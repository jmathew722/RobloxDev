# 02 — Restore smaller two-arm Seeker fist animation

## Requirements
Keep the previous appealing attacking fist animation with both arms. Replace the V9 one-hand presentation with two small fists in the Seeker viewmodel. Other weapons remain unchanged. This is not the Hider Punch ability.

## Design and implementation
- Locate previous working arm model, animation tracks, joint rig and timing. Restore that animation and reuse the current Beast skin color/material/appropriate clothing. If history or asset is unavailable, reconstruct an original equivalent alternating left/right jab from existing rig and record that fallback.
- Use both hands/forearms in lower-left and lower-right of camera, compact symmetrical idle stance, center unobstructed. Start at 70–80% previous apparent size, not a permanent global scale change to character limbs. Tune per viewport/FOV (including narrow mobile portrait if game supports it) and keep HUD/crosshair/touch attack input free.
- When attack is held/active under existing controls, run continuous alternating punches, e.g. left extend/retract then right extend/retract. Sync visual strikes to valid weapon attack cadence. If weapon supports click attacks, each accepted activation triggers one strike and continuous animation only during legal held attack. Do not add extra damage, change range or attack rate, invalidate cooldown, or auto-attack while idle.
- Reuse existing first-person viewmodel adapter. Cosmetic camera arms are noncolliding/nonqueryable, no server hitbox, no hidden actor data. Retain colored appearance through Seeker blackout only for the permitted own viewmodel.
- Prefer stable animation tracks or pooled transforms with smooth easing, not per-frame model clone. Avoid clipping, heavy camera shake, excessive screen coverage and broken skin attachment on equip.
- Cancel/return to idle promptly on release or interruption; cleanup on weapon switch, spectator transition, respawn, death, round end, focus loss. Exactly one local model with two visible arms; no duplicate old single-arm instance.
- Test old/new animation comparison, every supported Seeker skin, left/right cadence, long hold, rapid release, different FOV/screens, attack hits unchanged, and unchanged appearance of flamethrower/scythe/other weapons.
