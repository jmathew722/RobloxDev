# 01 — V4 product rules, balance numbers and preservation of V3

## 1. Carry-forward baseline
Prior V3 introduced compact top HUD, Hide/Show UI, actual Spectate, 3–5 combined human/bot roster, Compact/Medium/LargerMedium maps chosen at lock; standard blocky noob Hiders and original Beast outfits; 180s Hunt plus lobby/hide/results; default B Circle 1.25× speed near; Freeze Circle at 5 lifetime wins with 2s entry freeze; Wallbreaker at7 lifetime wins, temporary 2× upgraded base speed and interior destruction; original V2 Gun, Scythe, Fist at10; V3 free wheel and win-credit economy, Fire 10 credits, Ice 10 Robux guaranteed cosmetic, creator-only /dev Practice preview, bots Practice no durable rewards. Preserve actual working systems and original black/white outline Beast vision. Ordinary Hiders not visible to Beast outside authorized 20s-cooldown scan, including avatar effects, skin, weapons, animation and hidden sound/position data. V4 supersedes only explicit changes below. If actual implementation differs/has defects, audit and fix, document.

Use Beast/Hunter as same role, not a new role system. Hiders and Spectators unaffected by paid cosmetic/stats. One selected weapon, one B Circle class, one extra active ability (optional Wallbreaker), one skin, core Scan always available. Stat levels separate from loadout slots, locked at round start and applied only to Beast. No midround purchases/equip/level changes affecting active stats.

## 2. Progression and content catalog
| Item | Type | Exact requirement | Notes |
|---|---|---:|---|
| Gun | Weapon | Free | 3 accepted shots per second, hold |
| Scythe | Weapon | 3 lifetime wins | Primary forward dash, 2s cooldown; existing separate room sweep |
| Fist | Weapon | 10 lifetime wins | Always punch animation, real contact tag |
| Flamethrower | Weapon | 35 trophies | One-time permanent earned purchase; charge/energy/cooldown |
| Boost B Circle | Class | Free | Generic proximity, 1.25× upgraded base |
| Freeze B Circle | Class | 5 lifetime wins | 2s freeze on eligible entry, no boost stack |
| Wallbreaker | Extra ability | 7 lifetime wins | 2× upgraded base temporary, eligible interior destruction |
| Scan | Core | Free | V2/V3 existing timed reveal, exact 20s cooldown |
| Default Beast | Cosmetic | Free | Original distinctive Beast |
| Fire Beast | Cosmetic | 10 trophies | Permanent earned purchase |
| Ice Beast | Cosmetic | Free 1% rare candidate OR existing 10-Robux game pass | Guaranteed shop purchase separate from free draw |
| Electric Beast | Cosmetic | Free 0.5% rare candidate OR 100-Robux game pass | Original appearance only |
| Speed / Visibility / Hitbox | Stats | 5 trophies each level | Each 0–5, no paid shortcuts |

Trophies = previous spendableWinCredits, **not lifetime wins**. Each confirmed eligible human winner earns the V3 round amount (normally 1, wheel amount 1–5 every third qualifying completion) as lifetime wins, and normally equal Trophies unless a new rare skin replaces trophies. Lifetime count monotonically grows, threshold unlocks preserved. Buying 15 stat points costs 15×5=75 trophies; Fire10, Flamethrower35 cost separately; if purchasing all three categories total earned-spend cost 120 trophies (75+10+35), not counting starting free or earned drops. No trophies bought for Robux. Paid cosmetics confer no power, stats or improved drop odds. Developer max state temporary in non-progressing Practice.

## 3. Proposed stat tuning (not creator-fixed except 0–5 and cost)
Balance should be mild and meaningful. Keep all constants in validated Config. Existing V3 actual base speed and render range may be deliberately tuned; adapt formulas to actual values, record measured tests. Initial values below are **proposed**:
| Stat level | Speed multiplier of base | Example if base17 studs/s | Outline view distance (if base65) | Gun forgiveness bonus vs level0 |
|---:|---:|---:|---:|---:|
| 0 | 1.000 | 17.00 | 65 studs | +0.00 studs |
| 1 | 1.025 | 17.43 | 70 | +0.15 |
| 2 | 1.050 | 17.85 | 75 | +0.30 |
| 3 | 1.075 | 18.28 | 80 | +0.45 |
| 4 | 1.100 | 18.70 | 85 | +0.60 |
| 5 | 1.125 | 19.13 | 90 | +0.75 |

Speed upgrades base only, then MovementModifierService priority Freeze/staging → Wallbreaker2× → Boost1.25× → upgraded base. No multiplying boosts together, no repeated acceleration. Max at example base17: level5 upgraded19.125, Boost23.90625, Wallbreaker38.25. During Scythe dash, use bounded separate dash movement action, not compounding all speed stats into a teleport. Visibility increases environment outline/view range only, not normal Hider reveal through walls or ordinary silhouettes. Scans remain exactly existing cooldown/duration/rules. Hitbox adds bounded virtual tag forgiveness to ranged checks and very small contact/dash/flame edge tolerance, never increase real avatar collider, never permit wall/floor tags or extend Fist into ranged attack. Actual cap derived from verified V3 dimensions; see detailed stat/weapon docs.

