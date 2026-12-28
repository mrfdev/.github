# mrfdev community resources

Looking for a Minecraft plugin, client mod or player guide? **[Browse the project directory](profile/README.md)**.

- [Get support](SUPPORT.md) for a project or find the right issue tracker.
- [Report a security or privacy concern privately](https://github.com/mrfdev/.github/security/advisories/new). Read the [security policy](SECURITY.md) before sharing details.
- [Contribute a fix or suggest an improvement](CONTRIBUTING.md).

## Maintaining this repository

[profile/README.md](profile/README.md) appears on the organization’s GitHub profile. Use absolute links there and in the shared guides so they work from other repositories. Link to project release pages and setup instructions instead of copying version numbers.

GitHub uses the support, security and contribution guides as [organization defaults](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file). A project’s own guide takes precedence. A project with its own issue templates or chooser configuration replaces the entire [shared issue chooser](.github/ISSUE_TEMPLATE/). Keep a private reporting link in any custom chooser.

## Checking links

The [link workflow](.github/workflows/check-links.yml) checks local files, headings and issue form targets on pull requests and pushes to `main`. On Mondays at 06:17 UTC and on manual runs, it also checks web links, verifies that private reporting is enabled and flags linked mrfdev repositories that have been archived, renamed or made private. Check the Actions log for failures. The workflow never edits files or opens issues.

Run the same checks from the repository root with [lychee](https://github.com/lycheeverse/lychee/releases) (tested with 0.25.0). Online checks also use an authenticated [GitHub CLI](https://cli.github.com/).

```sh
scripts/check-links.sh
scripts/check-links.sh --online
```

The private report form requires sign-in. When changing that route, confirm that private vulnerability reporting is enabled and open the form while signed in, without submitting a report.
