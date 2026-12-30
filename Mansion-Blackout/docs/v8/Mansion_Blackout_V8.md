# Mansion Blackout V8 • Complete Claude Code master brief

Start with prompt B for implementation and release, or select A or C for read-only or local-only mode. The selected original projects remain untouched. Each File heading identifies a virtual path. All 22 instruction documents, 16 numbered stages, 203 acceptance cases, two portable example scripts and editable SVG icon sources are embedded. Separate PNG renders are in the ZIP.

For the standalone edition, read the instruction sections directly. Save embedded Lua and SVG code blocks to their named paths in the separate workspace when needed. Render the ten individual SVGs to same-name PNG files in art/ first, then render Inventory.svg for the sheet. Use an approved SVG renderer such as Inkscape. The first ten images are the inventory assets. The sheet is for review. Do not upload a sheet as an individual item.

The standalone reference examples passed 201 portable assertions. Actual project implementation, Studio testing, source control and publishing must be verified independently.


---

# File • START_HERE.md

# Mansion Blackout V8 • Start here

## Get running

1. Download the complete ZIP and extract it outside Roblox Creation. Open the V8 folder containing this guide in Claude Code. In a terminal opened in that folder run `claude`. Keep the instruction kit separate from the game and never overwrite an existing project CLAUDE.md.
2. If the ZIP fails, use Mansion_Blackout_V8.md alone. Its File headings embed the instruction files, examples and icon vector source. Use sections directly or reconstruct the named files in a separate working directory. The ZIP includes pre-rendered PNGs. If only the master is present, render the embedded SVGs at 512 × 512 before approved import.
3. Give Claude Code access to the latest actual editable game and its local tooling. If it lives outside Roblox Creation under Downloads, supply that path instead. Do not paste credentials. Pick one prompt below. For the full run use B. You do not have to paste each stage separately.
4. PROMPTS.md contains prompts for each stage and for interruptions, testing and repairs. If both editions are present, follow the extracted files once. The master is a mirror, not a second task.

## A • Inspect only

```text
Read the Mansion Blackout V8 kit and inspect my latest actual game in Roblox Creation under Downloads in read-only mode. Trace the mobile and desktop inputs, Gun simulation, wall collisions, B Circle, Scan, phases, roles, admin authorization, cosmetics, paid entitlements and profile writers. Identify which V7 features are actually installed. Report real paths, release workflow and missing dependencies in chat. Do not run, write, sync, save, commit, push or publish. Stop after the inspection.
```

## B • Full implementation and release

```text
Execute Mansion Blackout V8 end to end from this extracted kit or the embedded sections of the master Markdown. Read CLAUDE.md, RULES.md, the ordered stages 00–15, QA, prompts, art and reference examples. Use my latest actual game under Roblox Creation in Downloads as read-only input. Make a complete independent V8 working copy first. Implement all stages in actual Roblox Luau and real place content. First fix two-thumb hold, aim and movement, then enforce the new one-shot-per-second slower Gun with solid cover. Complete the B Circle entry arrow, ten-second timers, accurate arcing Injector, original movement and animations, hideable lobby UI, environment, five detailed skins, independent gemstones and effects, safe trading, and admin challenges in every mode. Migrate existing accounts safely. Integrate the supplied icons, test, repair regressions and record evidence. Continue every unblocked task. Review and commit all relevant V8 changes in the separate copy. Push through the verified Git workflow and publish the complete tested artifact once to the correct existing Roblox experience. Verify official version and a fresh server. Respect stage 15, protect original local projects and report each result or blocker separately.
```

## C • Build and test only

```text
Execute the V8 full prompt B with a local-only scope override. Implement stages 00–14, test, repair and prepare the candidate in an independent V8 copy. Do not commit, push, publish, upload assets externally or modify live data. Report remaining release dependencies and stop after local validation.
```

Full mode authorizes a remote change and a live release with the user's established access. It does not supply Git access, a place file, Studio, asset approval or a phone. This packet contains specifications, original icons and reference rules. It does not prove the actual game is built or live.


---

# File • CLAUDE.md

# Mansion Blackout • V8 implementation contract

## Instructions for Claude Code

Maintain the execution mode selected by the creator in START_HERE.md. If no mode is specified, inspect only. Never alter the original local projects, their Git metadata or original saved place. Keep existing repo conventions and instructions. Check actual project state before choosing tools or names. Earlier design briefs are evidence of intended mechanics, not proof of production code.

### Priorities

1. Reproduce and repair the reported mobile stiffness in the independent copy. Preserve simultaneous joystick, right-thumb aiming and automatic Gun fire. The older three-shot rate is retired. One shot every full second, real travel time, first wall wins. Update active code, bots using the regular Gun, UI strings, test assumptions and balance displays.
2. Implement entry-only tracking, the shorter Scan cooldown, 10-second opening phase and accurate aim/throw. Keep other roles hidden by default. Then integrate responsive movement, original character animations, lobby control and map finish. Verify again on mobile after every change to input, camera or locomotion.
3. Deliver five distinct original Beast looks and five inventory gemstone choices including the default empty effect. Give each qualifying bundle its independent items once. Complete permanent ownership, selection, attribution, inventory icons and migration before allowing trading.
4. Design trades around permanent, independently identifiable item copies. One authoritative commit decision per transaction. Test retries, crashes and concurrent operations on isolated data. Keep existing paid rights and progression intact.
5. Allow authorized admin challenge runs in every available host mode without bypassing normal requirements for real awards. Test cross-mode isolation. Conclude with multiplayer, devices, regression tests and release evidence.

### Implementation discipline

- Locate actual composition roots, current services, modules, mapped content, release target and toolchain. Use a single owner for input, damage, statuses, vision grants, results and persistent mutations. Contract names in the packet are illustrative. Do not build duplicate systems that never run.
- Use working server and client code, original art, physical map changes and real interactions. Every added module must be reachable from the packaged place. Do not ship example tests, debug switches, shop fixtures or mock receipts.
- Work in numerical order with small integrated changes. Keep docs/V8_STATUS.md, docs/V8_MAPPING.md and docs/V8_TEST_RESULTS.md current in the separate copy. Record paths, commands, actual comparisons, evidence and open failures. Resume from observed state using PROMPTS.md.
- Use the supplied reference cases for pure calculations. Exercise production code separately. Avoid inventing Roblox asset IDs, deployment scripts or game IDs. Keep paid user data, permissions and production credentials private.
- Preserve unrelated gameplay. Reconcile missing V7 dependencies minimally. Report unrelated gaps. A brief alone cannot replace a source tree or place. Do independent work when blocked and identify the exact missing input.
- No copying third-party game code, meshes, symbols, icons, soundtracks or animations. The movement direction is fluid, precise and responsive. The inventory direction is simple collectible portraits paired with faceted gems. Use original designs and authorized project assets.
- Treat the release as incomplete until the approved commit, remote head, complete place and official version are individually verified. Publish only in full mode. No production charge or real item transfer is needed for testing.

### Final report

Return independent source path, changed files and content, all accepted defaults, evidence per requirement, pending tools and assets, counts of tests by environment, rejected or failing cases, final Git revision, reviewed branch, remote SHA, CI state, artifact identity, Roblox target and place version, live smoke result and rollback readiness. A human should be able to find each feature in the running game using this report.


---

# File • RULES.md

# V8 • Gameplay and product decisions

## Governing deltas

| System | New rule |
|---|---|
| Regular B Circle | Existing nearby notification and conditional 1.25× speed remain. On entry add a tiny Beast-only directional arrow for 3 seconds to the original entry point. No continuing location feed |
| Scan / Pulse | The ordinary manual Beast locator has a 10-second cooldown from accepted activation. Retain the existing authorized reveal duration and user-triggered behavior |
| Head start | Exactly 10 seconds of hiding, followed by the normal 180-second Hunt. The head start used to last 20 seconds |
| Regular Gun | 1 shot/s everywhere this weapon is used. Slightly slower visible ballistic travel, no penetration of solid walls. Supersedes V7's 3/s in code, UI, QA and challenge robot |
| Beast touch | Hold the free right side for the equipped primary and drag that finger to look. Retain movement, jump and ability buttons. No separate phone Shoot button |
| Extractor | Explicit Aim control and accurate curved preview. Fire the syringe from the accepted launch origin with gravity and keep three valid hits for Mini |
| Lobby | Small accessible Hide UI toggle at top right stays available for restoration |
| Cosmetics | Default skin + regular empty gem, Fire + Fire, Ice + Freeze, Electric + Plasma Matter, Dark Lord + Red Crystal. Independent slots, icons and ownership. No effect for regular gem |
| Trading | Trade non-default skin and gem copies separately in game, subject to player and item eligibility. Protect both default items from any transfer |
| Challenges | Authorized admins can run challenges in any supported mode. Ordinary players, progression and saved results remain isolated |

## Chosen defaults for unanswered design details

| Decision | Starting value and reason |
|---|---|
| Arrow | One fixed map point per true entry. Multiple entrants may have separate arrows. Same entrant replaces their prior arrow on genuine re-entry. Exiting alone does not erase it. Remove on death or role/encounter invalidation. Use existing radius and stable exit margin, otherwise 20 and 21 studs |
| Scan | First charge ready when Hunt begins. Use established reveal duration, fallback 3 seconds if no duration exists. Cooldown starts at acceptance, including a valid empty scan |
| Gun | 85% of measured finite V7 speed. If hitscan or no meaningful prior speed, begin at 120 studs/s. Straight projectile, preserve approved range. Three seconds maximum only if compatible with established range. No bonus penetration from upgrades |
| Mobile | 140 ms contact threshold inherited from V7, camera starts immediately. Preserve per-weapon recovery and passive behavior |
| Aim | One Aim toggle, second Throw action in aim state, same clear cancel path. Suggested flat-target launch speed 80 studs/s, effective gravity 100 studs/s² down, maximum path time 1.4s and horizontal cap 48 studs only if project lacks tuning |
| Dark Lord | Suggested 30 spendable trophies for the first Dark Lord + Red Crystal bundle. No Robux price or new pass. Keep one configuration switch for creator adjustment. Existing owners of other eligible skins receive their matching effect once |
| Duplicate policy | Keep uniquely identified item copies. An acquisition via trade never spawns the partner item. Existing paid license is retained, an individual transferable collectible may move only when allowed. Prevent permanent-license regrant after trading |
| Trading | Two humans in the same server lobby. One open negotiation each, 1–4 items per side, 30s invitation, 90s edit timeout, 3s final review after both lock. No currencies, giveaways or external transfers |
| Admin runs | All host modes, isolated unranked challenge overlays or a reserved same-server session using the chosen host rules. No progress, items or receipt minting from admin runs |
| Movement | Responsive directional acceleration, deceleration, turning, jump and landing feel, no new paid mobility, no universal free wall Dash. Preserve exact prior speed modifiers |

## Prior behavior retained

Keep the actual 3–5 participant maps, fixed actor identity, one main Beast, team roles and end rules. Preserve one Hider Taunt selection, Beast weapon, chosen circle and existing regular ability. Freeze circle has its own behavior. Dead Zone keeps 4/28 max HP per eligible second or 7/28 with Flash Step. No regular B Circle arrow or speed bonus on those alternate circles. Flash Step still has no primary, moves at 1.5× and phases only through allowed partitions. Dash retains one-obstacle cap and legal floor support. Fist stays passive. Scythe dash keeps 2s recovery. Flame keeps its charge, fuel and recharge.

Preserve V6 bomb, Flashbang masks, V5 Angel protection, Mini conversion, allowed reveal windows, original avatars, automatic HUD hiding in Hunt, spectating, functional bot Hiders, human Seeker Practice, wheel, skins, Wild, King's Foot and progression except changes above. The established 10-second opener is distinct from both the Scan cooldown and reveal time. No asset, visual update or admin mode may silently loosen authoritative gameplay.


---

# File • PROMPTS.md

# V8 • Claude Code prompts

Use Prompt B from START_HERE.md for one continuous full run. In a standalone copy use the embedded files. Every prompt inherits the creator's scope. Never expand a review-only or local session into release. The prompts below are optional restarts for individual stages.

## Resume after interruption

```text
Recover the selected V8 mode from the creator's latest instruction. Read the V8 brief, real working copy diff, tracker, test report, any pending trade journal evidence and actual Git and publication receipts. Preserve original local projects. If scope is unclear, inspect only. Find the first unfinished dependency and continue all authorized tasks in order. Do not replay a transaction, issue another reward or publish a second time. Record exact remaining blockers.
```

