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
