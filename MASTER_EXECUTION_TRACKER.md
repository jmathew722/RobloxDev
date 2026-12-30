# Master execution tracker: V7 and V8

Marks: `[ ]` pending, `[~]` in progress, `[x]` completed and verified, `[!]` blocked, `[F]` failed. The single cases, with evidence for each, are in `Mansion-Blackout/docs/V7_TEST_RESULTS.md` and, for V8, `V8_TEST_RESULTS.md`.

## V7

| | ID | Requirement | Needs | Main files | Evidence | Left open |
|---|---|---|---|---|---|---|
| [x] | V7-00 | Audit, separate copy, V6 Gun checked | V6 | docs/V7_MAPPING.md | `fields gun` 8 | |
| [x] | V7-01 | One order of events | 00 | RoundService, RoundMachine | rules, `mates` 12 | |
| [x] | V7-02 | Flash Step 10, Dead Zone 20, Dash free | 01 | Catalog, ProfileRules, Store | `zones shop` 15 | Rejoin with a real save |
| [x] | V7-03 | Flash Step: speed, inner walls | 01 | FlashStepService, MovementService | `flash` 20, `alone` 16 | |
| [x] | V7-04 | Clearer sight | 03 | VisionProxyRegistry | `flash`, looked at | Picture series |
| [x] | V7-05 | Dead Zone clock | 01 | ZoneRules, ZoneService | `drain` 17, `last` 8 | |
| [x] | V7-06 | Ring and own gauge | 05 | ZoneController, Gauge | `drain` | |
| [x] | V7-07 | With Angel, bomb, protection | 05 | RoundService | `mates` 12 | |
| [x] | V7-08 | Dash route | 01 | DashRules | rules, golden distances | |
| [x] | V7-09 | Dash movement | 08 | BurstService, MovementService | `dash` 18 | |
| [x] | V7-10 | Dash controls | 09 | RoleController | `dash` | Real pad |
| [x] | V7-11 | Bots | 05 | BotService | `brains` 3, `bots` 6, `solo` 54 | |
| [x] | V7-12 | Tests and regression | all | tests/ | V7_TEST_RESULTS.md | `crew angels` |
| [x] | V7-13 | Readiness review; no publishing | 12 | docs/V7_STATUS.md | pushed, remote read back | |
| [!] | V7-HW | Real phone and gamepad | | | | Needs a person with the devices |

## V8

| | ID | Requirement | Needs | Evidence | Left open |
|---|---|---|---|---|---|
| [ ] | V8-00 | Baseline and mapping | V7 | | |
| [ ] | V8-01 | Head start 10 s, one clock | 00 | | |
| [ ] | V8-02 | Mobile combat | 00 | | |
| [ ] | V8-03 | Gun: 1 shot a second, real bullet, no walls | 01, 02 | | |
| [ ] | V8-04 | Entry arrows, scan 10 s | 01 | | |
| [ ] | V8-05 | Extractor aim and curve | 01 | | |
| [ ] | V8-06 | Hide interface, Trade button | 00 | | |
| [ ] | V8-07 | Movement and animation | 02 | | |
| [ ] | V8-08 | Mansion, lobby and Beast looks | 00 | | |
| [ ] | V8-09 | Skins and gemstones | 00 | | |
| [ ] | V8-10 | Gem effects and icons | 09 | | |
| [ ] | V8-11 | Trading | 09 | | |
| [ ] | V8-12 | Settlement and recovery | 11 | | |
| [ ] | V8-13 | Admin challenges | 03 | | |
| [ ] | V8-14 | Verification | all | | |
| [ ] | V8-15 | Commit and push; the owner publishes | 14 | | |
