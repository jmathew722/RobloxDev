# 03 — B Circle classes, movement modifiers, Fist and Wallbreaker

## 1. Shared rules
All powers belong to active Beast during locked Hunt only. Existing manual global detection remains available on 20s cooldown, 3s live outline/location reveal default, no ordinary Hider rendering outside authorized scan, no through-wall Gun/Scythe melee. Circle radius and hider suspense audio are existing V2 mechanics; upgrade them rather than duplicate a second detector. Use trusted actor records for both human and NPC.

Use central EffectiveMovement service to avoid speed overrides. Only one class equipped and one weapon, plus optional Wallbreaker. Test combinations incl. Fist + Freeze + Wallbreaker. Every action/trigger checks roundId, active map, phase, now<deadline, Beast current model generation, eligible Hider/target status, locked item ID and server entitlements already captured. Client only visual/intent. All tag outcomes go through one ledger. No permanent changes to player rigs or map template.

## 2. B Circle / default Boost class

### User-facing behavior
A visible radius ring centered on Beast follows them in ordinary Hider scene (respect occlusion; no global through-wall marker) and Beast outline renderer. If one or more living Hiders enter the same-floor ring, Beast sees generic "Someone nearby" and hears existing subtle ping, Hiders receive their own escalating heartbeat/music and danger indicator. **While at least one remains inside, Beast moves 1.25× configured base speed.** Once last Hider leaves or becomes inactive, speed returns to current effective unboosted state (or Wallbreaker if active). No boost outside Hunt. No exact count/identity/direction/location leak to Beast.

### Authoritative sampler
Reuse V2 ProximityService as source of truth, configured radius 20 studs, exit hysteresis +2, same-floor and vertical tolerance 8. Sample ~10Hz, each active Hider exactly once. Circle object noncolliding and nonqueryable, never blocks raycasts/contact/path. Determine floor from canonical Map/RoomService; authorized transition zones for stairs, no upper-floor false positives. Same-floor wall can produce generic alert, not physical tag. Maintain occupancy keyed by actorKey + current model generation, not Player list; bots qualify too.
```text
for each active Hider:
    valid = same round, valid character, alive, same floor, within vertical tolerance
    distance = horizontal distance(roots)
    if wasInside:
        inside = valid and distance <= Radius + ExitMargin
    else:
        inside = valid and distance <= Radius
    emit Enter if not wasInside and inside
    emit Exit if wasInside and not inside
    update private Hider danger/tier
nearAny = any(current occupants)
if nearAny changed:
    send generic Beast nearby state
if selected circle == Boost:
    set named CircleBoost modifier iff nearAny and valid Hunt
else:
    clear named CircleBoost
```
Immediate invalidation on status/round change (not delayed by sample). Rate-limit one-shot cues but maintain correct near boolean. Multi-Hider crossing does not stack: 1.25× whether one or four inside. If Hider forfeits/tagged while inside, remove immediately. If Hider crosses threshold during Wallbreaker, near state still tracks; effective speed remains 2× until Wallbreaker ends. Then if occupancy true use 1.25×, otherwise base. Test exact boundary, exit hysteresis, different floors, simultaneous enter/leave, character reset and round transition.

## 3. Freeze B Circle — free at 5 lifetime wins
Unlock threshold 5 verified in server profile or authorized dev-preview Practice. Select alternate circle in lobby/intermission; locked for current Beast. It retains shared ring, generic near alert and Hider danger audio but **replaces** default 1.25× boost with freeze on first entry. Do not combine classes.

### Entry condition and duration
A living Hider transitioning from outside→inside selected Freeze radius is frozen for **2.0 seconds** from authoritative entry processing timestamp (not UI duration). Initial sample at Hunt launch treats a valid already-near Hider as entry, but safe spawns should prevent unfair instant spawn hit. Freeze triggered per target independently. No client freeze request, no repeated extension on every sample. Same-floor through-wall proximity entry can cause freeze by deliberate circle semantics; walls still block contact/shots. Exiting ring after freeze begins does not shorten full 2 seconds (unless inactive/round ends). Immunity begins after thaw for 6 seconds (proposed). Must exit and re-enter after immunity to trigger new freeze. Staying inside never repeats. If Hider re-enters during immunity, show near feedback but no freeze; require another genuine exit/re-entry after immunity. Hysteresis prevents radius-edge spam.

