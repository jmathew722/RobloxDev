# 04 — Visible weapons and Beast fists

## Goal
The Seeker can actually see their equipped weapon and attack motion in blackout, not a white outline. Weapons look like their equipped model/skin. Preserve vision limitations on environment/targets, and do not expose hidden targets by modifying global rendering.

## Work
- Audit every weapon registry entry and equip/unequip mechanism. Build a common local first-person weapon viewmodel adapter instead of a one-off flamethrower hack. Use existing models/animations, material colors, skins and attachments. On compatible third-person views maintain legitimate world weapon visuals for other actors as allowed by rules.
- Render a non-colliding, non-queryable camera-relative visual with no gameplay authority. Apply only to local equipped weapon. Use dedicated camera model or compatible render layer/proxy with non-white material appearance; keep it separate from the geometry outline system. Adjust near clipping, field of view, camera offset and device aspect ratios. Correct model orientation, pivot and scaling per weapon.
- For fists use existing Beast skin-colored/material-matched hand or forearm mesh, visible at lower-right of screen with an intentional idle pose. Target approximately 10–20% screen area (initial visual recommendation), avoid crosshair, attack zone and charge bar. Never show the whole Beast body in front of camera. Play a brief strike/retract animation synchronized with actual validated punch; no damage derived from the hand.
- Flamethrower shows actual tank/nozzle or equipped model, visible muzzle and stream; scythe swings or dashes with visible attack animation; every other equipped weapon has visible material and relevant attack motion. Use existing attack animations where available, safe tweens or original poses otherwise.
- Keep viewmodel stable with mouse, mobile camera drag, FOV change, jumping and dash. Light bob optional; avoid obstructing aim. No camera motion heavy enough to cause disorientation.
- Exclude own viewmodel from server raycasts, proximity checks, pathfinding, collisions and hitboxes. Avoid double rendering owner world weapon in first-person; restore visibility on role/equip/camera change. Do not change other players' outlines or reveal actors not allowed.
- Remove viewmodel, animation tracks, render-step callbacks and listeners on death, spectator switch, round end, character respawn and weapon swap. Ensure exactly one local viewmodel.
- If blackout uses a separate viewport, select a supported model/particle compositing approach. Preserve occlusion for world effects. Validate actual Studio output rather than assuming a parent or render layer bypasses blackout.
- Test all weapons with different Beast skins, mobile and desktop ratios, switching mid-attack, fists idle and strike, UI hide, spectator, death, reset, and blackout secrecy.
