# 15 • Review, commit, push, publish and verify

## Scope

Run release actions only under full prompt B. Confirm original local source files and Git state are preserved. Identify the actual independent V8 working tree, current branch, upstream, branch protections, CI triggers, deployment owner or group, correct existing universe and place, known recovery version and asset upload workflow. Confirm whether Git push publishes automatically before pushing. Never guess an ID or create a replacement public game. If access is missing finish safe independent work and record which operation is blocked.

## Prepare a complete candidate

- [ ] Verify all stages and test evidence on the intended candidate. No blocking defects remain. Include all mansion variants, lobby, collision groups, authorized icon IDs, five equipped Beast looks, animations, effect templates, UI, scripts and existing products. Reject an incomplete script-only map export.
- [ ] Verify source mapping and supported Roblox build or Studio copy workflow. Record artifact path, build identifier and digest. Prefer a fresh candidate made from the final exact revision. If a merge changes the tree, repeat applicable testing on that tree.
- [ ] Confirm profile migration, entitlement receipts, rollback reader compatibility, trade settlement recovery and permission defaults. Old servers that write older snapshots must drain or be prevented from trading before rollout. Use a feature gate for new trades independent of journal recovery. Keep admin permission denial as the default.
- [ ] Confirm clean authorized asset imports and usage permissions. No unreviewed public distribution or paid purchases. Keep secrets, test inventory, forced admin or targeting tools and private traces out of the published build.

## Normal Git flow

Use repository-specific conventions. Example read-only checks in the independent V8 root follow.

```sh
git rev-parse --show-toplevel
git status --short --branch
git diff --stat
git diff --check
```

Inspect actual changed and new files. Explicitly stage reviewed implementation paths including the mapped assets, migration, tests and relevant documentation. Preserve unrelated changes. Review the staged diff. Use the real existing remote and review workflow. Do not overwrite anyone's work, bypass checks, force-push, add credentials or fabricate a revision.

```sh
git diff --cached --check
git diff --cached --stat
git diff --cached
git commit -m "Ship V8 tracking, combat, movement, Beast cosmetics, trading and challenges"
git rev-parse HEAD
git show --stat --oneline HEAD
```

Use `git push` only after verifying current upstream behavior. Otherwise specify the actual reviewed remote and branch mapping. Verify the remote branch or merge SHA and observe CI. If push triggers production, complete all release gates before that push. A pending review stays pending. A non-deploying review push can proceed while publisher credentials are unavailable if the change is ready. A commit is not a Roblox version.

## Publication and recovery

Publish the tested complete candidate once using the verified existing Roblox pipeline or supported Studio publish-to-existing-place workflow. If CI already deployed, inspect that deployment instead. Preserve audience, supported devices, pass prices and place identity. Record actual deployment output and verify version history before any retry. After an ambiguous timeout check the official place revision and running build before resubmission.

In a fresh server inspect version, lobby toggle, original avatar, inventory and icons, server policy availability, mobile hold, one shot per second, head start, three-second arrow, Scan cooldown and approved admin menu. Use authorized test accounts or private test fixtures. No live item exchange or real charge is required. Log failures without exposing credentials. If a severe trade problem appears disable new negotiations immediately while leaving reconciliation active. Reconcile in-flight journal decisions, then use a compatible known recovery revision or reviewed forward repair. Never roll profiles back or resurrect spent items. Recheck the official version and smoke test.

## Final evidence

Report V8 workspace, preserved originals, source SHA, remote SHA, review and CI, exact build artifact, creator, universe, place, previous and new versions, deployment timestamp, fresh-server proof, migration and recovery status, blocked steps and known issues. If review notes change after release, distinguish the later notes-only commit from the deployed build.
