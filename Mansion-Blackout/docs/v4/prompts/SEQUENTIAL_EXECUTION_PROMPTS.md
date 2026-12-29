# Sequential Claude Code V4 execution and bug repair prompts

Use with actual game project and full kit. Master is binding contract. Each checkpoint is execution, not an isolated rewrite or plan. Continue automatically when feasible; resume after context changes by reading current status and actual source.

## V4-0 — Auditing real V3 game and release target
```text
Read the entire V4 kit and V3 spec if present. Audit actual existing MANSION: BLACKOUT Roblox repo/project, AGENTS.md/CLAUDE.md, place/maps/room/vision/weapon/input/avatar/actor/profile/shop/Dev/AI code, original assets, prior test results, current bugs, Git user edits/branch/remote, actual Roblox universe and place, authenticated supported publish workflow, real Ice pass ID/base10 and current data schema. Create actual docs/V4_REPOSITORY_MAPPING.md and V4_IMPLEMENTATION_STATUS.md, record baseline and test access, reproduce blocking bugs. Preserve repo and current game; don't guess target or start a demo. Continue code execution V4-1.
```
## V4-1 — Trophies, profile migration and earned purchases
```text
Implement V4-1 in actual source. Migrate V3 spendable win credits once to Trophies, keep lifetime wins, old receipts and Fire ownership, initialize HunterStats speed/visibility/hitbox each0..5, new owned Flamethrower, earned Ice/Electric flags. Preserve confirmed data, no reset on unavailable, safe atomic store transforms and receipt retry/dedup. Each stat upgrade exactly5 trophies per point max5, all15 total75; confirmed one click one increment, independent axes. Fire remains10 trophies, Flamethrower35 one-time owned, threshold weapons/abilities still lifetime3/5/7/10. No paid stat shortcut, practice/dev preview no persistence. Test V3 migration once, concurrent/stat/award/purchase/uncertain commit, insufficient, max, rejoin and threshold preservation. Update real status/evidence, proceed V4-2.
```
## V4-2 — Actual Hunter stats and interactive menu
```text
Implement immutable locked HunterStats at roster start and actual effective parameters in movement/vision/hitbox systems. Proposed +2.5% base speed/level (max12.5), +5 studs environment outline range/level, modest bounded tag forgiveness (Gun +0.15 studs/point, tiny real-contact tolerance), no ordinary Hider visuals outside authorized scan, no through-wall or Fist ranged contact. Movement priority upgraded base, correct Boost1.25 or Wallbreaker2, no stacking. Add real top Stats panel with five segments/0..5 each, exactly5 trophies upgrade, lifetime and trophy balance, pending/max/insufficient, real server response, safe mobile/desktop/gamepad. Preview max separate, no active round change. Run actual stat movement/outline/hitbox/menu tests, fix, record tuning and proceed.
```
## V4-3 — Rare earned skins and Electric pass
```text
Implement exact free per-eligible-qualifying-winner candidate draw integer1..200 (Ice1–2=1%, Electric3=0.5%, trophies4–200=98.5%). Preserve V3 every-third shared wheel 60/25/9/5/1, one immutable multiplier and individual draw once at valid finalization; lifetime amount retained even if new rare replaces all trophy amount, duplicate owned candidate falls back to normal trophies, receipt records actual applied result atomically/idempotently, no paid spins/rerolls or practice rewards. Add original Electric Beast cosmetic, permanent earned Ice/Electric independent of official pass ownership; prior Ice base10 pass retained, actual Electric game pass base100 Robux correct existing experience, verify ID/config/permissions/price, official server ownership refresh and explicit platform prompt only, no automatic purchases or invented IDs. Preserve Fire10 trophies. Add actual result/Shop odds and ownership UI. Test distribution/eligibility/wheel/duplicate receipts/migration/owned/cancel/spoof; actual owner-only setup blocker explicit. Proceed V4-4.
```
## V4-4 — Gun and Scythe dash
```text
Implement actual V4 Gun exact server min interval1/3s (3 accepted shots/s), immediate valid shot and hold-to-fire mouse/touch/controller, no lag burst, stop release/cancel/phase, correct server hitbox/LOS with stat levels. Replace Scythe primary stationary slash with actual short forward dash, 2-second start-to-start cooldown, bounded server path/swept real body contacts, obstacle stops and no through-wall/teleport, tag all valid distinct contacted Hiders once, preserve separate prior room sweep and gate conflicts, original dash animation/VFX approved, movement modifier restore and no stacked speed. Test actual Studio physics/LOS and server clock exact boundaries, inputs and cleanup. Fix failures and update status.
```
## V4-5 — Fist continuous punch animation
```text
Implement Fist while active Hunter equipped: original continuous alternating punching animation loop using actual supported Animator/rig and approved asset IDs, no active attack button, passive instant true body-contact tag independent of keyframe. Preserve lifetime10 unlock, no Gun-inflated/radius/through-wall tag at Hitbox5; actual plausible contact with fast movement, server ledger/deadline/dedup. No ordinary Hider flame/punch/skin effects exposed to Beast outside scan, clean stop/restore on role/avatar/spectator/end. Test loop actual playback and contact both directions, false near/wall, same rig sizes/skins, cleanup; report any asset import required. Proceed.
```
## V4-6 — Flamethrower full gameplay
```text
Implement fourth exclusive fictional Flamethrower, permanently buy35 trophies once. Actual server Ready→Charging 3.0s uninterrupted hold (no emission/tag before)→Firing with proposed3s meter at bottom→Recharging exactly5s after empty/release post-emission→Ready full, release/repress new charge, no early fire/lag burst/stale action. Actual original charge/flame/recharge animations and stylized non-graphic VFX, short bounded cone and real server LOS/contact exposure (~0.35s proposed) tags through common ledger, no through-wall. Sustained eligible authored group contact (~0.6s) shared DestructionService with actual collision/visual/outline/nav changes, bounded cap, protected floors/outer boundaries/lobby/admin/staging/templates, fresh map next round, original dissolve/fracture VFX not physics hazard. Gate conflicting Wallbreaker, use same bot action facade, no client damage or destruction list. Test exact timings, meter, actual touch/movement, walls/props/protected, cleanup and balance. Fix and proceed.
```
## V4-7 — Admin Room and clean UI
```text
Build actual original protected Admin Room annex in existing waiting lobby, visible barrier, touch/proximity native code dialog, accepted in-game code literal admin PLUS verified server creator/developer allowlist; private expiring sender-bound challenge, actual per-user gate passage only, no global collision off. Actual clickable central MAX EVERYTHING pedestal grants temporary all item/skin previews and effective stats5/5/5 via shared DeveloperPreview / V3 /dev, forces next Practice/no durable wins/trophies/paid ownership; public correct code denied, no profile writes, off/rejoin restores real profile. Polish compact top menu/Stats/Shop/Spectate/Add Bot/Hide and accessible weapon action controls, bottom Flame meter, rare results, cooldowns/pending/errors, real native click/touch/gamepad. Test authorized vs unauthorized physical passage/button, preview cleanup, no breakables in room, UI safe-area and actual click. Update status.
```
## V4-8 — Integration, balance, fixes
```text
Execute docs/07_QA_ACCEPTANCE_MATRIX.md on actual V4 source. Run actual discovered static/build/unit and Roblox Studio independent 3/4/5-human matches, bot Practice, mobile/gamepad, exact stat system and migration/spends, rare/Wheel and official paid ownership, original avatar/animation/vision, gun3/s/dash2s/contact/Fist/Flame3s charge/5s recharge and physical wall destruction, admin authorization/preview and clean HUD, V3 scan/circle/Wallbreaker/spectator/progression/audio. Reproduce and fix all P0/P1 bugs, rerun actual tests, measure balance/performance and tune only non-fixed values. Produce editable complete artifact. Honest PASS/FAIL/BLOCKED/NOT RUN; no fake Studio outputs, no unauthorized spend or data reset. Mark exact owner-only gates. Proceed V4-9 when ready.
```
## V4-9 — Actual Git commit, push and publish
```text
Creator requests commit/push/publish V4. Follow docs/08_RELEASE_GIT_AND_PUBLISH.md. Verify actual existing repo remote/branch, creator's Roblox universe/place, current auth and intended target, real Ice/Electric pass base10/100 IDs/permissions and original animation/asset approvals. P0/P1 release gates must pass for live publish. Review diff and existing user edits, stage all related actual V4 files only (no secrets/cache), meaningful commit, verify SHA, push authorized remote branch/PR workflow, verify remote SHA/CI. Build/sync exact committed full actual game, publish verified existing place via supported authenticated Studio or existing official pipeline, verify real place version/receipt and smoke test where authorized. No force, branch bypass, wrong/new experience or Robux purchase. If runtime/owner-pass/permissions unavailable, finish verified source/build/Git actions allowed, report precise publish blocked and next owner step, no fake success.
```

