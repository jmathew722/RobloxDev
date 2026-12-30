# 03 • Gun cadence, aim and movement

## One trigger path

All enabled inputs feed one per-equipped-weapon controller. Mouse and gamepad retain their existing immediate press semantics. Only the right-side touch uses the short hold threshold. A mobile Gun hold never forces camera lock, root facing, an aim-down-sights state or a lower movement speed. Remove unintended movement changes at their source. Avoid compensating by forcibly resetting WalkSpeed each frame, which would erase valid freezes and slows.

1. Use the existing render step after camera motion to obtain the reticle ray. Compute the viewport point from the actual reticle center. In centered mobile play this is the center of the camera viewport, independent of finger position. Respect third-person offset and existing first-person behavior.
2. Update desired aim on camera change, send bounded shot requests only while held. Prefer retaining the established authoritative fire path. If adding a scheduler, use a single trigger deadline, one shot per due tick, phase-preserving interval of 1/3 s and no catch-up burst. Clear trigger on release. Avoid separate task loops per touch. Multiple presses cannot reset the server weapon rate.
3. Validate equipped Gun, owner, match, phase, generation, finite normalized aim, allowed muzzle and cadence server-side. Keep cooldown across releases and input-device switches. For per-shot networking accommodate frame jitter with the existing authoritative schedule or a bounded one-slot buffer. Cancel unsent buffered work on release and expiry. No repeated blind server shots from a missing stop event. If maintaining a held-fire protocol, bound its lifetime with refreshed input, reliable stop and immediate invalidation on loss of eligibility.
4. Server derives muzzle from the real rig and rechecks solid obstruction from muzzle to intended hit. Respect upgrades, Skull width, ordinary hitboxes, occlusion and Protect. Preserve aimed blind fire, but disable any target-based aim assistance or hit direction indicator that reveals positions during blackout. Do not route paid upgrades through client input.
5. Recoil is cosmetic and additive, limited and decaying within the existing camera system. Do not restart a tween that fights pan on every bullet. Cosmetic effects must not stall control. Reuse emitters and clean up tracers. Never load a mesh or wait on server confirmation in the camera callback.

## Correct speed composition

Read existing authoritative base, stat and active ordinary movement modifiers. Compute once from sources. A legitimate hard root or freeze wins. Otherwise apply existing buffs, then a single bomb factor of 0.8 for the main Beast in range. Shooting and Flashbang multiply by 1. Do not repeatedly multiply the last speed or divide it back on exit. Remove the source by device ID and recompute from currently active modifiers. Never apply bomb slow to Hiders.

| Controlled trial at base 16 | Expected speed |
|---|---|
| Gun held, no effect | 16 |
| B Circle active, Gun held | 20 |
| Bomb only | 12.8 |
| B Circle plus bomb | 16 |
| Existing 2× Wallbreaker alone plus bomb | 25.6 |
| Hard freeze | 0 until legitimate release, then recompute |

## Performance proof

Use identical rig, map and device. Compare flat unobstructed trials with no modifiers for at least five seconds. Log actual displacement, target speed, camera delta, shot requests/acceptances, frame timing and modifiers. Reject an unexplained speed difference over 5% or any recurring control freeze. Use ten-second holds on stable networking. Target 30 accepted shots in ten seconds measured from first fire with an exclusive end. Investigate frame-bound losses or jitter. Rate cap remains 3/s sustained with no burst after stalls. Profile at 30 and 60 FPS and under latency. A released trigger may have an already submitted shot in flight, never a continuing stream.
