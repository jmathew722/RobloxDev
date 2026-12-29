# 12 | Future release from the separate V5 project

## Current scope

All files in the original Roblox Creation folder under Downloads are read-only. This release chapter is for the later V5 execution run. Never sync into, save into, run a formatter against, change Git state inside or publish the original V4 project. If the current request is review-only, report findings and stop before all modification, commit, push and publication steps. Keep V5 entirely separate. The following steps apply when the creator starts V5 implementation and release with the execution prompt.

## Select a complete working source

Read V4 project metadata and repository configuration without changing anything. Prefer a fresh separate clone into an unused V5 directory using the verified upstream and baseline, then copy relevant local source/assets that have not yet been committed from V4 into the V5 copy with an explicit inventory. If V4 is only a local place, duplicate the place into a new V5 workspace and work on the duplicate. If the source is a non-Git export, preserve its folder layout and identify the actual repository before pushing. Do not use a linked Git worktree that edits Git metadata in the original folder. Avoid writing through symlinks, absolute Rojo paths, output paths, Studio autosave or old sync sessions to V4. Never bring secrets, browser data or local credentials into the new repository.

Review the actual baseline SHA, branch, upstream, existing release workflow and deployment triggers. Some repositories deploy on push. Determine this before pushing. Identify the existing Roblox experience, creator or group, universe ID, start place or intended subplace ID, current version, appropriate account permissions and recovery version. Distinguish a local source copy from a live place target. Keep a recoverable V4 version and migration strategy. Do not create a new public experience or change its audience.

## Build and verify

Use installed project-supported type checks, lint, tests, Studio, Rojo and release tooling. Verify real map hierarchy, scripts, assets, animations, game passes, current content permissions and production settings. Run the actual available commands. A Rojo project containing only code may require syncing to the V5 place copy before exporting a complete world. Compare the output against V4's actual content. Record the editable artifact path and hash. Do not publish an incomplete source-only arena.

Check the human Seeker fix, multiplayer, private reveal windows, avatar restoration, hidden UI, shield interception, new paid-in-trophies roles and safe migrations in real engine/tests. Fix known material defects. If essential publisher access is unavailable or the target is unclear, complete independent implementation and verified Git work where possible and specify the missing dependency. Keep failed, untested and successful checks distinct.

## Commit and push from V5 only

1. Confirm current Git root is the separate V5 working tree and latest intended baseline. Inspect status, diff, required assets and any unrelated source already present. Keep secrets, local profiles, diagnostics and unrelated files out of the commit. Follow the repository's rules for tracked place files and large assets.
2. Stage all relevant V5 implementation, tests, original assets, mappings and necessary documentation by reviewed paths. Run `git diff --cached --check` and review staged contents. Commit a meaningful change such as `git commit -m "Implement V5 Taunt Roles, challenges, avatars and bot fixes"`. Capture `git rev-parse HEAD` and `git show --stat --oneline HEAD`. No empty release commit.
3. Push the approved branch with the established remote and workflow. Verify its remote SHA and any pull request, build or required review. Where branch protection exists, follow the normal process. Do not force push, bypass review, reset user work or leak credential-bearing URLs. If a correction is needed, make another reviewed commit, push and rebuild from the final version.
4. Associate the final artifact with the actual release commit or verified merge. If approved CI automatically publishes on that push, observe the workflow and verify its artifact and Roblox response. Do not run an additional blind publication.

## Publish the V5 build

Use Roblox Studio's supported publish-to-existing-place workflow with the complete V5 build and verified target, or the project's authenticated official deployment pipeline. Avoid an unrelated new place or accidental source overwrite. Use actual creator credentials through existing supported sign-in. No secrets in chat or repository. Preserve V4 store fields, place visibility, device support and pricing. Check actual deployment receipt/version history after the action. If success is ambiguous, query the official place version before retrying.

Smoke-test a fresh server where available. Confirm V5 version, own avatar, Taunt Roles, bot selection, the correct controls, challenge launch and safe return. Verify startup without resetting live progress or making Robux purchases. Old servers may run prior code. Follow the actual rollout policy with backward-safe records. If a severe regression appears, use a known compatible prior version or issue a reviewed roll-forward fix. Never erase paid items, owned Taunts, trophies or challenge completion as part of rollback.

## Final evidence

Report original V4 preservation, new V5 working path, changed modules and assets, previous and final revisions, actual automated and Studio checks, known limitations, commit SHA, branch, verified remote SHA, CI or review state, target universe and place, official place version, artifact identity, live smoke result and rollback plan. If release notes need a later docs-only commit, distinguish it from the commit used to build the published place.
