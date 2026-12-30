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
