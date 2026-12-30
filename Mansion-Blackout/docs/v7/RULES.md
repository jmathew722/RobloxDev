# V7 • Binding requirements and explicit defaults

## Final creator decisions

| Item | Category | Permanent purchase | Gameplay |
|---|---|---|---|
| Flash Step | Seeker weapon | 10 trophies | Passive. Zero weapon damage. No attack button. 1.5× movement speed. Phase through interior walls. Stay supported on stairs and floors. A clearer environment and improved outlines while Hiders stay hidden. |
| Dead Zone | Beast circle | 20 trophies | Passive medium circle visible to the Beast and Hiders. Every full second of exposure deals 1/7 of maximum health, or 1/4 with Flash Step equipped. |
| Dash | Hider ability | Free by default | One forward burst through at most one logical wall or object. Shares the single Hider ability slot. No attack or damage. |

Use the final fractions above. Discard the earlier fifth and third. “Foot flash step” and “last step” refer to Flash Step. It is separate from King's Foot. Dead Tone means Dead Zone. Dash is separate from the damaging Scythe attack. Main Beast, Seeker and Hunter refer to the same actor. An owned item has no effects until locked in its correct slot.

## Open design choices, adjustable in one config

| Topic | V7 default | Meaning |
|---|---|---|
| Hider Dash price | 0 trophies | Grant access to everyone. Keep the previously selected role, including None. Do not auto-equip. |
| Dash travel | 20 studs over 0.20 s | Horizontal forward direction from accepted character facing. Shorten at a blocker. Grounded use only. Cooldown is 8 s from acceptance. |
| Dash crossings | One authored obstacle group | A wall with trim or separate mesh pieces is one. A second distinct wall stops movement. Floors, stairs as pass-through surfaces, shell, ceilings, voids and restricted regions are never traversable. |
| Dead Zone radius | 20 studs | 40-stud diameter. Horizontal center distance, edge included, same playable floor and encounter. Ordinary partition walls do not stop it. |
| Exposure | First hit after a full eligible second | No entry burst. Partial damage remains after escape. Exit clears the unfinished second. Re-entry starts a fresh one. No passive healing. |
| Protect | Break exposure while shielded | No stored hit, delayed burst or restored HP. A fresh one-second interval starts when immunity ends. |
| Slots | One Hider Taunt. One Beast weapon plus one circle plus the existing regular ability selection | Own all permanently. Preserve existing compatible regular powers, passive perks and scan. A new circle replaces the previous circle. No simultaneous weapons or circles. |
| Flash Step without Dead Zone | Allowed, with an explicit lobby warning if no elimination source | Recommend a pairing and offer a deliberate equip shortcut if owned. Never auto-buy, silently change loadout or invent touch damage. |
| Environment visibility | Capped brighter low-light view, shorter sight distance than a Hider | Improve geometry, contrast and outline clarity without increasing player visibility. Preserve normal FOV initially. Respect authorized scan or reveal windows and Flashbang. |
| Speed order | Existing permitted movement ×1.5 once × legitimate temporary effects | Freeze or a true root wins. Honor any established safety cap, and reconcile it with the promised 1.5× baseline. No multiplying last frame's value. |

## Loadout decision table

| Main weapon | Selected circle | Weapon result | Circle result |
|---|---|---|---|
| Gun, Fist, Scythe or Flamethrower | Dead Zone | Existing attack behavior and cadence | 4 of 28 HP per eligible second |
| Flash Step | Dead Zone | Passive mobility and enhanced map only | 7 of 28 HP per eligible second |
| Flash Step | Default B Circle | Passive mobility only | Existing alert and speed semantics only. No new damage |
| Flash Step | Freeze circle | Passive mobility only | Existing freeze semantics only. No new damage |
| Other | Other | V6 behavior | V6 behavior |
| Mini Beast or Angel | None inherited | Existing support abilities | Cannot own the main Beast's active zone |

Dead Zone never inherits an entry freeze, 1.25× B Circle speed or a permanent target reveal. Do not remove existing non-directional proximity audio if independent. Self-Destruct and Flashbang are Hider Taunts and cannot be equipped alongside Dash. A shield from another player's Angel can still apply.

## Exact health contract

The existing main Beast retains its separate ten-unit punch model. A living Hider's logical maximum is 28 units for this table. For another canonical health scale, map the exact fractions to one authoritative fixed-point representation. Ordinary legal instant eliminations remain instant. No client heals. No `Humanoid` regeneration accidentally restores partial exposure damage.

| Full eligible seconds | Normal remaining units | Paired remaining units |
|---|---|---|
| 0 | 28 | 28 |
| 1 | 24 | 21 |
| 2 | 20 | 14 |
| 3 | 16 | 7 |
| 4 | 12 | 0, resolve once |
| 5 | 8 | Eliminated |
| 6 | 4 | Eliminated |
| 7 | 0, resolve once | Eliminated |

If a normal Hider remains inside for 2.90 seconds, leaves for two seconds and returns, 20 units remain and five further full seconds are required. Two separate 0.9 s visits yield zero damage. A paired Hider with 7 units who leaves at 3.99 s survives until another full eligible second. These examples assume no shield, other hit or terminal event.

## Earlier features to preserve

- V5 Angel arms near the main Beast for 15 seconds. A lethal Dead Zone tick is a Beast-caused elimination, so it can trigger Angel. An active Angel cannot take another tick. Protect still lasts five seconds with the existing cooldown. The last living Hider converting may still end the round.
- Mini conversion clears former Hider exposure. Friendly Mini is exempt. Alert, Scream and scan can reveal only permitted targets for the correct remaining time. Normal enhanced map visibility never locates Hiders.
- V6 bomb slowing applies to the Beast even while phasing. Blast damage still takes half main Beast maximum health. A lethal tick against an armed planter interrupts a still-pending bomb like another legal Beast elimination. A Flashbang mask hides the enhanced map and ring, without suspending physics, cooldowns or Dead Zone.
- Practice uses the same mechanics and existing no-progression rule. Keep the King's Challenge isolated with its regular Gun robot and Punch-only Hider. Preserve King bonus, Wild streak, wheel, skin odds and purchase receipts in ordinary rounds. Skull never widens the field or lengthens Dash.
- A Dash may take a user out of danger but grants no invulnerability. Resolve the real approved trajectory when a hazard is due. A mid-dash death, freeze or role change cancels movement safely.
