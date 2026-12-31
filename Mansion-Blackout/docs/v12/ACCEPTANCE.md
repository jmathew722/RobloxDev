# V12 acceptance matrix
Populate PASS/FAIL/BLOCKED with actual evidence. Studio-dependent rows require actual Studio/live evidence.
| ID | Scenario | Expected |
|---|---|---|
| F01 | Aim Flashbang | Separate Throw visible; aim alone doesn't throw |
| F02 | Throw tap/mobile/desktop | One legal throw, camera controls intact |
| F03 | Range comparison | Medium range measurably longer; preview matches server |
| F04 | Invalid throw/cooldown/wall | Existing legality enforced |
| D01 | Self-destruct activation | Server immediately protects accepted activation |
| D02 | Beast hits during fuse | No damage/ordinary kill |
| D03 | Fuse completes | One explosion, mandatory self elimination |
| D04 | Race/duplicate/reset | No resurrection, double detonation or stale invulnerability |
| G01 | Gun baseline vs V12 | Harder forgiving aim; direct hits still work |
| G02 | Occluded/moving targets | Valid server hits, no wall/snap cheat |
| G03 | Other weapons/bot aim | No unintended damage/cadence/AI change |
| P01 | Flash Step walls/doors | Pass internal obstacles |
| P02 | Plants/shelves/furniture | Pass props without snag |
| P03 | Stairs/floors/perimeter | Walk stairs, retain support, no void |
| P04 | End phase inside wall | Safe legal recovery, other colliders intact |
| M01 | Human roles movement | Both faster, measured corridor and agile transitions |
| M02 | Modifier interactions | Role ratios/upgrades/boosts/slow/Angel retained |
| M03 | Movement across layouts | Collision, stairs, camera and mobile stable |
| M04 | Animation | Original responsive run/strafe/jump/land |
| B01 | Beast visual size/detail | Intimidating, slightly bigger, texture and silhouette refined |
| B02 | All skins/hands | Rig/attachments and V10 two fists work |
| B03 | Hitboxes/weapon origin | Established mechanics unchanged |
| C01 | Dark red crystal | Existing good design preserved |
| C02 | Other gems | Three unique recognizable original motifs |
| C03 | Icons | Simple original symbols, legible in inventory/trade |
| C04 | Gems/skins economics | Existing IDs/ownership/odds/trade preserved |
| K01 | Each skin elimination | Unique non-graphic tag effect, victim briefly visible |
| K02 | Living adjacent victim | No surviving player revealed |
| K03 | Duplicate/self kill/reset | Correct attribution, once per kill, cleanup |
| W01 | Wall Breaker multiple obstacles | Break all eligible internal path objects/walls |
| W02 | Stairs and essential geometry | Protected and traversable, no void |
| W03 | Reset/concurrency | Restored template, no off-path destruction |
| L01 | Overlapping stacked floors | No B Circle alert/bonus/arrow |
| L02 | Same floor radius | Existing entry semantics preserved |
| L03 | Shared stair/landing | Valid proximity allowed; unrelated stairs not |
| L04 | Bots/quest shared query | Same legal floor-aware membership |
| V01 | Designs all weapons | Recognizable original detailed model/material |
| V02 | Scythe dedicated button | Tap dash only; right hold no dash |
| V03 | Other weapons | Existing hold/camera controls unchanged |
| V04 | Flame effect | Improved fire matching actual cone; 2s/7s unchanged |
| E01 | Wall Breaker selected | Scan inactive/hidden; old remote rejected |
| E02 | Scan selected | Wall Breaker inactive/hidden |
| E03 | Legacy data/ProBot | One canonical ability, ownership preserved |
| R01 | V9–V11 regression | Timing, skins, Angel, maps/data/AI unchanged beyond V12 |
| R02 | Repeated rounds and mobile | No leaks, crash or new severe performance issue |
| R03 | Build/Studio/live tests | Actual results and blockers documented |
| R04 | V12 Git checkpoint | Reviewed commit/push receipt or honest blocker |
