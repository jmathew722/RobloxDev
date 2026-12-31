# V12 acceptance matrix
Evidence names are test modes in `docs/TEST_PLAN.md` and tests in `tests/`. V12 is not published by itself, so nothing here is from the live game.
| ID | Scenario | Expected | Result | Evidence |
|---|---|---|---|---|
| F01 | Aim Flashbang | Separate Throw visible; aim alone doesn't throw | PASS | `v12 flash`: aiming throws nothing, a separate button appears |
| F02 | Throw tap/mobile/desktop | One legal throw, camera controls intact | PASS (Studio) | `v12 flash`: two presses throw one; `crew` devices. Real phone: not tried |
| F03 | Range comparison | Medium range measurably longer; preview matches server | PASS | `v12 flash` at 8, 18, 28 and 34 studs: lands within 0.75 of the guide |
| F04 | Invalid throw/cooldown/wall | Existing legality enforced | PASS | `v12 flash`: a wall stops it; forged throws do nothing |
| D01 | Self-destruct activation | Server immediately protects accepted activation | PASS | `v12 guard` |
| D02 | Beast hits during fuse | No damage/ordinary kill | PASS | `v12 guard`: more than 20 hits of both kinds |
| D03 | Fuse completes | One explosion, mandatory self elimination | PASS | `v12 guard`: one blast, 5 of 10 health, planter out |
| D04 | Race/duplicate/reset | No resurrection, double detonation or stale invulnerability | PASS | `fields bomb`, `fields reset`, `v12 guard` |
| G01 | Gun baseline vs V12 | Harder forgiving aim; direct hits still work | PASS | rules "V12 gun": the same clean shots hit, fewer near misses do |
| G02 | Occluded/moving targets | Valid server hits, no wall/snap cheat | PASS | `v8 gun` 18, `fields gun` 8 |
| G03 | Other weapons/bot aim | No unintended damage/cadence/AI change | PASS | `v4`, `v12 scythe`, `v9 beast` |
| P01 | Flash Step walls/doors | Pass internal obstacles | PASS | `v12 phase`, `zones flash` |
| P02 | Plants/shelves/furniture | Pass props without snag | PASS | `v12 phase` |
| P03 | Stairs/floors/perimeter | Walk stairs, retain support, no void | PASS | `v12 phase`, `zones flash`: never out of the house |
| P04 | End phase inside wall | Safe legal recovery, other colliders intact | PASS | `zones flash`: put back beside the wall |
| M01 | Human roles movement | Both faster, measured corridor and agile transitions | PASS | `v12 move` |
| M02 | Modifier interactions | Role ratios/upgrades/boosts/slow/Angel retained | PASS | `v12 move`; rules for slows and speeds |
| M03 | Movement across layouts | Collision, stairs, camera and mobile stable | PARTLY | `v12 move`, `walk`; three maps in the map tests. Real phone: not tried |
| M04 | Animation | Original responsive run/strafe/jump/land | PASS | `v12 move`; rules for the gait |
| B01 | Beast visual size/detail | Intimidating, slightly bigger, texture and silhouette refined | PASS | `tests/visuals`; seen in Studio with V13 |
| B02 | All skins/hands | Rig/attachments and V10 two fists work | PASS | `v11 skins`, `v11 hands`, `v10 fists` |
| B03 | Hitboxes/weapon origin | Established mechanics unchanged | PASS | `tests/visuals`: hitbox parts unchanged |
| C01 | Dark red crystal | Existing good design preserved | PASS | `tests/visuals` |
| C02 | Other gems | Three unique recognizable original motifs | PASS | `tests/visuals`: three shapes, all different |
| C03 | Icons | Simple original symbols, legible in inventory/trade | PASS | seen in Studio with V13 |
| C04 | Gems/skins economics | Existing IDs/ownership/odds/trade preserved | PASS | rules for copies, odds and trades unchanged |
| K01 | Each skin elimination | Unique non-graphic tag effect, victim briefly visible | PASS | `v12 catch` |
| K02 | Living adjacent victim | No surviving player revealed | PASS | `v12 catch`: nobody still in the round is drawn |
| K03 | Duplicate/self kill/reset | Correct attribution, once per kill, cleanup | PASS | `v12 catch`, `v12 guard`: no effect for a self-destruction |
| W01 | Wall Breaker multiple obstacles | Break all eligible internal path objects/walls | PASS | `v12 break` |
| W02 | Stairs and essential geometry | Protected and traversable, no void | PASS | `v12 break`; rules "geometry" |
| W03 | Reset/concurrency | Restored template, no off-path destruction | PASS | `v12 break`, `trouble` |
| L01 | Overlapping stacked floors | No B Circle alert/bonus/arrow | PASS | `v12 floors` |
| L02 | Same floor radius | Existing entry semantics preserved | PASS | `v8 entry`, `v12 floors` |
| L03 | Shared stair/landing | Valid proximity allowed; unrelated stairs not | PASS | `v12 floors`: three pairs of places on a staircase |
| L04 | Bots/quest shared query | Same legal floor-aware membership | PASS | bots use `ProximityService`; the V13 quest asks it too |
| V01 | Designs all weapons | Recognizable original detailed model/material | PASS | `v11 hands`; Flamethrower seen in Studio |
| V02 | Scythe dedicated button | Tap dash only; right hold no dash | PASS | `v12 scythe` |
| V03 | Other weapons | Existing hold/camera controls unchanged | PASS | `fields gun`, `v4 flame` |
| V04 | Flame effect | Improved fire matching actual cone; 2s/7s unchanged | PASS | `v4 flame`: 2.0 s and 7.0 s; seen in Studio |
| E01 | Wall Breaker selected | Scan inactive/hidden; old remote rejected | PASS | `v12 break` |
| E02 | Scan selected | Wall Breaker inactive/hidden | PASS | `v12 scan` |
| E03 | Legacy data/ProBot | One canonical ability, ownership preserved | PASS | rules "abilities"; `v9 beast` |
| R01 | V9–V11 regression | Timing, skins, Angel, maps/data/AI unchanged beyond V12 | PASS | the whole list in V12_TEST_RESULTS.md |
| R02 | Repeated rounds and mobile | No leaks, crash or new severe performance issue | PARTLY | `trouble`; `soak` with V13. Real phone: not tried |
| R03 | Build/Studio/live tests | Actual results and blockers documented | PASS | V12_TEST_RESULTS.md |
| R04 | V12 Git checkpoint | Reviewed commit/push receipt or honest blocker | PASS | branch `V12`, pushed |