## 00 • Source and baseline

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/00_AUDIT.md. Locate the real latest Mansion Blackout project. Inventory the current mapping and preserve the originals. In build mode create the separate V8 workspace, capture the two-thumb fault and baseline images, and trace asset, economy and release ownership. Record actual changed paths, tests A01–A08, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 01 • Round authority

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/01_AUTHORITY_AND_CLOCKS.md. Implement the exact 10s opening gate and 180s Hunt with one clock. Verify actor generations, first-frame eligibility, late joins, masks and terminal event order. Record actual changed paths, tests B01–B10, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 02 • Touch controls

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/02_MOBILE_COMBAT.md. Repair simultaneous joystick, free right-side hold-to-attack and same-finger pan first. Use the equipped active primary, keep ability buttons, exclude passive attacks and prove reliable release. Compare five-second mobile walks. Record actual changed paths, tests C01–C18, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 03 • Gun flight

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/03_GUN.md. Replace every active regular Gun rate with one shot per second. Add slower authoritative flight, muzzle obstruction and swept first-contact cover checks. Test bots and widening against thin walls. Record actual changed paths, tests D01–D16, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 04 • Tracking

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/04_TRACKING.md. Implement a frozen world-point arrow per true default B Circle entry for three seconds. Preserve legitimate speed and occupancy. Reduce manual Scan cooldown to 10s and demonstrate grant privacy. Record actual changed paths, tests E01–E20, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 05 • Injector

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/05_EXTRACTOR.md. Deliver the explicit Aim, Throw and Cancel flow. Use a shared gravity arc, obstruction-aware preview and real first impact. Measure errors at multiple distances and check Mini conversion. Record actual changed paths, tests F01–F13, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 06 • Lobby and controls

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/06_LOBBY_UI.md. Create a tiny top-right lobby hide and restore control with a generous mobile hit target. Add Trade navigation, preserve pending confirmations, lobby role controls and correct in-match context. Record actual changed paths, tests G01–G10, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 07 • Movement

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/07_MOVEMENT.md. Build original responsive locomotion and animation sets across rigs, Beast, support, bots and real account avatars. Measure directional response, capped speeds and uninterrupted mobile shooting. Record actual changed paths, tests H01–H13, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 08 • Environment and skins

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/08_ART_DIRECTION.md. Build the mansion and lobby material pass and five distinct Beast looks. Review every stance and camera. Prove cosmetic geometry leaves hitboxes, floor semantics, movement and concealment intact. Record actual changed paths, tests I01–I11, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 09 • Inventory and migration

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/09_COSMETICS.md. Implement independent slots, prior ownership migration, single-issue linked bundles and provenance. Demonstrate old accounts, all 25 combinations, tradable copies, pass rights and no remint after transfer. Record actual changed paths, tests J01–J14, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 10 • Effects and icons

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/10_GEM_EFFECTS.md. Import the ten original icon assets through the approved workflow. Wire each independent gemstone to one confirmed removal with legal viewers. Validate styling, masking, effect counts and cleanup. Record actual changed paths, tests K01–K12, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 11 • Trade UI

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/11_TRADE_INTERFACE.md. Implement the complete two-party lobby trade negotiation with eligibility, canonical offers, revision resets, final review, mobile controls and cancellation. Prove defaults cannot transfer. Record actual changed paths, tests L01–L15, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 12 • Trade durability

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/12_TRADE_SETTLEMENT.md. Implement durable reservations, a single commit decision and recovery on profile load. Run the full crash matrix, prove unique ownership and preserve account rights. No production data experiments. Record actual changed paths, tests M01–M17, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 13 • Admin challenges

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/13_ADMIN_CHALLENGES.md. Integrate authorized challenge launching in every registered mode. Rehearse King and Wild, safe queuing, temporary results, cleanup and normal progression isolation. Record actual changed paths, tests N01–N11, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 14 • Verification

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/14_VERIFICATION.md. Run the whole test matrix against real systems. Record mobile, independent multiplayer, visual, performance and crash-recovery evidence separately. Repair and rerun. Prepare an editable complete candidate. Record actual changed paths, tests O01–O08, repairs, reruns and blockers in the independent copy. Keep deployment for stage 15.
```

## 15 • Release

```text
Continue the approved Mansion Blackout V8 run. Keep original projects read-only. Read CLAUDE.md, RULES.md, current tracker and stages/15_RELEASE.md. Only with authorization for full release, verify workflow, gate, recovery and target. Commit relevant independent V8 changes, push normally, publish exactly once and verify the remote, official version, fresh server and original preservation. Record actual changed paths, tests P01–P07, repairs, reruns and blockers in the independent copy. Report each confirmed release fact separately.
```

## Fix a camera lock or firing through a wall

```text
In the independent V8 copy trace one actual mobile Gun shot from touch ownership and pan through accepted movement, muzzle clearance, time of flight and first impact. Compare a right drag with and without the left thumb held. Reproduce a shot from behind a wall at maximum width. Fix the earliest conflicting input or query. Keep normal speed, one shot per second, no cover penetration and no post-release stream. Rerun groups C and D without deployment.
```

## Fix an arrow that tracks a live Hider

```text
Capture the first inward crossing with the Beast and Hider both moving. Move the Hider around the Beast after entry. Inspect private event contents and all render bindings. Replace current-character lookups with the immutable point and synchronized expiry. Preserve separate legitimate Scan grants. Repeat crossing, death, re-entry, opacity mask and two-client tests. No release.
```

## Fix an inaccurate Injector

```text
In isolated V8, log preview and accepted origin, velocity, time, effective gravity, range, width and first obstruction in the same coordinates. Reproduce a level shot and an elevated target. Repair the first divergent calculation, update the one shared solver and prove static agreement within 0.5 stud. Keep gravity, cover and three-hit Mini logic. Retest without publishing.
```

## Recover an inventory mismatch

```text
Use synthetic copies of the affected state. Inspect item IDs, acquisition history, current writer generations, reservations, terminal decision and settlement receipts. Freeze conflicting operations. Reproduce with a simulated interruption and repair idempotent recovery. Never invent replacement copies, replay pass grants, contact players or manually overwrite a live profile. Prove all counts, equipment and restrictions under both login orders before enabling new trades.
```

## Resume a partially completed release

```text
Within an existing full-release authorization only, compare candidate digest, actual remote head, CI records and official Roblox version history. Resume the first unconfirmed step. If already deployed, verify the live game instead of publishing again. Report exact successes, pending dependencies, fresh-server result and migration recovery readiness.
```


---

# File • stages/00_AUDIT.md

# 00 • Baseline, isolation and reproduction

## Read-only inventory

Locate the latest actual game under the supplied path. Distinguish instructions, source, Studio place and old exports. Verify which map models, animations and code ship from which source. Observe package locks, current build tools, branches, deployment automation and Studio mapping. Use non-mutating Git inspection such as `git --no-optional-locks status --short`. Do not print credential-bearing URLs or load a live sync against the original.

| Trace from actual entry point | Capture | Failing symptom to look for |
|---|---|---|
| Touch → camera → held action → server | All input contexts, legacy Tool hooks, callbacks, release and cancellation | Blocked pan, left movement reset, stuck firing, duplicate inputs |
| Gun / Injector → impact | Origin, aim transforms, query filters, time step, range, widening, HP | Wall penetration, inconsistent shot preview, old rate |
| Lobby → head start → Hunt | Actor lock, bots, gates, status, clock and death hooks | Two overlapping clocks, early shot or late release |
| B Circle and Scan | Enter/leave detection, old cooldown, viewer-specific reveal grants | Arrow becoming a tracking channel |
| Cosmetics and progression | Boolean unlocks, game pass ownership, skin replacement rolls, receipts and saves | Missing backfill or repeated item creation after trading |
| UI and assets | Existing appearance rig, hidden state, HUD layers, current approved art | Unrestorable button, avatar leaks or missing permissions |
| Challenge runtime | Supported modes, permissions, admin preview, encounter IDs, reward flags | Cross-match progress or unauthorized grant |

Mode A returns these findings in chat and stops here.

## Independent working copy

Use a new destination outside the original project and packet. Prefer a full separate clone of the actual verified revision, then reconcile local-only modifications and necessary assets from an explicit manifest. Avoid linked worktrees, hardlinks, absolute paths and symlinks back to original. If only a place exists, duplicate the complete editable place and use a supported workflow on that copy. Never generate a new empty project over the production target. Confirm build outputs, Studio auto-save and sync point to the V8 copy. Keep secrets, user data and unrelated edits out. Verify original manifest again after release.

## First controlled reproduction

Use a human Gun Beast against moving Practice Hiders in a flat hallway with a thin wall and a doorway. Record displacement over five seconds with and without firing, attack and accepted shot times, touch identities, camera yaw, movement modifiers and frame cost. Repeat in opposite touch order. Capture one shot aimed at a target behind the wall and a current Injector throw that misses the indicated mark. Record V7 visuals at a matched lobby camera, three mansion landmarks and all skin inventory views. Use isolated profile fixtures for both earned and paid unlocks. Save the actual observed baseline, including missing capabilities.

Create docs/V8_MAPPING.md, docs/V8_STATUS.md and docs/V8_TEST_RESULTS.md. List actual first-party owners and functions. Do not assume V7 tasks ran merely because a specification exists. Preserve unrelated differences. Identify the minimum compatible dependencies for V8 before moving on.


---

# File • stages/01_AUTHORITY_AND_CLOCKS.md

# 01 • Round clocks and server authority

## Phase changes

Maintain the current roster lock and one encounter ID per actual session. Set authoritative headStartAt only once after map, characters and required controls are ready. Compute huntAt = headStartAt + 10 and endsAt = huntAt + 180 in standard play. Replicate the three timestamps, current phase and revision to participants. Clients show remaining time by synchronized server time with ceiling while positive. Do not add a second wait after displaying ten. The normal Hunt stays action-only after the countdown. Preserve challenge-specific win conditions and timers when explicitly different.

| Time from start | Expected behavior |
|---|---|
| 0 | Hiders released to hide. Main Beast restrained by existing start gate. Clear all stale action tokens |
| 9.999 | No damage, targeting, active Scan, B Circle arrow, Dead Zone exposure, charge preloading or Beast AI pursuit |
| 10.000 | Single Hunt transition. Release gate, initialize circle occupancy and Scan. Require fresh attack input |
| 19.999 | If first Scan was at 10, second still rejected |
| 20.000 | Second accepted if otherwise eligible |
| 190.000 | Standard timeout wins over actions exactly on deadline. Release all active contexts |

Retain the original permissible Hider head-start behavior, including ordinary walking. Do not enable new early offense or trade. When Hunt starts with Hiders already inside a circle, initialize one entry per valid occupant using that instant's position. Bot timing follows the same clock. Late clients reconstruct remaining time. Cancellation during loading returns everyone to the existing safe state.

## Single ordered mutation path

Add a server sequence, actor generation, current role revision, movement and action ownership, deadlines for accepted shot and Scan, and versioned cosmetic selections to the actual current round record. Keep inventory, receipts and trade journal persistent. Never persist entry arrows, action bindings, movement interpolation, masks or temporary admin state.

Accept player intent rather than targets or results. Get real player from the server event callback. Validate data type, bounds, finite vectors, allowed action, serial, generation, encounter, phase, locked loadout, life, cooldown and mode. Reject cheap failures before queries. Deduplicate on bounded per-actor sequence scope. Bots call the same internal resolver. Never yield while committing a state transition. Defer content loading and durable writes to their correct owners. Give each observer only their own valid view and a resync path.

Process events in authoritative chronological order. At equal times preserve V7 precedence for timeout, earlier scheduled devices, existing damage ticks and valid new commands. Add projectile contacts as timed scheduled events with a stable server serial. A blocked impact wins a tie against a player hit. A hit after a latched outcome is ignored. Commit damage batches, conversion and result exactly once. Attribute a kill effect only after the outcome owner records a qualifying removal. On exit invalidate generation-bound callbacks, projectiles and grants. Clear admin reward privileges by construction.


---

# File • stages/02_MOBILE_COMBAT.md

# 02 • Required mobile movement and weapon repair

## Fix the actual obstruction

Trace right-side touch from UserInputService or the existing control controller through UI selection, pan, weapon activation, movement modifiers and camera animation. Inspect full-screen transparent buttons, UIActive state, modal captures, priority actions that sink input, repeated Tool.Activated calls, per-shot AutoRotate or WalkSpeed writes, direct root orientation, forced zoom and synchronous loading. Fix the first conflicting owner. A shot must not force aim mode, lock a thumb, suppress normal speed, restart a blocking animation or take over camera yaw.

Remove the mobile primary Shoot button and its hidden interaction region. Observe the existing pan stream passively. Never build an invisible half-screen button. For default Roblox camera, let it continue to receive pan input. With a custom camera reuse its single existing delta path. Handle actual processed UI and system input, distinguishing custom gameplay pan from menus. Use the current viewport, actual GUI insets and safe areas in one coordinate space. The free right half starts at its midpoint. Exclude Jump, ability controls, chat, thumbstick, inventory, scroll areas, system menus and text focus. Decorative effects and blindness masks are pass-through.

## Gesture contract

1. Eligible living main Beast in active Hunt, active primary equipped and no owning touch. Capture the specific InputObject that began in free right-side gameplay. Keep left movement independent in either start order. Only a new valid press may claim the trigger.
2. Moving the owner immediately rotates the camera. At 140 ms of continuous contact start primary fire even while dragging. Short swipes pan only. Crossing left later does not cancel. A touch beginning on a control or on left never turns into a trigger. Additional fingers do not replace the owner.
3. While held update the current reticle ray after camera movement. Read the center or existing crosshair, never aim at the thumb coordinates. Handle once per frame locally and transmit only bounded action updates required by the active weapon. Do not call a fresh attack loop on every movement event.
4. Stop on that contact's End or Cancel even over UI. Release of another finger cannot stop it. Clear trigger on focus loss, rotation, controller swap, menu, loadout, role change, death, results or respawn. No automatic transfer to already held fingers. Fresh press required. Remove legacy handlers to prevent double submission.
5. A V6 blackout hides the world, while legal movement and weapon input still work. No auto-aim or tracking information. Keep visible ability buttons usable with another finger and suppress accidental trigger when pressing them. New right-side presses still work under blackout.

## Per-weapon mapping

| Equipped weapon | Right-side hold | Release and secondary |
|---|---|---|
| Gun | One shot at eligibility, then one per full second using current aim | Stop new requests immediately. A previously launched bullet continues |
| Scythe | Existing forward dash on eligible hold and each ready 2s interval. Use current direction | No delayed new dash after lift. Preserve the separate approved room-sweep ability button |
| Flamethrower | Hold starts existing 3s charge, then consumes fuel at established rate | Early release cancels charge. Stop flames on lift. Retain existing fuel and 5s full recharge rule |
| Fist | Passive contact continues without a primary press | Free pan only. No manual punch |
| Flash Step | Passive wall passage, 1.5× speed and enhanced environment | Free pan only. No attack, projectile or weapon damage |

Keep existing immediate mouse and gamepad equivalents aligned with weapon timing. A hybrid device may have one active attack stream. No cooldown reset by alternating devices. The active server owner must bound an abandoned continuous input and invalidate it immediately on role loss.

## Proof

Use three matched flat five-second walks on a phone, with and without holding fire. Compare median displacement within 5% with identical buffs and direction. Test turning separately against a matched pan gesture. Capture same-finger aim during sustained shooting, joystick retained on release, third-finger Scan and rapid switches between Gun and passive Flash Step. Profile at 30 and 60 FPS. Include physical phone evidence separately from emulator results. Repeat after stage 07 and on the final build.


---

# File • stages/03_GUN.md

# 03 • One-second regular Gun and solid cover

## Rate and feel

Find the actual Gun controller, server validator, bot and challenge robot fire, configuration, animation length, tooltip and tests. Replace the active V7 three-shot rule everywhere a regular Gun is used. Keep actual legacy documentation historical. One accepted shot sets nextFireAt = acceptedAt + 1.0 seconds on the server. No queued recovery shots, rate recovery by re-equipping, device alternation, remote spam or firing twice after a stall. A ten-second uninterrupted ideal hold from the first shot yields 10 rounds in [0,10). A new trigger before readiness cannot bypass the gate. Match stable input to the synchronized next-ready time and avoid a full extra second of delay on a near-early request.

Measure current bullet speed and range in a known corridor. Use 0.85× existing finite speed. For hitscan start at 120 studs/s. At that fallback 30 studs takes 0.25 s and 60 takes 0.50 s. Preserve verified gameplay range. Derive lifetime from range / speed plus only a cleanup tolerance. Never apply damage at click followed by a slower cosmetic tracer. Use one timestamped authoritative straight flight and synchronize visual trails to confirmed origin, direction and speed.

## Collision algorithm

- Compute screen reticle aim intent at fire time, validate direction and actual equip. Derive muzzle from the server rig and verified barrel attachment. Check obstruction from a trusted body/weapon origin to muzzle. If a barrel reaches through a nearby wall, terminate on the near wall or deny the invalid shot. A third-person camera peeking around a corner never authorizes an impossible muzzle hit.
- Use a bounded swept segment every simulation step from previous position to next, capped at remaining range. Test initial overlap and handle thin walls even at low FPS. The map query includes closed doors, solid props, floors, transparent solid windows and every collision proxy that stops projectiles. Review CanQuery and collision group masks. Explicitly include interior walls even if the Beast can phase through them with another loadout. Exclude harmless particles, local indicators, cosmetic shells and the shooter. No reliance on discrete Touched events.
- For width bonuses use a conservative world sweep with the effective radius and a separate valid-target sweep. Sort by contact distance. World wins ties and ambiguous corners. For enlarged target proxies verify the physical path to a valid body point does not cross cover. A big hitbox cannot let a bullet reach someone wholly behind a wall. No incidental target acquisition beyond the nearest stop. Never use camera ray alone.
- Step moving obstacles and target poses at the equivalent authoritative simulation instant. Substep relative motion when a door or Dash crosses a long frame. A wall destroyed before contact can open a route. A wall present at contact ends that projectile permanently. Never retroactively resume a consumed shot. Verify solid surfaces on all map sizes.
- On first contact consume the projectile once. Revalidate identity, role, life, round and immunity then call the normal damage owner. A shield can stop damage without granting penetration. No duplicate hit on body parts. Stop trail exactly at the confirmed endpoint with a brief original surface spark, no wall damage, no revealing hidden players via missed shots. Clean up on range exhaustion, end and invalid source per existing kill policy.

Deliver a trace of the earliest solid and character distances, shot timestamps, measured speeds, predicted versus actual impacts and zero-through-wall cases. Test an open doorway, glass, near-muzzle clipping, moving door, thin wall, max hitbox plus Skull, multiple targets and a stalling server. Verify a Gun-equipped bot and King's Challenge robot obey the same rate.


---

# File • stages/04_TRACKING.md

# 04 • Regular B Circle entry arrows and Scan

## Capture once

Only the living main Beast with the regular default B Circle receives this feature. Preserve the established radius, same-floor definition, speed and proximity feedback. Include living human and bot Hiders in the same encounter. Exclude eliminated actors, allies, Mini, Angel, spectator, lobby, other floors and other scenes. Use current server-approved centers, not accessories, camera positions or client overlap claims.

Maintain per-pair state with previous valid centers, stable occupancy, entry generation, immutable entry point and expiry. Inside the configured radius is inclusive. Use the baseline exit margin or radius + 1 stud to rearm. Do not spam on small boundary jitter. Ordinary speed bonus remains 1.25× once for any occupants and clears after the final real exit. Existing logic for actual movement status takes precedence over UI expiry. No stacking per Hider.

On a genuine transition emit the normal nearby cue once, capture the Hider's world-space position at the first inward crossing and send a private single event to the Beast. For a fast step solve horizontal relative motion. Let r be previous Hider minus previous Beast, v be the change in that relative offset and R be radius. Find the earliest inward root u in [0,1] of dot(v,v)u² + 2dot(r,v)u + dot(r,r) − R² = 0. Use the interpolated Hider world position h0 + u(h1 − h0). Handle zero displacement, numerical near-zero tolerance, tangency, a crossing by the moving Beast and a fast Dash with both endpoints outside. Tangency without entry does not generate repeated cues. For legitimate discontinuities discard the connecting segment and sample the new valid pose. Do not invent a crossing along a teleport path. Account for floor transition at the crossing.

## Show a small historical cue

Use a short-lived opaque cue key, the fixed position and expiry = firstEntryTime + 3.0. Never attach to the live character. No user name, line to target, movement updates, identity, current distance or Hider follow camera. Store the snapshot privately on server for resync until expiry. Render a thin small arrow on the inside of the ring or a compact screen-edge compass layer. Suggested glyph 14–18 logical pixels on phones, high contrast, no input capture. Derive direction every frame from the *stored point* relative to current Beast position and camera's horizontal basis. For a forward-facing camera, use atan2(dot(flatDirection, right), dot(flatDirection, forward)) with image pointing up at zero. Handle vertical camera and coincident point with last valid yaw or a stationary dot. If the Beast moves or turns the arrow rotates to keep pointing at the same world mark. If the Hider turns around the arrow must not follow.

For distinct entrants use one cue each, up to the roster maximum. Offset overlapping arrows by a few pixels, never overwrite the wrong player's timer. A true re-entry replaces only that entrant's previous cue. Leaving after entry does not erase the 3s historical mark. Death, conversion, invalid source, role change or end clears it. Under blackout hide arrows and continue their absolute timers. A client receiving an event 0.6s late gets 2.4s. Discard expired and stale events. Do not enable arrow on Dead Zone or Freeze. Bot Beast may chase only the fixed point during the allowed window.

## Scan

Update the manual locator to a server-confirmed 10.0s cooldown. First eligible at Hunt start. Keep range and duration of the installed reveal unless missing, then use the configured fallback. Only the permitted outline grant may track the Hider during its short active interval. Empty valid cast consumes cooldown. Invalid early request does not change it. Keep the button ready indication synchronized, accessible under other controls and reset by encounter. Do not change Scream, Alert, bomb warning or Angel timers. Use the existing union of valid grants. A scan during blackout never bypasses it.

Prove a Hider entering east then moving north leaves the arrow east. A Beast moving around the mark rotates the pointer correctly. Check exact expiry, quick exit, re-entry, dual cues, Dash crossing, alternate circles and two independent clients.


---

# File • stages/05_EXTRACTOR.md

# 05 • Beast Cell Injector aim and gravity

## Controls and accuracy

Keep the permanent Beast Cell Extractor role, previous costs, one equipped Taunt, unlimited legal attempts and first individual to land three valid hits claiming the only Mini Beast seat. Replace ambiguous double-tap behavior with a visible Aim action. On first press ready the syringe and show a reticle, curved guide, expected first-contact marker and compact range bar. Provide a distinct Throw action while aiming and Aim again or Cancel to holster. A tap on Aim cannot also throw. Inherit controller focus and keyboard mapping. Preserve independent left movement and camera drag. Mobile controls avoid Jump, joystick and system safe areas. A Hider is never bound to the Beast's right-side trigger.

Use the actual hand or tool launch attachment and a consistent body proxy on all rigs. Derive intended destination by a reticle ray with finite range. Clamp to safe bounds and solve the low feasible trajectory to the chosen surface or free aim plane. Support a slightly elevated initial pitch even at equal heights. For horizontal distance d, positive downward gravity g, speed s and relative height y, compute D = s⁴ − g(gd² + 2ys²). With d > epsilon and D ≥ 0, tan(theta) = (s² − sqrt(D))/(gd). Use a numerically stable equivalent near cancellation. Use current horizontal heading for a near-vertical degeneracy and clamp legal pitch. If unreachable, show an amber broken end cap or range-limit marker and preview the actual bounded fallback launch. Never suggest a guaranteed hit or silently lock onto the Beast through cover.

## Shared simulation

- Use one reviewed configuration and shared pure solver for preview and simulation. Position p(t) = p0 + v0 t + (0,−g,0) t²/2. Use the actual chosen effective gravity consistently. A purely simulated projectile should not also inherit a second engine gravity acceleration. Use current short-to-medium range if present. Defaults in RULES.md apply only when absent.
- Clip at first contact or verified time/range limit. Sample curved segments finely enough that arc departure from a chord stays below the collision tolerance, e.g. g × dt²/8 ≤ 0.05 stud. Use continuous swept segment tests, including the same effective Skull width on the authoritative and preview path. Test near-muzzle and initial overlaps. Use the same permitted wall masks and obstructions as a real throw. The first wall stops the arc before any target.
- Place quiet dots up the rising portion and toward the descending impact. Use an outlined ring at first real contact, a cross for an obstruction and a hollow bracket for range clipping. Show where the current shot will travel. No prediction of future target movement. With a stationary rig and unchanging world require impact marker agreement within 0.5 stud. First-frame streaming uncertainty must never paint a false confirmed hit.
- Recompute preview on pose, aim, obstruction or equipment changes at a bounded refresh rate with pooled local geometry. No per-dot network messages. At release sample the same current direction and source. The server verifies pose, speed, angle, same encounter and cooldown and derives the shot. On disagreement reconcile against the server. Do not accept a claimed hit or damage value.
- Credit one hit on the main Beast only through the existing hit authority. Never award for a protected wall, previous round, another NPC or duplicate segment. Recheck simultaneous third-hit ownership and the final Hider conversion. Clear aim interactions, pending throw, marker and old role action on death, unequip, conversion or end. Whiteout hides guidance without changing the trajectory or eligibility.

Test 8, 20, 35 and near-maximum studs, elevated landing, lower stair, sprinting Beast, low ceiling, moving door, cover, short aim, cancel and rapid input. Record actual launch and impact samples alongside displayed marks. Confirm the arc visibly rises then falls on level shots.


---

# File • stages/06_LOBBY_UI.md

# 06 • Lobby hide toggle and navigation

Build one persistent lobby control in a dedicated ScreenGui sibling of the lobby content it controls. Keep it above the hidden container but out of platform-owned regions. Anchor top-right to the actual safe rectangle with 10–14 px inset and account for reserved Roblox top-bar controls. Derive available space from current device layout. Test notch, orientation, tablet, UI scale and long language settings. Avoid subtracting safe insets twice.

Use a small eye / eye-slash glyph on a 28–32 logical-pixel dark translucent rounded plate with a quiet outline, hover and focus response. Give it at least a 44 × 44 touch target spaced away from nearby controls, with a clear accessible name “Hide interface” or “Show interface”. Use a single Activated path. Mouse, touch and controller must each toggle it once. Keep the visible restore button reachable when all other custom lobby content is hidden.

Maintain explicit state for phase, lobbyHidden, open panel, current transaction state and focus. On hide close ordinary panels and remove them from selectable navigation and hit testing. Preserve data and background timers. Restore the ordinary lobby home view on Show. Never hide core Roblox menus, movement or mandatory platform purchase UI. During an active trade require an explicit cancel or finish before hiding its confirmation. Avoid ambiguous taps confirming an item exchange. Expire invitations normally. A trade invite received while hidden may surface a tiny attention dot on the restore control, without reopening the HUD.

Add a Trade button alongside inventory and shop with a recognizable exchange glyph and text. On small screens move correctly into the existing expandable lobby dock. Preserve Spectate, role selection, mode selection and Add Bot. Avoid stale transparent buttons over gameplay. Admin challenge controls appear only for eligible administrators with server enforcement.

At phase entry hide the lobby toggle and all lobby panels and clear lobby focus, then mount only current role controls, essential context timers and action cues. A hidden lobby must never hide required Hunt actions, Aim, Scan, jump or the new arrow. Keep chosen hidden state during that session when returning to the lobby. Restore eye button after respawn. Avoid persistent profile writes merely for toggling. Verify trade readiness, hidden settings, phase change, menu capture and restoration for ten cycles.


---

# File • stages/07_MOVEMENT.md

# 07 • Responsive movement and original animation set

## Feel targets

Build a responsive arena movement feel using the existing Roblox character controller. Preserve identity of this mansion game and existing role stats. Avoid importing another game's movement scripts, animation assets, camera effects or maps. Give Hiders quick starts, controlled turns and soft landings. Let the Beast feel deliberate through stronger upper-body poses, planted feet and distinct turns without making input laggy. No new free wall jump, sprint multiplier, slide exploit or invulnerability.

Audit Humanoid movement, custom controller, AutoRotate, root constraints, network ownership and camera. Keep the current single movement writer. Measure acceleration, lateral reversal and deceleration before changing. If a correction is needed use frame-rate-independent input smoothing or the existing motor, never double-filter default analog input. Initial tuning targets are 90% requested speed within 0.12s and stopping on flat ground within 0.16s when legal. Preserve analog magnitude, normalize diagonal acceleration and use consistent normal capped speed on every axis. No dash from repeated jump or key switching. Apply reduced but controllable air steering without changing jump height or inventing flight. Keep moving platforms, ramps, stairs and ledges functional.

Use canonical speed inputs from stats plus allowed buffs. Base 16 normal Gun at all trigger states stays 16. Regular B Circle with eligible Hider becomes 20. Flash Step at 16 becomes 24 or 30 with the default active boost. Bomb slowdown, hard freeze and planting lock keep precedence. Preserve Dash trajectory, authorized Wallbreaker, Scythe motion and collision policies. No aim-induced walking slowdown. Never force the camera or change root CFrame every frame for cosmetic animation.

## Animation deliverables

| Actor | Base set | Role overlays |
|---|---|---|
| Personal lobby avatar and Hider | Relaxed breathing, start, forward walk, run, backward walk, left/right strafe, stop, jump, fall, landing, stair blend | Scream, Punch, Injector aim/throw, Dash, planting and flash placement |
| Main Beast and five looks | Guarded idle, strong stride, forward lean at speed, lateral shift, planted turn, landing compression | Gun raise and brief recoil, scythe charge/dash, Fist motion, fuel charge, passive phase ripple |
| Support | Mini shorter quicker stride, Angel idle hover and moving wings | Alert and Protect gestures |
| Bot and challenge robot | Same role-appropriate locomotion including starts and turns | Telegraph attacks through existing rules |

Use supported Animator ownership and replicating tracks according to actual rig. Check both R6 and R15 if enabled. Preserve personal proportions, feet, hands and attachment alignment. Create original authored keyframes or original procedural joint poses with a tested replication approach and bounded fallback. No fake animation IDs. Load once per character generation. Pool tracks, use an appropriate movement priority, upper-body-only action overlays and short crossfades of about 0.10–0.18s. Avoid concurrent default and custom locomotion owners. Scale stride rate to measured ground-relative planar speed, compensate for conveyors, handle near-zero without foot skating. Footfall markers are for approved sounds only. Damage and cooldowns never depend on animations loading.

Support reduced motion, limited camera recoil and stable aiming. No automatic camera bob in precision aim. Compare first-person, third-person, spectator and remote movement on two clients. Keep hidden Hider motions and shadows invisible to the Beast. Stop old tracks and connections on role or rig changes. Collect video for matched left-right turn, walking while holding Gun, stairs at 1.5×, wall exits, short Dash, Flashbang and moving bot routes. Profile at 30 and 60 FPS.


---

# File • stages/08_ART_DIRECTION.md

# 08 • Mansion, lobby and Beast art pass

## Environment

Capture fixed cameras in the lobby, first staircase, long corridor, small hiding room, large hall and each map size. Keep the mansion layout, navigation clearances, secret routes, hit proxies, spawn points, safe areas, support tags and floor IDs. Add an original material library using existing owned textures, Roblox materials and authored details. Preserve functional readability in ordinary, Beast-outline and enhanced Flash Step vision.

| Surface | Construction | Gameplay check |
|---|---|---|
| Lobby | Warm walnut wainscot with separate grain direction for rails, muted plaster, brass edge profiles, slate entrance tile and woven deep teal runner | Door and room labels stand out. Toggle and Trade button retain contrast |
| Corridors | Dark smoked oak boards, subtle panel trim and local worn edges at thresholds. Vary seams and direction by room rather than random per part | No false door outlines, hiding silhouettes or high-frequency shimmer |
| Stairs | Worn tread fronts, brushed metal railing posts and slightly lighter nosing | Clear first step and landing for low-light Beast. No added collision lips |
| Landmarks | Give each wing an original shape and color cue, e.g. arched library shelves, tall window mullions and an amber service stair | Preserve navigation from shadows. Avoid cues that broadcast hidden actors |
| Lighting | Warm local practical lights against cool distant window light, restrained highlights, contact shadows, controlled haze and bloom | Never override the viewer's mask or outline hierarchy. Keep dim phone screens playable |

Use sensible texture density across scaled walls. Check seams at doors and mirrored surfaces. Reserve high-resolution material maps for close hero surfaces. Use reusable materials and modest modular meshes. Disable collision, query, touch and shadow costs for purely decorative additions where appropriate. Never append animated props indiscriminately to the wall group. Compare old and new map classification counts. Verify the Gun cannot pass new solid cover and that V7 Dash still counts each structural obstacle once.

## Five original Beast variants

Use the same gameplay body, attachment names and reach for all. Design for recognition at the far end of a hallway. Begin from an original articulated hood, recessed visor, segmented shoulders and weighted mantle. Add believable material transitions, roughness, edge wear and restrained secondary motion. Readability comes from distinct silhouettes before particle effects.

| Variant | Silhouette and construction | Material and motion |
|---|---|---|
| Regular | Split graphite hood, layered collar, riveted brow, angular jaw guard, staggered straps and small silver clasp | Charcoal canvas, satin dark metal and small pale eyes. Very slight fabric lag. No default kill VFX |
| Fire | Split furnace crest, vented layered shoulders, charred cape hem and inset chest grate | Basalt plates, weathered bronze, thin orange cracks. Slow ember lift with sparse soft highlights |
| Ice | Tall asymmetric shards, beveled cheek facets, split frozen collar and angular back ridge | Frosted ceramic, pale cyan edge planes, dark blue underlayer. Faint cold vapor, no gameplay freeze |
| Electric | Swept conductive fins, coil-shaped shoulder fixtures, violet insulated panels and narrow lightning visor | Blue-black machined plates, violet filaments and small safe pulses. Avoid flickering strobes |
| Dark Lord | Three-point black iron crown integrated into the hood, tall flared collar, deep garnet lining and crystal chest clasp | Brushed obsidian edges, crimson stone faces, subdued red rim and trailing mantle. No extra reach or silhouette collision |

Fit wrists and attachments during every weapon stance. Keep masks clear of first-person camera. Verify normal maps and transparency at low quality. Ensure added elements are lightweight, massless, welded or appropriately rigged, non-damaging and never separate hit targets. A matching render can be used for inventory preview. Keep icons in the kit as the original flat collectible marks. Before declaring completion show all five looks front, three-quarter, in motion, in a cramped doorway and on low graphics. Restore each human's original avatar after the round.


---

# File • stages/09_COSMETICS.md

# 09 • Independent skin and gemstone inventory

## One catalog and permanent defaults

| Skin | Companion gem | Effect ID | Acquisition |
|---|---|---|---|
| Regular | Regular / None | None | Both permanently available, bound to account, never transferable |
| Fire | Fire | Fire | Existing Fire grant path |
| Ice | Freeze | Freeze | Existing Ice drop or approved purchase |
| Electric | Plasma Matter | PlasmaMatter | Existing Electric drop or approved purchase |
| Dark Lord | Red Crystal | RedCrystal | Suggested first bundle at 30 trophies, configurable |

Canonicalize legacy IDs at a versioned migration boundary. Keep display labels separate from IDs. Never infer the equipped gem from the skin at kill time. Every combination of five looks and five gem choices must work, including any look plus None and Regular plus a colored effect.

## Data and migration

Extend the actual profile owner. Conceptual fields include schemaVersion, inventory copies keyed by unique ID, skinSlot, gemSlot, grant history, consumed acquisition IDs, trade reservations, pending operations and revision. An item records copy ID, category, catalog key, current owner, acquisition origin, restriction flags, mint receipt and location in the transfer lifecycle. Preserve stable item identities through trades. Use server-generated IDs once per operation outside retryable datastore transforms. Keep permanent account rights, historical grants and current inventory separate.

1. Build synthetic fixtures for new accounts, legacy single flags, all four old skins, first-time drop, receipt retry, mixed paid and earned origins, unknown old fields, absent selections and partially migrated records. Never write a failed load as a blank account.
2. Ensure default skin and empty gem are always available outside tradeable stacks. Preserve previous equipped skin. If no legacy effect choice exists choose its matching gem once if valid or default None. Do not overwrite any valid new choice on subsequent loads.
3. For each distinct qualifying skin already owned before V8, grant a skin copy and matching gemstone once using a stable migration key per account and canonical pair. If already represented, add only missing entries. Converge paid and earned legacy flags for one existing skin into one pair unless real separate copies are proven. Preserve the most restrictive known origin if provenance is uncertain. Test rejoin and interrupted saves.
4. New direct first grants from the existing shop, legitimate drops or a verified platform receipt award the pair in one serialized mutation. Do not take a second price for the gemstone. Handle the Dark Lord first purchase with one 30-trophy debit and both copies atomically. Check prior receipt, account lock, funds, category and purchase history before committing. Retain the existing Ice and Electric probabilities and existing policy on duplicates.
5. Keep grant history even after a trade. Trade receipt of a skin gives only the listed skin. A gifted or traded gem never unlocks a skin. Re-checking a permanent pass cannot duplicate a previously moved collectible. Platform passes themselves never transfer. If old perpetual access requires an equipped entitlement, preserve that account-bound right separately and mark the nontransferable license clearly. Never mint free market copies on each login. Disable transfers of items whose safe policy or provenance remains unresolved.
6. Use the existing session-locked writer. No external calls, effect emission or fresh random draws inside a retryable update. Reject stale save overwrites. Add migration verification, bounded completed receipt compaction with durable replay protection and older-server compatibility before enabling trade.

## Equip and presentation

Add two independent tabs or columns named Beast Skins and Gemstones. Each compact square tile shows a supplied original icon, item name, selection check, count where relevant and a distinct bound or reserved mark. Never hide a trade restriction behind color. Provide focus and readable mobile labels. Equipped preview combines the selected Beast and a separate effect demonstration. Equip Fire, then Plasma Matter, then switch skin to Ice. Plasma Matter remains equipped. Setting gem to None immediately clears only the preview effect. Apply authoritative wardrobe for the next locked round. No mid-Hunt swaps.

Trade the equipped last copy and the affected slot falls back to Regular or None before next use. If another copy remains, preserve a valid selection by deterministic copy order. Do not let a stale equip callback reclaim a moved item. Preview in private UI only. No profile mutation until user confirms a real choice. Keep only one preview rig active and clean up on panel close.


---

# File • stages/10_GEM_EFFECTS.md

# 10 • Gemstone effects and inventory icons

## Trigger contract

Use only a server-confirmed, deduplicated Beast elimination after shield rejection, role checks and gameplay settlement are resolved. Attribute the effective gem snapshot from roster lock to the elimination record. Use match ID, victim identity and life generation plus elimination serial as the event key. Fire once for each distinct actual removal. A physical Humanoid death callback, weapon contact, animation marker or damage tick is never sufficient on its own.

Eligible sources include ordinary Gun, Fist, Scythe dash or room sweep, Flame and lethal Dead Zone. A simultaneous sweep creates one event per legitimate victim. Exclude hit attempts, protected targets, nonlethal ticks, Angel conversions that remain active support, Injector conversion, Self-Destruct suicide or collateral, disconnects, resets, timeout, scripted tests and lobby deaths. None generates zero effect. A matching gem is optional regardless of the skin. Retain current award rules without additional kill credit.

Use server-filtered recipients. Where a world marker would disclose a hidden position, show the Beast a short non-positional confirmation or approved local vignette and show the local effect only to eligible observers. Do not reveal other Hiders, trails or a victim's prior hidden position through wall outlines. Suppress effects under visual masks. No delayed replays after a blackout. For admin test runs allow cosmetic preview without durable reward events.

## Short original effects

| Gem | Timing and shape | Cleanup |
|---|---|---|
| Regular | No added particles, sound, decal or animation | Keep normal established removal |
| Fire | 0–0.12s tiny ember seal. 0.12–0.55s tapered orange tongues curl upward in a loose spiral. Arc of ash scatters softly | Extinguish by 0.9s |
| Freeze | 0–0.18s pale frost star expands at the ground. Blue faceted shards rise and fracture into a restrained cold mist | Dissolve by 1.0s |
| Plasma Matter | Violet core gathers two tilted orbital bands, contracting to a bright pinpoint with fine branching filaments | Soft single pulse. Clear by 0.8s |
| Red Crystal | Three dark ruby facets rise around a taller cut crystal, fold inward to a crown outline and separate into red glints | Fade by 1.1s |

Use original non-graphic visuals and project-owned sound cues if available. No full-screen flicker, physics, collision, actual freezing, burning, health, impulse, terrain changes or extra ability. Pool templates. Start with a cap of four simultaneous full effects and a lower particle count under mobile quality settings. Reduced effects mode keeps one readable glyph and a fade. Tear down on round change even if the victim model despawns first. A failed asset load cannot delay elimination.

## Icon integration

art/ contains source SVG and transparent PNG pairs. Map Skin_Default, Skin_Fire, Skin_Ice, Skin_Electric and Skin_DarkLord to the skin catalog. Map Gem_None, Gem_Fire, Gem_Freeze, Gem_PlasmaMatter and Gem_RedCrystal to the gem catalog. The empty gem uses a diagonal slash. Use the PNGs through the actual project's approved asset pipeline, record returned authorized image IDs in its asset manifest and verify experience permissions. Do not enter invented IDs. Keep a readable text or local viewport fallback while assets await approval. Original SVG paths allow later art revisions. Maintain centered containment with 8% breathing room and consistent high contrast. Status, category names, price and quantity are UI labels outside the icon bitmap.

Create an automated preview grid of all 25 combinations plus selected, disabled, pending and occupied trade tiles. Check 48, 72 and 128 pixel renderings on phone and PC. Confirm icon-to-item mapping and spelling, especially Electric versus Plasma Matter and Ice versus Freeze.


---

# File • stages/11_TRADE_INTERFACE.md

# 11 • Trading, consent and eligibility

## What can move

A trade exchanges individual non-default Beast skin copies and independent gemstone copies between two eligible human players in the same server lobby. Offer one to four copies per side. Allow skin for gem, mixed sets, duplicates with distinct IDs and any valid non-default type. Both must contribute at least one valid item. Block Regular skin and Regular/None gem absolutely, including alias IDs. No account rights, game passes, currency, Robux, abilities, stats, preview items, purchase receipts, borrowed items or outside consideration. Never solicit contact details or real-world exchanges.

Before enabling, verify current Roblox policy and official platform APIs for the experience, account and item origins. For each participant use server-side PolicyService:GetPolicyInfoForPlayerAsync and review applicable fields including IsPaidItemTradingAllowed for any applicable paid-derived item. Check restrictions inherited by included companion gems. Respect platform, experience, parental and jurisdiction restrictions and any stronger project restrictions. Do not equate a game pass license with a transferable inventory copy. Unknown paid provenance stays restricted. A failed eligibility fetch must never become unrestricted access. Revalidate at commit. Preserve genuinely eligible earned items where permitted. No client eligibility flag. Display a neutral reason without exposing personal policy data.

## Interaction flow

1. Lobby Trade button opens a roster of eligible humans. Display unique username with display name and avatar thumbnail to disambiguate. Honor block, privacy, trade opt-out and active invitations. Exclude self, bots, loading profiles, round-locked actors, active admin challenges and unresolved transactions. Add per-sender and per-recipient invitation rate limits. Cancel or decline cleanly.
2. Send an invitation with exact sender identity and an expiry, initially 30s. No trade before explicit acceptance. One active session per participant. On acceptance create a new server ID, two stable participants, editing revision and a visible 90s inactivity expiry.
3. Show symmetric columns You give and You receive. Each tile shows category, actual icon, complete name and amount. Selecting a duplicate references one immutable copy ID. Summarize the exact effect and that the partner item is separate. Explain loss of an equipped last copy. Never imply prices or calculated value parity.
4. Each offer edit submits expected revision and item copy ID. Validate sender's side, current ownership, available status, limits and trade eligibility. Publish the canonical revised view to both. Any actual edit invalidates both readiness states, both final confirmations and any current review time. Discard stale UI replies.
5. Each player independently locks the shown revision. With both locked, freeze proposals and start a three-second server review timer. Show the final counterpart, both lists and all copy counts. A player can unlock to edit, resetting both confirmations. Disable accidental Enter, double-click confirmation and touches leaking through a hidden panel. Confirmation must be a fresh action after review.
6. Require both explicit final approvals for the exact same revision. Even after one approval the other can cancel before the durable decision. A declined or stale session cannot be revived. During processing disable edits, hide and duplicate submit. Only show success after receiving a durable outcome from stage 12.
7. After success display a receipt with counterpart, exact items exchanged, transaction ID and equipped fallback. Reconcile both inventories from authoritative data. On retry/reconnect show pending or the same final result. Do not claim an item was returned before a reservation is durably released.

## Edge conditions

If either party enters matchmaking or leaves before the commit decision, invalidate the lobby session and abort under the transaction rules. A disconnect after the durable commit triggers completion and reconciliation. If match assignment races with confirmation, the same server owner decides which action acquired the actor first. Never start a Hunt with ambiguous equipment. On mobile use vertically stacked offer summaries with persistent labels, readable item counts and separate Cancel and Confirm targets. No modal hidden behind Hide UI. No unverified text rendering or trade messages beyond the predefined UI.


---

# File • stages/12_TRADE_SETTLEMENT.md

# 12 • Durable settlement and recovery

## Ownership invariant

Every non-default collectible has one stable copy ID and one authoritative owner or explicitly reserved transfer state. Every pending transaction has exactly two participants and immutable lists of incoming and outgoing copy IDs with original provenance. Neither user may equip, trade, sell or re-grant a reserved item. Rechecking a platform license is never an inventory mint trigger. Total transferable copies per item before and after a successful trade must match, excluding separately recorded legitimate grants.

Use the project's current durable transaction facility if it genuinely provides the required guarantees. Roblox DataStore UpdateAsync on two separate user keys is not a cross-profile atomic transaction. Two independent saves, a client ACK, a MemoryStore lock alone or two sequential remove-and-add calls are insufficient. Use a durable transaction journal with fenced profile writes as described here or a proven equivalent. Never race the project's profile-session system with a second writer. If the existing store cannot persist and reconcile reservations safely, keep production trading disabled until the adapter and failure tests pass. Finish UI and isolated tests.

## Durable protocol

1. **Preflight**. Require both approvals for exact offerVersion, mutually distinct user IDs and a still-live lobby session. Revalidate policy, current server-issued inventory revisions, real ownership, no grants pending, approved item origin and capacity after exchange. Acquire participant action gates in ascending user ID order. Prevent profile release, round lock or another mutation racing preparation. Recheck cancellation after each yield. Keep the gates per actor, never a server-wide economy freeze.
2. **Create**. Generate tradeId once on the server. Persist immutable manifest with revision, participants, item copies and metadata, expected writer generations, creation time, bounded preparation lease and PREPARING state. Compare existing journal on retry. Conflict means quarantine and investigate, never reuse an ID for a changed proposal.
3. **Reserve**. In deterministic participant order persist each profile's pendingTradeId, outgoing unavailable copies, expected state and reservation fence. Commit each reservation through its active session owner with a durable acknowledgement before continuing. Re-read current record on retries. Do not delete or duplicate copies. Reject pending operations from another transaction or a superseded writer. Save matching preparation acknowledgements to the journal. An ordinary session autosave must never overwrite a reservation.
4. **Decide**. After both durable reservations, current policy checks and final confirmation validation, one conditional update on the journal makes the single irreversible decision PREPARING → COMMITTED or PREPARING → ABORTED. The commit requires matching current reservation evidence, valid session fence and lease. Cancellation or expiry before decision competes through that same conditional update. Read back ambiguous writes. A final decision cannot change. No inventory is usable by either side during uncertainty.
5. **Apply committed**. For each participant atomically remove the listed reserved outgoing IDs, grant the other list with unchanged IDs and restrictions, record the processed receipt and reconcile equipped fallback. Keep incoming and affected items unavailable until both participant applies are durably acknowledged. Retry returns the same result. If the second apply fails, finish it later. Never compensate by returning the outgoing item after commit. Mark completion only after both receipts, then release both local gates and safely clear pending flags with receipt evidence. Stale saves cannot bring prior copies back.
6. **Apply aborted**. Confirm the durable ABORTED decision before clearing the matching reservations. An unreserved side requires no inventory mutation. Never add outgoing copies back as new IDs. Guard against a delayed stale preparation by checking reservation fence, current pending ID and final journal state before exposing any actor. Mark abort settled once cleanup is confirmed.
7. **Reconcile**. On profile load, server handoff, queued retry, server shutdown recovery or a timed-out write, inspect pending records before enabling affected equipment or trading. Query the durable decision with current version semantics. If PREPARING and lease expired, request a fenced abort through the journal. COMMITTED completes via idempotent replay. ABORTED releases only matching holds. Unknown or inconsistent state stays unavailable with a retry message and a diagnostic ID. Never guess ownership from the client. Preserve terminal receipts or compact only with safe per-copy provenance and a durable replay barrier.

## Implementation boundaries

Run no external calls, side effects, randomization or messaging inside a retryable update callback. Keep transactions and manifests bounded to small offers. Retry transient failures with backoff and budget awareness. Avoid periodic global datastore scans. Use durable participant references and project-supported repair queues. Keep human-readable logs limited to internal IDs, versions, status and nonsecret reason. Provide an operational reconciliation path. Disable new trades independently of recovery. Old servers incapable of respecting pending records must drain or be isolated before opening the feature.

## Required crash experiment

Force a failure after journal creation, reservation A, reservation B, durable commit, apply A, apply B, completion and final acknowledgement. Restart the fixture with two different load orders. Include disconnect, stale duplicate, throttling, expired lease, competing equip, revoked policy and stale session save. Assert no usable duplicates, no missing items, one final decision, original provenance, same receipts on replay and correct last-copy fallback. Recovery must work with either user offline. Use test stores only.


---

# File • stages/13_ADMIN_CHALLENGES.md

# 13 • Admin challenge runner across modes

## Permission and entry

Use the established trusted server allowlist or verified creator/group role check. Recheck current permission for open, select, launch, restart, stop and result access. Validate actual user ID and actual encounter relationship. A client button, typed password, admin-room entry, preview inventory, replicated attribute or chat string cannot authorize an admin run. Do not expose a public grant-all action. On a permission lookup failure deny that command and log a private reason. No secrets in the user interface.

Give eligible administrators a compact Challenges panel. Populate available challenges and host modes from actual registries. Include Standard, Practice, human Seeker, bot variants, current dedicated challenge environments, test modes and future supported entries. Screen shows challenge, chosen mode, role, participants or bot fill, map, restarts, progression state and availability. Include Start, Restart and End with confirmation for stopping an active admin run. Show private status in a small admin-only strip outside core play where appropriate.

## Launch anywhere without hijacking others

- A permitted admin can initiate a run from lobby, active round, intermission, spectator, Practice, other host modes and challenge sessions. Keep challenge selection independent from host selection. If the initiating admin is an active competitor, reserve a new encounter for their next safe transition or move them using existing explicit leave rules. Never silently remove an active player, end an unrelated round or leak challenge roles into it.
- Use the selected host's map, match settings and eligible actor policy. Where the challenge imposes a specific roster, create a scoped sub-encounter inside that selected context. If capacity is unavailable keep the request queued visibly with a cancel action and launch when free. Do not count an accepted request as a completed launch. Invite other humans only with explicit opt-in. Restrict test bots and forced roles to the isolated encounter.
- King's Challenge always supports the human Punch-only Hider against a functional Gun robot. Use one accepted Gun shot per second and the new cover rules. Retain ten valid contacts and safe return. A different host mode does not turn this into a live public duel with arbitrary equipment.
- Call of the Wild uses an isolated simulated attempt with three consecutive eligible challenge wins, failure and reset. Keep temporary receipts separate from any live streak. Test optional prior challenge state before and after returning. Run every actual additional registered challenge with its own validation and finish logic.

## Scope and cleanup

Set an immutable adminRunId, unranked flag and reward policy at creation. Require encounter identity on all results and character ownership. Skip durable trophy, win, skin roll, challenge unlock, leaderboards, item grants, trade and pass changes. Show the real success or failure and what would have happened in normal play in a clearly labelled test summary. The regular challenge path must still award its normal legitimate unlock. If an admin wants real progression they may also enter an ordinary eligible run using the normal rules.

Stop/restart releases maps, temporary tools, AI loops, target grants, timers, role locks and profile references. Clean up on disconnect, permission loss and shutdown. Restore the appropriate prior lobby or spectate state. Do not revive an eliminated participant in a still-running normal match. Log initiating admin ID, challenge, host mode, session ID, start/end, outcome and stop reason. Record one verified matrix row per challenge × available mode including failures, bot behavior and normal match continuity.


---

# File • stages/14_VERIFICATION.md

# 14 • Verification, playtest and release candidate

## Run independent checks

From reference/ use `texlua V8Rules.spec.luau` or compatible Lua 5.3+ for the portable examples. The terminal harness uses dofile, which must be replaced with a local ModuleScript require in Studio tests. These examples check time and decision logic with supplied inputs. No engine, DataStore, authorization or live physics occurs in them. Port assertions to the real integrated controllers and verify the actual mapped modules. Execute configured project builds, lint, type checks and tests. No waiting in unit tests. Inject clocks, fixed fixtures and deterministic receipt sequences.

## Session matrix

| Fixture | Procedure | Required evidence |
|---|---|---|
| Physical phone | Three flat five-second walks with and without trigger. Turn, jump and aim. Switch weapons and background the app | Matched median displacement within 5%, direction tracking, interruption safety. Document FPS and input |
| Geometry lab | Thin wall, glass, window opening, close corner, moving door, lower floor, landing, moving avatar and a bot | First-hit distances, no penetration, Injector preview accuracy, Shot IDs and times |
| Two independent clients | Enter east, move north, then reveal with Scan. Repeat under blackout and after another entry | No tracking through stale arrow. Exact expiry at 3s and cooldown at 10s. Independent viewer captures |
| Three to five players | Real head start and full Hunt, concurrent entrants and trades around roster lock | Exact clock and single outcome, no trade inside a round |
| Art gallery | Five rigs, original avatars, 25 look/effect combinations, old and new surface captures | Original assets approved and mapped. Reduced FX, no body-proxy changes |
| Trade lab | Isolated accounts and storage, paid and earned provenance, each journal failure and separate reconnect orders | Manifest, states, item totals, no duplication and repeat idempotence. Never use live player items |
| Admin lab | Cross-product of registered challenges and modes. Launch during normal play and quit midway | Scope isolation and unchanged durable balances. Ordinary challenge still rewards |
| Endurance | At least ten consecutive rounds plus one full real-time 10+180s cycle when survivors remain | Connection, instance, animation and pool counts, server timing and release of statuses |

For each qa/ACCEPTANCE.md ID, record expected and observed values, exact build, device, map, rig and result. Keep earlier failures. Include one minimal reproducible trace and rerun for every bug. A simulation is not physical phone evidence. Compare mobile frame cost, camera, device heat when feasible, server impact work and replication traffic against baseline. Measure all three maps. Exercise V7 phasing, Dash, Dead Zone, prior masks, challenge bonus and Fire, Ice and Electric ownership after trade.

## Release gate

Block production for unresolved profile loss, missing entitlement, duplicate or disappearing items, false success, unauthorized admin controls, hidden player location leak, active camera lock, shots crossing solid walls, missing release assets or missing critical device and multiplayer coverage. If trading is unsafe keep the production entry disabled and report V8 incomplete. Avoid a partial public release presented as the requested full update. In local-only mode stop after the tested editable candidate and report. Continue every independent repair and verification within scope.


---

# File • stages/15_RELEASE.md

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


---

# File • STATUS.md

# V8 • Execution tracker

Copy to docs/V8_STATUS.md in the independent workspace. States are NOT RUN, ACTIVE, PASS, FAIL, BLOCKED or OUT OF SCOPE. All stages start unverified. See qa/ACCEPTANCE.md. Keep separate lines per test environment in the evidence report.

| Stage | Objective | Checks | State | Files, evidence or blocker |
|---|---|---|---|---|
| 00 | Source and baseline | A01–A08 | NOT RUN | — |
| 01 | Round authority | B01–B10 | NOT RUN | — |
| 02 | Touch controls | C01–C18 | NOT RUN | — |
| 03 | Gun flight | D01–D16 | NOT RUN | — |
| 04 | Tracking | E01–E20 | NOT RUN | — |
| 05 | Injector | F01–F13 | NOT RUN | — |
| 06 | Lobby and controls | G01–G10 | NOT RUN | — |
| 07 | Movement | H01–H13 | NOT RUN | — |
| 08 | Environment and skins | I01–I11 | NOT RUN | — |
| 09 | Inventory and migration | J01–J14 | NOT RUN | — |
| 10 | Effects and icons | K01–K12 | NOT RUN | — |
| 11 | Trade UI | L01–L15 | NOT RUN | — |
| 12 | Trade durability | M01–M17 | NOT RUN | — |
| 13 | Admin challenges | N01–N11 | NOT RUN | — |
| 14 | Verification | O01–O08 | NOT RUN | — |
| 15 | Release | P01–P07 | NOT RUN | — |

## Implementation and evidence

- Selected mode, independent path, protected source inventory, baseline SHA and actual place mapping
- Installed tool versions, original observed faults and screenshots from isolated copy
- Decisions that differ from RULES.md, evidence and reason
- Last completed stage, current highest risk and next concrete task

| Case | Build, device and actors | Fixture and action | Expected | Actual | Status | Evidence, repair and rerun |
|---|---|---|---|---|---|---|
| A01 | — | Compare original manifest | No changes | — | NOT RUN | — |

## Release record

- [ ] Real asset permissions and complete place artifact verified. Attach digest.
- [ ] All 203 checks assessed separately from reference examples.
- [ ] Mobile, remote viewpoints, migration, policy, trade failure and admin matrices recorded.
- [ ] Existing account entitlements and old-server rollout protection proved.
- [ ] Commit, remote and review or CI state recorded separately.
- [ ] Universe, creator, start place, previous version, new version and timestamp observed.
- [ ] New-server smoke test and rollback path recorded.
- [ ] Original local projects unchanged.


---

# File • qa/ACCEPTANCE.md

# V8 • 203 verification cases

Start with every row pending. Record actual revision, environment, prerequisites, expected and observed results, evidence and remediation per case. Repeat multi-device and multi-mode rows separately. A portable test is not a Studio or device result. Use isolated test profiles for economy and recovery. Publication checks apply only to full release mode.

## 00 AUDIT

- [ ] A01 — Original local projects and Git metadata match their baseline manifest.
- [ ] A02 — Actual source and Studio mapping include all mansion variants and lobby.
- [ ] A03 — Record current production feature gaps separately from design briefs.
- [ ] A04 — Capture movement, fire cadence and camera trace before repair in independent copy.
- [ ] A05 — Capture original Gun wall and Injector preview behavior on known fixture.
- [ ] A06 — Record approved assets and legacy entitlement sources without secrets.
- [ ] A07 — Check staging versus production targets and deployment triggers.
- [ ] A08 — Confirm no runtime references back to the original source.

## 01 AUTHORITY AND CLOCKS

- [ ] B01 — At time zero release Hiders only.
- [ ] B02 — At 9.999s block Beast movement, firing, charging, Scan and damage.
- [ ] B03 — At 10s begin Hunt exactly once and initialize existing occupants.
- [ ] B04 — At 190s timeout takes precedence over an equal-time hit.
- [ ] B05 — At 189.999s a valid terminal hit can win before timeout.
- [ ] B06 — Late join and spectator see correct remaining time.
- [ ] B07 — Bot Beast and human gates use identical authoritative clock.
- [ ] B08 — Cancel during countdown. No late release in another match.
- [ ] B09 — Old role, token, actor generation or action serial cannot change the match.
- [ ] B10 — Two simultaneous encounters maintain separate timers, cues and results.

## 02 MOBILE COMBAT

- [ ] C01 — Camera-only swipe under threshold emits no primary.
- [ ] C02 — Left-first joystick and right hold sustain movement, aim and automatic fire.
- [ ] C03 — Right-first contact followed by joystick gives identical control.
- [ ] C04 — Drag across midpoint while firing. Same finger retains pan and attack.
- [ ] C05 — Start on left and drag right. No accidental trigger.
- [ ] C06 — Jump, Scan, class buttons and chat cannot start an attack.
- [ ] C07 — Lift joystick first. Firing continues. Lift trigger first. Walking continues.
- [ ] C08 — Extra right finger cannot duplicate or inherit firing.
- [ ] C09 — Lift over UI, cancel, rotate, background and resume. No stuck action.
- [ ] C10 — Start and continue right hold while blind. No visual targeting aid.
- [ ] C11 — Three five-second trial pairs produce under 5% movement difference.
- [ ] C12 — Matched yaw has no blocking or doubled pan.
- [ ] C13 — Scythe right hold observes 2s charge-independent recovery. Separate sweep works.
- [ ] C14 — Flame needs 3s, releases immediately and respects recharge.
- [ ] C15 — Fist remains passive. Flash Step remains attack-free.
- [ ] C16 — Gun to passive to Gun requires a fresh touch.
- [ ] C17 — Desktop and controller remain functional with one trigger stream.
- [ ] C18 — Physical phone, small screen and tablet results separate from emulator.

## 03 GUN

- [ ] D01 — Ideal held Gun yields ten shots within ten seconds from first fire.
- [ ] D02 — Reject re-press at 999ms. Allow at 1000ms.
- [ ] D03 — Device switching or repeated requests do not reset cadence.
- [ ] D04 — No catch-up volley after a frame stall.
- [ ] D05 — Regular bot and King's robot obey identical Gun timing.
- [ ] D06 — Measure configured bullet speed and impact time at two known distances.
- [ ] D07 — No early hitscan damage while tracer travels.
- [ ] D08 — A thin wall stops shots at low FPS.
- [ ] D09 — Closed glass and solid props block. An open doorway allows a clear shot.
- [ ] D10 — Camera peeking around cover cannot shoot through a wall at the muzzle.
- [ ] D11 — Clip the muzzle through a wall. Bullet stops on the near side.
- [ ] D12 — Door closes before impact and blocks. Door opens before contact and allows flight.
- [ ] D13 — Wall tied with victim wins. Nearest eligible unblocked victim hit once.
- [ ] D14 — Max Hitbox and Skull cannot penetrate cover near an edge.
- [ ] D15 — A shield blocks the hit without a second victim or payout.
- [ ] D16 — End round mid-flight. No hit or callback in next encounter.

## 04 TRACKING

- [ ] E01 — Regular circle entry triggers the nearby alert and 1.25× boost once.
- [ ] E02 — Arrow points east on east entry even if Hider runs north.
- [ ] E03 — Beast turns and moves. Direction remains relative to fixed mark.
- [ ] E04 — At 2.999s visible. At 3s gone.
- [ ] E05 — A brief exit retains only the original historical arrow.
- [ ] E06 — A new genuine entry replaces just that Hider's cue.
- [ ] E07 — Two entrants have independent private directions and expiry.
- [ ] E08 — Boundary jitter does not spam alerts or stack speed.
- [ ] E09 — Last exit clears boost. Remaining occupant keeps boost.
- [ ] E10 — Dash across full circle in one step yields correct interpolated entry.
- [ ] E11 — Moving Beast crosses a stationary Hider. Correct fixed point captured.
- [ ] E12 — Different floors and unrelated encounters do not trigger.
- [ ] E13 — Death or conversion removes affected cue and occupancy.
- [ ] E14 — Dead Zone and Freeze never receive regular B arrow.
- [ ] E15 — Blackout hides cue. Expired arrows stay gone.
- [ ] E16 — Main Beast cannot see a new model, name or live trail from cue alone.
- [ ] E17 — Valid Scan consumed at time zero. Reject at 9.999 and accept at 10.
- [ ] E18 — Empty valid Scan consumes cooldown. Invalid command does not.
- [ ] E19 — Concurrent outline grants expire independently. No extra reveal after mask.
- [ ] E20 — Bot chases only authorized fixed entry or active reveal.

## 05 EXTRACTOR

- [ ] F01 — Aim opens guide without shooting. Throw commits exactly once.
- [ ] F02 — Cancel restores movement and removes guide.
- [ ] F03 — Left stick, camera and Jump work throughout aim.
- [ ] F04 — Level aim visibly rises then falls.
- [ ] F05 — Static shots at 8, 20, 35 and maximum range agree within 0.5 stud.
- [ ] F06 — Stair and lower-floor target agree with preview.
- [ ] F07 — Low ceiling or nearer wall clips the trajectory.
- [ ] F08 — Rotating or moving updates origin and destination.
- [ ] F09 — Out-of-range and near-vertical aim stay finite with honest markers.
- [ ] F10 — Max Skull width and wall block agree on preview and server.
- [ ] F11 — Unlimited throws remain bounded by legitimate action timing.
- [ ] F12 — Third valid hit converts once even with simultaneous contenders.
- [ ] F13 — Mask, conversion, death and round end clean up guidance.

## 06 LOBBY UI

- [ ] G01 — Top-right eye fits small and notched screens.
- [ ] G02 — Hide removes ordinary lobby panels and input capture.
- [ ] G03 — Show restores usable lobby in one tap.
- [ ] G04 — Mouse and controller activate once and preserve focus.
- [ ] G05 — Respawn while hidden retains restore control.
- [ ] G06 — Required Hunt actions remain after hiding lobby.
- [ ] G07 — Trade button opens roster. Spectate and Add Bot remain reachable.
- [ ] G08 — Hidden UI cannot confirm or obscure pending trade consent.
- [ ] G09 — Orientation change repositions eye without covering platform controls.
- [ ] G10 — Ten lobby transitions leave no duplicate buttons.

## 07 MOVEMENT

- [ ] H01 — Walk, strafe, reverse, turn, stop, jump and landing blend on supported rigs.
- [ ] H02 — Actual account avatars preserved in lobby and Hider roles.
- [ ] H03 — Beast and Mini locomotion visibly distinct.
- [ ] H04 — Angel wings and movement continue under new controller.
- [ ] H05 — Robots animate instead of sliding along paths.
- [ ] H06 — Diagonal movement does not multiply permitted speed.
- [ ] H07 — Analog magnitude, stair ascent, low headroom and platforms remain usable.
- [ ] H08 — At base 16 normal speed, B boost 20 and Flash Step 24 or 30 as appropriate.
- [ ] H09 — Freeze, planting, Dash and bomb slow overrides remain correct.
- [ ] H10 — No recoil-induced movement lock or aim jitter.
- [ ] H11 — Hidden body, footstep VFX and accessory animation do not betray Hiders.
- [ ] H12 — R6/R15 where supported and remote clients display correct track layers.
- [ ] H13 — Reset and re-equip do not accumulate tracks.

## 08 ART DIRECTION

- [ ] I01 — Compare every recorded lobby and map viewpoint against baseline.
- [ ] I02 — Floor grains, tile seams, stair nosing and room identity remain readable.
- [ ] I03 — Visual trim has no impact on Dash group count or navigation.
- [ ] I04 — Low mobile quality preserves landmarks and hiding readability.
- [ ] I05 — Hider, standard Beast and Flash Step lighting remain distinct.
- [ ] I06 — Regular has detailed hood, mask and collar with no default kill effect.
- [ ] I07 — Fire, Ice and Electric each have recognizable profiles at distance.
- [ ] I08 — Dark Lord has distinct crown and red crystal detail.
- [ ] I09 — Weapon attachment alignment survives all skins and animations.
- [ ] I10 — No skin changes damage, reach, hitboxes or physical movement.
- [ ] I11 — No unapproved textures or missing assets ship.

## 09 COSMETICS

- [ ] J01 — New user has both permanent defaults.
- [ ] J02 — Each previously owned non-default skin backfills correct gem once.
- [ ] J03 — Repeat migration and rejoin after trading. No duplicate item issuance.
- [ ] J04 — Legacy paid and earned overlap cannot mint an extra pair.
- [ ] J05 — Load failure preserves old record and blocks writes.
- [ ] J06 — First approved Dark Lord purchase grants a pair for one configured debit.
- [ ] J07 — Insufficient funds or lost-response retry cannot double-charge.
- [ ] J08 — Ice and Electric receipts, earned drops and entitlement policy remain correct.
- [ ] J09 — Equip Fire + Plasma Matter and persist across rejoin.
- [ ] J10 — Change only skin, then only gem. Other slot remains stable.
- [ ] J11 — All 25 skin and gem combinations work including defaults.
- [ ] J12 — Only transferred copy arrives. No automatic paired grant on trade.
- [ ] J13 — Last copy traded reverts affected slot. Duplicate ownership retains valid choice.
- [ ] J14 — No mid-round outfit or effect change from stale equip response.

## 10 GEM EFFECTS

- [ ] K01 — Regular gem produces no extra effect on every skin.
- [ ] K02 — Fire curls, Freeze shards, Plasma orbit and Red Crystal crown are distinct.
- [ ] K03 — Gun, Scythe, Flame, Fist and lethal Dead Zone produce chosen effect once.
- [ ] K04 — Multi-target sweep produces one valid event per removal.
- [ ] K05 — No effect for shield rejection, nonlethal hit or Angel conversion.
- [ ] K06 — No effect for suicide, collateral, disconnect, timeout or reset.
- [ ] K07 — Repeated death callback cannot replay the visual.
- [ ] K08 — Blackout and hidden positions remain private.
- [ ] K09 — Reduced FX and quality settings keep visual readable.
- [ ] K10 — Inspect all ten icons at 48, 72 and 128 pixels.
- [ ] K11 — All artwork IDs authorized and correct in actual experience.
- [ ] K12 — Effects disappear promptly without physics, rewards or leaked emitters.

## 11 TRADE INTERFACE

- [ ] L01 — Invite one eligible human from lobby and explicitly accept.
- [ ] L02 — Reject self, bots, hidden profiles, busy players and opted-out partners.
- [ ] L03 — Decline, timeout and rate limits behave cleanly.
- [ ] L04 — Regular skin and default gem cannot enter either offer, including aliases.
- [ ] L05 — Each allowed non-default skin and gem can be offered independently.
- [ ] L06 — Mixed offers identify exact copies and original acquisition restrictions.
- [ ] L07 — No currencies, tools, abilities or passes in offer slots.
- [ ] L08 — Restricted account or policy lookup failure prevents unsafe transfer.
- [ ] L09 — Both participants see the same canonical item lists and identities.
- [ ] L10 — Any edit clears locks and prior confirmations on both sides.
- [ ] L11 — Stale offer version and double-tap do not confirm.
- [ ] L12 — Three seconds of review required after both parties lock.
- [ ] L13 — A single approval never commits. Both approved revision required.
- [ ] L14 — Cancel before decision returns to lobby safely.
- [ ] L15 — Hidden UI, roster lock and phone scrolling cannot bypass consent.

## 12 TRADE SETTLEMENT

- [ ] M01 — Store immutable transaction once. Retry finds the same receipt.
- [ ] M02 — Reserved copies cannot be equipped or offered elsewhere.
- [ ] M03 — Concurrent negotiations cannot reserve the same ID.
- [ ] M04 — Decline after first reservation safely aborts.
- [ ] M05 — Cancel racing durable commit results in one terminal decision.
- [ ] M06 — Disconnect before decision cancels or resolves the existing decision.
- [ ] M07 — Disconnect after commit completes when the participant is offline.
- [ ] M08 — Restart after journal creation and after each reservation.
- [ ] M09 — Restart after durable commit and after each participant apply.
- [ ] M10 — Restart after completion and before client acknowledgement.
- [ ] M11 — Run recovery with either participant loading first.
- [ ] M12 — Throttle, stale writer and lease expiry never create two usable copies.
- [ ] M13 — Policy revoked before commit blocks transaction.
- [ ] M14 — Failure with unknown journal stays pending until reconciled.
- [ ] M15 — Compare total copies by item ID before and after each fault.
- [ ] M16 — Replay successful result without regranting a traded pass-derived item.
- [ ] M17 — Disable new trading while allowing in-flight recovery.

## 13 ADMIN CHALLENGES

- [ ] N01 — Ordinary user and preview-only player cannot start admin commands.
- [ ] N02 — Server permission loss invalidates further use.
- [ ] N03 — Run every registered challenge in each supported host mode.
- [ ] N04 — Invoke from lobby, Practice, Hunt, intermission and spectator.
- [ ] N05 — Occupied roster queues safely instead of disrupting ongoing round.
- [ ] N06 — Admin King duel preserves Punch and one-per-second Gun.
- [ ] N07 — Admin Wild attempt exercises win streak and reset without permanent changes.
- [ ] N08 — Other players join admin test only by opt-in.
- [ ] N09 — Restart, exit and disconnect release scoped resources.
- [ ] N10 — No admin trial rewards, receipts, wins or live progress writes.
- [ ] N11 — Ordinary challenges can still award real progress.

## 14 VERIFICATION

- [ ] O01 — Re-run V5 Taunts, V6 hazards and V7 Flash Step, Dead Zone and Dash.
- [ ] O02 — Run all map sizes with moving Hider bots and selectable human Seeker.
- [ ] O03 — Verify solo duel and ordinary match cannot affect each other.
- [ ] O04 — Ten lifecycle loops show no lasting inputs, effects, lamps or connection growth.
- [ ] O05 — Full 10s head start plus 180s Hunt observed with surviving Hider.
- [ ] O06 — Record Studio, true multiplayer and real phone results separately.
- [ ] O07 — Review before/after rendering and frame-time evidence.
- [ ] O08 — Record exact automated tests and failed-case reruns.

## 15 RELEASE

- [ ] P01 — Final artifact has approved assets, mapped code, no privileged fixtures.
- [ ] P02 — Check migration rollback and recovery with old server coexistence.
- [ ] P03 — Confirm intended creator, universe, place, automation and recovery version.
- [ ] P04 — Verify staged paths, commit and remote or merged SHA.
- [ ] P05 — Observe CI, deployment status and official Roblox version separately.
- [ ] P06 — Verify fresh server or record an explicit blocker.
- [ ] P07 — Compare original project manifest after all work.


---

# File • reference/V8Rules.luau

```lua
-- Portable math and decisions for fully validated, ordered inputs.
-- No real game services, replication, authentication or persistent storage.
local R = {}
R.shot=1000
R.scan=10000
R.arrow=3000
R.gems={Regular="None",Fire="Fire",Ice="Freeze",Electric="PlasmaMatter",DarkLord="RedCrystal"}
function R.phase(ms)
    if ms < 0 then return "Lobby" end
    if ms < 10000 then return "Hide" end
    if ms < 190000 then return "Hunt" end
    return "Done"
