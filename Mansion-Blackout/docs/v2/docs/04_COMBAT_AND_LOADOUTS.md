# 04 — Combat, hitbox repair and exclusive weapon controls

## 1. Rules common to attacks
Hunter is the only attacking role. Game violence is stylized supernatural tagging/elimination; no realistic wounds or blood. No attack performed during lobby, hide, results, spectating, after deadline or by Hider. Targets are living active Hiders in the locked roster/current map only. Eliminate through the same authoritative tagging transaction and outcome ledger for all weapons. Ignore dead/forfeited/spectator/lobby targets and map props. No client damage or target list.
- Use Hunt phase + server now < deadline + current active Hunter character + correct equippedWeapon.
- Per-action cooldown and attack recovery enforced server-side; reject spoofed action names, unexpected aim args and rate-limit abuse. Client progress rings are estimates only; accept/reconcile server nextReadyAt.
- Tagging is one-hit in this game's fantasy rules; duplicate hits are no-ops. No friendly/self hits and no duplicate awards. A hit must be valid under current map, room, character and phase at commit time.
- Cooldown consumes on valid initiated attack even if miss (except documented invalid room or prohibited request); blocked/invalid intents do not trigger state effects. Feedback distinguishes allowed shot miss vs rejected action.
- Server origin/facing reads real current character, not client-provided muzzle position. Client sends aim direction intent (not hit target) for Gun only. Consider existing first-person camera alignment and server facing tolerance to avoid breaking legitimate pitch/yaw; test movement under ordinary latency.
- Attack animations/effects on clients are visual only. A missing animation/Sound cannot let client award a tag. Reconcile predicted animation with server response if needed, never predict elimination.
- If role/round/character changes mid-action, cancel by generation token. Cleanup removes weapon tools, one action binding set, pending tasks and timers.
- Preserve V1's gun styling and existing animation assets if original/authorized. Scythe style original, matte black/ivory supernatural silhouette with fantasy sweep VFX, not a copy of other games.

## 2. Gun: default free weapon
**V1 issue:** gun shoot button inconvenient, hitboxes hard, fire tempo too slow. Replace with responsive aim/trigger experience and reliable hit system. Use existing tag blaster model (if working).

### Controls
| Platform | Fire | Scan |
|---|---|---|
| Keyboard/mouse | Left mouse or existing primary action; optional Space/keyboard alternate only if not conflicting with jump | Q |
| Gamepad | Right trigger (R2/RTrigger); press/hold | left bumper or existing available binding |
| Touch | Large persistent Shoot button on lower-right safe region, reach with thumb; press/tap or hold | separate adjacent scan button |

Touch hit target minimum roughly 48–56 logical pixels (increase ~72–84 for primary Shoot on typical mobile) with safe area and adaptive scaling; actual Studio device emulation validation. Keep Roblox movement joystick, jump, camera gestures and scan button unblocked; place primary within reach. Avoid overlapping scythe attack or spectator buttons. Respect current input-mode changes. One binding source to prevent double firing from both ContextActionService and Tool.Activated; handle `Begin` / `End` / `Cancel` or equivalent supported events. Holding triggers one immediate request then repeat at server-config cadence (~0.30s per shot); releasing, equipping other weapon, UI closed, focus loss, death, character swap, spectator, phase exit, or input cancellation stops loop instantly. No unscheduled catch-up burst after lag; no reload/limited ammo unless existing approved gameplay requires it. All input methods work in first-person outline mode. Preserve touch look/aim independently; tapping Shoot must not unexpectedly move camera.

### Rapid fire server flow
```
RequestAttack(roundId, Fire, aimDirection)
 -> cheap payload/rate validation
 -> permission + time + correct Gun + character/map check
 -> cooldown/recovery check (now >= gunReadyAt)
 -> derive server origin & normalize valid intent
 -> set nextGunReadyAt = now + GunCooldown
 -> find nearest valid server-side target with forgiving hit volume
 -> block by actual world obstruction (walls, doors, furniture, floors)
 -> commit tag transaction if still valid; otherwise legal miss
 -> private feedback (accepted, cooldown, hit/miss)
 -> round outcome if all Hiders confirmed tagged
```
Use one accepted shot per request, no accidental double fire from parallel inputs. Incoming flood must neither shorten cooldown nor increase server workload linearly without bounds. Keep cooldown separate from rate limiter. Gun default 0.30s (~3.33 accepted shots/s); adjust slightly on playtest with smaller maps and scan frequency, never revert to slow clunky V1 without justification. Maximum shot reach 90 studs proposed; tune if necessary. Hunter should be able to blindly tag an invisible Hider when aimed correctly. Scan just provides temporary aim assistance from revealed position, not a different hit ruleset.