```text
on ProximityEnter(actorKey, generation):
    if selectedCircle != Freeze or not eligibleHunt: return
    if target invalid or now < target.immuneUntil or hasActiveFreeze: return
    freezeId = unique token(roundId, actorGeneration, sequence)
    freezeUntil = now + 2.0
    MovementModifier.Apply(target, "CircleFreeze", freezeUntil, freezeId)
    FreezeState(target human only, freezeUntil)
    optional generic Beast cue "Hider frozen" (no target marker/count/direction)
    schedule expiration (or centralized timed effects loop)
on expiry:
    only remove matching current freezeId
    immuneUntil = freezeUntil + immunity
    recompute effective movement from current base + valid modifier state
on elimination/forfeit/round end/character change:
    clear freeze, timers, occupancy, immunity immediately; restore safe rig
```

### Actual immobilization
- Stop effective movement and jump (Humanoid WalkSpeed 0, JumpPower/JumpHeight as appropriate to actual rig) and pause bot movement/path goal. Suppress input locally for affected human, show readable top status "FROZEN • 2.0s", subtle original ice-lock visual/cue, never hide danger. Use server authoritative motion enforcement appropriate to Roblox character network ownership: validated freeze position and supported server ownership/constraints where needed. Test actual human-client movement attempts under latency; merely setting client WalkSpeed isn't enough. Avoid exploitable or janky effects: do not anchor permanently, teleport through walls on thaw, freeze camera unnecessarily or disable menu/spectate accessibility. If root anchoring/temporary ownership is used in current implementation, scope to actual model generation and restore original supported ownership/anchored state safely.
- Effective freeze blocks movement, not the timer or ability to look; no Hider attacks. Fist, Gun, Scythe can validly tag a frozen Hider if normal conditions met. Freeze alone is not elimination.
- NPC frozen status actually pauses navigation/brain movement until expiry; no bypass by repeated MoveTo. ActorService invalidation cancels frozen targeting and returns model to lobby or removes.
- Multiple Hiders may freeze simultaneously; Beast proximity feedback generic. Do not reveal frozen avatar outlines to Beast outside scan, including ice particles, sound directional cues, nameplates or frozen markers. Hider own visuals/normal spectator POV may show original freeze visual.
- Track target expiry server side; client display uses synchronized server time, expires even if lost thaw event. Use token/idempotent cleanup, ensure Hider not stuck after death/reset/role swap.
- Separate gameplay freeze class from cosmetic Ice Beast: Ice skin doesn't grant freeze and Freeze circle doesn't require paid skin.

## 4. EffectiveMovement modifier service
Only one trusted owner calculates active movement to avoid boost/freeze/Wallbreaker races. Capture role-specific base walk/jump from config/current rig, don't let clients set base or independent abilities write speed. Named modifiers with sources, actor generation, roundId and authoritative expiry. Pure rule:
```luau
-- illustrative, adapt to actual code
local function effectiveSpeed(base, frozen, wallbreaker, circleBoost)
    if frozen then return 0 end
    if wallbreaker then return base * 2 end
    if circleBoost then return base * 1.25 end
    return base
end
```
Examples base17: no near 17, Boost active 21.25, Wallbreaker active 34 even if Boost true, after wallbreak if near 21.25, no near 17. Hider base16 frozen 0 then 16 unless another approved modifier. No 42.5 speed from multiplying, no accidental double speed from same event, no clearing unrelated modifiers. Use priority for existing hide/staging lock (immobile), active freeze, wallbreaker, boost, base. In lobby restore proper standard avatar speed. Jump-related freeze restores actual prior legitimate configuration via recompute, not stale values. Movement sanity/teleport checks aware of active 2× Beast; don't flag valid boost, still block unauthorized speed/wall traversal. Apply only when value changes; no per-frame setting unrelated properties. ActorService tests role change and repeated enter/exit.

## 5. Fist — third weapon, 10 lifetime wins

### User-facing behavior
Fist is a *passive contact weapon*; no punch action, active attack button or range hit. Equip Fist as exclusive weapon (Gun/Scythe removed) in lobby at threshold. During actual Hunt, if living Hider makes physical body contact with Beast (whether Hider moves into Beast or Beast into Hider), Hider is instantly tagged/eliminated. Show compact "FIST • contact tags" status. Keep scan, B Circle and optional Wallbreaker available; no attack cooldown button. Use brief non-graphic supernatural tag flash/sound and remaining count. A hider touching Beast with Gun or Scythe equipped is NOT tagged by contact.