end
function R.accept(now, ready, period, eligible)
    if not eligible or now<ready then return false,ready end
    return true,now+period
end
function R.projectileSpeed(old)
    if old and old>0 and old<math.huge then return old*0.85 end
    return 120
end
function R.impact(wall,actor,dist)
    if wall and wall<=dist and (not actor or wall<=actor) then return "Cover" end
    if actor and actor<=dist then return "Actor" end
    return "Flight"
end
-- Relative XZ start and delta. Caller handles startup occupancy and invalid segments.
function R.enter(x,z,vx,vz,r)
    local a=vx*vx+vz*vz
    local b=2*(x*vx+z*vz)
    local c=x*x+z*z-r*r
    if c<0 or a<1e-12 then return nil end
    local d=b*b-4*a*c
    if d<=0 then return nil end
    local u=(-b-math.sqrt(d))/(2*a)
    if u>=0 and u<=1 then return u end
    return nil
end
function R.point(x,z,dx,dz,u,entryMs)
    return {x=x+u*dx,z=z+u*dz,untilMs=entryMs+R.arrow}
end
function R.canShow(p,now,regular,masked,valid)
    return p~=nil and now>=p.untilMs-R.arrow and now<p.untilMs and regular and not masked and valid
end
function R.lowArc(d,y,s,g)
    if d<0.0001 or g<=0 or s<=0 then return nil end
    local disc=s^4-g*(g*d*d+2*y*s*s)
    if disc<0 then return nil end
    local slope=(g*d*d+2*y*s*s)/(d*(s*s+math.sqrt(disc)))
    local vx=s/math.sqrt(1+slope*slope)
    return vx,vx*slope,d/vx