## 3. Hitbox redesign — forgiving but correct
### Problem audit
Inspect current V1 collision groups, CanQuery flags, ray origin, ray direction/pitch, Tool handle, avatar rig, accessories, body parts, root position, network delay, world filtering, false hit on invisibility proxies, and client/server agreement. Reproduce failures in a small fixture (target centered, off-center, behind door, behind wall, stationary and moving). Do not only enlarge HumanoidRootPart or rely on touched events.

### Canonical target volume
- Derive server-side collision-friendly logical volume from the actual live character rig (R6/R15 as project supports), centered on root/torso with reasonable avatar-size bounds. Exclude cosmetic accessories, tails, giant hats, invisible tools and VFX. Use math-based oriented bounding box/capsule proxy or noncolliding server logical proxy managed per active Hider. If using physical proxy Part, CanCollide=false, CanTouch=false, appropriate query/filter group, not rendered to clients; never let it block navigation.
- Expand each side of target volume by ~0.75 studs (proposed), clamp overall radius/capsule bounds (e.g., max 2.5 studs horizontal), height based on supported rig with reasonable max. Expansion is small accessibility help, not an enormous hit area. Track actual current character position/orientation from server; attach/update boundedly and remove on inactive state.
- Use robust finite math and supported Roblox geometry queries. For swept/expanded candidate detection do not blindly accept spherecast's first hit on decorative props; account for actual shot blockers. A candidate can be considered even if bare thin centerline misses original body slightly **only** when aim lies within configured inflated volume and a real open line to actual body sample is confirmed.
- Evaluate at server-request receipt using authoritative current positions. Do not introduce untested lag compensation that accepts stale teleported position or bypasses blockers. If existing validated lag compensation exists, retain only if it checks same temporal world/character state and current round.

### Suggested two-stage intersection/occlusion
1. Derive trusted firing origin near actual character head/muzzle, validate origin is not through a wall relative to server character. Use finite normalized ray direction, length GunMaxDistance. Raycast world with filter excluding Hunter own character, visual-only ring, scan and proxy parts; include collidable/intentional ShotBlockers (walls/closed doors/furniture/floors).
2. Build bounded candidates from at most four active Hiders by intersecting ray/segment against their inflated oriented hit volume. Compute positive entry parameter t and a near actual torso/contact sample; reject outside range, invalid geometry/map/current character. Sort by nearest valid candidate t; cap candidates and LOS samples.
3. For each candidate, require t not beyond first solid world blocker along central ray (except actual target-body handling if filter includes it; separate world blocker ray from target selection). Require a clear short ray test from server origin to legitimate uninflated body contact/sample within a bounded aim-assist angular/lateral allowance. If that point is behind any solid blocker, reject candidate. Do not accept an inflated box sticking through a wall from a Hider in the next room. If target is partially exposed, a valid aimed exposed sample may count.
4. Select nearest valid **unobstructed** eligible target; one shot tags at most one Hider. Never tag through blocked wall, another floor, closed door or cover. Door open is valid only if authoritative current collision is open; ignore purely decorative non-blocking visuals only by explicit tags. Decide whether nearest active Hider body blocks subsequent candidates; default first valid visible target only.
5. Check participant identity and phase again at commit. Update ledger idempotently. For invalid candidate, legal shot miss and cooldown. Never rely on client transparency or Hunter vision state for server hit eligibility.
6. Use deterministic fixture/tests for ray intersection edge cases (parallel ray, inside volume, zero vector, NaN, exact boundary, farther than range, wall between gun and inflated volume, exposed edge, two players in line). Use tests in Studio for actual RaycastParams/physics and character rigs; mock pure math alone insufficient.
7. Debug visualization ONLY for Studio test profile and not ordinary game; no hidden target data in production UI/replication. Remove or disable Studio debug code in release config.

### Hit feedback
Private Hunter UI: small reticle flash / "TAG" text, hit sound, count updates; no permanent victim outline, identity, exact location, directional impact mark, hitbox or world-decal trace outside scan. Hider hit: immediate non-graphic elimination response and spectator transition. Accepted missed shot: short harmless discharge cue. Rejected spam: no sound spam. Visual projectile/tracer if used is local short stylized effect without exact victim tracking; avoid unnecessary networked projectile physics for hitscan.

## 4. Scythe: free unlockable alternative
**Unlock threshold:** 3 personal lifetime wins using either role. Gun remains always available. No cost, no Robux, no purchase receipt, no paid gamepass. Lobby select Gun or Scythe; only one equipped during Hunter role. If a Hider gets 3rd win during round end, Scythe appears selectable for following rounds once server profile confirms; do not equip it in the current match. Server rejects selection below threshold and rejects attacks that don't match equipped weapon. See progression doc.