### Server contact service
Do not use unchecked `Touched` alone (false hits from accessories, stale model and client manipulation; high speeds can miss touch). Do not use V2 enlarged Gun hitbox or circle radius as Fist range. Create canonical body hulls for standardized rig from actual torso/root and limbs or a tight capsule/OBB representation; exclude cosmetics, skin effects, tools, ring, giant accessories and weapon. Use a small configurable ~0.15 stud tolerance for numerical/replication smoothing, not inflated reach. Test on actual R6-style rig. If player collision groups prevent physical body collisions in V2, valid overlap of canonical body hulls still constitutes contact. No wall contact false positives.
- While valid Fist equipped in Hunt, bounded server sampler ~15–20 Hz checks up to four living Hiders. Optional `Touched` events from body parts act as **hints** to schedule same server validation, not direct tag authority. Use server root/body location and actual intersecting/near-contact canonical hull geometry. For fast movement at 2× and server tick gaps, use bounded swept hull/relative motion between server-observed valid consecutive positions only if actual movement path plausible and no blocker; don't accept teleport crossing or wall penetration. Test high-speed contact; avoid missing due to discrete steps.
- Require living same-round actors/current character generations, validated inside active map, Hunt deadline not passed, Beast selected Fist. Same-floor/elevation constraints where bodies don't touch vertically; actual overlapping legitimate stair contact may count if clear. Confirm contact line/path against actual current solid walls, floors, closed doors, furniture; no Fist tag through wall even if expanded hull overlaps. Destroyed Wallbreaker wall legitimately no longer blocks after authoritative destruction.
- Collect current valid touch targets and commit through existing elimination transaction, once per Hider; if multiple physically contact simultaneously, allow atomic valid batch (no duplicate win). Do not use per-remote damage or client victim IDs. At exact deadline reject.
- No contact outside hunt, while spectator, dev preview still Practice, safe lobby/staging, reset/eliminated bot, wrong weapon. Never tag Beast, outsider, prop or spectator.
- Use actual Roblox spatial query APIs/filters supported by engine and project. Test body facing/pitch, standardized avatar/skin cosmetic collider exclusions, moving Hider, running Beast with Wallbreaker, stacked floors, near but not touching, thin wall separation, two simultaneous contacts, exact deadline and cleanup. Avoid default character physics fling.

## 6. Wallbreaker — additional active ability, 7 lifetime wins

### Intent and balancing
The creator requests a regular power that makes Beast twice as fast and lets Beast walk through/destroy walls and objects. Implement this as an independent selectable **Wallbreaker** active extra ability. Core Scan always available; Wallbreaker not a B Circle class/weapon. Free unlock at 7 lifetime wins. Default tuned duration 5s, 45s cooldown from accepted activation, first ready 10s after Hunt start, cap 24 breakable groups per activation; all tunable. Press UI button (keyboard E or R if conflict, separate from Scythe room sweep; gamepad permitted button, mobile separate) to activate. It immediately applies 2× base effective speed, shows clear countdown, and automatically clears eligible mapped obstacles in actual movement path during window. It does not use a client-provided wall target list. On expiry speed and special traversal stop, while legitimately destroyed segments stay absent for remaining round. Reset next round. If cap reached stop additional breaking; active speed may continue until expiry, surface "Break limit reached" feedback, never cross intact protected objects. No teleport or destroying the entire map by pressing button once.

### Protected vs destructible map
Audit all three actual V2 layouts; add authored breakable **interior** wall segments, selected doors and props (e.g. panels, tables, simple barriers), enough meaningful shortcuts, original visuals. Tag server-owned groups with stable `BreakableGroupId`, `BreakableKind` (InteriorWall, Door, Prop), active MapVariant/MapInstance id, and collision/vision members. Only explicitly allowlisted destructible groups may be removed. Preserve:
- outer arena boundary and world safety, lobby/Beast staging, spawn safety, floors/ceilings supporting other floor, load-bearing/stair safety geometry, required route anchors, inaccessible-map partitions, protected objects and player characters;
- canonical `RoomVolume`/floor partitions and immutable room ID metadata, even if interior visual divider is destroyed (room sweep stays based on defined original rooms; document this rather than accidentally merge every room);
- actual active map only; no source templates, other rounds, UI, assets or workspace outside arena.

This guarantees "walk through walls and objects" for intended interior breakable geometry, not out-of-map travel. Visually distinguish protected boundaries only if necessary (subtle motif) without revealing Hiders. Ensure breakable wall pieces not giant whole-floor model; remove grouped visible and collision components consistently. Keep enough original cover; test with all three maps and repeated activation.