end
function R.height(vy,g,t) return vy*t-0.5*g*t*t end
function R.primary(w)
    return w=="Gun" or w=="Scythe" or w=="Flamethrower"
end
function R.effect(gem,beastRemoval,masked)
    if not beastRemoval or masked or gem=="None" then return nil end
    return gem
end
function R.transferable(item,paidOK)
    if item.bound or item.reserved or item.unknown then return false end
    if item.paid and not paidOK then return false end
    if item.kind=="Skin" then return item.id~="Regular" and R.gems[item.id]~=nil end
    if item.kind~="Gem" or item.id=="None" then return false end
    for _,v in pairs(R.gems) do if v==item.id then return true end end
    return false
end
-- Illustrative gate only. Persistent journal and reservations belong to stage 12.
function R.decide(t,now)
    if t.decision~="PREPARING" then return t.decision end
    if t.cancel or now>=t.expires or not t.allowed then return "ABORTED" end
    if t.a==t.revision and t.b==t.revision and t.locked and t.reserveA and t.reserveB
        and now>=t.reviewAt+3000 then return "COMMITTED" end
    return "PREPARING"
end
function R.touch(t,event,id,now,allowed)
    if event=="Reset" or (event=="End" and t.id==id) then
        t.id,t.start,t.active=nil,nil,false
    elseif event=="Begin" and allowed and not t.id then
        t.id,t.start,t.active=id,now,false
    elseif event=="Tick" and t.id and now>=t.start+140 then
        t.active=true
    end
    return t.active==true
