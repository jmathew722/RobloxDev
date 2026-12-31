# Master execution tracker: V7 and V8

Marks: `[ ]` pending, `[~]` in progress, `[x]` completed and verified, `[!]` blocked, `[F]` failed. The single cases, with evidence for each, are in `Mansion-Blackout/docs/V7_TEST_RESULTS.md` and, for V8, `V8_TEST_RESULTS.md`.

## V7

| | ID | Requirement | Needs | Main files | Evidence | Left open |
|---|---|---|---|---|---|---|
| [x] | V7-00 | Audit, separate copy, V6 Gun checked | V6 | docs/V7_MAPPING.md | `fields gun` 8 | |
| [x] | V7-01 | One order of events | 00 | RoundService, RoundMachine | rules, `mates` 12 | |
| [x] | V7-02 | Flash Step 10, Dead Zone 20, Dash free | 01 | Catalog, ProfileRules, Store | `zones shop` 15 | Rejoin with a real save |
| [x] | V7-03 | Map geometry: inner walls and stairs | 01 | MapVariants, FlashStepService | `flash` 20, `alone` 16 |  |
| [x] | V7-04 | Flash Step: speed, no attack | 03 | FlashStepService, MovementService | `flash` 20, `shop` 15 |  |
| [x] | V7-05 | Clearer sight | 03 | VisionProxyRegistry | `flash`: 80 studs, house drawn | Picture series |
| [x] | V7-06 | Dead Zone clock | 01 | ZoneRules, ZoneService | `drain` 17, `last` 8, `mates` 12 |  |
| [x] | V7-07 | Ring and own gauge | 06 | ZoneController, Gauge | `drain` |  |
| [x] | V7-08 | Dash route | 01 | DashRules | rules, golden distances | |
| [x] | V7-09 | Dash movement and controls | 08 | BurstService, MovementService, RoleController | `dash` 18 | Real pad |
| [x] | V7-10 | With Angel, bomb, protection and bots | 06, 09 | RoundService, BotService | `mates` 12, `brains` 3, `bots` 6 |  |
| [x] | V7-11 | Tests | all | tests/ | V7_TEST_RESULTS.md, `solo` 54 |  |
| [x] | V7-12 | Playtest with several people | all | tests/ | rounds 96, `beside` 15 | `crew angels`: run on V8, 25 |
| [x] | V7-13 | Readiness review; no publishing | 12 | docs/V7_STATUS.md | pushed, remote read back | |
| [!] | V7-HW | Real phone and gamepad | | | | Needs a person with the devices |

## V8

"Verified" here means in Studio or by the rule tests. The Mac's screen was locked, so a stage whose looks were never seen stays `[~]`.

| | ID | Requirement | Needs | Evidence | Left open |
|---|---|---|---|---|---|
| [x] | V8-00 | Baseline and mapping | V7 | V8_MAPPING.md; older folders unchanged | |
| [x] | V8-01 | Head start 10 s, one clock | 00 | `full`: 10.08 s and 180.11 s | |
| [~] | V8-02 | Mobile combat | 00 | rules, `fields gun` 8 | Two real thumbs on a phone |
| [x] | V8-03 | Gun: 1 shot a second, real bullet, no walls | 01, 02 | `v8 gun` 18 | |
| [x] | V8-04 | Entry arrows, scan 10 s | 01 | `v8 entry` 20 | |
| [x] | V8-05 | Extractor aim and curve | 01 | `v8 guide` 20 | |
| [~] | V8-06 | Hide interface, Trade button | 00 | `keep` 55 | Look at it on phone sizes |
| [~] | V8-07 | Movement and animation | 02 | `keep`: 90% speed in 0.04 s | Look at it |
| [~] | V8-08 | Mansion, lobby and Beast looks | 00 | same map as V7 by count; Beasts drawn offline | Look at it; frame rate |
| [x] | V8-09 | Skins and gemstones | 00 | `keep`, rules | |
| [~] | V8-10 | Gem effects and icons | 09 | `keep`: once for each catch | Look at it; pictures not uploaded |
| [x] | V8-11 | Trading | 09 | `trade` 34, two clients | |
| [x] | V8-12 | Settlement and recovery | 11 | power cut at every write | Real data stores |
| [x] | V8-13 | Admin challenges | 03 | `keep` | |
| [~] | V8-14 | Verification | all | V8_TEST_RESULTS.md: 97 in Studio, 28 by rules, 69 partly, 9 not run | The points above |
| [~] | V8-15 | Commit and push; the owner publishes | 14 | pushed; version 20 in Creator Hub | Check on a live server |

## V12 and V13

Kept in [V12_STATUS.md](Mansion-Blackout/docs/V12_STATUS.md) and [V13_STATUS.md](Mansion-Blackout/docs/V13_STATUS.md), with every requirement in the `ACCEPTANCE.md` of `docs/v12` and `docs/v13`.

| | ID | Requirement | Evidence | Left open |
|---|---|---|---|---|
| [x] | V12 | Stages 00 to 14 | V12_TEST_RESULTS.md | Real phone and gamepad |
| [x] | V13 | Stages 00 to 14 | V13_TEST_RESULTS.md | The 1000 Robux product; real phone and gamepad |
| [ ] | V13-15 | Publish and check live | | The owner decides when |
