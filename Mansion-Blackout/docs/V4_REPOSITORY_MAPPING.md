# V3 to V4 mapping

Baseline: commit `7903401`, live place version 15. V4 extends the V3 modules; nothing was replaced wholesale.

| V3 | V4 |
|---|---|
| `ProfileRules` schema 3, `winCredits` | schema 4: `trophies`, `hunterStats`, `ownedWeapons`, `ownedEarnedSkins`; V2 and V3 records upgrade in place |
| `ProfileService.buyFire` | one `spend` path for items and upgrades |
| `PassService` for Ice only | a small table of passes: Ice, Electric |
| `RoundMachine` awards wins | also draws the rare candidate once per human winner |
| `WeaponService` slash (`Melee`) | `Dash`; the slash is gone. The room sweep is unchanged |
| `ContactService` body checks | `WeaponService.touching`, shared by the Fist and the dash |
| `AbilityService` broke pieces itself | `DestructionService`, shared with the flame |
| `/dev` only | the same `DevService`, also reached from the Admin Room |

New files: `StatsRules`, `RewardRules` (shared); `FlameRules`, `AdminRules` (server rules); `FlameService`, `DestructionService`, `AdminRoomService`; `AdminRoomBuilder`; `PoseController`; `UI/Stats`, `UI/AdminDialog`.

Unchanged: maps, scan, circle, freeze, bots, spectating, the wheel's odds, Wallbreaker, the Beast's view.