end
return R
```


---

# File • reference/V8Rules.spec.luau

```lua
-- Terminal runner. Replace dofile with the actual ModuleScript loader in Studio.
local R=dofile("V8Rules.luau")
local n=0
local function eq(x,y)
    n=n+1
    if type(x)=="number" and type(y)=="number" and math.abs(x-y)<0.000001 then return end
    assert(x==y,"case "..n.." expected "..tostring(y).." got "..tostring(x))
end
eq(R.phase(-1),"Lobby")
eq(R.phase(0),"Hide")
eq(R.phase(9999),"Hide")
eq(R.phase(10000),"Hunt")
eq(R.phase(189999),"Hunt")
eq(R.phase(190000),"Done")
for _,pair in ipairs({{R.shot,1000},{R.scan,10000}}) do
    local ok,ready=R.accept(10000,10000,pair[1],true)
    eq(ok,true) eq(ready,10000+pair[2])
    eq(R.accept(ready-1,ready,pair[1],true),false)
    eq(R.accept(ready,ready,pair[1],true),true)
    eq(R.accept(ready,ready,pair[1],false),false)
end
local count,nextAt=0,0
for now=0,9999 do
    local ok
    ok,nextAt=R.accept(now,nextAt,R.shot,true)
    if ok then count=count+1 end
