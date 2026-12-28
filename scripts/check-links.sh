#!/usr/bin/env bash
# Run from any directory with lychee installed. Online checks also use GitHub CLI.
set -euo pipefail
cd "$(dirname "$0")/.."

inputs=(./*.md profile/*.md .github/ISSUE_TEMPLATE/*.yml)
root="file://${PWD// /%20}"
# Test absolute links to our own documents and issue forms against this checkout.
# The private form requires sign-in. Check its availability through the API below.
options=(
  --no-progress --include-fragments --exclude-all-private
  --remap "^https://github\.com/mrfdev/\.github/(?:blob|tree)/main/(.*)$ $root/\$1"
  --remap "^https://github\.com/mrfdev/\.github/issues/new\?template=([^&]+).* $root/.github/ISSUE_TEMPLATE/\$1"
  --exclude '^https://github\.com/mrfdev/\.github/security/advisories/new$'
)

case "${1:-}" in
  '') exec lychee --offline "${options[@]}" "${inputs[@]}" ;;
  --online) ;;
  *) echo "Usage: $0 [--online]" >&2; exit 2 ;;
esac

result=0
lychee --host-concurrency 2 --max-retries 2 "${options[@]}" "${inputs[@]}" || result=1

github_read() {
  local attempt response
  for attempt in 1 2 3; do
    if response=$(gh api "$@"); then
      printf '%s\n' "$response"
      return 0
    fi
    if (( attempt == 3 )); then return 1; fi
    sleep "$((attempt * 2))"
  done
}

reporting=$(github_read repos/mrfdev/.github/private-vulnerability-reporting --jq .enabled)
if [[ "$reporting" != true ]]; then
  echo "Private reporting is unavailable on mrfdev/.github. Check the security settings." >&2
  result=1
fi

# GitHub redirects renamed repositories and returns 200 even for archived ones.
# Compare the original URLs with the public catalog, including forks.
linked=$(lychee --dump "${inputs[@]}" |
  sed -nE 's|^https?://github\.com/mrfdev/([[:alnum:]_.-]+).*|\1|p' | sort -fu)
catalog=$(github_read --paginate 'orgs/mrfdev/repos?type=public&per_page=100' \
  --jq '.[] | [.name, .archived] | @tsv')
awk '
  NR == FNR { archived[tolower($1)] = $2; next }
  NF {
    name = tolower($1)
    if (!(name in archived)) {
      print "Check mrfdev/" $1 " (renamed, moved or no longer public)"
      failed = 1
    } else if (archived[name] == "true") {
      print "Check mrfdev/" $1 " (archived)"
      failed = 1
    }
    count++
  }
  END {
    if (!count) { print "No mrfdev links found. Check the link extraction."; exit 1 }
    print "Checked", count, "linked mrfdev repositories."
    exit failed
  }
' <(printf '%s\n' "$catalog") - <<< "$linked" || result=1
exit "$result"
