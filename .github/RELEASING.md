# Build and release setup

Both workflows generate `CHANGELOG.md` before packaging. The generated file is ignored by Git; it is supplied to BigWigs Packager as a manual changelog and saved with the build artifacts. No bot commit is created. GitHub Releases retains published release notes.

## Commit subjects

| Prefix | Release notes |
| --- | --- |
| `feat:`, `feat(scope):` | Added |
| `fix:`, `fix(scope):` | Fixed |
| `perf:`, `perf(scope):` | Improved |
| Any accepted prefix with `(internal)` scope | Omitted |
| Other prefixes or no prefix | Omitted |

Write the subject for players: `fix(nameplates): restore missing crowd-control auras`. Scopes and prefixes are removed from notes. `!` marks a breaking change. Merge subjects and duplicate notes are omitted. If nothing matches, notes say “Maintenance release.”

Version tags use forms such as `0.1.0`, `v0.1.0`, or `0.2.0-beta.1`. Tag builds use changes since the previous reachable version tag; branch builds use changes since the latest reachable version tag. Without a previous tag, matching commits from the full history are included. Both checkouts fetch full history.

## Package names

Both workflows set ZIP filenames and upload labels to `ElvUI_QuickAuraFilters-{project-version}`. Packager's `-n` argument uses a colon to separate the filename template from the upload label template. Providing only the filename leaves the upload label at its default.

A `0.1.0` tag produces `ElvUI_QuickAuraFilters-0.1.0.zip` and an `ElvUI_QuickAuraFilters-0.1.0` label. Later development builds use Git's tag-distance version, such as `ElvUI_QuickAuraFilters-0.1.0-3-gabcdef0`. Before any version tag exists, the version is the abbreviated commit SHA. Adding a version tag triggers the release workflow; it is a publishing action.

## GitHub configuration

- `CF_API_TOKEN` secret: CurseForge upload token. Workflows also accept the older `CF_API_KEY` secret name as a fallback.
- `WAGO_API_TOKEN` secret: Wago upload token.
- `DISCORD_COMMITS_WEBHOOK` secret: development notification webhook. If absent, notifications are skipped.
- `ANNOUNCER_BOT_TOKEN` secret: release bot token. If absent, announcements are skipped.
- `GITHUB_TOKEN`: provided by Actions; release workflow grants it `contents: write` and passes it to packager as `GH_API_TOKEN`.
- The addon TOC configures CurseForge project `1862760` and Wago project `vNAW2pKo`. Uploads also require the corresponding API secrets. Store upload credentials only in secrets.

Release announcements use news channel `1164433316976537620`. The bot needs permission to send and publish messages there. Release notes appear directly in the message; lengthy notes are shortened with a link to the full GitHub release. Development notifications keep the Repooc Reforged community banner and all pushed commit details, including internal commits; only player-facing changelogs are filtered.

The copied Netlify deployment step and Ratio Minimap Auras channel links have been removed. General help uses the Repooc Reforged Discord link.

## Local checks

Run `python .github/scripts/test_changelog.py` for isolated Git history tests. Run `python .github/scripts/changelog.py` to preview development notes without packaging, uploading, or sending Discord messages. Workflows and uploads still require an actual Actions run after secrets are configured.