### Action A — Melee slash
- Default cooldown 0.85 sec, forward arc 100° (half-angle 50°), reach 8 studs, configurable. Short stylized slash cue.
- Server uses Hunter actual root facing in XZ plane and trusted position; no client-specified target/room. Normalize horizontal vector to each live Hider, distance/range and dot product angle, same floor/elevation tolerance as appropriate for reach. Reject out-of-map/invalid character. Check obstruction from Hunter to real target body; normal walls/doors/cover block melee. Sort valid targets by distance; default single nearest valid Hider per slash (tunable only after creator review). Same-room membership not strictly required for melee if there is legitimate unobstructed doorway and within range.
- Animation contact phase may be immediate server-side for responsive tag; if existing animation uses short windup then apply eligibility at authoritative contact and cancel on state/deadline change. Never tag after deadline.
- No requirement that Hunter see Hider; blind slash works naturally, including if proximity alert is active.

### Action B — Room sweep / supernatural room tag
Player requested a second attack that "kills everything in the room." Interpret as eliminates **all living active Hiders physically in the exact same authoritative room at resolution**, not other players, Hunter, spectators, props, map, or adjacent rooms. This is an original non-graphic magical AoE mechanic. It deliberately ignores cover inside that one room; it does not shoot through walls to different rooms/floors.

Proposed balance: 40s cooldown from accepted activation, first available 10s after hunt starts; 0.75s windup, 0.25s recovery. Melee and RoomSweep have separate cooldowns, shared active-attack/recovery gate to prevent overlap. Cooldown starts when activation valid; if Hunter leaves room/dies/round ends during windup, cancel and keep consumed cooldown (avoid free spam/cancel exploit); invalid activation in Connector/unknown room uses no cooldown. UI clearly communicates "Enter a room", cooldown, windup and cancellation.

```
RequestAttack(roundId, RoomSweep)
 -> require active Hunter + equipped Scythe + valid map/phase/deadline
 -> require no active attack/recovery, room cooldown elapsed
 -> server RoomService.GetRoom(Hunter.root)
 -> must be kind Room; capture round / character generation / roomId
 -> consume cooldown, start windup and emit non-graphic telegraph
 -> wait until authoritative contact time (round token checked)
 -> if phase changed, deadline reached, room/floor changed, invalid character: cancel
 -> compute current room for EACH live eligible Hider
 -> collect those whose roomId + floor match captured room exactly
 -> commit all valid tags as one atomic batch (no mid-batch award/race)
 -> one feedback with tagged count or "Room empty"
 -> outcome evaluation once; clear attack token/recovery
```
- A Hider who moves out of the room before contact survives; a Hider who enters room before contact can be tagged. Threshold connector is not room, per deterministic membership; upper room shares no volume. Cover inside same exact room doesn't prevent sweep. No client-supplied "current room" or victim IDs. Empty room still consumes valid cast.
- Telegraph: short audible supernatural windup and visual floor/room effect for Hunter/current same-room Hiders (private recipient context, no victim coordinates). Maintain hider warning even if music muted. Hider nearby but outside room not tagged. If Hunter room changes, cancel; no explosion/realistic violence.
- Render effects inside room bounds, not entire map. Do not damage doors/furniture or activate physics impulses that disrupt layout. Keep effect readable in Hunter outline view without revealing Hiders until legitimately tagged/scan.
- If a sweep tags final Hiders and all locked Hiders were confirmed Hunter tags, Hunter wins once. If others forfeited, no-contest rule governs. Do not award +1 per tag or per victim.

### Scythe controls and HUD
| Platform | Slash | RoomSweep | Scan |
|---|---|---|---|
| Keyboard/mouse | Left click (or existing attack bind) | E (if free) | Q |
| Gamepad | Right trigger | Right bumper (if free) | left bumper |
| Touch | Large Slash button | Separate clearly labeled Room Sweep button, visually distinct / cooldown | separate Scan |
No Gun Shoot button while Scythe selected. No fire binding left attached to scythe and vice versa. Avoid simultaneous control invocation due to duplicated Tool.Activated/ContextAction listeners. Room sweep button displays readiness and "Enter a room" state from server-derived eligible context if provided; don't trust local room membership to authorize. Add accessibility labels, cooldown text, non-color-only readiness. Do not add paywall or store button.

## 5. Required tests (see full matrix)
Centered shot, near-edge assisted shot, clear miss, wall/closed doorway, open doorway, stacked floors, malformed aim, Hunter outside scan shoot blind, fast hold, touch tap/hold/release, gamepad trigger, spam, stale round, dead target, multiple targets in line, concurrent final tag, wrong weapon, 2-win Scythe locked/3 unlocked, melee front vs behind/cover, sweep same-room 0/1/2/4 targets, room boundaries, adjacent floor, leave windup, Hider enters/exits mid-windup, cast at deadline, no props affected, final sweep award once, cleanup/reconnect.