### Trusted activation
```text
RequestAbility(roundId, Wallbreaker)
 -> cheap schema/rate limit
 -> active Beast, current round+model, selected Wallbreaker + entitled
 -> Hunt now < deadline, firstReady/cooldown, not active
 -> mark activeUntil = min(now + duration, deadline)
 -> nextReadyAt = now + cooldown
 -> generation token, reset activation break count
 -> add Wallbreaker speed modifier, replicate own ability state
 -> start bounded traversal checks
```
No user-specified speed, duration, origin, target groups or damage. Reject after expiry/role/deadline, wrong slot or unauthorized dev. No cooldown reset on reconnect/model swap. Active state cancellable only by actual lifecycle, not client request for refunds. Reject overlapping activation. Scan allowed during Wallbreaker per normal cooldown; Gun/Scythe/Fist use documented existing validation; no attack wall bypass based on active power alone.

### Traversal and destruction algorithm
- Pre-index breakable groups on map activation; maintain lookup from validated Parts/Models to group, protected registry, state Alive/Destroyed, round map identity. Validate IDs unique and members current map, no protected mixed members, collision/outline proxies correlated. Marking a client-created object or spoofed attributes must not authorize deletion.
- During active effect only, sample actual server-observed Beast root previous and current position (bounded ~15 Hz) and facing/velocity if useful. Use supported spatial query/swept box/blockcast or small broadphase with filter of breakable candidate volumes along **plausible movement path/short forward contact**. Use a small anticipatory contact distance (e.g. 2–3 studs + current path distance bounded by movement speed/tick) so block clears as Beast reaches it rather than requiring penetration. Don't destroy a wall far away because camera points at it. Validate proximity, exact same active map, unobstructed path to first candidate considering protected blockers and no other-floor hit; if multiple layers, clear first valid group then bounded followup in path with cap. Avoid passing through walls before server confirms.
- For a valid group, atomically mark Destroyed and increment activation cap; disable/remove collision/query for group and remove/hide visible parts, decals and outline proxy entries. Prefer deterministic round-local removal of original group instance and lightweight original noncolliding debris VFX (bounded pooled, not physical hazards). If destroy callbacks asynchronous, server state and collision must update atomically enough that next cast sees true geometry. Use physics engine-supported queries and server ownership for destructive action; no broad client noclip, no setting whole character/map collision off.
- Notify MapService/VisionProxyRegistry with stable group IDs/map revision so ordinary Beast environment outline removes destroyed walls instantly, no invisible collisions or stale white outlines. Existing full-screen viewport should reflect new doorway/open passage with dark occlusion correctly. Hider view replicated world sees broken visual. Bots invalidate affected cached nav paths and recompute boundedly, not every debris event. Hitbox raycasts use current genuine blocker state; before break wall blocks, after break open route permits normal shot/contact. Room IDs remain unchanged. Ring stays visually grounded; cover removal affects hiding fairly.
- Stop after activation expires, cap, actor invalid, round deadline/map change. All pending jobs generation-checked; no stale group references. If Beast inside disappearing group, avoid collision snapping; protected boundary cannot be opened. On expiry do not reinsert walls while actors occupy them: destroyed stays for round, restore entire template only after avatars safely moved out. No damage to live Humanoids directly from VFX. Avoid physics flinging and trapped players, verify map route viability after maximum destruction.
- If actual geometry cannot support selective destruction (monolithic mesh/terrain), create safe modular breakable panels/props or author cutout versions of internal barriers. Do not claim wallbreaker works if only speed effect, pretend client transparency or pass through all collision. Test actual movement and destroyed obstacles in Studio.

### Controls and feedback
Compact dock: "WALLBREAKER READY" or countdown, click/tap/gamepad, activation bar shows remaining duration. On press while disabled show reason, no client success before server ack. Beast animation/cue original, environment VFX unobtrusive. Hiders hear local original break cue when appropriate; do not reveal Hider positions to Beast outside scan. Preserve audio group mixing, mute options and generic warnings.

## 7. Required regression cases
- Circle boost with zero/one/four inside, exit/forfeit/last eliminated, same-floor wall vs upper floor, no stepwise accumulation, timer end.
- Freeze at wins 4 locked/5 unlocked; two simultaneous targets, exact 2s, no refresh inside, exit/re-enter immunity, Hider attempts movement/jump, bot pause, role swap and cleanup; no Beast Hider outlines from ice FX.
- Fist at 9 locked/10 unlocked, one weapon only, actual contact both directions, near miss, wall/floor separation, fast Wallbreaker run, duplicate touched, Fist vs Gun/Scythe, no active attack button, dead/spectator/no-Hunt ignored.
- Wallbreaker 6 locked/7 unlocked, valid ready activation, exactly 2× base speed even with Boost, duration/cooldown and first delay, real interior break/prop, protected outer floor and lobby, adjacent room geometry, max cap, source template intact, vision/nav/collision sync, Gun/Scythe blockers before/after, expiry mid-motion, abort/new map clean.
