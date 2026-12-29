# Sequential Claude Code execution prompts

Use these in the real source repository after placing the complete V3 kit in it. Master is source of truth; prompts are execution checkpoints, not independent speculative projects. Paste one at a time if Claude Code loses context, otherwise use full master and let it continue automatically. All actual tests and release actions must be truthfully reported.

## V3-0 — audit and release target

```text
Read the full MANSION: BLACKOUT V3 kit and V2 spec if present. Inspect actual existing game repository, CLAUDE.md/AGENTS.md, Git state/user changes, Rojo/project/place mapping, source and assets, actual V2 round/vision/weapon/persistence/audio/input/spectator modules, test toolchain, existing Roblox universe/place and deployment settings. Identify real verified remote/branch and creator-owned experience target, current place version and whether authenticated publishing/Studio is available. Do not expose secrets, publish now, override unrelated work or start new project. Create V3_IMPLEMENTATION_STATUS.md, V3_REPOSITORY_MAPPING.md, baseline checks and release target metadata. Then execute V3-1 through actual source, not just plan.
```

## V3-1 — actors, roster and Practice

```text
Implement V3-1 in actual V2 game. Generalize participants to typed Human/Bot actor records with unique keys, current models/generation, role/status and optional Player, no fake NPC UserIds or persistence. Preserve V2 180-second Hunt and scan, ready total3..5, one Beast, map tier from locked total count, real human priority, queued bots interface, late join spectator, no active roster insertion. Capture Qualifying (3..5 humans only, no override) vs Practice (bots/dev) at lock; maintain existing confirmed tag/forfeit/timer/abort winner ledger. Add immutable final result and award interface, no Practice durable progression. Use shared trusted action facade and test locked counts, actor identity, reset/cleanup. Update paths/status and run checks, proceed to V3-2.
```

## V3-2 — profile and earned shop

```text
Implement V3-2 actual profile migration from current verified V2 schema, non-decreasing lifetimeWins and distinct spendable winCredits (legacy wins migrate once into both), preserve old receipt dedup and existing progress. Pure server entitlements: Scythe3, Freeze Circle5, Wallbreaker7, Fist10 lifetime wins, defaults free. V3 Fire Beast cosmetic atomic purchase exactly10 win credits once; ownership and debit in same UpdateAsync/adapter transaction, no losing earned thresholds; merge concurrent award/preference, no default overwrite on load errors. Store next-round weapon/circle/ability/skin preferences separately, one per axis, lock at roster. Ice platform ownership interface prepared but no fake owned flag or ID. Practice/dev no profile awards. Test migration, duplicate/uncertain commit, spending, thresholds, stale client/spoof, rejoin and rollback compatibility. Run actual checks and update status.
```

## V3-3 — B Circle classes and movement

```text
Implement V3-3 by upgrading V2 ProximityService: visible shared ring, same-floor radius/hysteresis, Beast generic near notification and own Hider danger audio. Default B Circle applies exactly1.25× base speed while any eligible active Hider inside, clears when last exits/eliminated/round ends. Free Freeze B Circle at5 lifetime wins, exclusive alternate class keeping alert but replaces speed perk with per-entry exact2-second freeze; no refresh while inside, proposed6s immunity and new genuine entry required, actual human/NPC immobilization and thaw, no ordinary Hider effects visible to Beast. One effective movement modifier owner, freeze/locked > Wallbreaker2× > circle1.25× > base, no stacking/stale restoration. Test actual proximity, multiple/floor, freeze movement and cleanup; update status and proceed.
```

## V3-4 — Fist and Wallbreaker

```text
Implement V3-4. Add free Fist at10 lifetime wins, exclusive weapon passive actual body contact elimination only, no primary attack button, trusted current actor/hull intersection plus actual blocker checks, no expanded gun/radius or client target, duplicate touch and deadline handled. Add free Wallbreaker at7 lifetime wins separate selectable extra active ability, scan retained: server accepted activation gives exactly2× base speed for proposed5s, cooldown45s first delay10s. Author destructible interior wall/door/prop groups in all map variants; bounded path-contact detection and server collision/visual removal, protect outer boundaries, floors/stairs, staging/lobby/source template, cap and restore fresh map next round. Sync Beast outline proxies, hit blockers, bot paths, stable canonical room membership. No client noclip. Add valid UI feedback, tests for real collisions, fast contact, walls before/after, modifier overlap, stale actions and new round. Fix and update evidence.
```