end
eq(count,10)
local ok,restart=R.accept(15000,nextAt,R.shot,true)
eq(restart,16000)
eq(R.projectileSpeed(200),170) eq(R.projectileSpeed(nil),120)
eq(R.impact(10,11,12),"Cover")
eq(R.impact(10,10,12),"Cover")
eq(R.impact(10,9,12),"Actor")
eq(R.impact(nil,nil,12),"Flight")
eq(R.impact(10,11,9),"Flight")
eq(R.impact(0,8,10),"Cover")
local u=R.enter(25,0,-10,0,20)
eq(u,0.5)
eq(R.enter(-30,0,60,0,20),1/6)
eq(R.enter(21,0,0,0,20),nil)
eq(R.enter(21,0,1,0,20),nil)
eq(R.enter(-10,20,20,0,20),nil)
local p=R.point(25,0,-10,0,u,800)
eq(p.x,20) eq(p.z,0)
eq(R.canShow(p,3799,true,false,true),true)
eq(R.canShow(p,3800,true,false,true),false)
eq(R.canShow(p,900,false,false,true),false)
eq(R.canShow(p,900,true,true,true),false)
eq(R.canShow(p,900,true,false,false),false)
for _,d in ipairs({8,20,35,48}) do
    for _,y in ipairs({-4,0,3}) do
        local x,v,t=R.lowArc(d,y,80,100)
        eq(x*t,d) eq(R.height(v,100,t),y) eq(x*x+v*v,6400)
        if y==0 then eq(R.height(v,100,t/2)>0,true) end
    end