## 4. Proposed weapon and effect tuning
| Parameter | Default | Creator fixed? |
|---|---:|---|
| Gun accepted fire rate | **3/s** | Yes |
| Gun cooldown | **1/3s** | derived from exact rate |
| Scythe primary dash cooldown | **2.0s** | Yes |
| Scythe dash movement length | 10–12 studs initially | No; tune actual layout/rig |
| Scythe dash duration | 0.30s | No |
| Scythe dash recovery | 0.15s separate from movement; 2s start-to-start maintained | No |
| Scythe secondary room sweep | preserve V3 actual cooldown/telegraph; propose 45s minimum if existing too short | No |
| Fist contact | actual body contact, no active attack action | Yes |
| Fist loop cadence | original 0.6–0.8s animation loop | No |
| Flamethrower unlock | **35 trophies** | Yes |
| Flamethrower charge | **3.0s** uninterrupted valid held input | Yes |
| Full flame meter | 3.0s active emission; 100% → 0% | No |
| Recharge | **5.0s** from emission stop/depletion | Yes |
| Flame virtual range | 12 studs | No |
| Flame region | ~30° half-angle, short cone/swept bounded contact | No |
| Hider tag exposure | 0.35s continuous valid flame contact | No |
| Breakable exposure | 0.60s continuous eligible contact | No |
| Fire sampling | ~12–15Hz bounded while active | No |
| Flame destruction cap | max 6 authored breakable groups per firing segment | No |
| Original V3 scan cooldown | **20s** | previous binding |
| Hunt duration | **180s** | previous binding |
| Stats max / point cost | **5 / 5 trophies** | Yes |
| Ice and Electric candidate chance | **1% / 0.5%** | Yes |
| Electric pass configured base price | **100 Robux** | Yes |
| Ice pass configured base price | **10 Robux** | carry-forward |
| Admin in-game code | **admin** | Yes, not identity auth |

All timed behavior measured with authoritative monotonic server time, synchronized UI from timestamps. No client-supplied rates or duration. User phrase "not too OP" requires playtest. Do not silently change hard numbers; tune non-fixed range/duration/bonuses after actual tests. Use bounded shared movement/attack state, no simultaneous impossible abilities, no clipping through protected walls. Prefer short charge telegraph + limited fire + recharge, room sweep separate meaningful cooldown, Fist tight contact, Dash path wall checks, hitbox bonuses modest. 
## 5. Qualifying vs Practice and award timing
- Standard Qualifying mode: 3–5 ready eligible humans, no bots and no developer override, same V3 roster/role/phase/map rules. One Beast, remaining Hiders. Hiders still living at valid timeout are eligible winners, Beast only if all locked Hiders personally confirmed-tagged before deadline. No credit to eliminated, forfeited, spectator, disconnect without valid outcome, aborted/no contest. Existing V3 player/actor semantics, no fake UserIds.
- Practice: includes bots or trusted dev/max preview. No durable wins/trophies/reward skins/purchases via preview. Practice wheel visual may run separately but no actual reward draw or progression. Mark before lock and in results. All actual combat/stat effects can test, but no competitive privilege. Preserve human priority and maximum 5 total.
- Once valid result immutable, every third completed qualifying round selects shared wheel amount via V3 exact weights; otherwise 1. Individual rare candidate draws from uniform integer1..200 for each eligible human winner (Ice 1–2; Electric3; trophies4..200). One candidate per human award operation, receipt stable; no repeats, paid spins, rerolls or UI RNG. If candidate new skin, persist earned ownership and lifetime amount, add zero trophies; show rare result. Already owned via earned/platform confirmed => add usual trophies, no new duplicate item. Do not grant extra trophies AND new rare on same round unless creator changes rule. Practice no skin rolls. If pass ownership transient unavailable, resolve with trusted check where possible; independently earned reward valid without pass, record exact outcome, see rewards doc.
- Round lock captures stat/equipment, profile entitlement, mode; profile may update after finalized match, but no changing active round. Results show lifetime award, trophy award or earned skin, wheel status, saving/pending. 
## 6. Admin and safety
Password `admin` is intentionally known in-game challenge, not real security. Trusted creator/developer only may cross/activate. Server allowlist or verified owner/group authorization and lobby state, challenge token, per-user physical passage, rate limits. Central button sets *effective preview* all items+5 levels+skin previews only in Practice, no profile writes, no purchased pass state or permanent competitive advantage. Same source as /dev; toggle off/reset leaving. Ordinary player typing correct code cannot get access; explicitly disclose this interpretation. Protected lobby room never included in arena breakable registry. 
## 7. Acceptance value
An actually playable V4 within existing game: real shop/spend/upgrade, new rare ownership and verified pass, physical admin room with authorized click, responsive top/energy UI, 3/s gun, 2s dash, passive punch, charged flame with real safe wall destruction. Original V3 status/voice/vision/audio & bots/spectator unchanged. Actual gameplay tests across map sizes and input, and verified commit/push/publish target. Never equate these Markdown specs with actual implementation.