## V3-5 — fixed avatars and Beast skins, Ice entitlement

```text
Implement V3-5. Make all humans/NPC Hiders the same controlled classic blocky square rig, yellow skin, blue torso/shirt, green legs, no account-specific UGC; Beast original special Default outfit and Fire/Ice cosmetic versions with identical physical rig/stats/hitboxes. Preserve V2 black/white Beast view (no Hider visuals outside scan), role swap cleanup, animations/camera, scan proxy. Integrate Fire ownership from V3 profile. For Ice verify actual intended experience's legitimate one-time cosmetic game pass configured base10 Robux, actual product ID/price/permissions, official MarketplaceService server ownership verification, explicit user platform prompt, canceled/failed/spoof not entitled, no automatic purchase, no fake ID. If owner-only setup needed record precise dashboard step and mark blocked; do not spend Robux or publish incorrect pass. Test real avatars, skin equality, ownership states, role changes. Run checks and update status.
```

## V3-6 — playable bots and secure /dev

```text
Implement V3-6. Add actual clickable Add Bot button adding exactly one NPC slot per valid lobby click; cap total humans+NPCs at5, trim bots for real humans before lock, remove optional queued bot, no active insertion. Actual NPC standardized rig + bounded Pathfinding/Humanoid AI Hider cover/flee/freeze and Beast patrol/generic proximity and authorized scan-based search, no omniscient coordinates, same action/round validation, bot spectator targets, no DataStore profiles or durable practice rewards. Support solo human+2..4 bots and testing either role in Practice, visible counts/label. Implement exact /dev command server verified creator or explicit allowlist only, lobby toggle temporary preview all items/skins, no paid ownership/grants or permanent progression, Practice mode and restored normal preferences on off/rejoin. Deny normal players/client spoof. Run AI/cap/permission/cleanup tests and update status.
```

## V3-7 — top HUD, functional Spectate and every-third wheel

```text
Implement V3-7. Move compact UI status toward top safe area, reduce oversized panels, actual clickable Hide/Show UI with always-reachable restore, critical timer/alerts and touch actions accessible. Functional native Spectate button eligible nonparticipants, authorize actual live target incl. bots, previous/next/exit, restricted Beast vs normal Hider POV, correct restore. Finish clickable Add Bot, loadout and shop state, selected circle/weapon/ability/skin, Fist no attack button, Freeze/Wallbreaker feedback. Implement free shared wheel at every third completed qualifying round with exact integer weights 1=60,2=25,3=9,4=5,5=1, server draw once immutable during results, no reroll/paid spin/client RNG, personal award +multiplier to eligible winner's lifetime and credits via same receipt, Practice separate cadence/no durable award, abortions don't count. Animation lands on server result and shows odds, skip/reduced motion safe. Test cadence, exact thresholds, duplicate finalization, multiple winners and actual click/touch/gamepad. Update status and proceed.
```

## V3-8 — integration QA and repair

```text
Execute docs/07_QA_TEST_MATRIX.md against ACTUAL source. Run available static/build/unit checks and actual Roblox Studio local 3-,4-,5-human rounds plus solo/multi-human bots, verified avatars, freeze/Boost speed, Fist contact, Wallbreaker collision and outline/map recovery, actual compact Hide/Show and Spectate clicks, Fire atomic spend, Ice verified game pass/ownership/prompt cancel, wheel and progression/migration/idempotence, /dev owner-only, mobile/gamepad, V2 scan/gun/scythe/audio regression. Fix reproducible P0/P1 defects and rerun. Make editable valid final build/artifact. Record actual evidence and status PASS/FAIL/BLOCKED/NOT RUN, no fake runtime checks, no cost incurred. If critical verification or owner-only configuration unavailable, finish code/tests possible and mark exact publish blocker. Proceed to Git/release per documented permissions.
```

## V3-9 — real Git commit, push, publish and verify

