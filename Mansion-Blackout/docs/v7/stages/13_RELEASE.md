# 13 • Commit, push, publish and verify

## Establish the target

Run external operations only in full release mode. Resolve the independent root, verified upstream and destination branch, required review process, production deployment triggers, configured Roblox owner or group, universe, specific existing place, actual current version and rollback artifact. Keep private values out of the report. Never invent a target or overwrite the original local projects. If Studio is the source of truth, confirm which sync and export yield the complete place. Never publish a code-only build missing map, avatar assets, tags, collision groups, terrain, audio or products.

Review V7 changes and evidence from qa/ACCEPTANCE.md. Confirm no developer fixture can issue free production ownership, no accidental paid modifications, actual data migration and a compatible previous version or roll-forward plan. If CI automatically releases on push, finish all publication checks before that push. Otherwise complete authorized safe Git review work even when publisher access is missing. Keep blocked evidence distinct.

## Git procedure

Use actual repository procedures. Example commands below are checks in the independent V7 root. No new remote or repository based on guesses.

```sh
git rev-parse --show-toplevel
git status --short --branch
git diff --stat
git diff --check
```

Review tracked and untracked changes. Stage only intended source, necessary maps or assets, tests, mappings and relevant documentation with explicit reviewed paths. Follow the project's large-file and branch rules. No credentials, local caches, unrelated work or private gameplay logs. Review the staged diff before committing.

```sh
git diff --cached --check
git diff --cached --stat
git diff --cached
git commit -m "Add V7 Flash Step, Dead Zone and Hider Dash"
git rev-parse HEAD
git show --stat --oneline HEAD
```

Use `git push` only with the verified upstream and expected branch behavior, otherwise supply the actual reviewed mapping. Never force-push or rewrite unrelated history. Observe branch policy, required checks and merge results. Verify remote head, distinguish a pending review from a shipped merge and rebuild if the merge changes the tested tree. Do not invent an empty commit if everything already exists.

## Publish the complete tested artifact once

Record release commit or merged SHA, final build command or Studio workflow, artifact path and digest. Verify the exported place contains all original map variants, server systems, new geometry metadata and client scripts. Use the approved authenticated existing Roblox deployment pipeline or Studio's supported publish-to-existing-place command with the correct independent candidate. Preserve audience, place configuration and pass prices. Do not publish twice if CI has already done it. Confirm official version history or deployment receipt before retrying a timeout. Git success alone is insufficient.

Enter a fresh server when available. Confirm V7 build, lobby categories, Dash access, Flash Step passivity, visible Dead Zone, known stair route and return to lobby. Use test accounts or approved practice fixtures without real purchases or altering other players. Record the tested version, prior stable version and any rollout limitation for older servers. If severe regression appears, follow the established compatible rollback or reviewed corrective build. Never roll back players' data or erase new entitlements.

## Final receipt

Report separate statuses for local implementation, tests, device play, reviewed commit, pushed SHA, CI/merge, artifact, official published version and fresh-server behavior. Include unresolved dependencies, original source preservation and an actionable recovery path. If a later documentation commit is required, identify it separately from the build commit. On context reset query receipts and history first. Never republish merely because the earlier conversation ended.
