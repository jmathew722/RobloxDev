# Mansion Blackout V7 • Complete Claude Code execution brief

Choose one prompt in the first section. For end-to-end execution use B. The original source is read-only. The full release prompt changes the remote and live experience from an independent candidate. All file references below designate embedded sections. This edition includes 20 Markdown documents and two source files, with 14 development stages and 156 acceptance checks. The standalone rule examples passed 192 assertions during preparation. Engine and publication checks are still pending.

The package assumes free Dash, 20 studs of travel, an eight-second cooldown and a 20-stud Dead Zone radius. See RULES.md for the explicit tradeoffs and all other settings.


## Priority mobile repair

Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation.


---

# File • START_HERE.md

# Mansion Blackout V7 • Flash Step, Dead Zone and Dash

## Start on the computer with your game

1. Extract V7.zip next to your existing projects. Open the folder that contains this document in Claude Code. If using the command line, open a terminal in that folder and run `claude`. Keep this brief outside the original game. Never replace the game's own instruction file with the copy in this kit.
2. If only using the master Markdown, open the folder containing that file and tell Claude Code to use it as the complete V7 brief. Each section marked File is an embedded file. Use references to those sections directly. For runnable examples, copy the two embedded reference code blocks into a separate reference directory with the indicated names.
3. Supply the actual latest game path if it differs from Roblox Creation under Downloads. Prefer editable project source plus the complete place. Do not paste any credentials. The release prompt uses local authorized Git and Roblox connections.
4. Pick one prompt below. B includes the audit and the full release. C is for playtesting locally. A is optional. The other prompts in PROMPTS.md are for individual stages, recovery or focused repairs.

## A • Inspect only

```text
Read the Mansion Blackout V7 brief, rules and stage 00. Inspect the latest actual game under Roblox Creation in Downloads strictly read-only. Report real paths, current revision, V6 compatibility, collision and floor semantics, server movement and damage owners, the specific sources of Gun movement stiffness or camera capture, a render visibility assessment and release readiness. Do not run the project, create files, change Git state, sync or publish. Stop after reporting in chat.
```

## B • Implement and release

```text
Execute the full Mansion Blackout V7 brief. Use the extracted kit or its single master Markdown with embedded sections. Read CLAUDE.md, RULES.md, all stages 00–13, qa/ACCEPTANCE.md and both reference scripts. Locate my latest actual game under Roblox Creation in Downloads. Keep all original local projects and their Git metadata read-only. Build an independent V7 working copy and check its entire place and source mapping. Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation. Implement Flash Step, Dead Zone and Dash in real Roblox Luau, including shop, controls, visuals, bots, networking, geometry, persistence and tests. Follow the stage instructions, fix failures, update the tracker and complete all available tasks. Test the integrated game. Review and commit the relevant V7 changes, push through the verified workflow, publish the complete tested build once to the correct existing Roblox experience and verify the official version and fresh server. Respect the release gates in stage 13. Finish independent work if any connection is missing. Report actual paths, changes, checks, unresolved risks and each Git and Roblox result separately. Do not claim unobserved results.
```

## C • Implement and test locally

```text
Execute the V7 full implementation prompt B with a strict local-only override throughout the run. Start with the mandatory stage 00 mobile shooting repair. Complete stages 00–12 and prepare a release candidate in a separate V7 working copy. Do not commit, push, deploy, publish, spend Robux or modify production data. Leave the original source untouched and report local verification and release readiness.
```

## What this kit provides

A staged development brief, independent examples for portable rules, QA cases, recovery prompts and release instructions. The editable game, private credentials, gameplay assets and Studio are not included. The design uses the recorded V6 specification. Its local implementation still needs inspection. Passing the portable checks cannot establish working Roblox movement, rendering, networking or deployment.


---

# File • CLAUDE.md

# V7 implementation contract

## Scope and order

Start with START_HERE.md. Use the creator's current selected mode throughout. If no mode is chosen, inspect only. Source folders, place files, Git metadata and unrelated work in earlier local versions stay unchanged. Only run full release when the user explicitly selects that mode. Keep incoming repo instructions. Match actual conventions and installed tool versions. Do not assume a repo, game ID, remote, deployment pipeline, file structure, model name, physics service wrapper or authoritative release branch from this brief.

## First implementation priority • Simultaneous mobile movement, aiming and shooting

Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation. Full instructions are in the mobile section of stages/00_AUDIT.md. If phone access is missing, continue the rest of the work and keep phone verification pending.

## Desired player experience

The Beast silently crosses interior walls at 1.5× speed, sees a clearer mansion, walks upstairs and cannot attack with Flash Step. The environment alone becomes easier to read. A visible medium Dead Zone ring deals timed damage to Hiders. Its faster rate comes only from the confirmed Flash Step pairing. A Hider equips Dash in the one Taunt slot and crosses at most one obstacle in a medium forward burst. Everyone understands what happened on touch, desktop and controller.

## Delivery rules

- Read RULES.md and the entire numbered sequence before changes. Where the current project differs from the assumed V6 baseline, preserve existing behavior outside explicit changes and record missing dependencies. Use real source as authoritative for paths and integration. Keep unrelated missing historical features out of this release. If only instructions are present, never manufacture a replacement game and call it the user's build.
- Map responsibilities to existing owners. Keep a single round authority, authoritative character movement path, camera stack, economy writer, damage resolver and result pipeline. Add tested adapters around actual controls instead of introducing competing loops or global overrides. New modules must be loaded and reachable in the built place.
- Before wiring combat, demonstrate a small playable path through a partition, upstairs and beside another player whose normal collision remains intact. Then prove concealment, timed health, radius rendering, pairing and Dash. Include mobile play.
- Treat client input as requests. Server validates current role, ownership, phase, encounter, allowed equipment, time, life, movement and legal geometry. Do not rely on client-supplied targets, damage, position, map tags, cooldowns or counts. Grant no permanent testing rights. Keep test fixtures and debug state out of production.
- Preserve 180-second Hunt, map selection, one main Beast, existing powers, skins, progression, effects, bot practice, isolation of King's Challenge, personal avatar rules, V6 mobile firing, original audio and action-only match interface. No new paid product.
- Use STATUS.md as the initial docs/V7_STATUS.md in the separate copy. Record discoveries in docs/V7_MAPPING.md and tests in docs/V7_TEST_RESULTS.md. Write down actual before and after behavior. Keep failed attempts with their precise fix and rerun. Resume only in the selected mode.
- Use the portable tests for calculations and transition examples. Replace the filesystem harness with project tests for Roblox. Run the actual integrated checks. Preserve existing test workflows. Do not count simulation assertions as live engine, device or publication results.
- Work through every available task. If a device, build, permission or actual place is missing, continue independent tasks, state exactly what remains unverified and avoid unsupported success claims.

## Completion evidence

Return the independent root and baseline, changed files and mapped services, final tuning values, observed tests split by environment, remaining blockers, release artifact and revision, remote branch and verified SHA, CI/review state, Roblox creator/universe/place/version, live smoke result and rollback plan. A local file save, generated notes or Git push does not establish Roblox publication.


---

# File • RULES.md

# V7 • Binding requirements and explicit defaults

## Final creator decisions

| Item | Category | Permanent purchase | Gameplay |
|---|---|---|---|
| Flash Step | Seeker weapon | 10 trophies | Passive. Zero weapon damage. No attack button. 1.5× movement speed. Phase through interior walls. Stay supported on stairs and floors. A clearer environment and improved outlines while Hiders stay hidden. |
| Dead Zone | Beast circle | 20 trophies | Passive medium circle visible to the Beast and Hiders. Every full second of exposure deals 1/7 of maximum health, or 1/4 with Flash Step equipped. |
| Dash | Hider ability | Free by default | One forward burst through at most one logical wall or object. Shares the single Hider ability slot. No attack or damage. |

Use the final fractions above. Discard the earlier fifth and third. “Foot flash step” and “last step” refer to Flash Step. It is separate from King's Foot. Dead Tone means Dead Zone. Dash is separate from the damaging Scythe attack. Main Beast, Seeker and Hunter refer to the same actor. An owned item has no effects until locked in its correct slot.

## Open design choices, adjustable in one config

| Topic | V7 default | Meaning |
|---|---|---|
| Hider Dash price | 0 trophies | Grant access to everyone. Keep the previously selected role, including None. Do not auto-equip. |
| Dash travel | 20 studs over 0.20 s | Horizontal forward direction from accepted character facing. Shorten at a blocker. Grounded use only. Cooldown is 8 s from acceptance. |
| Dash crossings | One authored obstacle group | A wall with trim or separate mesh pieces is one. A second distinct wall stops movement. Floors, stairs as pass-through surfaces, shell, ceilings, voids and restricted regions are never traversable. |
| Dead Zone radius | 20 studs | 40-stud diameter. Horizontal center distance, edge included, same playable floor and encounter. Ordinary partition walls do not stop it. |
| Exposure | First hit after a full eligible second | No entry burst. Partial damage remains after escape. Exit clears the unfinished second. Re-entry starts a fresh one. No passive healing. |
| Protect | Break exposure while shielded | No stored hit, delayed burst or restored HP. A fresh one-second interval starts when immunity ends. |
| Slots | One Hider Taunt. One Beast weapon plus one circle plus the existing regular ability selection | Own all permanently. Preserve existing compatible regular powers, passive perks and scan. A new circle replaces the previous circle. No simultaneous weapons or circles. |
| Flash Step without Dead Zone | Allowed, with an explicit lobby warning if no elimination source | Recommend a pairing and offer a deliberate equip shortcut if owned. Never auto-buy, silently change loadout or invent touch damage. |
| Environment visibility | Capped brighter low-light view, shorter sight distance than a Hider | Improve geometry, contrast and outline clarity without increasing player visibility. Preserve normal FOV initially. Respect authorized scan or reveal windows and Flashbang. |
| Speed order | Existing permitted movement ×1.5 once × legitimate temporary effects | Freeze or a true root wins. Honor any established safety cap, and reconcile it with the promised 1.5× baseline. No multiplying last frame's value. |

## Loadout decision table

| Main weapon | Selected circle | Weapon result | Circle result |
|---|---|---|---|
| Gun, Fist, Scythe or Flamethrower | Dead Zone | Existing attack behavior and cadence | 4 of 28 HP per eligible second |
| Flash Step | Dead Zone | Passive mobility and enhanced map only | 7 of 28 HP per eligible second |
| Flash Step | Default B Circle | Passive mobility only | Existing alert and speed semantics only. No new damage |
| Flash Step | Freeze circle | Passive mobility only | Existing freeze semantics only. No new damage |
| Other | Other | V6 behavior | V6 behavior |
| Mini Beast or Angel | None inherited | Existing support abilities | Cannot own the main Beast's active zone |

Dead Zone never inherits an entry freeze, 1.25× B Circle speed or a permanent target reveal. Do not remove existing non-directional proximity audio if independent. Self-Destruct and Flashbang are Hider Taunts and cannot be equipped alongside Dash. A shield from another player's Angel can still apply.

## Exact health contract

The existing main Beast retains its separate ten-unit punch model. A living Hider's logical maximum is 28 units for this table. For another canonical health scale, map the exact fractions to one authoritative fixed-point representation. Ordinary legal instant eliminations remain instant. No client heals. No `Humanoid` regeneration accidentally restores partial exposure damage.

| Full eligible seconds | Normal remaining units | Paired remaining units |
|---|---|---|
| 0 | 28 | 28 |
| 1 | 24 | 21 |
| 2 | 20 | 14 |
| 3 | 16 | 7 |
| 4 | 12 | 0, resolve once |
| 5 | 8 | Eliminated |
| 6 | 4 | Eliminated |
| 7 | 0, resolve once | Eliminated |

If a normal Hider remains inside for 2.90 seconds, leaves for two seconds and returns, 20 units remain and five further full seconds are required. Two separate 0.9 s visits yield zero damage. A paired Hider with 7 units who leaves at 3.99 s survives until another full eligible second. These examples assume no shield, other hit or terminal event.

## Earlier features to preserve

- V5 Angel arms near the main Beast for 15 seconds. A lethal Dead Zone tick is a Beast-caused elimination, so it can trigger Angel. An active Angel cannot take another tick. Protect still lasts five seconds with the existing cooldown. The last living Hider converting may still end the round.
- Mini conversion clears former Hider exposure. Friendly Mini is exempt. Alert, Scream and scan can reveal only permitted targets for the correct remaining time. Normal enhanced map visibility never locates Hiders.
- V6 bomb slowing applies to the Beast even while phasing. Blast damage still takes half main Beast maximum health. A lethal tick against an armed planter interrupts a still-pending bomb like another legal Beast elimination. A Flashbang mask hides the enhanced map and ring, without suspending physics, cooldowns or Dead Zone.
- Practice uses the same mechanics and existing no-progression rule. Keep the King's Challenge isolated with its regular Gun robot and Punch-only Hider. Preserve King bonus, Wild streak, wheel, skin odds and purchase receipts in ordinary rounds. Skull never widens the field or lengthens Dash.
- A Dash may take a user out of danger but grants no invulnerability. Resolve the real approved trajectory when a hazard is due. A mid-dash death, freeze or role change cancels movement safely.