```text
Execute docs/08_RELEASE_GIT_AND_PUBLISH.md. Creator explicitly requests commit, push and publish V3. Verify existing repo, authorized branch/remote, existing Roblox experience universe/place/creator and actual game pass base10/ID/asset permissions. Confirm release-critical P0/P1 gates pass before live publish. Review Git diff/status, preserve unrelated user changes, no secrets/caches or destructive reset/force, stage actual V3 source/tests/docs/required assets, create meaningful real commit and verify SHA. Push the verified branch using allowed workflow, confirm actual remote SHA/PR/CI if applicable. Build artifact must correspond to committed source and valid full place. Publish to verified existing place via actual supported authenticated Studio or established official pipeline only; no invented endpoints or wrong place, no Robux purchase. Verify official published version/receipt and smoke test new version where authorized; preserve rollback data compatibility. If any target/access/required Studio or paid-config verification missing, don't fake publish, complete verified Git steps allowed and report exact blocker/manual step. Provide actual commit, push and publish evidence separately.
```

## Resume after context reset

```text
Read full V3 kit, V3_IMPLEMENTATION_STATUS.md, V3_REPOSITORY_MAPPING.md, actual current source and Git diff, prior test/release evidence. Identify last truly completed milestone; checked boxes without functional evidence do not count. Work from highest-priority unfinished/failed requirement, implement real code and tests, fix, rerun, continue dependency order. Do not rewrite working V2/V3 or reset user's changes. Complete verified Git/publish workflow only after release gates. Report actual blockers.
```

## Focused repair: widget doesn't click / hidden UI can't restore

```text
Reproduce actual native button clicks in Studio desktop/mobile: Hide/Show, Spectate, Add Bot, Shop. Inspect Active/Visible, z-order, input capture, hit region, button connections, safe area, modal and role gating. Use one controller/state source, keep restore outside hidden container, real server requests for authorized actions, no duplicate bindings. Verify independent client spectators, touch and gamepad, role/round cleanup. Fix actual source and run tests UI/SP/BOT, record evidence.
```

## Focused repair: speed/freeze/Fist/Wallbreaker interacting

```text
Reproduce actual V3 movement/collision bugs in a two-room/floor fixture and live clients. Audit one modifier owner, current actor generation, exact authoritative freeze2s, entry/exit/immunity, default boost1.25 and Wallbreaker2 without stack. Test Fist actual contact hull vs inflated Gun hitbox, wall/floor blocker, fast swept movement and deadline; Wallbreaker authored group/path and protected geometry, actual collision/outline sync and next-map restore. Do not use client noclip or set all WalkSpeed permanently. Repair code, add tests CIR/FRZ/FST/WB, run actual Studio verify if possible.
```

## Focused repair: bot stuck / bot Beast cheats

```text
Inspect BotNavigation and ActorService actual path/rig states, map connections/floors, freeze and stale path generation, pathfinding bounds and movement. Fix real server NPC motion and stuck recovery without teleporting through walls. Beast AI must use patrol/generic near and legitimate active scan/last-known memory, no ordinary precise Hider coordinate tracking. Use same weapon, contact, room and cooldown rules, no bot DataStore profiles. Test both NPC roles, human/bot cap, spectator targets and practice no awards; update evidence.
```

## Focused repair: award/shop/migration/paid ownership

```text
Treat any credit loss, duplicate win/debit or false paid ownership as P0. Inspect actual profile schema and migration once, lifetime vs credits, immutable roundId/multiplier receipt, wheel count/weights, UpdateAsync transform replay/uncertain response, concurrent preference/fire purchase. Fire cost10 once, no threshold reduction; Ice only verified official server game pass ownership and correct base10 product, no client or /dev persistent grant. Repair code using safe fake/isolated tests, never reset real data or spend Robux; document actual platform verification blocker.
```

## Final release continuation (after owner config or Studio tests)

```text
Resume V3-9 using actual saved status and docs/08. Verify owner-provided Ice game pass belongs to correct existing Roblox experience and base10, correct authenticated publish permission, actual Studio/runtime acceptance evidence and final source/artifact. Resolve any remaining release blocker; re-run affected tests. Review new diff, commit any necessary verified fixes, push approved branch, confirm remote SHA. Publish exact verified existing place from corresponding final build through supported authenticated workflow, verify published version and live smoke. Do not publish if critical failures or wrong target remain. Return actual evidence and rollback instructions; do not claim an action not executed.
```
