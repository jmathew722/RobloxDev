# V3 implementation status

Last updated 29 December 2026. Evidence is in [V3_TEST_RESULTS.md](V3_TEST_RESULTS.md); the release itself in [V3_RELEASE_REPORT.md](V3_RELEASE_REPORT.md).

- Baseline: commit `9fbb8c2` on `main`, live place version 10
- Saved data: V2 records (`schemaVersion` 2) are upgraded in place to 3
- Ice Beast pass: **not created**. `Config.IcePassId` is 0, so the shop says "Unavailable" and Ice cannot be bought

## Milestones

| | Milestone | Status |
|---|---|---|
| V3-0 | Audit and baseline | done |
| V3-1 | Actors, cap of 5, qualifying and practice rounds | done |
| V3-2 | Profile upgrade, wins and credits, unlocks, Fire | done |
| V3-3 | Boost and Freeze circles, one owner of movement | done |
| V3-4 | Fist, Wallbreaker, real destruction | done |
| V3-5 | Blocky figures, Beast, Fire and Ice outfits, pass check | done in code; a real pass purchase is BLOCKED until the pass exists |
| V3-6 | Bots, `/dev` | done |
| V3-7 | Compact interface, Hide UI, spectating, wheel | done, then reworked into drop-down menus at the owner's request |
| V3-8 | Tests and fixes | done; what was not tested is listed in the test results |
| V3-9 | Commit, push, publish | done, live version 14 |

## Requirements

| ID | Requirement | Main files |
|---|---|---|
| R01 | Compact top strip, Hide UI | `client/UI/HUD`, `client/Controllers/HUDController` |
| R02 | Spectating | `server/Services/SpectatorService`, `client/Controllers/SpectatorController` |
| R03 | Boost circle: generic warning, 1.25x | `server/Services/ProximityService`, `server/Logic/CircleRules` |
| R04 | Freeze circle, 5 wins, 2 s | same, and `MovementService` |
| R05 | Blocky Hiders, original Beast | `server/Services/AvatarService`, `shared/Outfits` |
| R06 | Fire 10 credits; Ice 10-Robux pass, looks only | `server/Services/ProfileService`, `PassService`, `shared/Catalog` |
| R07 | One bot per click, 5 in total, real behaviour | `server/Services/BotService`, `server/Logic/BotRules` |
| R08 | `/dev` for the creator, practice only | `server/Services/DevService`, `DevAccess` |
| R09 | Wheel every third qualifying round, 60/25/9/5/1 | `shared/WheelRules`, `server/Logic/RoundMachine`, `client/UI/Wheel` |
| R10 | Fist, 10 wins, true contact | `server/Services/ContactService`, `server/Logic/ContactRules` |
| R11 | Wallbreaker, 7 wins, 2x speed, breakable map | `server/Services/AbilityService`, `MapService`, `shared/MapLayout` |
| R12 | Data safety, V2 behaviour kept | `shared/ProfileRules`, `server/Services/ProfileService` |
| R13 | Commit, push, publish | release report |

## Left for the owner

1. In Creator Hub, create a game pass "Ice Beast" for this experience at 10 Robux and put it on sale.
2. Put its number in `Config.IcePassId` in `src/shared/Config.luau`, rebuild and publish.
3. Test the purchase once in the live game. Only a published game can.
