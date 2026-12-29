# 08 — Production release: commit, push, publish and verification

## 1. Scope and authorization
The creator expressly requests Claude Code implement V3 and then commit, push and publish the game. This authorizes the intended **existing MANSION: BLACKOUT project and verified creator-owned experience**, not arbitrary repositories, new public experiences, unrelated accounts, destructive changes, buying Robux, force-push, branch protection bypass or publishing another target. Reconcile actual repo instructions with supported deployment access. No need to ask repetitive approval for routine explicitly requested commit/push/publish once identity, access and readiness are verified, but if identity ambiguous or key owner-only action needed, stop that action and ask the smallest clarification. Never invent access or game ID. This package itself did not have the game code/repo or authenticated Studio.

## 2. Phase A — baseline and target audit
Before any modification record:
- `git status --short --branch`, `git rev-parse --show-toplevel`, `git branch --show-current`, `git log -1 --oneline`; inspect `git remote -v` privately and actual repo/branch protection/CI. Never include remote token credentials in report; redact URLs if sensitive. Determine approved remote/branch from repo config, creator's existing workflow and instructions; if detached HEAD, ambiguous multiple remotes, unrelated changes or missing remote do not guess. Choose established feature/release branch or authorized main workflow; document.
- Review existing CLAUDE.md/AGENTS.md, .gitignore, Rojo project/build workflow, game source/assets, existing release CI and deployment scripts. Identify whether repository contains actual editable place or Rojo-synced scripts plus Studio world, and exact source-of-truth. If no current source, request repository/Studio export instead of fabricating game. 
- Record current Git HEAD SHA and intended rollback base; preserve user uncommitted/unstaged modifications. Do not run destructive `git reset --hard`, `git clean -fd`, overwrite unrelated files, auto-stash creator changes without clarity, delete history, expose keys, or force-push. Use explicit path staging. If conflict with creator changes, isolate/resolve carefully or ask before altering unrelated work.
- Identify **Roblox universe/experience ID and place ID** separately via actual Studio place info, project deploy config or Creator Dashboard existing experience. Verify title/creator ownership and that target is correct main/start place or intended subplace. No guessed IDs. Verify Studio/official deployment capability, permission to publish under current signed-in creator/group role, current published version, private test target if available. Use existing credentials/config, keep tokens private, no requests for passwords in chat; owner can perform login through authorized UI if needed.
- Verify Ice game pass target (actual universe, pass ID, configured base price10/sale, approved icon/description), authorized original skin/audio assets and permissions. If creator setup required, record exact blocker. Game pass separate from place publish; do not create unrelated passes or spend Robux. 
- Audit actual production data schema/keys and migration/rollback compatibility; no production resets or fake wins. Ensure test/debug settings disabled except server-authorized /dev.
- Create `docs/V3_IMPLEMENTATION_STATUS.md`, `docs/V3_REPOSITORY_MAPPING.md`, `docs/V3_TEST_RESULTS.md`, release metadata (nonsecret). Keep actual IDs as needed in project configuration; never commit authentication secrets.

## 3. Phase B — implement, test and build exact release content
Execute milestones 0–8 from master. Plan only when necessary, then write actual Luau/Studio game data. Complete all requests with real controls, server authority, original asset variants, AI and persistence. Run installed build/type/lint/unit checks and fix errors. Discover actual tool versions/commands; e.g. if project uses Rojo, inspect `rojo --version` and project mapping; run its supported build command with actual output path (example `rojo build default.project.json -o build/MansionBlackoutV3.rbxlx` only if correct for this repo). If game environment data lives in Studio exclusively, use the verified existing workflow to synchronize/export place content; a source-only Rojo build may omit world assets if mapping incomplete, never publish incomplete file. Use actual build artifacts and inspect open in Studio.
- Use safe local/generated output folder per repo .gitignore; do not commit massive unrelated cache, logs, test profiles, auth credentials, or binary artifacts unless repo intentionally tracks them as source-of-truth. Include required original authored assets/config/metadata and reproducible build instructions.
- Run V3 acceptance matrix, V2 regression, actual 3/4/5 multiplayer and bots, mobile/gamepad, actual avatar and wall/physics, real UI actions, verified pass setup, migration/receipt, dev access. Separate mock vs live. Fix all P0/P1 issues. Validate no stale developer privilege or production fake entitlement. Profile test environment isolated; no real purchase to test. If approved audio ID import was V2 pending, resolve actual asset/permission before release or clearly mark real blocker.
- Actual final artifact from final source, record build path, tool version, build logs and file hash where practical (SHA256). Confirm actual place opens with expected V3 source and original environment; ensure all required original map tiers and shop UI present. Do not assert static build proves engine correctness.

