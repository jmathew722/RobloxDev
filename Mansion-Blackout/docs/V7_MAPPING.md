# V6 to V7 mapping

Baseline: commit `f5032f7`. V7 is the branch `V7`, in a separate clone.

| V6 | V7 |
|---|---|
| Four weapons, two circles, five Taunt Roles | Flash Step (`FlashStepService`), Dead Zone (`ZoneService`), Dash (`BurstService`) |
| Inner walls share the house's collision group | their own group, `InnerWalls`, which only a Flash Step Beast (`Phaser`) passes |
| `RoundService` ends rounds on time and by devices | `due()` settles the zone, then devices, then the zone again, in order of time |
| `MovementService`: walking, dash, slow | also Flash Step's 1.5 and `glide`, which carries a body during a Dash |
| The Beast sees white lines on black | with Flash Step also slate walls, up to 80 studs |
| Each shop shelf shows every item | shelves slide |
| `ownedCircles` was always empty | bought circles are kept there; profile schema still 5 |

New files: `ZoneRules`, `DashRules` (shared); `ZoneService`, `FlashStepService`, `BurstService`; `ZoneController`, `Gauge`.

Decisions: this game's Beast walks at 17, not the 16 of the examples, so Flash Step gives 25.5. The internal name of the Dash is "Burst", because the Scythe already had a "Dash".