---

# File • PROMPTS.md

# V7 • Claude Code prompts

For one uninterrupted run use prompt B from START_HERE.md. The following are resumable prompts for a session with the V7 packet available. If only the master Markdown is present, use its embedded files. All prompts below inherit existing authorization. In read-only mode report observations only.

## Priority repair • Mobile Gun controls

```text
In implementation mode, complete the mobile repair section of stages/00_AUDIT.md first. Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation. Trace touches on both sides, panning, movement modifiers, frame cost and accepted shots. Test left-first and right-first, jump, a short swipe, focus loss, Flashbang and returning from Flash Step. Fix the first incorrect input, physics or animation behavior at its owner. Do not replace legitimate freezes or bomb slows. Record precise observations and rerun after all weapon changes. Keep publication for stage 13.
```

## Resume or recover a context reset

```text
Recover the current V7 execution mode from my instruction, inspect the isolated V7 diff, tracker, test report and available release evidence. Keep the original game folders untouched. Resolve any gap between claims and observed state. Check the mobile Gun repair and M01–M30 before considering it complete. Pick the earliest unverified prerequisite, implement and test it, then continue through every remaining authorized stage. Do not repeat a completed purchase, push or publication. If previous scope is unclear inspect only.
```

## 00 • Source isolation and mandatory mobile repair

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/00_AUDIT.md. Identify the latest actual Mansion Blackout project. Preserve original local projects as read-only. Create a separate complete V7 copy and map actual systems, place assets, geometry, movement, visibility and release workflow. Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation. Update the V7 tracker and record actual results for A01–A03 and M01–M30. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 01 • Round ownership

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/01_ROUND_AND_NETWORK.md. Extend authoritative match records, equip snapshots, scoped requests, HP and timestamp ordering. Prove two encounters cannot share effects and late operations cannot reach a new life. Update the V7 tracker and record actual results for A16–A18. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 02 • Catalog and loadouts

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/02_SHOP_AND_LOADOUT.md. Implement permanent purchases, single Hider selection, compatible Beast slots, build warnings and atomic migration. Check exact balances, simultaneous purchase and rejoin. Update the V7 tracker and record actual results for A04–A18. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 03 • Mansion geometry

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/03_MAP_GEOMETRY.md. Classify each real map, separate support and boundary collision from interior walls, author stable logical object groups and validate floor transitions. Build the two-wall and mixed-mesh test lane. Update the V7 tracker and record actual results for B10–B19, E03–E19. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 04 • Flash Step

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/04_FLASH_STEP.md. Implement a passive weapon with zero direct damage, no attack UI, 1.5× speed and local actor-specific interior wall passage. Preserve stairs and support. Exercise embedded cleanup, speed interactions and return to Gun. Update the V7 tracker and record actual results for B01–B21. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 05 • Enhanced map vision

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/05_VISION.md. Improve environment readability and white structural outlines on the Beast client only. Compare independent viewpoints. Protect hidden Hiders, effects and late avatars. Test timed grants and V6 masks. Update the V7 tracker and record actual results for C01–C15. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 06 • Dead Zone simulation

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/06_DEAD_ZONE.md. Implement one passive field per eligible main Beast. Use exact 4/28 or 7/28 steps per full eligible second. Validate independent clocks, immunity gaps, floor edges, conversion, deadline and single settlement. Update the V7 tracker and record actual results for D01–D28. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 07 • Visible field

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/07_RING_AND_FEEDBACK.md. Show the medium field to both sides. Align visual and server radius on floors and stairs. Display personal danger privately without leaking target data to the Beast. Update the V7 tracker and record actual results for C11–C14, D11–D18. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 08 • Dash solver

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/08_DASH_PATH.md. Implement a full-body forward path solver. Cross zero or one approved logical group. Reproduce every golden distance and verify conservative clear endpoints against actual geometry. Update the V7 tracker and record actual results for E01–E19. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 09 • Dash execution

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/09_DASH_RUNTIME.md. Wire the exclusive Hider action into touch, keyboard and controller. Execute the validated path with rollback on interruption, 8s cooldown and no damage or invulnerability. Test correction, camera and cleanup. Update the V7 tracker and record actual results for E01–E26. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 10 • Cross-feature integration

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/10_COMPATIBILITY.md. Reconcile all existing roles, V6 hazards, shields, outcome order, bots, challenges and spectators. Trace marginal outcomes and durable reward retries. Update the V7 tracker and record actual results for D19–D28, F01–F12. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 11 • Production tests

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/11_TESTS.md. Run the portable assertions and map them to production tests. Add actual fixture tests for server authority, crossing geometry, HP, ordered events and network delay. Record evidence by QA case. Update the V7 tracker and record actual results for A01–F13. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 12 • Playtest and candidate

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/12_PLAYTEST.md. Run repeat rounds and multiplayer verification. Repeat M01–M30 on the final build. Measure simultaneous two-thumb walking, panning and continuous Gun fire on a physical phone, recording any unavailable checks accurately. Compare baselines, repair defects, recheck and export a complete V7 candidate. Keep simulator-only results explicit. Update the V7 tracker and record actual results for A01–F15. Repair failures and rerun related checks. Leave publication to stage 13.
```

## 13 • Release

```text
Continue V7 in the approved mode. Preserve originals. Read CLAUDE.md, RULES.md, current tracker and stages/13_RELEASE.md. Check stage 00 mobile Gun fixes and M01–M30 before release. Do not publish with unresolved camera capture, firing-only movement loss, stuck fire or missing critical phone evidence. Only in authorized full release mode, inspect deployment automation. Commit relevant V7 changes and verify the remote. Publish the complete tested build once to the existing intended place. Verify actual version and fresh-server smoke test separately. Update the V7 tracker and record actual results for F15–F18. Repair failures and rerun related checks. Report the verified local, remote and Roblox states individually.
```

## Repair a fall through stairs

```text
In the isolated V7 copy replay the failure on a marked stair route. Capture floor IDs, root sweep, original and assigned collision masks, support surface, active part and map revision. Repair the actual misclassified proxy or actor assignment. Keep interior passage and show a second ordinary player remains blocked. Recheck descent, landing, exterior corner, respawn and passive loss inside a wall. No remote actions.
```

## Repair a visibility leak

```text
Record independent main Beast and Hider views with the same moving subject, camera and timestamps. Isolate name, mesh, attachment, shadow, highlights, HUD, ring, Dash streak and last grant expiry. Fix the first unauthorized output without hiding legal structural outlines. Rerun C01–C15 including mask overlaps and spectators. Work in V7 only without deployment.
```

## Repair a double tick or wrong winner

```text
Reproduce with a controlled V7 clock and two actors. Capture exposure generation, eligible intervals, prior HP, due times, immunity, conversion, damage cause and finalization receipt. Compare normal, paired, staggered entry, exact deadline, pending bomb and overlapping immunity. Repair the earliest violation and retest settlement and save replay on isolated profiles only.
```

## Repair a Dash through two barriers

```text
Log V7 swept proxy, group IDs, ordered body-expanded intervals, safe endpoints, last approved pose and per-step verification. Reproduce trim, oblique hit, overlapping groups, narrow gap and dynamic door. Fix the actual classifier or execution issue. Re-run the entire E suite with both server and client recordings. Keep release for stage 13.
```

## Recover an interrupted release

```text
Only within full release authorization, inspect the V7 remote head, CI record, artifact digest and official Roblox history before taking any action. Resume the first incomplete operation. If publication already succeeded, verify it without issuing it again. Keep previous local projects safe. Report the confirmed version, live behavior and any remaining blocker.
```


---

# File • stages/00_AUDIT.md

# 00 • Baseline, independent workspace and mobile Gun repair

## Read-only pass

- [ ] Find the newest real Mansion Blackout project under the supplied path. Distinguish prompt bundles from editable Luau, mapped assets, Rojo files and actual .rbxl or .rbxlx places. Compare revisions, uncommitted local content, map sources, toolchain, project instructions, release history and installed workflows. Use read-only inspection commands such as `git --no-optional-locks status --short` if appropriate. Avoid loading a Studio session with active sync against the original.
- [ ] Identify the service that owns each concern below. List the path and function or instance where each currently happens. Obtain facts from the current project. No guessed paths, account identity or release destination.
- [ ] Mode A ends here with a report in chat. No generated reports on disk, saves, modifications, sync, tool installs or Git operations that write metadata.

| Trace | What to capture | Change risk |
|---|---|---|
| Inventory | Actual spendable balance, lifetime wins, migration, receipts, old shop IDs, current locks and equip | No lost paid or earned items |
| Round | Actor keys, generations, team, active window, bots, late join and cleanup | A late timer can mutate a new match |
| Movement | WalkSpeed owner, buffs, server validation, network ownership, character scaling and root constraints | Global no-collision or speed stacking |
| Map | Interior walls, stair collision surfaces, support geometry, exterior, stairs between floors, movable doors and destructibles | Misclassified boundary or double-counted wall |
| Perception | Black map shader or local scene, white highlights, grants, screen effects, spectator switching and AI | Enhanced map leaks players |
| Health | Direct deaths, V5 Angel, shield, V6 bomb, HP and outcome ledger | Unintended healing, false tag or duplicate payout |
| Inputs | Legacy Tool events, right-side phone hold, camera, action dock, gamepad | Attack survives switch to passive weapon |
| Release | Place source of truth, universe and place identity, remote, build workflow, CI deployment triggers | Wrong project or double publication |

## Create the V7 copy in build or release mode

Use an unused directory separate from both the originals and the instruction kit. For Git prefer an independent clone of the verified baseline plus explicitly inventoried unpushed revisions, local work and assets. Do not use linked worktrees, hardlinks or symlinks back to the original. With a place-only source, duplicate the editable file, preserve its hierarchy and work in the duplicate with a supported Roblox workflow. Keep credentials and unrelated files out. Verify project mapping, output paths, absolute asset references, auto-save and Studio sync destinations all point to the new working tree. Record baseline file manifest and actual version. Never overwrite an unrelated working copy.

Create a test map in a development-only fixture. Include one partition, a tiled wall with trim, adjacent separate barriers, a staircase, a low landing, a prop, a door, an upper room and the map shell. Verify an ordinary human and a bot can use the unmodified route before changes. Capture actual client and server positions, role UI, existing scan/flash behavior and default speed. Confirm normal Gun, circle, Taunt, shield, Self-Destruct and reward paths where present. Record existing failures independently of V7.

Exit with docs/V7_MAPPING.md, the copied tracker and an initial test report. If the complete source is missing, identify what can still be inspected or tested without applying the spec to a guessed place.

## Mandatory first repair in the working copy • Gun movement on mobile

The creator still reports the original fault. Never infer it was fixed because a previous design brief requested it. Perform this after copying and before new feature implementation. In inspection-only mode describe the likely causes without running a session.

Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation.

Capture a controlled Gun trial before changes. Trace input ownership, actual GuiObject hit targets, processed status, pan deltas, MoveDirection, movement modifiers, root velocity, camera mode, animation priority, server shots and frame cost. Inspect repeated Tool activation, aiming states, input sinks, root writes, AutoRotate changes, camera recoil and full-screen overlays. Identify and fix the first conflicting owner. Never remove intended movement effects to make a test pass. If a physical phone is unavailable, exercise input traces and simulator checks, continue independent work and leave real-device cases pending.

### Mobile right-side hold and drag

#### Remove the conflict at its source

- [ ] Find all phone Gun button creation and legacy action handlers. Remove only the touch Gun button and its input interception. Check ContextActionService auto-buttons, Tool.Activated and touch-tap fallbacks. Keep the same equip flow, aim feedback, desktop mouse, gamepad trigger, mobile jump, scan, activated powers and other weapons.
- [ ] Observe touches alongside the camera. Never create a full-screen transparent button, take modal focus, suppress thumbstick gestures globally or route camera input through the shooter. Never write CurrentCamera.CFrame in a second independent pan loop.
- [ ] With Roblox default camera, observe UserInputService.TouchStarted, TouchMoved and TouchEnded passively. Preserve default pan. With an existing custom camera, route the owner's deltas through its existing input function exactly once. Confirm UI handling with actual gameProcessedEvent traces. Exclude handled UI in all cases. If a custom camera marks its own touches processed, reuse its explicit gameplay eligibility instead of globally ignoring processed input.

#### Input coordinates and eligibility

Measure the visible play area using one consistent pixel system. Resolve inset handling once for the chosen ScreenGui and hit testing. Use camera ViewportSize, safe areas and actual interactive rectangles, not a fixed phone width. Center split belongs to the right side at x ≥ left + width / 2. Recompute on orientation, viewport or safe-area changes. Test both notches, tablet and hybrid laptop. Do not subtract the top inset twice.

At initial contact require active local main Beast with Gun, alive and equipped in Hunt, touch input, no modal/text focus or system menu, and an available contact in the right half. Exclude thumbstick, jump, chat, buttons, joystick, console keyboard, scroll regions and interactive overlays. Classify by the real control bindings and bounds. Decorative HUD, static reticle and the Flashbang mask must pass through. A touch that began on a control or left half stays ineligible until lifted, even if dragged right.

#### Gesture state machine

| State | Event | Operation |
|---|---|---|
| Idle | Eligible contact begins | Save the InputObject itself as owner, active generation and monotonic start time. Pan available immediately. Go to Pending |
| Pending | Same contact moves | Preserve pan and hold timer. Never require a still finger |
| Pending | Released before 140 ms | Clear owner, no shot. A brief swipe remains camera-only |
| Pending | Still held at 140 ms | Submit first shot using current camera aim. Go to Firing |
| Firing | Position changes | Pan once via camera owner. Never stop simply because it crossed the split |
| Pending or Firing | Different finger begins or ends | Keep original owner. No duplicate pump, no stealing or cancellation |
| Firing | Owner ends or cancels | Stop repeat immediately. No automatic transfer to another held finger |
| Any | Modal opens, focus lost, weapon/role changes, elimination, camera replacement, rotation or match exit | Invalidate local generation, clear owner and pending repeat. Require a fresh valid touch |

Do not cancel for a visual flash or ordinary aim motion. Start slide-over buttons only on an appropriate new press, never from the held owner crossing a control. Use the input end event even when gameProcessedEvent becomes true at lift. Observe Cancel as well as End. Bind once per controller lifetime. On reset disconnect listeners and remove render callbacks by their own names only.

#### Verify independently

Log only temporary debug values. On a real phone, start walking on the left, press and drag right for five seconds, fire through a turn, jump with a third finger, keep walking after right release, then reverse touch order. Walk and turn when the world is blacked out. Compare camera yaw for the same physical drag before and during firing. Investigate any swallowing of deltas or doubling of yaw. Show evidence for a short swipe with zero shots and a long hold with one stream. Studio mouse simulation cannot prove simultaneous touch handling.

### Gun cadence, aim and movement

#### One trigger path

All enabled inputs feed one per-equipped-weapon controller. Mouse and gamepad retain their existing immediate press semantics. Only the right-side touch uses the short hold threshold. A mobile Gun hold never forces camera lock, root facing, an aim-down-sights state or a lower movement speed. Remove unintended movement changes at their source. Avoid compensating by forcibly resetting WalkSpeed each frame, which would erase valid freezes and slows.

1. Use the existing render step after camera motion to obtain the reticle ray. Compute the viewport point from the actual reticle center. In centered mobile play this is the center of the camera viewport, independent of finger position. Respect third-person offset and existing first-person behavior.
2. Update desired aim on camera change, send bounded shot requests only while held. Prefer retaining the established authoritative fire path. If adding a scheduler, use a single trigger deadline, one shot per due tick, phase-preserving interval of 1/3 s and no catch-up burst. Clear trigger on release. Avoid separate task loops per touch. Multiple presses cannot reset the server weapon rate.
3. Validate equipped Gun, owner, match, phase, generation, finite normalized aim, allowed muzzle and cadence server-side. Keep cooldown across releases and input-device switches. For per-shot networking accommodate frame jitter with the existing authoritative schedule or a bounded one-slot buffer. Cancel unsent buffered work on release and expiry. No repeated blind server shots from a missing stop event. If maintaining a held-fire protocol, bound its lifetime with refreshed input, reliable stop and immediate invalidation on loss of eligibility.
4. Server derives muzzle from the real rig and rechecks solid obstruction from muzzle to intended hit. Respect upgrades, Skull width, ordinary hitboxes, occlusion and Protect. Preserve aimed blind fire, but disable any target-based aim assistance or hit direction indicator that reveals positions during blackout. Do not route paid upgrades through client input.
5. Recoil is cosmetic and additive, limited and decaying within the existing camera system. Do not restart a tween that fights pan on every bullet. Cosmetic effects must not stall control. Reuse emitters and clean up tracers. Never load a mesh or wait on server confirmation in the camera callback.

#### Correct speed composition

Read existing authoritative base, stat and active ordinary movement modifiers. Compute once from sources. A legitimate hard root or freeze wins. Otherwise apply existing buffs, then a single bomb factor of 0.8 for the main Beast in range. Shooting and Flashbang multiply by 1. Do not repeatedly multiply the last speed or divide it back on exit. Remove the source by device ID and recompute from currently active modifiers. Never apply bomb slow to Hiders.

| Controlled trial at base 16 | Expected speed |
|---|---|
| Gun held, no effect | 16 |
| B Circle active, Gun held | 20 |
| Bomb only | 12.8 |
| B Circle plus bomb | 16 |
| Existing 2× Wallbreaker alone plus bomb | 25.6 |
| Hard freeze | 0 until legitimate release, then recompute |

#### Performance proof

Use identical rig, map and device. Compare flat unobstructed trials with no modifiers for at least five seconds. Log actual displacement, target speed, camera delta, shot requests/acceptances, frame timing and modifiers. Reject an unexplained speed difference over 5% or any recurring control freeze. Use ten-second holds on stable networking. Target 30 accepted shots in ten seconds measured from first fire with an exclusive end. Investigate frame-bound losses or jitter. Rate cap remains 3/s sustained with no burst after stalls. Profile at 30 and 60 FPS and under latency. A released trigger may have an already submitted shot in flight, never a continuing stream.

### Weapon transition and release criteria

Flash Step must have no active trigger, weapon damage or phone Shoot button. Perform a Gun → Flash Step → Gun sequence between matches with touches still down. Old contacts must never start a new trigger. Require a fresh touch for the newly equipped Gun. Repeat after spectator, menu, death and Flashbang. Stage 12 repeats M01–M30 in the final integrated build. Record device, median of three matched five-second walks, yaw, actual shot timestamps and release behavior. Preserve the original source. Do not release with unresolved input blocking, firing-only stiffness, stuck shooting or missing critical physical phone evidence.


---

# File • stages/01_ROUND_AND_NETWORK.md

# 01 • One round authority and actor lifecycle

## Extend current records

| Owner | Required fields or equivalent | Reset |
|---|---|---|
| Persistent player | Canonical V7 ownership, selected weapon, selected circle, selected Hider role, purchase receipts | Durable |
| Active actor | Encounter ID, roster key, character generation, role revision, locked selections, permitted actions, accepted position and floor | Generation or encounter per existing policy |
| Main Beast | Effective weapon, movement sources, vision profile, circle center and active configuration | Role change or end |
| Living Hider | Logical maximum health and remaining units, exposure start, next due time, prior eligibility, Dash readiness, active movement token | Exposure on exit. HP on new life or round only |
| Client | Viewer role, current camera generation, revision, active grants, UI bindings and action acknowledgement | Rebind on state change |

Use the existing stable participant key for players and NPCs. Actor remains one participant through Mini or Angel conversion. Round ID must distinguish independent encounters and repeated plays on the same map. No conflation of user ID, character instance and life generation. Do not persist temporary movement or damage state. Store one scalar or exact integer HP representation for V7. Do not build parallel authoritative health pools.

## Message contract

Use the project's current transport. The following are semantic intents, not a requirement to create new remotes.

| Intent | Accept from sender | Derive and validate on server | Result |
|---|---|---|---|
| Buy or equip | Known catalog ID and bounded operation ID | Profile lock, price, lobby permission, balance, category and ownership | Current authoritative state and receipt |
| Dash | Current round token, generation, serial and optional finite planar facing hint if required by existing controller | Actual actor, current heading, origin, geometry, permissions and cooldown | Accepted ID, travel times, authoritative path or rejection and readiness |
| Update view | Client acknowledges revision or requests bounded resync | Current role, mask, source-specific grants, own HP and legal rings | Private current snapshot only |
| Dead Zone or Flash Step | No client damage, activation toggle, speed or wall permissions | Locked roster, eligible phase, server poses, time and tags | Automatic movement or server damage decisions |

Reject malformed or stale actions without starting a query or spending use. Bound request frequency per actor and limit prior action receipts to a current context window. Replaying a valid serial returns its prior result. Serialize state mutation through the existing round owner. Validate before expensive queries and recheck the generation when applying a completed async result. Never yield in a purchase or combat commit.

## Time and order

Use an authoritative monotonic simulation clock and synchronized display times. Step through due events in chronological order. At an equal time first honor a terminal result or Hunt deadline, then apply previously scheduled V6 device resolutions in creation order, then scheduled Dead Zone batches, then newly received intents by server serial. A movement or shield transition committed before a due instant affects its eligibility. Sample the authoritative pose, floor, shield interval and role at that instant before applying damage. A shield includes its start and excludes its end. At a tie with expiry, immunity has just ended, so start fresh exposure and wait a full second. Do not backdate new network commands. A hit due strictly before timeout is processed before timeout even if a frame crosses both. Latch outcome once.

## Transitions

On death, conversion, removal, phase end or cancellation invalidate delayed movement, destroy visual handles by owner, remove current exposure, close input requests and restore only properties owned by V7. Existing shields, masks and effects keep their own cleanup logic. Rebuild lawful current state after generation change. Never reset a cooldown or partial health by re-equipping, streaming or menu toggling. Guard exits against old callbacks replacing a newer character's collision state.


---

# File • stages/02_SHOP_AND_LOADOUT.md

# 02 • Economy, ownership and readable loadouts

## Extend the catalog

- [ ] Adopt stable internal IDs consistent with existing conventions. Map FlashStep to weapon and DeadZone to circle. Dash belongs to Hider Taunt Roles. Never alias the Scythe primary, a V6 flash effect, a physical Tool name or King's Foot. Use the existing trophy symbol and balance. No new Robux purchase.
- [ ] Add nonnegative integer prices from one configuration. Flash Step alone is 10. Dead Zone alone is 20. Both cost 30. Dash defaults to free. Free ownership must work in brand-new and returning profiles without subtracting anything, issuing a shop receipt repeatedly or overriding an existing equipped Taunt.
- [ ] Read existing profile, migration chain, shop catalog, entitlement checks, session lock and receipt behavior. Add missing fields idempotently. Preserve old selections that remain valid. Do not default a failed profile load to a blank account. Maintain unknown fields and old format compatibility during mixed-version rollout. Apply selection and entitlement validation server-side after migration.
- [ ] Use the existing transaction pathway. Check sender, mode, loaded state, affordable current balance, prior receipt, prior ownership and catalog. Atomically store ownership, updated spendable trophies and operation receipt. Never reduce lifetime wins. On uncertain response reconcile the authoritative record. Do not mutate other services or trigger animations inside a retryable save transform.
- [ ] A replay returns the prior result with current balance. Simultaneous purchases with 20 trophies cannot produce both items. Reject invalid negative prices, client overrides, obsolete role IDs and mid-Hunt swaps. Keep preview and practice temporary rights outside persistent ownership.

## Equip and confirmation

Display separate rows for Weapon, Circle and the game's existing regular Beast ability selection. Show one Hider role slot with None. Selecting Dash replaces the currently equipped Hider role, without deleting its ownership. Selecting another Taunt removes Dash. Allow multiple owned Beast categories to be combined. Show current selection, which item would be replaced and which passives remain. Do not interpret “all” as running every weapon handler together.

At lobby lock, serialize server-confirmed stable IDs into the encounter. Derive a pairing flag only by comparing both effective IDs for the same main Beast. Buying an item is not equipping it. Reconnect restores locked match selections where eligible. The shop cannot change a live interval.

## Suggested card text

| Card | Primary description | Conditional detail |
|---|---|---|
| Flash Step | “Move 50% faster, walk through interior walls and see the mansion more clearly. No attack.” | “Pair with Dead Zone for a four-second takedown.” |
| Dead Zone | “Drain nearby Hiders every second. Seven seconds from full health.” | “Flash Step equipped • Four seconds from full health.” |
| Dash | “Burst forward through one wall or object. Eight-second cooldown.” | “Equipping Dash replaces your current Hider ability.” |

Use localized config-derived times. Distinguish 7 seconds from full health from remaining time for a wounded Hider. While inspecting a paired preview show a concise 7s → 4s comparison. A passive build without any legal elimination source shows “This loadout has no damaging attack. Equip Dead Zone or switch weapons.” Provide direct navigation to owned choices. Never charge from preview, auto-unlock Dead Zone or force a second purchase. Preserve an intentional non-damaging choice. Warn again only when a relevant selection changes.

Exit with screenshots of affordable, insufficient, owned, paired, unpaired and single-Hider-slot states. Prove rejoin, concurrent purchase, duplicate receipt, failed load, old selection and preview isolation.


---

# File • stages/03_MAP_GEOMETRY.md

# 03 • Authoritative map semantics

## One vocabulary for all mansion variants

Inspect Compact, Medium and LargerMedium separately and any actual equivalents. Create a server-owned registry per map instance from existing tags, model boundaries or reviewed metadata. Keep visual categories separate from collision permissions. Semantic classification is part of the map build. Apply it to generated rooms, replacements, streamed descendants, closed doors, broken walls and moving props. Rebuild the affected entry when state changes. Do not infer safety solely from part thickness, material, names, color or a local client's streamed subset.

| Geometry | Flash Step | Dash | Notes |
|---|---|---|---|
| Interior wall and attached solid trim | Cross | One group | All pieces of that one structural partition share an authored local group ID |
| Closed interior door | Cross if explicitly marked as interior partition | One closed door group | Open clear doorway consumes nothing. Runtime hinge remains intact |
| Approved solid furniture or prop | Ordinary collision | One object group | Only the Hider Dash is granted object traversal |
| Stair treads, ramps, floors and landings | Solid and walkable | Use as support, never cross through the slab | Keep original Humanoid step handling |
| Ceilings, exterior walls, roof, void barrier, locked lobby or admin barrier, encounter boundaries | Solid | Hard stop before entry | Safety overrides every visual or parent tag |
| Cosmetic noncolliding detail, particles, rings, avatar accessories | No obstruction | Ignore, no allowance spent | Keep actual damaging and targeting queries separate |
| Unknown solid, unclassified moving platform or missing metadata | Solid | Hard stop | Log fixture location for manual classification |

## Group and support rules

1. Assign a stable obstacle key scoped to map instance and structural object, e.g. a wall model plus its attached baseboard. An authored door and adjacent wall remain distinct unless they really form one permitted crossing. Separate walls in the same Room folder must have distinct keys. Do not group all touching parts, all pieces of a room, or two wall sheets separated by open space. Reject disconnected groups in map validation. If a single giant mesh forms both floor and wall, split collision proxies or author faithful independent collision volumes before granting access.
2. Floor IDs describe walkable surfaces, not a fixed world-Y guess. Resolve using authoritative downward support probes plus per-map room volumes or navigation labels. Exclude characters, cosmetic effects and vertical wall faces. Keep the actor on their last valid supported floor for ordinary short airborne motion within the same legal volume. No jumping to evade the zone using a transient nil floor.
3. Define exactly one effective floor at each stair sample. Use the mapped lower half until the transition plane and upper half from that plane, with deterministic boundary ownership. Match the visual ring to this definition. Do not damage an upstairs Hider directly above the Beast. Brief floor transitions must not reset exposure when both actors remain legally co-located through the crossing.
4. At an outer corner, hard shell collision takes precedence over an overlapping interior pass tag. If the map relies on exterior walls removed by other powers, add a separately reviewed structural boundary that is never passable. Validate room bounds against the actual mansion shape, not a coarse bounding rectangle alone.
5. For Roblox PhysicsService, inspect current group count and all group pair behavior before adding any. Configure the matrix once, without rewriting unrelated pairs. A BasePart has one CollisionGroup. Preserve team, projectile, NPC and accessory collision behavior through explicit equivalent groups or existing proxy design. If group capacity is limited use reviewed partition proxies. Do not disable world collision globally or change shared CanCollide for one actor.

## Validation fixture

Author a single wall crossing with thin trim, two nearly touching parallel walls, a hollow model, an oblique partition, closed and open door, movable prop, low ceiling, support slab, top stair landing, stair sidewall, gap, outer shell and protected room. Mark expected classifications directly in the test file. Test from both sides and with maximum allowed character proxy size. Verify no globally changed collision behavior for a simultaneous ordinary Hider. Produce a per-map coverage report of traversable groups, exceptions and invalid mixed groups. Any ambiguous solid stays solid until resolved.


---

# File • stages/04_FLASH_STEP.md

# 04 • Flash Step weapon and movement

## Equip a truly passive weapon

- [ ] Extend weapon factory and registry with a passive capability descriptor. Equip the movement and vision sources once for the living main Beast with locked FlashStep in Hunt. It consumes the weapon slot even if the project usually requires a Tool instance. Prefer an existing passive loadout adapter. Suppress attack controls, shoot reticle, Gun hold observer, active weapon input, auto-attack contact, damage callbacks and weapon animation tracks. Do not consume normal camera, joystick, scan or class controls.
- [ ] A passive input check in the UI is insufficient. Reject generic attack, Gun fire, both Scythe attacks, automatic Fist touch damage, Flame damage, stale projectiles that cannot legally belong to this loadout and replays from a prior round at the authoritative owner. Flash Step grants no melee, touch, trail, impact, dash-through or wall damage. Existing legal circle damage is a separate cause.
- [ ] No left-over right-side mobile fire region. A right thumb drag turns the camera. A hold stays silent. Death, spectating and the next round restore the selected weapon's controls. Keep V6 hold-to-fire working when Gun is selected again.
- [ ] Optionally add a quiet, short, original translucent ripple at the Beast's own feet when entering a partition. Make this decorative and pooled. No attack animation, knockback, tracking trail to another character or world lighting change. Keep existing skin identification.

## Speed composition

Derive movement from a clean authoritative baseline. For a living unrooted actor use current base after persistent stats, ×1.5 if the main Beast locked Flash Step, then existing independent movement buffs, then one active bomb factor of 0.8. Apply the project's reviewed cap if any. Preserve legitimate hard locks and recompute on release. Do not multiply a previously modified WalkSpeed, touch all Humanoids every frame or create a competing sprint controller.

| Base 16 trial | Expected before an explicit legacy cap |
|---|---|
| Flash Step only | 24 |
| Flash Step plus Dead Zone | 24 |
| Flash Step plus V6 bomb slow | 19.2 |
| Flash Step plus separate default B Circle active 1.25× | 30 |
| Flash Step plus permitted Wallbreaker 2× | 48 |
| Hard root | 0, then current recomputed value |

Wallbreaker is still an independently activated existing ability. Its intentional destruction is restricted to the old valid destructible targets while active. Flash Step itself never damages geometry. Ensure high speed does not tunnel through nonpassable walls even under reduced simulation rate. Check balance on all maps. Do not silently grant extra reach or immunity.

## Wall pass without breaking stairs

Use the server-reviewed collision matrix or equivalent actor-scoped proxy from stage 03. Store the relevant prior collision identity per body part before changing it. Track current character generation and late-added parts. Exclude decorative pieces as appropriate. Preserve support collision, gravity, stair ascent, ramp traversal, head clearance, climb rules and bounded map access. An ordinary Hider standing next to the Beast still collides with the same wall. Avoid anchoring the Beast, forcing a Physics state, enabling flight or looping teleports to cross a wall.

Maintain an authoritative last legal full-body pose outside any partition, a recent supported floor and the current map revision. The Beast may move through multiple permitted walls. If it stops within an allowed partition retain the valid phasing state while equipped. Handle camera near-clipping locally. Before removing that state while embedded, find the nearest validated exit along the traversed corridor on a supported legal side. If both sides are blocked use the last legal pose or the correct map recovery spawn. Recheck full proxy fit and headroom. Never spawn inside the wall, fall through the floor or cross a restricted barrier. Remove owned collision changes only after a safe pose is established. Ignore callbacks attached to a superseded character.

For server-owned NPCs ensure navigation can use approved phase links or direct movement constrained by the same swept bounds. No bot teleporting. Reevaluate movement permissions after a role swap and during server correction. Record the actual per-map test route and positions at the top and bottom stairs. Compare with an ordinary Beast in the same room.


---

# File • stages/05_VISION.md

# 05 • A clearer mansion while Hiders remain concealed

## Establish the hierarchy

Capture matched viewpoints at a short hall, long corridor, top stair, crowded room and distant doorway. Save one view each for a Hider, the previous Beast and Flash Step. The new view must show enough floor and wall surface to navigate, a clear stair lip and doorway at mid distance, brighter white edges and depth falloff. It must still be dimmer or shorter-ranged than a Hider's full-color map. Keep the existing camera FOV to avoid changing aiming sensitivity. Do not solve visibility by changing global Lighting for everyone.

Suggested first art pass when the current renderer supports it. Use cool charcoal floor and dark desaturated slate walls, pale gray detail and high-contrast near-white structural edges. Make the near floor readable without pure black. Emphasize stair treads, door frames, corners and navigable gaps. Soften small trim and distant clutter. Start with strong readability to roughly 45 studs and a fade approaching 80 studs, calibrated to each actual map and below the Hider visibility ceiling. Avoid harsh full-screen pulses. Preserve earned Visibility improvements inside the reduced envelope. These are authoring targets, not Roblox API property names.

## Implementation sequence

1. Audit current normal Beast concealment and environment rendering. Prefer the existing map-only scene and the same camera. If adding a simplified local geometry layer, source it from explicitly registered static or destructible map models. Never clone Workspace wholesale or expose live character descendants, scripts, secret admin assets or hidden objective data. Reuse geometry, track streaming additions and door destruction, limit outlines to structural edges and measure draw cost. No per-frame cloning.
2. Maintain an independent deny-by-default actor visibility decision. Conceal Hider body parts, accessories, faces, layered clothes, nameplates, held items, hair, trails, particles, emotes, UI markers, health, projected shadows, dash streaks and bot models. Reapply before rendering late accessories and respawns. A shoe, syringe or health number can betray location. Check camera inside translucent partitions and on both sides. Keep ordinary directional sounds according to existing gameplay.
3. Isolate the viewer's local effects. One lighting or render-profile owner applies stack changes and restores current authorized state. Do not blindly snapshot and overwrite other unrelated camera or Lighting changes. On failed geometry load keep old safe Beast view until the enhanced renderer is ready.
4. Preserve explicit, time-limited reveals. Scan, Scream, Mini Alert and the last three seconds of a planted V6 bomb can allow the existing minimal outline for that particular recipient and duration. Never show the full avatar. Do not add a reveal when the player enters the new ring, takes a tick, escapes or dashes. Do not send victim positions, HP, hit indicators or individual tick counts to the Beast client. Handle overlaps by valid sources, then drop the outline when all expire.
5. Apply V6 blackout above every world layer, reveal, ring, label and aim guide. Keep allowed non-positional action controls usable. Blackout remains 3.5 seconds for the main Beast. When it expires evaluate the current profile and grants at current server time. Do not replay expired markers. Whiteout works similarly for Hiders. World masks never pause zone damage or movement.
6. Ensure spectator rendering follows the existing policy. When camera target or role changes, dispose the former viewer's local layers and rebuild from current authority. No Hider information should remain after returning to Beast view. Restore the regular avatar and lobby appearance at exit.

## Acceptance

Place a motionless Hider and an active bot in the same exact environment capture, including a Hider within the ring, another behind a wall and one dashing. In the ungranted Beast view, no visible model, moving shadow, streak, damage flare or location label gives away identity. Confirm a legitimate three-second reveal appears and ends while the improved map stays present. Compare client output with the Hider client and normal Beast simultaneously. Check a ten-round run for accumulating connections, instances or persistent filter effects. Document that client-side concealment governs normal gameplay and cannot guarantee secrecy against a modified client.


---

# File • stages/06_DEAD_ZONE.md

# 06 • Dead Zone server simulation

## Activate

At roster lock confirm the real main Beast, effective weapon and selected circle. On active Hunt create a single passive field for each eligible encounter. Never create one per limb, client, model or observer. It follows the current server-approved root and expires on loss of the main Beast, phase end or a terminal result. No additional attack or hold button. Keep the existing standard active abilities independent. No default speed boost, entry freeze or target visibility in this circle.

Use an integer 28-unit health representation or an equivalent normalized ledger. Route all reductions through the current authoritative outcome owner. Health remaining is 28 minus 4 per ordinary full second or 7 per paired full second. Clamp to zero. Damage is always a fixed fraction of maximum health. Never subtract a fraction of remaining health. Do not reset the main Beast punch pool. If the project has Humanoid auto-regeneration, prevent that regeneration from bypassing the Hider ledger for this mode without changing other modes.

## Eligibility and clocks

For each living Hider in the same encounter compute eligibility from accepted server poses, matching resolved floor, valid live role, active Hunt, absence of Protect and distance. Measure dx² + dz² ≤ 400 at the default radius. Ignore model bounding boxes and accessories. Include the exact edge. No line-of-sight test through same-floor partitions. No upstairs spill. Exclude the Beast, Mini, Angel, eliminated players, spectators and other arenas. Apply equally to human and bot Hiders. Spawn grace only follows an existing documented gameplay protection rule.

| Transition | Action |
|---|---|
| Outside to eligible at t | Set start=t and first due=t+1. No entry damage |
| Still eligible at due | Apply one loss at that exact server instant. Advance due by 1, independent of frame length |
| Leaves before or exactly at due | No tick at that due if outside at the sampled instant. Clear start and due. Keep remaining HP |
| Shield begins | Clear exposure. Store no debt. Treat immunity as a gap |
| Shield ends while inside | Start a new uninterrupted second at that time |
| Death, conversion, forfeit, generation change | Unregister exposure immediately, clear only this actor's owned transient data |
| No more living Hiders | Evaluate the authoritative win once after the current damage batch |

## Implementation detail

1. Sample all participants using the existing server simulation. At most four ordinary Hider targets exist. Avoid workspace-wide queries, per-actor wait loops, damage from Touched, client clocks or a global once-a-second tick. Each entrant has an independent origin and due time. For stability use elapsed milliseconds or a tested equivalent with exact second boundaries.
2. Maintain a short pose and state history across simulation steps. Feed transitions at shield, role, teleport, dash and map changes. For fast accepted paths, split at floor or obstacle transitions and use relative motion. On a continuous linear segment solve the threshold crossing of squared XZ distance against radius². A constant relative position needs no division. A tangential touch lasting zero seconds earns no tick. Never interpolate across teleport or invalidated character generations. When history is missing, avoid inventing unproven exposure.
3. Merge due ticks in time order with stage 01. At a late heartbeat evaluate each earlier due time against the corresponding valid history. Compute due losses from exact boundaries and advance the original due time. Do not inflict catch-up hits merely because a Hider happens to be inside now. Stop at a shield, gap, terminal instant, generation loss or HP zero. At full scale at most seven hits can defeat a fresh Hider.
4. For simultaneous due times build a distinct affected set from a stable snapshot. Apply all reductions to eligible identities, route zero-health transitions as Beast damage, handle Angel conversion, then resolve once. Defer cosmetic events and physical avatar deaths until after logical state mutation. Store receipt identity per encounter, exposure generation, actor and due index so replay cannot duplicate damage.
5. Send the current Hider only their own remaining health and exposure state. Derive UI countdown locally from authoritative timestamps. No reliable remote flood each heartbeat. Do not send target count, center-to-target vector, actor identity or a precise damage ping to the main Beast.

## Clock examples

A enters at 12.35, B at 12.90. At 13.35 only A has lost a step. Both are down one step by 13.90. A normal A at 19.35 is eliminated, B remains until 19.90. With Flash Step they would finish at 16.35 and 16.90 respectively. If B exits at 13.89, a first tick at 13.90 is illegal. A Hider with a shield from 14.0 to 19.0 restarts at 19.0 and cannot take the next hit before 20.0.

Test both current Hider human and NPC damage with no attack input from the Beast. Changing profile ownership mid-round cannot change damage. Normal instant-kill weapons continue to eliminate an unprotected Hider even after a single nonlethal tick.


---

# File • stages/07_RING_AND_FEEDBACK.md

# 07 • The visible field and fair feedback

## Art and positioning

- [ ] Draw a client-local world ring around the actual main Beast for that Beast and every active Hider, with the same replicated radius and server-approved center. Default radius 20 studs means diameter 40. Use the existing ring renderer if possible. Show the ring continuously while the circle is active, even if no Hider is inside. No changing intensity tied to occupancy on Beast view.
- [ ] Use a narrow outer outline plus a broken inner band and a gentle inward motion so it reads differently from a V6 bomb or Flashbang. Suggested style is muted crimson with pale inner marks in ordinary vision and a white distinct double line in low-light Beast view. A paired field can use four evenly spaced glyphs and the normal field seven, indicating full-health duration, never live victim count. Make contrast and shape useful for colorblind players.
- [ ] Adaptively sample floor projections and split segments at unsupported areas, stairs and boundaries. Avoid drawing in midair across an upper landing or on ceilings. Keep the visible boundary aligned with the authoritative XZ circle at floor height. The same-floor rule continues behind internal partitions. Hide unrelated floors rather than projecting the ring onto every surface. Do not introduce body collisions or query hits.
- [ ] Interpolate the known Beast center through the existing movement presentation. Do not animate radius changes for dramatic effect if they would mislead a player about entry. For high latency, use authoritative entry/exit state for local feedback even if rendered motion has interpolation error. Verify an edge-crossing capture.

## Local health cue

A Hider inside the danger field needs to know whether to leave. Use an unobtrusive transient arc or small segmented world-safe status near their own permitted action button or lower screen, clear of both thumbs. Show remaining hits calculated as ceiling(current health units / current step) and an active one-second progress arc. Never label remaining hits as exact safe seconds for a partial interval. Use a brief indication on damage, fade after leaving and keep state ready on re-entry. If protected show shield state rather than a damage countdown. A user with no equipped action still receives the personal cue. No permanent scoreboard, roster or large health bar. No public overhead HP.

Keep the main Beast ring visually constant as hidden Hiders cross it. Use a local softened tick for victims only if the game has an authorized cue. No networked directional particle or sound on the hidden character. Respect volume and reduced motion. Gameplay can be understood with audio muted. Suppress all positional feedback under the white or black mask and rebuild from current state when it clears. Leave ordinary non-positional controls usable.

## Cost and cleanup

Pool components per viewer. Recalculate heavy ground samples at a bounded rate or when surface context changes. Update cheap transforms with the camera's visual pass. Test on a low-end mobile quality setting. Record active ring instances and connections across ten rounds. Dispose when the field owner leaves, the round ends, viewer changes or the map is retired. An interrupted transition must not leave the previous ring in a new arena.


---

# File • stages/08_DASH_PATH.md

# 08 • Hider Dash path solver

## Preconditions

Only an eligible living Hider with Dash locked can start a burst. Validate active Hunt, same arena, current generation, no active movement transaction, grounded support, normal phase, elapsed cooldown and no hard root, freeze, planting lock, seat, prohibited traversal or active role transition. Legal Flashbang blindness does not prevent use. Under one-role rules Dash cannot coexist with a second equipped Hider action. A shield provided by someone else does not forbid Dash.

Use server-accepted facing at button press, projected to horizontal and normalized. Use the actual rig forward basis on touch, keyboard and gamepad, not the camera's vertical pitch, tap location or arbitrary destination supplied by the client. Reject a near-zero or nonfinite vector. Lock heading for the burst. Default maximum horizontal displacement 20 studs. Vertical following is limited to ordinary supported walkable surfaces. No vertical wall climbing, aerial skips, floor drops or elevation teleports.

## Plan with body volume

Use the same canonical avatar-independent gameplay proxy as V6. Consider full width, headroom, facing and foot clearance. A center ray alone misses collisions at a shoulder. Check initial overlap separately because shape casts can miss initially intersecting parts. Registered effects, characters and nonblocking decorations follow the existing player collision policy. Every physical blocker must be classified by stage 03. An unknown solid is a stop.

1. Validate a supported, unembedded starting pose. If already inside a blocking group, reject and run existing correction. Retain a safe starting pose. Build a swept bounding volume along the intended route. Use appropriate Roblox spatial queries on the server, such as bounded overlap broad phase, Blockcast or Spherecast plus exact authored proxy checks. Keep collision filtering consistent between server plan and execution. Include thin obstacles. Do not assume broad-phase bounds alone are a true hit for meshes, wedges or doors.
2. Enumerate candidate intersections in order of distance along forward motion. Shape casts report one first hit. Supplement them with a bounded list of nearby authored blockers and entry/exit tests for each group. For simple boxes use a ray against boxes expanded by avatar support extents along each axis. For complex parts use authored convex proxies or conservative swept checks. Never jump in one-stud increments to find thin walls. Reject an incomplete query or too many unknown overlapping parts, without blindly approving the rest of the path.
3. Produce forbidden center intervals [near, far] along a supported path using full-body geometry and margin. For each *connected* logical obstacle merge overlapping component intervals of the same authored group. Expand for shoulders only once. Do not merge two distinct groups just because their padded intervals overlap. Two disconnected spans with the same invalid group ID are separate obstacles. Sort by entry, break equal distances with protected surfaces first. Hard geometry and missing support always override a pass allowance.
4. With no obstacle, stop at the furthest valid supported center within range. If the first encountered interval is hard, stop a small margin before it. With one passable group, compute the earliest safe pose beyond its far side. If that position exceeds the remaining range, overlaps any other blocker, lacks headroom or support, or requires crossing a second object, stop before the first group. Never finish embedded.
5. After a legal crossing keep moving in the original direction until range or the first further obstruction. Stop before the next blocker. If there is no usable space between barriers retreat the planned endpoint to the near side of the first. Validate the complete body volume at the result plus a legal support and encounter region. No moving through a second obstacle under any fallback.
6. Use a small configurable clearance, initially 0.1 studs after body expansion. Recheck actual fit. Reject a path with less than 0.5 stud of safe progress and do not spend its cooldown. For a valid shortened travel show a short motion and charge the normal cooldown. Keep the approved movement inside the normal legal map footprint at every intermediate step. Unsupported gaps end the route.

## Golden distances after body expansion

Use one straight supported lane, range 20 and skin 0.1. Intervals below already account for the body and are measured from the original center, before adding skin. The fixtures use flat ground.

| Input intervals | End distance | Passes | Explanation |
|---|---:|---:|---|
| No obstacle | 20 | 0 | Full travel |
| A 4–7 | 20 | 1 | Exit available |
| A 4–7, B 12–15 | 11.9 | 1 | Stop before B |
| A 4–8, B 8.05–12 | 3.9 | 0 | No room for a safe center between |
| A 5–22 | 4.9 | 0 | Thick wall consumes remaining range |
| Protected 7–8 | 6.9 | 0 | Never spend a pass on the shell |
| A 3–6, protected 5–9 | 2.9 | 0 | Cannot exit A without entering protected geometry |
| A 4–7, A trim 6–8 | 20 | 1 | One connected logical group |
| Prop 0.4–22 | 0 | 0 | Too little safe travel, reject |

A plan is valid for a specific map revision, actor generation and present obstacles. Hand the path, optional single approved group, last clear support and precise end to stage 09. Never give the client permission to select which object is crossed.


---

# File • stages/09_DASH_RUNTIME.md

# 09 • Execute Dash and bind controls

## Authoritative movement transaction

1. Reject unconfirmed, stale or ineligible requests using stage 01. Lock the actor's action owner, take accepted pose, solve the route in stage 08 and verify the map revision. Reserve cooldown only when a legal route exists. Store one action token, character generation, allowed obstacle key if applicable, start, end, last clear pose and next ready time. A repeated original action serial returns that action's receipt. Spam cannot create extra movement.
2. Run the approved 20-stud maximum motion over a nominal 0.20 seconds. A shortened route may take proportionally less time at equivalent speed. The cooldown uses the acceptance instant, next ready at +8.0 s. Cap integrated distance by the plan even when a frame stalls. Use the actual time parameter for each sample and match the visible character to server corrections. Do not depend on a client's local tween reaching a wall first.
3. Use the project's server-authorized movement primitive with bounded substeps and revalidation. If temporarily transferring network ownership for a supported assembly, remember the actual prior ownership policy, verify eligibility and return it on every exit. Where collision must be relaxed, scope it to the actor and the single approved group only, using per-pair constraints, a tested movement proxy or equivalent. Never disable all world collision, grant broad Flash Step groups, modify shared doors or turn off support. Reapply the correct mask even when an ability is interrupted.
4. Sweep the next segment against current solids including moving props, changed doors and protected regions. Track physical crossings by the approved key. Never approve a second group partway through a burst. If geometry changes invalidate the remaining route. Stop at the most recent full-body clear pose on a legal side. If inside the one approved object at interruption, use a verified clear side on the approved path without crossing an extra blocker. Fall back to a checked earlier pose or established safe recovery when essential. Do not restore collision while embedded.
5. Update collision and position before evaluating timed abilities at equivalent simulation instants. Evaluate legal traversal through Dead Zone, pending explosion, Fist contact and existing hazards along the actual path. Do not grant immunity, pause timers, cure damage or trigger damage on contact with the Beast. A position intersecting a thin barrier is still part of the same phase-approved path for same-floor field membership.
6. If the actor dies, transforms, freezes, leaves, loses its root, changes encounter or the match ends, cancel the action. Retain cooldown on a committed interrupted Dash for that life as applicable. Remove only V7-owned constraints and animation, restore current character movement policy and close the token. No delayed callback may move a replacement avatar. Give the next legitimate round a fresh ability state.

## Interface

Use one reachable contextual Dash button with a forward chevron, clear ready state and shrinking cooldown arc. Use existing Hider action mapping and localize its label. Prefer the existing first Taunt binding on keyboard and controller. If absent, choose a non-conflicting action during the input audit and display the actual binding. Activate once on deliberate press. Do not auto-repeat on hold. Pause input when a menu or text box has focus. A denied activation gives a brief non-modal reason, restores the usable state and never invents a cooldown.

Keep joystick, jump and camera controls independently usable. No collision with the V6 right-side Gun hold because that recognizer is available only on the Gun Beast. Let third-person camera follow smoothly without a forced yaw or snap. Keep action inputs available under Flashbang in accordance with V6. Do not enable a temporary second Taunt while Dash cools down.

Use a short original forward lean and a compact fading streak restricted to legal viewers. Avoid copying the Scythe slash, hit sounds or impact marks. A hidden Hider's streak, shadow, dust, cooldown and wall effects must never give a tracking cue to the Beast. Test with an active reveal ending mid-burst. Reduce effects when requested.

Exit with server path logs and independent recordings for open route, one wall, one object, two walls, combined wall/furniture, obstructed exit, mid-motion interruption, accidental double press and short cooldown boundary. Check actual wall and floor support, player authority and camera after each.


---

# File • stages/10_COMPATIBILITY.md

# 10 • Resolve interactions without duplicate outcomes

## Cross-feature matrix

| Existing feature | Required interaction |
|---|---|
| Gun | Prior mobile right-side hold and drag, supported desktop and controller inputs, 3/s cadence remain. Selecting Flash Step clears the trigger and denies old shots |
| Fist | Contact kill applies only with actual Fist equipped. Flash Step contact alone does nothing. Dash is vulnerable along its trajectory |
| Scythe | Damage, dash and room attack remain weapon-only. Hider Dash never grants sweep, attack reach or Scythe animation |
| Flamethrower | Existing fuel, charge and wall damage remain in their weapon state. Map revision changes invalidate paths through changed geometry |
| Scan and timed reveals | Existing permitted outlines only, exact expiry. Improved geometry does not make a silhouette permanent. A hidden Dash remains hidden |
| B Circle and Freeze | Exclusive with Dead Zone. Preserve their own actual mechanics when selected. A real hard freeze blocks starting a Dash |
| Wallbreaker | Preserve explicit timed destruction of approved surfaces only. Wall phasing alone never removes a wall. Shell remains protected |
| Shout and Slap | Three contacts per ordinary Hider and ten-unit Beast pool unchanged. A Hider cannot equip Scream alongside Dash |
| Extractor | Mini conversion immediately cancels exposure. One seat only. Mini does not inherit the main Beast weapon, health field or damage rate |
| Angel | Hider can arm using the existing proximity rules. Nonlethal exposure never transforms. Lethal tick before the end of arming is Beast-caused and converts once. An active Angel receives no damage |
| Protect | Suppress exposure during immunity. Clear progress on entry to immunity and restart from zero time when it ends. Never restore lost units |
| Self-Destruct | Apply ordinary main Beast slow even through partitions. An early lethal tick on the planter cancels the plant with shared use spent. A prior scheduled burst resolves first at an exact tie |
| Flashbang | Full V6 masking covers enhanced world and ring for the existing effect. Movement, zone damage and legal inputs continue. Rebuild only current visibility |
| Skull | No change to circle radius, tick amount, Dash travel or clearance. Retain actual existing weapon effects |
| King's Foot, Wild, wheel and skins | Only normal final personal results drive payouts. No reward per tick, crossing, escape or purchase. Practice remains nonpaying |

## Outcome order

A shielded target cannot be eliminated by a zone tick. For an unshielded target, apply fixed loss, clamp and open the existing elimination path only on reaching zero. Use one typed source such as DeadZone with main Beast actor ID and event identity. A lethal zone can trigger Angel like a valid main Beast hit, not like collateral. Once a Hider becomes a support role they never count as a living Hider. If the last living Hider converts, evaluate the V6 sweep rules now.

Use the authoritative chronological event ordering from stage 01. For multiple Hiders at zero together, mark all before deciding a winner. A previously committed V6 lethal sacrifice still gives Hiders the win. If a surviving prior blast removes the planter, invalidate its future exposure. Later delayed deaths cannot change an outcome, apply a second streak entry or trigger a duplicate reward. Retain V6 no-contest, forfeiture and deadline semantics.

## Bots, spectators and new rounds

- [ ] Preserve the selectable human Seeker in Practice with 2–4 bot Hiders. Test both normal and paired circles there. An NPC Hider uses the same HP logic and can react to the visible field using a reachable safe point and path recovery. Do not silently purchase a Taunt for a bot.
- [ ] If a configured practice bot may equip Dash, use the same planner and real cooldown. No teleport shortcut. With a Flash Step bot use explicitly phaseable navigation links only. It still cannot know hidden Hider coordinates, even while damaging one. Drop target tracking under V6 blackout and stop live aim steering to an unseen player.
- [ ] On spectate switch rebuild allowed view, clear previous personal health and bindings, preserve ability invisibility for active players. Test a mid-round join and return to lobby. Keep original avatar, no leftover status and no passive attack.
- [ ] King duel never gets an enhanced Beast or extra Hider Taunt. No damage crosses into another Standard or Practice match. Run tests with overlapping world coordinates but distinct encounters.
- [ ] Remove per-generation connections and constraints, timers, collision exceptions, input owners, health replication, ring pools and lamp changes on every exit. Trigger a staged interrupted map reload and confirm clean re-entry.


---

# File • stages/11_TESTS.md

# 11 • Code tests and deterministic fixtures

## Portable suite

From the kit's reference directory run `texlua V7Rules.spec.luau` or `lua V7Rules.spec.luau` in a compatible Lua 5.3+ environment. The test entry uses dofile only for this terminal harness. For Roblox tests require the module through the existing project runner. These functions illustrate validated, time-ordered rules with already expanded obstacle intervals. They do not discover obstacles, change real collision groups, grant equipment or provide an online damage handler.

## Prove the production implementation

1. Bind a deterministic clock to the actual authoritative resolver. Inject exact entry and exit times and verify per-actor due times. Use 0.999, 1.000, 3.999, 4.000, 6.999 and 7.000 second boundaries. Include delayed updates with a prior path crossing and a gap. Compare at 15, 30, 60 and 120 simulated FPS. Verify all produce the same ledger.
2. Test one Hider at the ring edge, another at radius plus 0.001 and a third directly above. Repeat while both sides move together, at a stair midpoint and during a Dash through the field. Simulate an unknown floor transition and verify a legal ordinary jump never resets the exposure timer.
3. Set immunity just before lethal, a shield ending at the old due instant and one active Angel window ending exactly at lethal. Test the actual V6 bomb/zone tie and normal timeout. Force the death signal twice. Inspect stable actor identity, receipts and immutable result.
4. Exercise the actual player action owner with mock input, invalid and stale requests, missing profile, duplicate operation IDs, failed save and delayed acknowledgements. Equip changes at roster lock must not influence an active match. Verify free access and legacy paid purchases survive rejoin.
5. Build three path fixtures per map variant. Use a known gap for a single object, touching double obstacles, oblique corridors and the boundary. Compare planned, sampled and final authoritative avatar centers. Vary frame interval, player scale, authorized generic body size, open doors, obstacle changes and direct versus grazing approach. Assert no second traversal and no overlap at exit.
6. Verify cleanup after leave, reset, freeze, transformation, late character parts, blackout, spectator and match changes. Re-run the V6 mobile fire, Self-Destruct and Flashbang regression fixtures in the same build. Check there is no hidden fallback Tool, leaked raw highlight or extra kill handler.
7. Run the project's real configured build, type checking, lint and tests. Only install supported dependencies in the isolated copy where authorized. Preserve test output in a sanitized report. Keep automation fixtures, debug flags and privileged tools out of the packaged place.

For a failure include the smallest reproducing trace, exact build, expected and observed values, severity, fix, affected paths and rerun evidence. Never replace a failed result with a planned fix. Continue to qa/ACCEPTANCE.md and physical tests.


---

# File • stages/12_PLAYTEST.md

# 12 • Multiplayer, mobile and balance gates

## Required play sessions

| Run | Scenario | Evidence |
|---|---|---|
| One | Human Seeker in Practice against moving bots on each map. Compare normal weapon, Flash Step with standard circle and Flash Step plus Dead Zone | Route times, speed, actual bot movement, stair and wall traces. No attack UI with Flash Step |
| Two | Two independent clients plus eligible actors. Synchronized captures of a Hider in an enhanced room, crossing a partition, inside the field, using Dash, then revealed briefly | Render comparison before, during and after the grant. Zero Hider leakage |
| Three | Five-person match. One Beast and Hiders with Dash, Angel, Self-Destruct and Flashbang. Use repeated matches for incompatible role combinations | Per-actor HP, warning and escape timing, interrupted blast, blackout with live ticks and a clean result |
| Four | Touch device with two thumbs, then controller and desktop. Alternate Gun and Flash Step in consecutive matches | Real camera response, no stuck fire, Dash reach and cooldown visibility, input cleanup |
| Five | Full 180-second Hunt plus at least ten repeated round lifecycles including interruptions | Object and connection counts, no leftover vision, stale ring, leaked speed or unexpected death |
| Six | King duel running independently beside ordinary game | No field bleed, accidental equipment, extras or progress contamination |

Use independent clients for visibility. A local camera switch alone cannot prove what a second player receives. Preserve actual hardware evidence separately from emulator results. Check phone portrait if supported, small landscape and tablet safe areas. Log resolution, FPS, camera mode and device type. Do not fabricate physical phone coverage.

## Balance and performance

Record first acquisition time, time in radius, legal escapes, mean duration of pursuits, repeated exit behavior, nearest safe obstacle, Dash success by map and attempted crossings rejected. A base 16 Hider moves 16 studs per second and a base 16 Flash Step Beast moves 24 before buffs. In a straight line its 8 studs/s advantage closes a 20-stud gap in 2.5 seconds. A Dash from the exact center may finish on the inclusive 20-stud boundary. The button is an escape opportunity, not a guarantee. Check this physically on the moving Beast. Preserve the requested speed, damage and prices. Tune optional distance, ring size, visibility falloff and cooldown only with reported evidence.

Capture baseline and V7 frame timings on the same device. Compare timed broad-phase queries, raycast counts, moving group updates, connection counts and effect budgets. Limit work by current participants and active fields. Avoid scanning all map descendants every frame. No per-frame network spam, dropped inputs, persistent growth, missed exact hits or player-revealing VFX. Reproduce under network delay and streaming. Observe that a late client sees only the remaining status.

Verify every applicable QA ID. Block production if critical evidence for safety, movement, secrecy, purchases or round correctness is missing. An unresolved exterior escape, hidden Hider visible to Beast, double charge, health reset exploit, deadlock or permanent controls bug is release-blocking. Preserve evidence for all failures. In local mode deliver a complete candidate and stop before remote actions.


---

# File • stages/13_RELEASE.md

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


---

# File • qa/ACCEPTANCE.md

# V7 • 156 acceptance cases

These cases start unverified. Use the isolated candidate, real team permissions and test profiles. Record environment, map, device, role, start condition, action, expected and observed result, evidence, status and repair or blocker for each ID. Include an additional row per distinct platform where needed. Do not mark integration or publication passed based on a portable test. Remote checks apply only within full release mode.

## A • Baseline, authority and progression

- [ ] A01 — Compare source manifests and Git state. Originals unchanged after isolated V7 run.
- [ ] A02 — Open complete candidate with all true map variants. Verify required scripts and collision definitions load once.
- [ ] A03 — Check release and test destinations. No inherited sync into an older project.
- [ ] A04 — Load new and legacy profiles. All old selections, trophies, lifetime wins, stats and entitlements remain intact.
- [ ] A05 — Simulate load failure. Never overwrite the old record with an empty profile.
- [ ] A06 — Attempt Flash Step at 9 and 10. Reject first. Second succeeds with zero remaining.
- [ ] A07 — Attempt Dead Zone at 19 and 20. Reject first. Second succeeds with zero remaining.
- [ ] A08 — Purchase both from 30. Exactly zero left. No lifetime debit.
- [ ] A09 — Repeat a purchase and retry a lost reply after reconnect. A single debit and durable ownership.
- [ ] A10 — Concurrent purchases from 20. No overspend and no unpaid grant.
- [ ] A11 — Dash accessible at zero balance. Existing equipped Taunt unchanged.
- [ ] A12 — Equip Dash then Flashbang. Only Flashbang remains equipped. Both remain accessible.
- [ ] A13 — Select weapon, circle and existing regular ability together. No duplicate weapon or circle.
- [ ] A14 — Preview Flash Step with default circle. Explain lack of damage, allow a deliberate choice and never auto-spend.
- [ ] A15 — Select Dead Zone while owning but not equipping Flash Step. Standard rate appears.
- [ ] A16 — Attempt a mid-round equip change and stale request after respawn. Neither changes the active loadout.
- [ ] A17 — Send invalid option and wrong encounter in controlled tests. No grants, damage or status.
- [ ] A18 — Rejoin at next lobby. Both trophy purchases persist and the locked selection is correct.

## B • Flash Step movement and controls

- [ ] B01 — At base speed 16 measure 24 on a flat route. Check ordinary speed returns next round.
- [ ] B02 — Switch eligible stat levels. The effective ordinary speed is multiplied once, never repeatedly.
- [ ] B03 — At 16 plus bomb slow expect 19.2. Leaving bomb restores 24.
- [ ] B04 — At 16 with separate B Circle 1.25× active expect 30. Selecting Dead Zone cannot produce that bonus.
- [ ] B05 — Hard movement lock overrides speed. Recompute current permitted value upon release.
- [ ] B06 — Test legitimate Wallbreaker while phasing. Destruction remains limited to its separate active window and approved assets.
- [ ] B07 — Try phone Gun hold and camera pan. No attack UI, projectile or recoil. Normal camera works.
- [ ] B08 — Try mouse, keyboard, gamepad and alternate weapon bindings. No attack for Flash Step.
- [ ] B09 — Contact a Hider with ordinary nondamaging circle. No Fist kill or direct damage.
- [ ] B10 — Traverse a wall beside ordinary Hider. Only Beast passes and wall remains.
- [ ] B11 — Traverse several approved partitions. No limit on count for Flash Step.
- [ ] B12 — Cross a closed approved interior door without opening or destroying it.
- [ ] B13 — Attempt an ordinary solid furniture prop. Preserve normal Beast collision.
- [ ] B14 — Ascend and descend each map's staircases and ramps, including landings. No missing support.
- [ ] B15 — Move into outer shell, lobby boundary, admin barrier and ceiling. No escape.
- [ ] B16 — Test a tagged partition touching an exterior corner. Protected collision prevails.
- [ ] B17 — Test unclassified solid and mixed floor/wall mesh. No unsafe traversal.
- [ ] B18 — Late body accessory and rig change leave intended collision permissions intact.
- [ ] B19 — Stop inside wall before phase ends. Safe supported recovery before collision restoration.
- [ ] B20 — End encounter while embedded and respawn as Hider. No stuck state or wall access.
- [ ] B21 — Switch to Gun in subsequent lobby. Right-side hold, aim and 3/s firing return.

## C • Map rendering and concealment

- [ ] C01 — Capture Hider, ordinary Beast and enhanced Beast at matched viewpoints. Enhanced map is visibly clearer and still more limited than Hider view.
- [ ] C02 — Stair edges, corners, walls and doorway silhouettes remain readable on small device.
- [ ] C03 — Visibility stat affects environment only within intended bounds.
- [ ] C04 — Stand hidden Hider directly in front of enhanced Beast. No body, name, accessories or shadow leak.
- [ ] C05 — Repeat with NPC, equipped syringe, late cosmetic and layered clothing.
- [ ] C06 — Observe a Hider dashing while concealed. No trail, effect, animation or marker leaks.
- [ ] C07 — Stand half inside wall with Hider behind it. No visibility bypass from camera clipping.
- [ ] C08 — Activate scan and let it expire. Only permitted outlines for exact window.
- [ ] C09 — Overlap scan, Scream and Alert. Expiring one does not remove another valid grant.
- [ ] C10 — Plant V6 bomb. Its early concealment and final 3s reveal are preserved.
- [ ] C11 — Trigger Flashbang. Black layer hides all geometry, outlines and ring for 3.5s.
- [ ] C12 — Let scan expire during mask. No stale outline on return.
- [ ] C13 — Hider whiteout covers field and positional information for 3s. Legal actions remain usable.
- [ ] C14 — Spectate then return to play and lobby. No leaking enhanced map or stale actor markers.
- [ ] C15 — Stream or destroy a wall. Map layer updates once without cloning characters or losing concealment.

## D • Dead Zone timing and effects

- [ ] D01 — Use ordinary weapon. Full health sequence per second is 28, 24, 20, 16, 12, 8, 4, 0.
- [ ] D02 — Equip Flash Step. Sequence is 28, 21, 14, 7, 0.
- [ ] D03 — At 0.999 second no loss. At 1.000 exactly one step. Replaying time yields none.
- [ ] D04 — At 3.999 paired Hider has 7 units. At 4.000 one lethal result.
- [ ] D05 — At 6.999 ordinary Hider has 4 units. At 7.000 one lethal result.
- [ ] D06 — Enter at 12.35 and 12.90. Each actor receives a first hit one second after personal entry.
- [ ] D07 — Leave at 0.99 and re-enter. No partial second carries.
- [ ] D08 — Leave at 2.90 normal. 20 units remain. Re-enter and take five full seconds to die.
- [ ] D09 — At an exact due time with actor already outside, no new hit.
- [ ] D10 — Stay outside for 30s. No unintended regeneration or continuing drain.
- [ ] D11 — At exactly 20 studs on same floor take damage. At 20.001 stay safe.
- [ ] D12 — Behind an interior partition within 20 on same floor still counts. Directly upstairs does not.
- [ ] D13 — Climb stairs alongside the Beast. Both assigned the same continuous floor maintain exposure.
- [ ] D14 — Jump on the same floor. No artificial immunity reset.
- [ ] D15 — Inspect field on both sides. 40-stud diameter, follows owner and appears without targets.
- [ ] D16 — Check Hider status cue and source. Correct local value and no numbers above other actors.
- [ ] D17 — Check Beast view with one and three occupants. No identity, direction or tick count leak.
- [ ] D18 — Pairing disabled by choosing another circle. No Dead Zone damage from mere ownership.
- [ ] D19 — Each of four existing weapons uses ordinary tick amount. Legal instant attack remains lethal.
- [ ] D20 — Active shield disables exposure. Five seconds of immunity create no deferred hit.
- [ ] D21 — Shield expires while inside. Wait one whole second before damage resumes.
- [ ] D22 — Trigger lethal damage inside Angel arming interval. Exactly one Angel conversion.
- [ ] D23 — Lethal at exact Angel window end. Ordinary elimination only.
- [ ] D24 — Two simultaneous lethal ticks and one late physical death. Single settlement, correct counts.
- [ ] D25 — Convert to Mini before tick. Exposure cleared and no Beast field inherited.
- [ ] D26 — Deadline exactly equals lethal instant. Timeout takes precedence. One millisecond earlier still counts.
- [ ] D27 — Delayed frame crosses multiple ticks and an exit. Historical interval limits applied loss.
- [ ] D28 — Flashbang blackout does not suspend damage or timer. Ring returns on legitimate expiry.

## E • Dash path and input

- [ ] E01 — Open floor. Move 20 studs forward over nominal 0.20s. No attack, no damage and no extra slot.
- [ ] E02 — Facing differs from camera. Follow accepted horizontal facing, no camera-pitch launch.
- [ ] E03 — One thin wall clears safely without destruction.
- [ ] E04 — One prop clears safely without pushing or destroying it.
- [ ] E05 — One wall with trim and multiple overlapping parts consumes a single pass.
- [ ] E06 — Two distinct walls stop before the second. First 4–7 and second 12–15 give 11.9 in expanded test lane.
- [ ] E07 — Prop then wall stops before wall. Wall then prop stops before prop.
- [ ] E08 — First 4–8 then 8.05–12 has no landing gap. Stop at 3.9.
- [ ] E09 — Thick obstacle from 5 to 22 ends Dash at 4.9. No embed or teleport beyond range.
- [ ] E10 — Two overlapping distinct groups cannot be passed together.
- [ ] E11 — First blocker is protected shell. Stop before it even with unused allowance.
- [ ] E12 — Hard barrier intersects an otherwise allowed wall. Stop on safe side of both.
- [ ] E13 — Door open consumes no pass. Closed eligible door counts once.
- [ ] E14 — Door closes during burst. Revalidate and stop safely. No second crossing.
- [ ] E15 — Very thin obstacle, grazing shoulder and angled wall each count under body sweep.
- [ ] E16 — No headroom beyond wall. Never end in a low ceiling.
- [ ] E17 — Unsupported gap, floor slab, vertical stairs and out-of-bounds destination rejected or clipped safely.
- [ ] E18 — Disconnected mislabeled object spans cannot cross two distinct barriers.
- [ ] E19 — Starting overlap or near-zero free progress rejects without spending cooldown.
- [ ] E20 — Freeze or immobilization blocks activation. No cooldown consumed.
- [ ] E21 — Queue duplicate records or hold down the button. One accepted movement at most.
- [ ] E22 — At 7.999 seconds refuse. At 8.000 allow a fresh valid activation.
- [ ] E23 — Desktop, controller and mobile use existing action mapping. No joystick lock or camera snap.
- [ ] E24 — Cross a live damage instant during Dash. No immunity, delayed damage or restored HP.
- [ ] E25 — Freeze, elimination, map change and transformation mid-burst clear constraints and restore current permissions.
- [ ] E26 — Lagged movement and a large frame interval cannot exceed range or skip the second wall.

## F • Cross-version, device and release

- [ ] F01 — Practice with human Beast against two, three and four bot Hiders. No stationary regression or persistent rewards.
- [ ] F02 — Bot target has identical field damage and uses legal escape routes.
- [ ] F03 — Bot Beast has no access to concealed Hider tracking and respects blackout.
- [ ] F04 — Separate King duel ignores all new equipment and fields.
- [ ] F05 — King bonus, Wild, wheel, shop, skin and replay receipts remain correct.
- [ ] F06 — Skull and attack width upgrades cannot grow the field, radius or Dash distance.
- [ ] F07 — Lethal tick cancels pending Self-Destruct, shared use remains spent.
- [ ] F08 — A lethal blast at exact shared due instant ends the encounter before later tick processing.
- [ ] F09 — Shout, Extractor, Angel, Flashbang and Self-Destruct still work individually.
- [ ] F10 — V6 Gun mobile hold and camera do not become stiff after using Flash Step.
- [ ] F11 — Five-person trace verifies real positions, equipment and one final result.
- [ ] F12 — Full 180s Hunt and ten repeated transitions clear movement, vision, rings and timers.
- [ ] F13 — Compare client/server frame timing and pooled object counts against baseline.
- [ ] F14 — Verify real phone controls separately from emulation. Record hardware limitations.
- [ ] F15 — Confirm candidate contains reviewed geometry, collision tags and assets without live debug fixtures.
- [ ] F16 — Verify final revision, remote SHA, actual CI status and no duplicate deployment action.
- [ ] F17 — Record official existing Roblox place and version and compare with intended target.
- [ ] F18 — Smoke-test fresh server and check recovery version. Original local sources unchanged.

## M • Mandatory mobile Gun repair, first and final builds

Repeat using the real Gun before and after Flash Step integration. Capture phone and simulated results separately. Mark failures or missing hardware explicitly.

- [ ] M01 — Human mobile Gun user enters Hunt. Separate shoot button and its invisible active area are absent.
- [ ] M02 — Left joystick first, right hold second. Both walking and firing continue.
- [ ] M03 — Right hold first, left drag second. Firing continues and movement starts.
- [ ] M04 — Drag the held finger horizontally and vertically. Camera follows once per delta and shot direction follows reticle.
- [ ] M05 — Quick 100 ms swipe pans with no shot. Sustained 140 ms hold begins the first shot under default settings.
- [ ] M06 — Start on left and cross the center. No shot. Start on eligible right and cross left. Original hold persists.
- [ ] M07 — Start on Jump, scan, class, chat, shop, scroll or other control. It never becomes a trigger by sliding.
- [ ] M08 — Add a second right finger. No double stream. Release original thumb. New finger cannot take over until re-pressed.
- [ ] M09 — Release joystick first. Gun continues. Release trigger first. Movement continues.
- [ ] M10 — End a touch over UI with processed status true. Trigger still stops.
- [ ] M11 — Open system menu, lose focus and return. Repeat after orientation change. No unrequested firing.
- [ ] M12 — Test safe areas on a small phone and tablet. Reticle and effective input split agree.
- [ ] M13 — Attempt hold in lobby, Hider, Mini, Angel, spectator and results. No Gun behavior.
- [ ] M14 — Enter blind state while already firing. Camera and shot stream keep responding.
- [ ] M15 — Start a fresh hold while blind. New trigger still works.
- [ ] M16 — Repeat ten equip and respawn cycles. One controller, one stream, no duplicate pan.
- [ ] M17 — Mouse and gamepad keep prior immediate trigger behavior. Hybrid switching does not duplicate.
- [ ] M18 — At 30 and 60 FPS compare five-second movement trials with identical conditions. Difference stays within 5% and no visible hitch.
- [ ] M19 — Ten seconds of stable sustained fire from first shot gives nominal 30 shots with exclusive end.
- [ ] M20 — Repeated taps and device switching cannot bypass server cadence.
- [ ] M21 — A frame stall does not emit a catch-up burst. Release cannot sustain future shots.
- [ ] M22 — Fire at a wall from offset camera. Server blocks the shot at actual muzzle obstruction.
- [ ] M23 — Shoot and turn near an eligible target. Existing hitbox and Skull width apply once.
- [ ] M24 — Hold with base speed 16. No firing-only slowdown or facing lock.
- [ ] M25 — At normal 16 enter bomb radius. Speed becomes 12.8, then 16 on exit.
- [ ] M26 — B Circle boosted speed 20 becomes 16 inside. Lose boost while inside. Speed becomes 12.8.
- [ ] M27 — Change a movement buff during slow. Exit recomputes from current speed.
- [ ] M28 — Freeze overrides movement. When freeze ends resume legitimate active speed without resetting another status.
- [ ] M29 — Fist contact, Scythe dash/sweep and Flame controls work separately without hidden Gun shots.
- [ ] M30 — Check profiler during repeated shots. No synchronous per-shot asset loading or new input bindings.


---

# File • STATUS.md

# V7 • Implementation tracker

Copy into the independent working tree during implementation. These stages begin NOT RUN. Use ACTIVE, PASS, FAIL, BLOCKED and OUT OF SCOPE. Keep separate statuses for device and release checks.

| Stage | Objective | Cases | Status | Verified evidence, paths and blockers |
|---|---|---|---|---|
| 00 | Source isolation and mandatory phone Gun repair | A01–A03, M01–M30 | NOT RUN | — |
| 01 | Round ownership | A16–A18 | NOT RUN | — |
| 02 | Catalog and loadouts | A04–A18 | NOT RUN | — |
| 03 | Mansion geometry | B10–B19, E03–E19 | NOT RUN | — |
| 04 | Flash Step | B01–B21 | NOT RUN | — |
| 05 | Enhanced map vision | C01–C15 | NOT RUN | — |
| 06 | Dead Zone simulation | D01–D28 | NOT RUN | — |
| 07 | Visible field | C11–C14, D11–D18 | NOT RUN | — |
| 08 | Dash solver | E01–E19 | NOT RUN | — |
| 09 | Dash execution | E01–E26 | NOT RUN | — |
| 10 | Cross-feature integration | D19–D28, F01–F12 | NOT RUN | — |
| 11 | Production tests | A01–F13 | NOT RUN | — |
| 12 | Playtest and candidate | A01–F15, M01–M30 | NOT RUN | — |
| 13 | Release | F15–F18 | NOT RUN | — |

## Evidence per check

| QA ID | Map, role and device | Expected | Observed | State | Evidence | Fix and rerun |
|---|---|---|---|---|---|---|
| A01 | Source inventory | Independent V7 | — | NOT RUN | — | — |

## Record for each session

- Authorized mode, independent workspace, baseline revision and protected source manifest
- Actual source-to-place mapping and current tool versions
- Changed services, assets and corresponding acceptance IDs
- Device and independent client evidence, outstanding gaps, severity and next specific action
- Final tuning decisions and source of each changed default

## Release record

- [ ] Full candidate with all maps, metadata and assets. Record digest.
- [ ] Reviewed source revision, staged files, target branch and remote head.
- [ ] Automated tests, multiplayer, mobile and deployment evidence recorded separately.
- [ ] CI or merge outcome recorded, including deployment trigger state.
- [ ] Verified creator, universe, place, prior version, new version and time.
- [ ] Fresh-server test observed or marked unavailable.
- [ ] Rollback path preserves entitlements, data and earlier local projects.

## Mandatory mobile evidence

| Build | Device and input | Median walk distance without / with firing | Camera drag | Shots per 10s | Release / weapon switches | M01–M30 |
|---|---|---|---|---|---|---|
| Original baseline in isolated copy | Pending | — | — | — | — | NOT RUN |
| First repair | Pending | — | — | — | — | NOT RUN |
| Final integrated build | Pending | — | — | — | — | NOT RUN |


---

# File • reference/V7Rules.luau

```lua
-- Portable examples for trusted, validated state. No engine calls.
-- Use monotonic integer milliseconds and already ordered transitions.
local R = {}
R.radius, R.dashLength, R.dashCooldown = 20, 20, 8000
local price = {FlashStep = 10, DeadZone = 20, Dash = 0}
function R.quote(balance, owned, id)
    if not price[id] then return balance, "Unknown" end
    if owned[id] then return balance, "Owned" end
    if balance < price[id] then return balance, "Insufficient" end
    return balance - price[id], "Grant"