### P0 gate (must pass)
No impossible/failing qualifying match, wrong timer, roster >5, actual participant hidden-info leak, freeze lock/permanent speed exploit, Fist wrong contact/wall tag, Wallbreaker protected/outside destruction or stale map/vision/collision, invalid progression/duplicate win/spend, unauthorized /dev, client-granted ice/paid entitlement, broken profile/migration, secret leakage, wrong universe/place/branch, major crash or missing required source/assets. A failure or unverified critical behavior blocks public publish.
### P1 gate (requested functional readiness)
Actual Hide/Show and Spectate clickable, compact usable across inputs, all avatars/skins correctly present and approved, real bots AI and practice mode, wheel presentation correct, Gun/Scythe preserved, real configured and verified Fire/Ice shop, proximity and audio, repeated clean rounds. If unavailable owner-only setup or crucial runtime verification, not fully release-ready; do not silently publish broken/incomplete V3. Commit/push tested implementation to allowed branch with explicit status if appropriate; finish owner step before live publish.
### P2
Measured aesthetics/tuning/performance improvements; document accepted minor nonblocking limitations only with evidence. Creator-requested hard numbers unchanged.

## 4. Phase C — review and commit real implementation
After final code/build/tests:
1. Inspect `git status --short`, `git diff --stat`, `git diff --check`, reviewed actual diff and changes to dependencies, data schema, remote permissions, monetization. Run secret scan if available/appropriate, inspect config and .gitignore. Ensure user work preserved, no accidental key, production profiles, giant cache, signed URL, credentials, or test-only force flags. Verify all requested relevant implementation, tests, docs and required original assets included. Do not stage unrelated preexisting changes just because user said "all"; commit all V3-related actual changes.
2. Stage explicit real changed paths with `git add -- <actual-paths>`. If clean repo and all changes verified V3, broad staging only if no unrelated files/secrets after inspection; explicit staging safer. Check `git diff --cached --stat`, `git diff --cached --check`, staged diff. Do not commit empty placeholder or claim commit if no actual files.
3. Commit with meaningful message, e.g. `git commit -m "feat: release Mansion Blackout V3 gameplay and progression"` after actual changes. If repo requires milestone commits, preserve existing convention and final release commit; do not squash/rewrite history without authorization. Check `git rev-parse HEAD`, `git show --stat --oneline HEAD`, `git status --short --branch`. Record actual commit SHA and branch, distinguish unrelated uncommitted work.
4. Ensure final release artifact corresponds to committed actual source/config; if build generated after commit without source changes record SHA and hash. If fixes required after commit, make additional reviewed commit; no amend/force without need. If release report after publishing changes docs, a separate docs commit is fine (do not claim a docs-only commit is actual deployed code).

