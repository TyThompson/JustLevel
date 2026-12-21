# Addon Gazette notes

JustLevel ships **one Gazette story per CurseForge release**. Players should see the final behavior since the last `N-N-N-release` tag, not one small story per TOC bump.

`CHANGELOG.md` can keep a section for each TOC bump. That file is the development history. `GazetteProvider.lua` is what Addon Gazette shows.

## Between releases

1. Bump `## Version` in `JustLevel.toc` and `JustLevelTrace/JustLevelTrace.toc`.
2. Record the TOC bump in `CHANGELOG.md` if you want the per-version history.
3. Rewrite the single pending Gazette story so it describes the final player-facing behavior since the last CurseForge release tag. Update that story's version, numeric ID, date, headline, and changes to match the new TOC.
4. Fold the new change into that same story. Do not prepend another Gazette release for a TOC bump.
5. Drop notes that a later change reversed or replaced. The pending story must not contradict itself.
6. Keep each pending change line to no more than two sentences when possible. Split a longer fact across extra lines in that same story, and do not drop a real player-facing change. `CHANGELOG.md` per-version bullets can stay as development history.
7. Leave Gazette IDs from earlier CurseForge releases unchanged.

Gazette `currentVersion` must match `## Version` in `JustLevel.toc`. Numeric IDs use `major * 1000000 + minor * 1000 + patch` (`1.1.108` → `1001108`).

Do not regenerate `GazetteProvider.lua` from the full `CHANGELOG.md`. That recreates one story per TOC bump.

CI checks that Gazette has exactly one version newer than the latest `N-N-N-release` tag when that tag is available, and that the newest Gazette version matches the TOC. After a release tag lands on the current TOC, the next TOC bump starts the next pending story.

## Release

Publish by tagging current `main` as `N-N-N-release`. Do not tag from a notes-only pull request. After that tag exists, keep the shipped Gazette story as published history.