end
function R.speed(ordinary, flash, bomb, root)
    if root then return 0 end
    return ordinary * (flash and 1.5 or 1) * (bomb and 0.8 or 1)
end
function R.step(weapon, circle)
    if circle ~= "DeadZone" then return 0 end
    return weapon == "FlashStep" and 7 or 4
end
function R.inside(center, p)
    if center.match ~= p.match or not center.floor or center.floor ~= p.floor then return false end
    local x,z = center.x-p.x,center.z-p.z
    return x*x + z*z <= R.radius*R.radius
end
function R.view(flash, masked, grant)
    if masked then return "Black",false end
    return flash and "Enhanced" or "Standard", grant == true
end
function R.newLife()
    return {hp=28, nextAt=nil}
end
-- One chronological interval for one living actor. Caller splits the interval
-- at every crossing, shield, role, interruption or pending external event.
-- At the endpoint the new eligibility wins. A due time equal to deadline loses.
function R.advance(s, now, eligible, step, deadline)
    local hits = 0
    local function tick()
        s.hp=math.max(0,s.hp-step)
        hits=hits+1
        if s.hp == 0 then s.nextAt=nil else s.nextAt=s.nextAt+1000 end
    end
    if step == 0 or s.hp == 0 then s.nextAt=nil return 0 end
    while s.nextAt and s.nextAt < now and s.nextAt < deadline do tick() end
    if s.hp == 0 or now >= deadline or not eligible then
        s.nextAt=nil
    elseif not s.nextAt then
        s.nextAt=now+1000
    elseif s.nextAt == now then
        tick()
    end
    return hits