## Resume after context reset
```text
Read full V4 kit, actual V4_IMPLEMENTATION_STATUS.md, V4_REPOSITORY_MAPPING.md, current Git diff/source and test/release evidence. Find last genuinely complete milestone; don't trust checked boxes without code/behavior. Continue highest priority unfinished requirement, implement real code and rerun tests; preserve working V3/V4 and user edits. Execute remaining milestones and actual release workflow only on verified authorized target. Report exact bugs/blockers.
```
## Repair: trophies wrong, repeated upgrade or rare award
```text
Treat negative trophies, repeated stat deduction/level or rare/wheel duplicate as P0. Reproduce with actual schema and isolated fake atomic store; inspect migration once, lifetime vs trophies, stable operation IDs, purchase and award receipts, duplicate replay after rare ownership changes, concurrent spends/award, load error. Preserve prior data. Fix actual update transforms, server validation and UI pending/snapshot, test STAT/ECON/RWD exact candidate odds, same receipt, no player paid reroll or preview durable grant. Run real isolated evidence if available.
```
## Repair: admin room can be bypassed
```text
Reproduce with ordinary account knowing code admin, fake challenge, tailgate, direct remote/max button, stale actor and dev toggle. Verify trusted server owner/allowlist plus per-user gate permit, actual proximity/lobby and central button validation, Practice locked mode and preview copies not profile. Repair source, no globally open barrier or public permanent ownership/credits. Test authorized actual interaction separately; verify production denies spoof.
```
## Repair: weapons too OP or stuck
```text
Reproduce actual current Gun accepted timestamps, Scythe path/cooldown, Fist contact loop and Flame state/meter in engine fixture with two rooms, blocker, eligible group, protected wall, floor above. Fix exact hard rate3/s, dash2s, charge3s, recharge5s, actual contact/LOS, generation cancellation, one movement owner, bounds and destruction registry. Tune non-fixed dash distance, flame energy/range/exposure/cap, gun forgiveness/stat scaling only from measured balance. No wall noclip or hidden Hider visuals. Run GUN/DASH/FST/FLM/DST/BAL + V3 tests and evidence.
```
## Repair: UI click/meter/animation fails
```text
Inspect native input bindings, overlapping GUI buttons/topbar safe area, active/visible, focus, release/cancel, old round state, server ack/timestamps, animation rig/asset ownership, track lifecycle. Fix actual stat/shop/admin/spectate/hide and weapon controls, ensure Flame bottom bar correctly charges/drains/recharges, Fist loop and Scythe dash originals actually play, no duplicate tracks or lost controls. Test desktop/touch/controller, role swaps and repeated rounds; asset permission blockers honest.
```
## Finish release after creator-only setup
```text
Resume V4-9 from actual status. Verify creator-provided pass IDs/base prices and original animation approvals/Studio runtime results, owner allowlist and target universe/place. Re-run affected tests and actual edited place build. Review related diff, commit fixes and push approved remote branch, verify SHA. Publish exact correct existing game via authorized supported workflow only after critical gates pass, verify official version and live smoke/rollback. If still blocked provide exact action; do not claim permission/commit/push/publish not observed.
```
