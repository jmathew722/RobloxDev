# V4 implementation status

Updated 29 December 2026. Baseline: commit `7903401`, live place version 15. Test evidence is in [V4_TEST_RESULTS.md](V4_TEST_RESULTS.md); commit, push and publish are recorded in [V4_RELEASE_REPORT.md](V4_RELEASE_REPORT.md).

## Requirements

| ID | Requirement | Where | Status |
|---|---|---|---|
| R01 | Speed, Visibility, Hitbox 0 to 5, 5 trophies a step, 75 for all; Stats menu | `StatsRules`, `ProfileRules`, `ProfileService`, `UI/Stats` | PASS |
| R02 | Trophies separate from lifetime wins; V2 and V3 records upgrade once; Flamethrower 35 | `ProfileRules`, `Catalog` | PASS, except a real live record (not run) |
| R03 | 1% Ice, 0.5% Electric instead of that round's trophies; wheel unchanged | `RewardRules`, `RoundMachine`, `ProfileRules.award` | PASS |
| R04 | Electric Beast at 100 Robux, Ice at 10 | `Outfits`, `PassService`, pass 2134944651 | PASS, except a purchase by another account (not run) and the pass icon (owner) |
| R05 | Admin Room, barrier, code, max preview, practice only | `AdminRoomBuilder`, `AdminRoomService`, `AdminRules`, `DevAccess` | PASS |
| R06 | Scythe dash every 2 s, room sweep kept | `WeaponService`, `MovementService.dash` | PASS |
| R07 | Gun, exactly three shots a second while held | `WeaponRules`, `WeaponService` | PASS |
| R08 | Fist always punches, tags by contact only | `PoseController`, `ContactService` | PASS |
| R09 | Flamethrower: 3 s charge, 3 s flame, 5 s recharge, meter | `FlameRules`, `FlameService`, `UI/HUD` | PASS |
| R10 | Flame breaks inner walls and props, map restored each round | `DestructionService`, `MapService` | PASS |
| R11 | Shop, Stats, Admin and Spectate interface | `UI/*`, `HUDController` | PASS on an emulated phone |
| R12 | Balance, V3 regression, security | tests | PASS, except real devices (not run) |
| R13 | Commit, push, publish | [release report](V4_RELEASE_REPORT.md) | PASS: version 16 |

## Decisions the package left open

| Topic | Choice | Why |
|---|---|---|
| Electric and Ice for someone who already owns the skin | they get the trophies | nobody loses a reward |
| Room sweep cooldown | kept at 40 s | the package asks for 45 only if it proves too short; with a warning and one room it did not |
| Early release of the flame | still recharges 5 s | otherwise tapping would beat the limit |
| Letting go while charging | free | a mistake should not cost 5 s |
| Stats at 5 | walk 17 to 19.1, outlines 65 to 90 studs, gun tolerance 0.75 to 1.5, fist 0.15 to 0.25, flame half-angle 30 to 35 degrees | noticeable, never decisive |
| Animations | joints posed in code | no uploaded assets, so nothing to approve or lose |
| Admin code | `admin` works only for accounts in `DevAccess` | the code is public knowledge |

## Bugs found on the way

| Bug | Fix |
|---|---|
| On the largest map a player could fall through floors that had not loaded on their device (also in V3) | players are held until their device reports the whole house, 8 s at most |
| The dash travelled 12.6 studs, over its limit of 12 | the slide after the push is taken off; now 10.8 |
| The flamethrower pointed at the ceiling while firing | mounted along the arm |
| Empty stat steps and shop weapon pictures were hard to see | lighter steps, side view |
