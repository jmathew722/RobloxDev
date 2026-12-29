# 09 | Avatar restoration, Beast design and in-match presentation

## Restore actual player avatars

Remove the V3 forced noob appearance on human lobby and Hider characters. Trace the entire spawn pipeline for starter character overrides, forced BodyColors, stripped clothing, applied descriptions, account appearance settings, post-spawn cleanup, camera rigs and delayed avatar loaders. Preserve legitimate user accessories, layered clothing, skin colors, face, proportions and supported character animation settings. Prefer Roblox's own character-loading workflow. If a custom rig is necessary, use the supported applied HumanoidDescription or player description path verified against current Roblox documentation. Do not mix two competing spawn owners.

Store a valid original human description before applying any Beast costume. On lobby return use the actual account appearance or safely cloned original. Never cache a converted Mini as the player's normal outfit. A slow avatar callback must verify user, actor generation, expected role and map before applying. If appearance loading fails, keep a temporary safe rig, retry boundedly and avoid replacing the player's later Beast form. Human players in the lobby keep their own avatar regardless of chosen shop preview. Use a separate preview model. Nonhuman lobby actors can use a distinct original NPC design.

Use a consistent gameplay body proxy driven by the real root for everyone. Identify supported rig sizes, preserve reasonable root height and animation handling, and test accessories extending beyond canonical bounds. Hats, wings, layered clothing, hair and visible personal items cannot make someone easier to tag or invisible to a valid collision. Exclude effects and decorative accessories from queries and proximity. Preserve camera height and navigation around low doors. The main Beast's ordinary vision must hide complete personal avatars, including late-added accessories, display names, cast shadows, decals, overlays, trails and equipped syringes. Fail closed while a new model loads. A timed grant shows a minimal approved outline only.

## Beast art direction

Keep V4's original hooded silhouette and all earned Default, Fire, Ice and Electric variants. Strengthen recognition with a high split collar, asymmetrical mantle, sculpted hood, recessed mask, bright eye slits and a restrained chest sigil. Use charcoal and aged silver on Default. Give Fire narrow amber seams, Ice cool cut facets, Electric indigo edging with small timed arcs. Match existing mansion materials. Preserve silhouette readability at distance without an oversized model, glowing room lights, constant camera shake or paid-stat differences. Build original project-owned parts or approved models. Give idle a slow breathing pose and one clear shoulder shift on approach. Keep the successful monochrome architectural camera for the person playing Beast.

Mini is a compact cousin of this design with paired short trailing wisps and a unique broken-line ring. Angel keeps the human identity with translucency, articulated wings and a soft rim. Use one animation owner per character. Implement shout, palm punch, hold/throw, Mini transition, alert pulse, Angel transformation, wing beats and protection using original animations or procedural joints. Record asset provenance, approval and observed playback. If using owned custom rig assets, verify permissions for the final creator account. Keep cues short and audible under the existing suspense music. No newly added music required.

## In-match screen contract

Hide all permanent game-owned UI when play starts. Disable top dock, stats, challenge cards, shop, trophy balance, roster, map name, countdown, role label, permanent remaining-player count and Hide UI toggle. No invisible full-screen input-capturing frame should remain. The black Beast viewport and world outlines are gameplay rendering. Keep those mounted separately from the UI visibility root. Do not interfere with platform safety, menu, accessibility or chat controls. Disable the game's default Backpack display if it duplicates custom weapon actions, restoring its prior state at lobby return.

| Scene | What remains |
|---|---|
| Lobby and intermission | Own avatar, Stats, Taunt Roles, Beast gear, Challenges, Add Bot, Practice role choice, Shop, Spectate where eligible |
| Plain Hider | Clear play area, native movement and contextual world cues |
| Shout & Slap | Scream and Punch buttons with cooldown and remaining pips on the buttons |
| Extractor | One ready/throw action. Brief aim bar, trajectory and cancel while aiming. Three progress pips on the control |
| Mini | Alert with remaining cooldown, own ring and granted target marker |
| Armed Hider | Angel button with diminishing 15s arc |
| Angel | Protect with cooldown, movement controls, nearby ring and private location markers |
| Main Beast | Necessary equipped actions, reticle and ability-specific feedback. Fist has no fake attack. Flame meter attaches to the fire control during charge, fire or recharge |
| King duel | Punch only with transient hit feedback. No other powers or passives |
| Spectator | Essential authorized previous, next and exit controls. Respect per-role vision |
| Results | Outcome and reward breakdown, challenge progress or completion check. Restore lobby after results |

Prefer small rings inside action buttons for cooldowns and one-shot transient feedback, for example a shield glint on successful protection. Keep the existing danger sound and in-world circle, avoid permanently mounting banner text. Provide input-equivalent cues for muted players. Keep controls usable with readable text and generous touch hit areas around native joystick/jump zones. Test gamepad transitions and focus. Native mouse/touch activation handlers must feed one action router. Inspect GuiService insets, actual layout, long labels and safe areas.

### Suggested action mapping

Q/E on keyboard, accessible face/shoulder buttons on controller and right-thumb touch actions can be reused by role. An Angel rising or descending must not also trigger Protect. Cancel aiming via secondary input or the displayed contextual cancel. Use one action set per role revision. On transition release captures, stop ongoing fire/aim, clear modal focus, unbind the old inputs and bind the new set once. No command while typing in chat. Verify holding an existing button through a role conversion cannot immediately consume the new ability.

## Performance and acceptance

Check personal avatar to Beast to lobby, personal avatar to Angel to lobby and personal avatar to Mini to lobby. Test two clients with different appearance loads. Profile large layered avatars, low visual quality, streaming and controller/touch. Capture before/after immediately on entry, at 3s, after obtaining a new accessory and after cleanup. Show that the only permanent game elements left in Hunt are genuine action controls and authorized world rendering.