end
eq(R.lowArc(85,0,80,100),nil)
eq(R.lowArc(0,0,80,100),nil)
for _,w in ipairs({"Gun","Flamethrower","Scythe"}) do eq(R.primary(w),true) end
eq(R.primary("Fist"),false) eq(R.primary("FlashStep"),false)
local t={}
eq(R.touch(t,"Begin",1,0,false),false)
eq(R.touch(t,"Begin",2,0,true),false)
eq(R.touch(t,"Tick",0,139),false)
eq(R.touch(t,"Tick",0,140),true)
eq(R.touch(t,"End",1,145),true)
eq(R.touch(t,"Begin",3,146,true),true)
eq(R.touch(t,"End",2,147),false)
eq(R.touch(t,"Tick",0,600),false)
R.touch(t,"Begin",4,1000,true)
eq(R.touch(t,"Reset",0,1300),false)
local catalog={Regular="None",Fire="Fire",Ice="Freeze",Electric="PlasmaMatter",DarkLord="RedCrystal"}
for skin,paired in pairs(catalog) do
    eq(R.gems[skin],paired)
    eq(R.transferable({kind="Skin",id=skin},true),skin~="Regular")
    eq(R.transferable({kind="Gem",id=paired},true),paired~="None")
    for _,gem in pairs(catalog) do
        local expect=nil
        if gem~="None" then expect=gem end
        eq(R.effect(gem,true,false),expect)
        eq(R.effect(gem,false,false),nil)
        eq(R.effect(gem,true,true),nil)
    end
end
for _,flag in ipairs({"bound","unknown","reserved","paid"}) do
    eq(R.transferable({kind="Gem",id="Fire",[flag]=true},false),false)
end
eq(R.transferable({kind="Weapon",id="Fire"},true),false)
local j={decision="PREPARING",allowed=true,expires=90000,reviewAt=1000,
    locked=true,reserveA=true,reserveB=true,revision=4,a=4,b=4}
eq(R.decide(j,3999),"PREPARING")
eq(R.decide(j,4000),"COMMITTED")
for _,flag in ipairs({"reserveA","reserveB","locked"}) do
    j[flag]=false eq(R.decide(j,4000),"PREPARING") j[flag]=true
end
j.a=3 eq(R.decide(j,4000),"PREPARING") j.a=4
j.b=3 eq(R.decide(j,4000),"PREPARING") j.b=4
eq(R.decide(j,90000),"ABORTED")
j.allowed=false eq(R.decide(j,4000),"ABORTED") j.allowed=true
j.cancel=true eq(R.decide(j,4000),"ABORTED")
j.decision="COMMITTED" eq(R.decide(j,99000),"COMMITTED")
j.decision="ABORTED" eq(R.decide(j,4000),"ABORTED")
print("PASS "..n.." portable V8 assertions")
```


---

# File • art/Gem_Fire.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#ffe29a"/><stop offset=".43" stop-color="#ff7233"/><stop offset=".98" stop-color="#ad2d24"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#381929" stroke="#ad2d24" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#ff7233" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 22L202 98 184 174 128 228 72 174 54 98Z" fill="url(#steel)" stroke="#ffe29a" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/><clipPath id="cut"><path d="M128 22L202 98 184 174 128 228 72 174 54 98Z"/></clipPath><g clip-path="url(#cut)"><path d="M128 5L115 63 58 94 68 51Z" fill="#ffe29a" /><path d="M40 54L93 85 78 136 38 179Z" fill="#ff7233" /><path d="M48 170L90 147 128 192 128 247Z" fill="#ad2d24" /><path d="M88 150L82 175 128 237Z" fill="#ff7233" /><path d="M58 97L78 136 101 91Z" fill="#ffe29a" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 5L115 63 58 94 68 51Z" fill="#ffe29a" /><path d="M40 54L93 85 78 136 38 179Z" fill="#ff7233" /><path d="M48 170L90 147 128 192 128 247Z" fill="#ad2d24" /><path d="M88 150L82 175 128 237Z" fill="#ff7233" /><path d="M58 97L78 136 101 91Z" fill="#ffe29a" /></g><path d="M128 61L173 95 169 147 128 189 87 147 83 95Z" fill="#381929" stroke="#ff7233" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/></g><path d="M126 166Q82 144 109 113L114 128Q134 112 126 84Q150 99 143 123L154 113Q164 152 126 166Z" fill="#ff7233" /><path d="M126 165Q112 146 135 127L135 150Z" fill="#ffe29a" /></svg>
```


---

# File • art/Gem_Freeze.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#e9ffff"/><stop offset=".43" stop-color="#5edfff"/><stop offset=".98" stop-color="#287bc5"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#0a264e" stroke="#287bc5" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#5edfff" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 17L199 79 199 164 128 235 57 164 57 79Z" fill="url(#steel)" stroke="#e9ffff" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/><clipPath id="cut"><path d="M128 17L199 79 199 164 128 235 57 164 57 79Z"/></clipPath><g clip-path="url(#cut)"><path d="M128 5L115 63 58 94 68 51Z" fill="#e9ffff" /><path d="M40 54L93 85 78 136 38 179Z" fill="#5edfff" /><path d="M48 170L90 147 128 192 128 247Z" fill="#287bc5" /><path d="M88 150L82 175 128 237Z" fill="#5edfff" /><path d="M58 97L78 136 101 91Z" fill="#e9ffff" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 5L115 63 58 94 68 51Z" fill="#e9ffff" /><path d="M40 54L93 85 78 136 38 179Z" fill="#5edfff" /><path d="M48 170L90 147 128 192 128 247Z" fill="#287bc5" /><path d="M88 150L82 175 128 237Z" fill="#5edfff" /><path d="M58 97L78 136 101 91Z" fill="#e9ffff" /></g><path d="M128 61L173 95 169 147 128 189 87 147 83 95Z" fill="#0a264e" stroke="#5edfff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/></g><g transform="rotate(0 128 124)"><path d="M128 124V84M117 94L128 104 139 94" fill="none" stroke="#e9ffff" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/></g><g transform="rotate(60 128 124)"><path d="M128 124V84M117 94L128 104 139 94" fill="none" stroke="#e9ffff" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/></g><g transform="rotate(120 128 124)"><path d="M128 124V84M117 94L128 104 139 94" fill="none" stroke="#e9ffff" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/></g><g transform="rotate(180 128 124)"><path d="M128 124V84M117 94L128 104 139 94" fill="none" stroke="#e9ffff" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/></g><g transform="rotate(240 128 124)"><path d="M128 124V84M117 94L128 104 139 94" fill="none" stroke="#e9ffff" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/></g><g transform="rotate(300 128 124)"><path d="M128 124V84M117 94L128 104 139 94" fill="none" stroke="#e9ffff" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/></g></svg>
```


---

# File • art/Gem_None.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#eff8ff"/><stop offset=".43" stop-color="#9cb3c8"/><stop offset=".98" stop-color="#3c506a"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#161d32" stroke="#3c506a" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#9cb3c8" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 32L203 80 195 166 128 225 61 166 53 80Z" fill="url(#steel)" stroke="#eff8ff" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/><clipPath id="cut"><path d="M128 32L203 80 195 166 128 225 61 166 53 80Z"/></clipPath><g clip-path="url(#cut)"><path d="M128 5L115 63 58 94 68 51Z" fill="#eff8ff" /><path d="M40 54L93 85 78 136 38 179Z" fill="#9cb3c8" /><path d="M48 170L90 147 128 192 128 247Z" fill="#3c506a" /><path d="M88 150L82 175 128 237Z" fill="#9cb3c8" /><path d="M58 97L78 136 101 91Z" fill="#eff8ff" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 5L115 63 58 94 68 51Z" fill="#eff8ff" /><path d="M40 54L93 85 78 136 38 179Z" fill="#9cb3c8" /><path d="M48 170L90 147 128 192 128 247Z" fill="#3c506a" /><path d="M88 150L82 175 128 237Z" fill="#9cb3c8" /><path d="M58 97L78 136 101 91Z" fill="#eff8ff" /></g><path d="M128 61L173 95 169 147 128 189 87 147 83 95Z" fill="#161d32" stroke="#9cb3c8" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/></g><path d="M59 201L194 53" fill="none" stroke="#0d1326" stroke-width="22" stroke-linejoin="round" stroke-linecap="round"/><path d="M59 201L194 53" fill="none" stroke="#eff8ff" stroke-width="10" stroke-linejoin="round" stroke-linecap="round"/></svg>
```


---

# File • art/Gem_PlasmaMatter.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#f4e2ff"/><stop offset=".43" stop-color="#ab83ff"/><stop offset=".98" stop-color="#6240bb"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#251555" stroke="#6240bb" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#ab83ff" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 31L192 57 220 122 192 189 128 221 64 189 36 122 64 57Z" fill="url(#steel)" stroke="#f4e2ff" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/><clipPath id="cut"><path d="M128 31L192 57 220 122 192 189 128 221 64 189 36 122 64 57Z"/></clipPath><g clip-path="url(#cut)"><path d="M128 5L115 63 58 94 68 51Z" fill="#f4e2ff" /><path d="M40 54L93 85 78 136 38 179Z" fill="#ab83ff" /><path d="M48 170L90 147 128 192 128 247Z" fill="#6240bb" /><path d="M88 150L82 175 128 237Z" fill="#ab83ff" /><path d="M58 97L78 136 101 91Z" fill="#f4e2ff" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 5L115 63 58 94 68 51Z" fill="#f4e2ff" /><path d="M40 54L93 85 78 136 38 179Z" fill="#ab83ff" /><path d="M48 170L90 147 128 192 128 247Z" fill="#6240bb" /><path d="M88 150L82 175 128 237Z" fill="#ab83ff" /><path d="M58 97L78 136 101 91Z" fill="#f4e2ff" /></g><path d="M128 61L173 95 169 147 128 189 87 147 83 95Z" fill="#251555" stroke="#ab83ff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/></g><ellipse cx="128" cy="125" rx="113" ry="28" transform="rotate(-29 128 125)" fill="none" stroke="#f4e2ff" stroke-width="5"/><circle cx="128" cy="125" r="23" fill="#60f6ff"/><circle cx="128" cy="125" r="13" fill="#fff"/></svg>
```


---

# File • art/Gem_RedCrystal.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#ffbbc3"/><stop offset=".43" stop-color="#ff4059"/><stop offset=".98" stop-color="#8f1937"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#270f25" stroke="#8f1937" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#ff4059" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 10L192 91 166 189 128 238 90 189 64 91Z" fill="url(#steel)" stroke="#ffbbc3" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/><clipPath id="cut"><path d="M128 10L192 91 166 189 128 238 90 189 64 91Z"/></clipPath><g clip-path="url(#cut)"><path d="M128 5L115 63 58 94 68 51Z" fill="#ffbbc3" /><path d="M40 54L93 85 78 136 38 179Z" fill="#ff4059" /><path d="M48 170L90 147 128 192 128 247Z" fill="#8f1937" /><path d="M88 150L82 175 128 237Z" fill="#ff4059" /><path d="M58 97L78 136 101 91Z" fill="#ffbbc3" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 5L115 63 58 94 68 51Z" fill="#ffbbc3" /><path d="M40 54L93 85 78 136 38 179Z" fill="#ff4059" /><path d="M48 170L90 147 128 192 128 247Z" fill="#8f1937" /><path d="M88 150L82 175 128 237Z" fill="#ff4059" /><path d="M58 97L78 136 101 91Z" fill="#ffbbc3" /></g><path d="M128 61L173 95 169 147 128 189 87 147 83 95Z" fill="#270f25" stroke="#ff4059" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/></g><path d="M128 80L150 122 128 165 106 122Z" fill="#ff4059" stroke="#ffbbc3" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 82V163L110 122Z" fill="#8f1937" /></svg>
```


---

# File • art/Inventory.svg