end
function R.dashReady(now, readyAt, canAct)
    return canAct and now >= readyAt
end
-- Flat supported lane ONLY. Intervals are already body-expanded,
-- conservatively validated, sorted and measured from a clear origin.
-- Each entry is {lo, hi, logicalGroupId, isHard}. Treat disconnected
-- intervals as separate blocks even if the author reused a group ID.
function R.route(intervals)
    local range,margin=R.dashLength,0.1
    local spans={}
    for _,v in ipairs(intervals) do
        local x,y,key,hard=v[1],v[2],v[3],v[4]
        if y < x or x <= 0 or key == nil then return 0,0 end
        if x <= range+margin then
            local last=spans[#spans]
            if last and last[3]==key and not hard and not last[4] and x <= last[2] then
                last[2]=math.max(last[2],y)
            else
                spans[#spans+1]={x,y,key,hard}
            end
        end
    end
    local first,second=spans[1],spans[2]
    if not first then return range,0 end
    local before=math.max(0,first[1]-margin)
    if before < 0.5 then before=0 end
    local finish=math.min(range,second and (second[1]-margin) or range)
    if first[4] or first[2]+margin > finish or finish < 0.5 then return before,0 end
    return finish,1
end
return R
```


---

# File • reference/V7Rules.spec.luau

```lua
-- Terminal harness. In Roblox tests substitute the project's module loader.
local R=dofile("V7Rules.luau")
local checks=0
local function eq(a,b)
    checks=checks+1
    if type(a)=="number" and type(b)=="number" and math.abs(a-b)<1e-7 then return end
    assert(a==b,"assertion "..checks.." expected "..tostring(b)..", got "..tostring(a))
end
for _,p in ipairs({{"FlashStep",10},{"DeadZone",20},{"Dash",0}}) do
    local id,price=p[1],p[2]
    local b,status=R.quote(price,{},id)
    eq(b,0) eq(status,"Grant")
    b,status=R.quote(12,{[id]=true},id)
    eq(b,12) eq(status,"Owned")
    if price>0 then
        b,status=R.quote(price-1,{},id)
        eq(b,price-1) eq(status,"Insufficient")
    end
end
local b=R.quote(30,{},"FlashStep")
eq(R.quote(b,{},"DeadZone"),0)
eq(R.speed(16,true,false,false),24)
eq(R.speed(16,true,true,false),19.2)
eq(R.speed(20,true,false,false),30)
eq(R.speed(16,true,false,true),0)
eq(R.speed(16,false,false,false),16)
eq(R.step("FlashStep","DeadZone"),7)
eq(R.step("FlashStep","Freeze"),0)
eq(R.step("FlashStep","Default"),0)
for _,w in ipairs({"Gun","Fist","Scythe","Flamethrower"}) do eq(R.step(w,"DeadZone"),4) end
local c={match="M",floor=1,x=2,z=3}
local p={match="M",floor=1,x=14,z=19}
eq(R.inside(c,p),true)
p.z=19.001 eq(R.inside(c,p),false)
p.z=3 p.floor=2 eq(R.inside(c,p),false)
p.floor=1 p.match="D" eq(R.inside(c,p),false)
for _,enhanced in ipairs({false,true}) do
    for _,mask in ipairs({false,true}) do
        for _,grant in ipairs({false,true}) do
            local map,target=R.view(enhanced,mask,grant)
            eq(map,mask and "Black" or (enhanced and "Enhanced" or "Standard"))
            eq(target,grant and not mask)
        end
    end
end
local limit=180000
for _,step in ipairs({4,7}) do
    local n=28/step
    for _,fps in ipairs({15,30,60,120}) do
        local s=R.newLife()
        local hits=0
        for frame=0,fps*(n+1) do
            local t=math.floor(frame*1000/fps)
            hits=hits+R.advance(s,350+t,true,step,limit)
            if frame%fps==0 then
                eq(s.hp,math.max(0,28-step*math.floor(t/1000)))
            end
        end
        eq(hits,n) eq(s.nextAt,nil)
    end
    local s=R.newLife()
    eq(R.advance(s,0,true,step,limit),0)
    eq(R.advance(s,999,true,step,limit),0)
    eq(R.advance(s,1000,true,step,limit),1)
    eq(R.advance(s,1000,true,step,limit),0)
    eq(R.advance(s,2000,false,step,limit),0)
    eq(s.hp,28-step)
    R.advance(s,2600,true,step,limit)
    eq(R.advance(s,3599,true,step,limit),0)
    eq(R.advance(s,3600,true,step,limit),1)
    eq(s.hp,28-2*step)
    local shield=R.newLife()
    R.advance(shield,500,true,step,limit)
    R.advance(shield,1200,false,step,limit)
    R.advance(shield,6200,true,step,limit)
    eq(R.advance(shield,7199,true,step,limit),0)
    eq(R.advance(shield,7200,true,step,limit),1)
    local late=R.newLife()
    R.advance(late,0,true,step,4000)
    eq(R.advance(late,5000,true,step,4000),3)
    eq(late.hp,28-3*step) eq(late.nextAt,nil)
    local last=R.newLife()
    R.advance(last,0,true,step,limit)
    eq(R.advance(last,n*1000-1,true,step,limit),n-1)
    eq(last.hp,step)
    eq(R.advance(last,n*1000,true,step,limit),1)
    eq(last.hp,0) eq(R.advance(last,n*1000+5,true,step,limit),0)
end
local function route(xs,want,passes)
    local d,k=R.route(xs)
    eq(d,want) eq(k,passes)
end
route({},20,0)
route({{4,7,"A"}},20,1)
route({{4,7,"A"},{12,15,"B"}},11.9,1)
route({{4,8,"A"},{8.05,12,"B"}},3.9,0)
route({{5,22,"A"}},4.9,0)
route({{7,8,"shell",true}},6.9,0)
route({{3,6,"A"},{5,9,"shell",true}},2.9,0)
route({{4,7,"A"},{6,8,"A"}},20,1)
route({{0.4,22,"prop"}},0,0)
route({{4,7,"A"},{11,13,"A"}},10.9,1)
route({{8,10,"wall"},{8,10,"guard",true}},7.9,0)
route({{2,3,"door"},{5,7,"prop"},{11,12,"wall"}},4.9,1)
route({{-1,2,"bad"}},0,0)
eq(R.dashReady(7999,R.dashCooldown,true),false)
eq(R.dashReady(8000,R.dashCooldown,true),true)
eq(R.dashReady(8001,R.dashCooldown,false),false)
print("PASS "..checks.." portable V7 assertions")
```
