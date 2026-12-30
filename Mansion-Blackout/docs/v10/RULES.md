# V10 tuning contract

LOCKED = explicitly requested or deliberately preserved. PROPOSED = initial technical design subject to V9 baseline and playtest; do not present proposed values as user-specified.

| Mechanic | Value / rule |
|---|---|
| Seeker fist visible arms | LOCKED 2, restore prior successful animation |
| Fist visual size | PROPOSED 70–80% of prior screen-space size, adjust framing so hands do not obstruct aim |
| Fist continuous animation | LOCKED while attacking; alternate left/right with actual attack cadence, no damage change |
| Hider Scream boost duration | LOCKED 4.0s exactly |
| Scream speed multiplier and reveal/cooldown | LOCKED existing V9 values (discover, don't invent) |
| Hider Punch use limit | LOCKED 5 per round (round-based reset is interpretation) |
| Hider Punch damage | LOCKED exact existing per-hit damage and damage pipeline |
| Punch targeting | LOCKED automatic valid in-range Beast target; manual activation still required |
| Punch effective range | PROPOSED 4–5 studs from the Hider's authoritative combat origin; measure existing value and favor short melee reach; no through-wall hits |
| Punch miss behavior | PROPOSED accepted attempt consumes a use, even if target is absent/out of range; invalid/spam events consume none. Preserve existing consumption rule if one already exists and document |
| Punch attack interval | LOCKED existing cadence/cooldown |
| Angel standard speed | LOCKED unchanged |
| Angel slow speed | LOCKED existing slow-mode value, unless broken |
| Angel Slow | LOCKED tap toggles between Normal/Slow; normal default on entry unless existing intentional persisted convention |
| Angel brightness | LOCKED unchanged |
| Angel permitted space | LOCKED interior building only, including camera; no exterior/void view |
| Visual quality | Original/built-in/authorized textures; all map sizes; budgeted effects; preserve blackout visibility |

Avoid hard-coded values scattered across weapon, bot and HUD scripts. Authoritative shared config for balancing. Preserve V9 flamethrower 2s charge, 7s fire, Sweep 15s, burnable props, weapon models and distinct bots unless explicitly touched. Do not introduce new monetization or progression rules.