```xml
<svg width="1184" height="655" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" font-family="DejaVu Sans"><rect width="1184" height="655" fill="#0b1020"/><text x="40" y="55" fill="white" font-size="28" font-weight="bold">MANSION BLACKOUT   /   V8</text><text x="1142" y="53" fill="#a2aecf" text-anchor="end" font-size="16">BEAST SKINS   +   GEMSTONES</text><rect x="40" y="94" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="52" y="104" width="185" height="185" xlink:href="Skin_Default.png"/><text x="144" y="316" fill="#eff8ff" text-anchor="middle" font-size="16" font-weight="bold">REGULAR</text><rect x="264" y="94" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="276" y="104" width="185" height="185" xlink:href="Skin_Fire.png"/><text x="368" y="316" fill="#ffe29a" text-anchor="middle" font-size="16" font-weight="bold">FIRE</text><rect x="488" y="94" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="500" y="104" width="185" height="185" xlink:href="Skin_Ice.png"/><text x="592" y="316" fill="#e9ffff" text-anchor="middle" font-size="16" font-weight="bold">ICE</text><rect x="712" y="94" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="724" y="104" width="185" height="185" xlink:href="Skin_Electric.png"/><text x="816" y="316" fill="#f4e2ff" text-anchor="middle" font-size="16" font-weight="bold">ELECTRIC</text><rect x="936" y="94" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="948" y="104" width="185" height="185" xlink:href="Skin_DarkLord.png"/><text x="1040" y="316" fill="#ffbbc3" text-anchor="middle" font-size="16" font-weight="bold">DARK LORD</text><rect x="40" y="370" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="52" y="380" width="185" height="185" xlink:href="Gem_None.png"/><text x="144" y="592" fill="#eff8ff" text-anchor="middle" font-size="16" font-weight="bold">NONE</text><rect x="264" y="370" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="276" y="380" width="185" height="185" xlink:href="Gem_Fire.png"/><text x="368" y="592" fill="#ffe29a" text-anchor="middle" font-size="16" font-weight="bold">FIRE</text><rect x="488" y="370" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="500" y="380" width="185" height="185" xlink:href="Gem_Freeze.png"/><text x="592" y="592" fill="#e9ffff" text-anchor="middle" font-size="16" font-weight="bold">FREEZE</text><rect x="712" y="370" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="724" y="380" width="185" height="185" xlink:href="Gem_PlasmaMatter.png"/><text x="816" y="592" fill="#f4e2ff" text-anchor="middle" font-size="16" font-weight="bold">PLASMA MATTER</text><rect x="936" y="370" width="209" height="248" rx="18" fill="#171d31" stroke="#333e58"/><image x="948" y="380" width="185" height="185" xlink:href="Gem_RedCrystal.png"/><text x="1040" y="592" fill="#ffbbc3" text-anchor="middle" font-size="16" font-weight="bold">RED CRYSTAL</text></svg>
```


---

# File • art/Skin_DarkLord.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#ffbbc3"/><stop offset=".43" stop-color="#ff4059"/><stop offset=".98" stop-color="#8f1937"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#270f25" stroke="#8f1937" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#ff4059" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#8f1937" /><path d="M23 188L37 161 79 148 44 165Z" fill="#ffbbc3" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#ff4059" /><path d="M65 158L85 192 118 218 99 193Z" fill="#8f1937" /><g transform="translate(256 0) scale(-1 1)"><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#8f1937" /><path d="M23 188L37 161 79 148 44 165Z" fill="#ffbbc3" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#ff4059" /><path d="M65 158L85 192 118 218 99 193Z" fill="#8f1937" /></g><path d="M128 28L78 52 51 128 75 158 91 172 128 200 165 172 181 158 205 128 178 52Z" fill="#101325" stroke="#070a17" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#ffbbc3" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#8f1937" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#ff5354" stroke="#ffbbc3" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#8f1937" /><path d="M72 132L99 150 118 148 94 145Z" fill="#ff4059" /><path d="M85 151L93 160 107 167 97 155Z" fill="#ffbbc3" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#ff4059" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#ffbbc3" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#ffbbc3" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#8f1937" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#ff5354" stroke="#ffbbc3" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#8f1937" /><path d="M72 132L99 150 118 148 94 145Z" fill="#ff4059" /><path d="M85 151L93 160 107 167 97 155Z" fill="#ffbbc3" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#ff4059" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#ffbbc3" /></g><path d="M128 183L146 202 128 227 110 202Z" fill="#121727" stroke="#ff4059" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 191L137 202 128 216 119 202Z" fill="#ff5354" /><path d="M77 95L51 15 99 54 128 6 157 54 205 15 179 95 128 77Z" fill="#232034" stroke="#ff4059" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M56 23L81 87 95 73Z" fill="#8f1937" /><path d="M128 10L110 70 128 62Z" fill="#ffbbc3" /><g transform="translate(256 0) scale(-1 1)"><path d="M56 23L81 87 95 73Z" fill="#8f1937" /><path d="M128 10L110 70 128 62Z" fill="#ffbbc3" /></g><path d="M128 43L147 71 128 100 109 71Z" fill="#ff4059" stroke="#ffbbc3" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 48L128 94 113 71Z" fill="#8f1937" /></svg>
```


---

# File • art/Skin_Default.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#eff8ff"/><stop offset=".43" stop-color="#9cb3c8"/><stop offset=".98" stop-color="#3c506a"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#161d32" stroke="#3c506a" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#9cb3c8" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#3c506a" /><path d="M23 188L37 161 79 148 44 165Z" fill="#eff8ff" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#9cb3c8" /><path d="M65 158L85 192 118 218 99 193Z" fill="#3c506a" /><g transform="translate(256 0) scale(-1 1)"><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#3c506a" /><path d="M23 188L37 161 79 148 44 165Z" fill="#eff8ff" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#9cb3c8" /><path d="M65 158L85 192 118 218 99 193Z" fill="#3c506a" /></g><path d="M128 28L78 52 51 128 75 158 91 172 128 200 165 172 181 158 205 128 178 52Z" fill="#101325" stroke="#070a17" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#eff8ff" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#3c506a" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#b1feff" stroke="#eff8ff" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#3c506a" /><path d="M72 132L99 150 118 148 94 145Z" fill="#9cb3c8" /><path d="M85 151L93 160 107 167 97 155Z" fill="#eff8ff" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#9cb3c8" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#eff8ff" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#eff8ff" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#3c506a" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#b1feff" stroke="#eff8ff" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#3c506a" /><path d="M72 132L99 150 118 148 94 145Z" fill="#9cb3c8" /><path d="M85 151L93 160 107 167 97 155Z" fill="#eff8ff" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#9cb3c8" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#eff8ff" /></g><path d="M128 183L146 202 128 227 110 202Z" fill="#121727" stroke="#9cb3c8" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 191L137 202 128 216 119 202Z" fill="#b1feff" /><path d="M128 36L83 62 63 112 98 72 128 59Z" fill="#333e58" /><path d="M66 134L43 114 50 157 80 172Z" fill="#3c506a" stroke="#eff8ff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><g transform="translate(256 0) scale(-1 1)"><path d="M128 36L83 62 63 112 98 72 128 59Z" fill="#333e58" /><path d="M66 134L43 114 50 157 80 172Z" fill="#3c506a" stroke="#eff8ff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/></g><path d="M128 55L138 74 128 92 118 74Z" fill="#eff8ff" /></svg>
```


---

# File • art/Skin_Electric.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#f4e2ff"/><stop offset=".43" stop-color="#ab83ff"/><stop offset=".98" stop-color="#6240bb"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#251555" stroke="#6240bb" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#ab83ff" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#6240bb" /><path d="M23 188L37 161 79 148 44 165Z" fill="#f4e2ff" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#ab83ff" /><path d="M65 158L85 192 118 218 99 193Z" fill="#6240bb" /><g transform="translate(256 0) scale(-1 1)"><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#6240bb" /><path d="M23 188L37 161 79 148 44 165Z" fill="#f4e2ff" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#ab83ff" /><path d="M65 158L85 192 118 218 99 193Z" fill="#6240bb" /></g><path d="M128 28L78 52 51 128 75 158 91 172 128 200 165 172 181 158 205 128 178 52Z" fill="#101325" stroke="#070a17" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#f4e2ff" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#6240bb" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#60f6ff" stroke="#f4e2ff" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#6240bb" /><path d="M72 132L99 150 118 148 94 145Z" fill="#ab83ff" /><path d="M85 151L93 160 107 167 97 155Z" fill="#f4e2ff" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#ab83ff" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#f4e2ff" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#f4e2ff" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#6240bb" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#60f6ff" stroke="#f4e2ff" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#6240bb" /><path d="M72 132L99 150 118 148 94 145Z" fill="#ab83ff" /><path d="M85 151L93 160 107 167 97 155Z" fill="#f4e2ff" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#ab83ff" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#f4e2ff" /></g><path d="M128 183L146 202 128 227 110 202Z" fill="#121727" stroke="#ab83ff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 191L137 202 128 216 119 202Z" fill="#60f6ff" /><path d="M76 113L23 87 56 85 29 39 88 74Z" fill="#6240bb" stroke="#ab83ff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M74 100L36 56 78 81Z" fill="#60f6ff" /><path d="M53 128L42 114 57 99 72 119Z" fill="#6240bb" stroke="#60f6ff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><g transform="translate(256 0) scale(-1 1)"><path d="M76 113L23 87 56 85 29 39 88 74Z" fill="#6240bb" stroke="#ab83ff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M74 100L36 56 78 81Z" fill="#60f6ff" /><path d="M53 128L42 114 57 99 72 119Z" fill="#6240bb" stroke="#60f6ff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/></g><path d="M150 12L98 74 126 71 112 109 160 55 135 57Z" fill="#60f6ff" stroke="#f4e2ff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/></svg>
```


---

# File • art/Skin_Fire.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#ffe29a"/><stop offset=".43" stop-color="#ff7233"/><stop offset=".98" stop-color="#ad2d24"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#381929" stroke="#ad2d24" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#ff7233" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#ad2d24" /><path d="M23 188L37 161 79 148 44 165Z" fill="#ffe29a" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#ff7233" /><path d="M65 158L85 192 118 218 99 193Z" fill="#ad2d24" /><g transform="translate(256 0) scale(-1 1)"><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#ad2d24" /><path d="M23 188L37 161 79 148 44 165Z" fill="#ffe29a" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#ff7233" /><path d="M65 158L85 192 118 218 99 193Z" fill="#ad2d24" /></g><path d="M128 28L78 52 51 128 75 158 91 172 128 200 165 172 181 158 205 128 178 52Z" fill="#101325" stroke="#070a17" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#ffe29a" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#ad2d24" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#ffe266" stroke="#ffe29a" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#ad2d24" /><path d="M72 132L99 150 118 148 94 145Z" fill="#ff7233" /><path d="M85 151L93 160 107 167 97 155Z" fill="#ffe29a" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#ff7233" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#ffe29a" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#ffe29a" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#ad2d24" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#ffe266" stroke="#ffe29a" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#ad2d24" /><path d="M72 132L99 150 118 148 94 145Z" fill="#ff7233" /><path d="M85 151L93 160 107 167 97 155Z" fill="#ffe29a" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#ff7233" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#ffe29a" /></g><path d="M128 183L146 202 128 227 110 202Z" fill="#121727" stroke="#ff7233" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 191L137 202 128 216 119 202Z" fill="#ffe266" /><path d="M85 96Q42 85 47 29L68 57 76 42 79 74 96 76Z" fill="#ad2d24" stroke="#ff7233" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M82 90Q58 75 55 53L80 78Z" fill="#ffe29a" /><g transform="translate(256 0) scale(-1 1)"><path d="M85 96Q42 85 47 29L68 57 76 42 79 74 96 76Z" fill="#ad2d24" stroke="#ff7233" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M82 90Q58 75 55 53L80 78Z" fill="#ffe29a" /></g><path d="M124 105Q78 83 108 37L115 56Q137 40 125 8Q170 30 145 63L163 49Q166 87 124 105Z" fill="#ff7233" stroke="#ad2d24" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M126 100Q106 84 118 67L123 77 142 50Q152 80 126 100Z" fill="#ffe29a" /></svg>
```


---

# File • art/Skin_Ice.svg

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="512" height="512"><defs><linearGradient id="steel" x1="0%" y1="0%" x2="38%" y2="100%"><stop stop-color="#e9ffff"/><stop offset=".43" stop-color="#5edfff"/><stop offset=".98" stop-color="#287bc5"/></linearGradient></defs><path d="M128 19L211 52 239 152 210 199 128 239 46 199 17 152 45 52Z" fill="#0a264e" stroke="#287bc5" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 29L202 59 229 149 201 191 128 225 55 191 27 149 54 59Z" fill="none" stroke="#5edfff" stroke-width="1" stroke-linejoin="round" stroke-linecap="round"/><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#287bc5" /><path d="M23 188L37 161 79 148 44 165Z" fill="#e9ffff" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#5edfff" /><path d="M65 158L85 192 118 218 99 193Z" fill="#287bc5" /><g transform="translate(256 0) scale(-1 1)"><path d="M129 232L77 221 16 196 31 159 70 140 48 126 96 131 128 173Z" fill="#111427" stroke="#090b14" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M23 188L37 161 79 148 54 174Z" fill="#287bc5" /><path d="M23 188L37 161 79 148 44 165Z" fill="#e9ffff" /><path d="M30 198L72 178 110 223Z" fill="#34384c" /><path d="M60 136L50 153 89 192 114 204 86 161Z" fill="#5edfff" /><path d="M65 158L85 192 118 218 99 193Z" fill="#287bc5" /></g><path d="M128 28L78 52 51 128 75 158 91 172 128 200 165 172 181 158 205 128 178 52Z" fill="#101325" stroke="#070a17" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#e9ffff" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#287bc5" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#c0ffff" stroke="#e9ffff" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#287bc5" /><path d="M72 132L99 150 118 148 94 145Z" fill="#5edfff" /><path d="M85 151L93 160 107 167 97 155Z" fill="#e9ffff" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#5edfff" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#e9ffff" /><g transform="translate(256 0) scale(-1 1)"><path d="M128 28L78 52 51 128 88 99 113 63 128 57Z" fill="url(#steel)" /><path d="M53 129L81 55 128 31 85 63Z" fill="#e9ffff" /><path d="M64 127L91 91 119 77 128 57 104 63Z" fill="#287bc5" /><path d="M65 129L88 113 128 129 128 151 83 142Z" fill="#060b15" /><path d="M82 102L101 112 128 103 128 89Z" fill="#353b57" /><path d="M80 114L118 127 113 135 92 129Z" fill="#c0ffff" stroke="#e9ffff" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round"/><path d="M72 132L89 161 122 189 99 150Z" fill="#287bc5" /><path d="M72 132L99 150 118 148 94 145Z" fill="#5edfff" /><path d="M85 151L93 160 107 167 97 155Z" fill="#e9ffff" /><path d="M99 146L128 131 128 186 113 174Z" fill="#252940" /><path d="M104 147L128 131 124 145 115 151Z" fill="#5edfff" /><path d="M48 139L70 190 111 222 98 196Z" fill="#1c2038" /><path d="M48 139L70 190 111 222 74 183Z" fill="#e9ffff" /></g><path d="M128 183L146 202 128 227 110 202Z" fill="#121727" stroke="#5edfff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 191L137 202 128 216 119 202Z" fill="#c0ffff" /><path d="M84 106L34 45 68 59 85 19 109 68Z" fill="#287bc5" stroke="#5edfff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M84 106L34 45 72 72 85 19Z" fill="#e9ffff" /><path d="M49 186L24 123 52 148 59 177Z" fill="#e9ffff" stroke="#5edfff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><g transform="translate(256 0) scale(-1 1)"><path d="M84 106L34 45 68 59 85 19 109 68Z" fill="#287bc5" stroke="#5edfff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M84 106L34 45 72 72 85 19Z" fill="#e9ffff" /><path d="M49 186L24 123 52 148 59 177Z" fill="#e9ffff" stroke="#5edfff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/></g><path d="M128 9L158 63 128 104 98 63Z" fill="#287bc5" stroke="#e9ffff" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/><path d="M128 9L135 62 128 104 106 61Z" fill="#e9ffff" /><path d="M135 62L128 9 158 63Z" fill="#5edfff" /></svg>
```