## 5. Phase D — push to verified authorized remote
Use actual established repository workflow. Verify remote host/name/branch/upstream from config, permissions and current history. Use existing authenticated Git CLI or connector as permitted. Example commands (placeholders resolve **actual** values, never paste angle brackets literally):
```bash
git status --short --branch
git branch --show-current
git remote -v
git fetch <verified-remote>
# inspect upstream/divergence and CI, preserve unrelated work
git push -u <verified-remote> <verified-release-branch>
git ls-remote --heads <verified-remote> <verified-release-branch>
```
- If branch already has upstream, use normal `git push` after verifying target. If non-fast-forward, branch protection or review required, use project's supported merge/PR workflow; do not force or bypass. Resolve conflicts carefully without discarding other changes. If protected main requires PR, push feature/release branch and open/update allowed PR only if authenticated/authorized; wait for required checks/approval before merging/publishing from main if workflow demands. No accidental fork or public repo. Do not create unrelated repo.
- Verify actual successful push output and remote branch references matching intended SHA (or approved merge commit). Record commit SHA, branch and PR/CI status. If auth/network fails, report exact error and required login/permission; don't claim push. If publication requires remote CI artifact, wait for real successful workflow and use corresponding artifact; no duplicate alternate publish.
- User asked commit/push all relevant V3 code. If runtime gate blocks live publication but verified implementation ready in branch, commit and push where allowed with honest status; do not imply published. Do not push known unsafe secrets or destructive unverified migration. 
## 6. Phase E — publish the existing Roblox experience
Only after release gates pass and exact target verified. Supported choices:
1. **Existing Studio workflow:** open actual verified built/synced place in Roblox Studio, use official publish-to-existing-experience/place workflow (e.g. current Studio File > Publish to Roblox / Publish to Roblox As when appropriate; verify current UI and exact existing target). Confirm correct universe/place and owner, not accidental new experience. If using synced source, ensure Studio DataModel includes current committed V3 edits/assets/maps. Save local editable source backup/build first. Publish under creator-authorized account and required permissions.
2. **Existing authenticated official deployment pipeline:** if repo already uses supported Roblox Open Cloud place publishing or official approved CI, verify target IDs, official endpoint/tool version, artifacts/content type and permissions against current Roblox docs. Use secret manager/environment already configured; no credentials printed, written to source, or requested in chat. Run existing publish command/workflow on verified commit and artifact. Do not invent CLI/npm command, undocumented API or simulate successful response. If environment lacks Studio control or official authenticated pipeline, give creator exact manual Studio publish steps and mark BLOCKED. 
3. **No arbitrary web scraping/unsupported tools** to bypass Roblox access, account/2FA, moderation, group or branch rules. If login/manual action required, instruct creator to perform authorized action. Do not create new experience/monetization product outside verified scope. Do not automatically switch experience privacy/public visibility, disable content maturity/safety or overwrite all places unless explicitly part of intended existing release workflow and verified; preserve current visibility/settings. User asked publish *the game*, publish intended place updates, not unintended change to audience/privacy.
- Before publish final confirmation screen/CI config must match actual universe/place ID and artifact, version, correct player cap 5, pass ID/base price10 and owned experience. No fake placeholders, debug forced roles/wins, test datastore config or missing paid pass. 
- Existing live servers may continue old version until restart/new server. Follow user's existing deployment policy, avoid disruptive forced shutdown unless explicitly authorized and safe; document version availability/rollout. No mass actions beyond requested publication.
- Publishing source and creating a pass are separate; verify product configuration and permissions in Creator Dashboard (actual official workflow). If owner-only setup required, describe precise step. Do not buy/test with real Robux unless user themselves chooses; legitimate supported test/cancel/owned account alternative. 
## 7. Phase F — verify release and smoke test
- Capture actual publish success receipt/output, experience title, universe ID, place ID, new place version/time/version history, artifact/commit SHA correspondence. If result uncertain, verify official published state before any retry; don't duplicate publish blindly. 
- Verify creator dashboard/version history or actual supported deployment API shows intended release. If possible join new/private staging/current published server with authorized test accounts or Studio appropriate workflow, verify V3 version label, lobby/top button, standardized noob, bot cap/practice, core gameplay and scan/abilities, profile loads, Fire shop and Ice actual prompt metadata without purchasing. Check logs/server errors. New live published server may differ from Studio; clearly mark environment. Do not expose personal player data. 
- If severe bug after publish, follow verified rollback policy and user's release authority. Use known prior editable place/version or approved Git revert/new fix commit with data-compatible migration; never blindly roll back profile schema or delete V3 earned progress/paid ownership. If earlier binary cannot preserve new fields, prefer safe roll-forward hotfix / temporarily disable feature via supported configuration, coordinate creator. Record rollback version/action/evidence. Not a destructive Git force reset.
- Final `git status`, remote SHA, publication verification and known limitations. If release report/docs added after publish, reviewed separate docs commit/push where authorized, distinguish published code commit.

## 8. Exact final report (do not fabricate)
```md
# V3 implementation / release report
- Existing repo and source of truth:
- Baseline commit; working user changes preserved:
- Implemented V3-0..9 status:
- Requirement R01..R13 table with actual source paths and evidence:
- Actual checks executed + observed output; failed/not run/blockers:
- Roblox Studio 3/4/5-human / bots / mobile tests:
- Profile migration, receipt, Fire and Ice ownership evidence:
- Map destructions / movement / vision / AI and measured performance:
- Ice verified game pass ID / base price / availability; no purchase made:
- Build path / tool version / artifact hash:
- Git commit SHA / branch / remote confirmation and PR/CI if applicable:
- Publication target universe/place and creator verification:
- Publish command/workflow and actual resulting version/receipt:
- Live smoke test actual result / why not run:
- Blocked actions (exact owner manual steps / required access):
- Known limitations, proposed tuning changes, rollback plan:
```

When blocked, say what is and is not complete precisely. An MD prompt package is not a game implementation, a local commit is not push, pushed code is not published Roblox place, and Studio build is not evidence of live publish. Never label all tasks complete if critical items remain. Provide exact manual owner steps and resume prompt for remaining release.
