# 12 • Release, verify and recover

## Scope and preflight

Only run remote operations in explicit full-release mode. Check the root resolves to the independent V6 copy, not any source in Downloads. Confirm the correct existing owner/group, universe, place, start or subplace identity, account access, prior stable version, known rollback mechanism, Git remote, protected branch rules, build source, release tags and CI publish triggers. Match IDs against actual configuration and the official experience. A similar name is insufficient. Do not create a replacement experience or change visibility. Never print credentials, buy assets or make live test purchases.

- [ ] Compare the full candidate with the baseline. Verify geometry, models, script mapping, animation permissions, camera, GUI, upgrades, entitlements, migrations and prior shop products. A script-only build may lack the actual map. Use supported Studio export or current release tooling for a complete build.
- [ ] Run actual project-supported checks and record the test matrix. Resolve known blocking issues first. With missing critical engine validation, hold production publication and auto-deploying pushes. Complete local and safe nondeploying review work within scope. Mark outstanding steps accurately.
- [ ] Confirm rollback retains unknown profile keys, both new ownership flags and spend receipts. Prefer a compatible rollback build or forward fix over overwriting profiles. Never restore a historical snapshot of player data to roll back gameplay.

## Commit and push

Run commands selectively from the verified independent Git root. Respect existing hooks, deployment branches and review process. Omit unrelated changes and credentials. If a project uses a non-Git place export, identify the real repository before any push. Never create a remote based on a guessed name.

```sh
git rev-parse --show-toplevel
git status --short --branch
git diff --stat
git diff --check
```

Inspect pending local-only files separately. Stage reviewed source, mapped assets, tests and necessary documentation by explicit paths using `git add -- <reviewed paths>` with real paths substituted. Inspect staged content and any large-file workflow. Never use force push, history rewrite, a destructive reset or empty release commit.

```sh
git diff --cached --check
git diff --cached --stat
git diff --cached
git commit -m "Ship V6 mobile Gun controls, Self-Destruct and Flashbang"
git rev-parse HEAD
git show --stat --oneline HEAD
```

Push to the verified branch with its actual workflow. When upstream is already verified and normal push semantics match, use `git push`. Otherwise use the verified remote and explicit branch mapping from the project. Verify remote SHA via its actual head or merged revision and observe required CI. Record a pending review honestly. Do not bypass protected branches. If push triggers publication, verify deployment via CI before any manual action. Do not publish twice.

## Publish once

Associate the final tested place artifact and digest with its actual source revision. Rebuild and recheck any merge that differs. Publish using the official existing authenticated Roblox release pipeline or Studio publish-to-existing-place from the complete V6 candidate. Never publish the V4/V5 local place. Preserve account, price, release audience and intended target. Record the actual official place version and timestamp. On timeout check version history and workflow output before retrying. A Git push alone does not establish a successful Roblox release.

Smoke-test a fresh server. Check the version, correct lobby, Taunt cards, mobile Gun with human Seeker in Practice, camera, warning, recovery and normal lobby return. Use approved test accounts without live grants. Do not disrupt other active players. Older servers may still run the prior version. Observe normal rollout behavior.

## Closeout

Report original project preservation, independent root, actual change list, tests and hardware coverage, unresolved issues, final commit and remote SHA, CI result, artifact, creator/universe/place, previous and new official versions and fresh-server outcome. Clearly distinguish each unknown. If release fails, preserve tested work and evidence. For a severe live regression use the established compatible rollback procedure or a reviewed repair. Recheck the fresh server and both old and new entitlements. If final notes need a follow-up commit, distinguish that revision from the deployed build.
