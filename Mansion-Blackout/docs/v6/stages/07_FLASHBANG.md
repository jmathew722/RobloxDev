# 07 • Flashbang and accessible vision masking

## Device

- [ ] Require the locked Flashbang Taunt on an eligible living Hider. Reuse the same valid-site check. Reserve one use on that actor's encounter record, independent of bombSpent. Allow different equipped Hiders to place separate devices. Do not root the caster.
- [ ] Show the stationary warning and larger ring immediately, including to the main Beast. The device stays at placement while the player moves. People can flee or enter before detonation. A normal caster elimination does not undo a committed placed device if the round remains live. Cancel on round termination.
- [ ] At accepted time + 2.0 seconds snapshot eligible positions once. Apply the appropriate sensory effect only to those in range at that instant. Someone walking out after impact stays affected. Someone arriving afterward receives nothing. No health damage, movement penalty, role change, stun, automatic attack interruption or physical impulse.
- [ ] Main Beast gets opaque black until burst + 3.5. Hiders including caster, Mini and active Angels in range get opaque white until burst + 3.0. Role at impact determines color. A still-playing transformed user keeps remaining duration. Clear on elimination, spectator switch or end. Bound updates to the correct character and encounter.

## Rendering order

The Beast's existing world renderer includes white outlines. Setting scene light to black alone leaves Highlight and screen markers visible. Use the local visual-state owner, temporarily suppress tracking displays and draw a full-bleed solid layer over all world output. Hide highlights, names, 3D markers, custom viewport content, silhouettes, beam guides, target reticles, Alert indicators, aim assist, direction markers and spatial damage indicators. Do not destroy the grant ledger. Apply equivalent white coverage to other affected roles, including Angel tracking. No black-outline contrast through the mask.

Place only essential non-positional action buttons and Roblox navigation above the world mask as needed to allow play. No permanent HUD. The mask must not consume input. Use a non-interactive decoration with no activation binding, modal behavior or selectable focus. Exclude it explicitly in custom touch hit testing and test that actual camera input passes through. A held Gun stream, thumbstick, camera swipe, jump, ordinary Scythe, Flame charge, Fist contact and active power controls still work under their normal rules. New right-side touches during a mask remain valid. A pre-existing freeze or planting lock remains legitimate.

Use solid static coverage, a single replacement at impact and clean removal on expiry. No rapid flashes, pulsing exposure, repeated camera cuts or forced sound spikes. Offer an optional reduced-brightness opaque neutral fill for whiteout via lobby accessibility settings with identical occlusion and duration. Default is white. Do not expose the world through the alternative. Extend only the expiry for overlapping masks, no stacking or repeated strobe. If a second pulse arrives after role conversion retain the first color during continuous coverage and apply the later end time.

## Clocks and restoration

Use endAt = max(activeEnd, burstAt + duration) for one existing continuous mask. Compare against synchronized server time locally. A player receiving a burst 0.4s late at t=2.4 has 3.1s of Beast blackout remaining. A message received after expiration does nothing. Store current version and clear by owner. An old cleanup task must not remove a newer mask. Track server sensory state for AI and target-dependent assists. A purely client-rendered mask cannot guarantee secrecy against modified clients. Minimize replicated extra information.

On expiry rebuild from current viewer role, camera and still-active grants. A scan cast during the blackout pays its standard cooldown and expires normally. Display it only for any time still valid. Never restore a screenshot or cached list from before impact. No stale outline, fog, Lighting change or white frame survives lobby respawn. Test the first and last rendered frame at multiple frame rates. Compare world-only capture with the allowed control layer separately.
