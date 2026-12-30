# V7 to V8 mapping

Baseline: V7 commit `038ea30`. V8 is the branch `V8`, in a separate clone inside `RobloxCreations`. Specification: [v8/](v8/).

| V7 | V8 |
|---|---|
| Hiding 20 s, scan every 20 s | 10 s and 10 s; the first scan is ready when the hunt starts |
| Gun: three shots a second, hits at the click | one a second, a real bullet at 120 studs a second, stopped by the first solid thing (`BulletRules`, `BulletService`, `BulletController`) |
| The Beast is told "someone is near" | also a 3 s arrow to where somebody came in; the place never moves (`EntryRules`, `ProximityService`, `EntryController`) |
| Extractor: aim, then throw | the guide is the very flight the server works out (`Syringe`) |
| Lobby bar always there | an eye in the top right corner hides and shows it (`EyeButton`) |
| Roblox's walking animation | the game's own, worked out for each body on each device (`Gait`, `LocomotionController`) |
| Three rare skins, one box each | five redrawn looks (`Outfits`), five gemstones (`Gems`, `GemController`); worn separately |
| `ownedEarnedSkins` | also `copies` and `grants`: each skin and gem is a thing with an id and an origin (`Collection`); save version 6 |
| No trading | two people at a table (`TradeSession`, `TradeService`, `TradePanel`), handed over by a journal (`Settlement`) |
| Challenges only for real | developers can try them unranked, nothing saved (`AdminRunService`, `TestsPanel`) |
| House and lobby | warmer, cleaner surfaces and lights; the same walls, floors, cover and spawns |

## Where skins come from

Fire: trophies. Ice and Electric: game pass, or won. Dark Lord with the Red Crystal: 30 trophies. The first time each skin is owned it brings its gemstone, once per account. A traded copy brings nothing extra.

## Decisions

- This Beast walks at 17, not the 16 of the examples; the bonuses are the same.
- What was bought with Robux can be traded only if Roblox allows it for that person; if the answer does not come, it is no.
- `Config.TradingEnabled = false` stops new trades and still finishes those under way.
- Gem icons are drawn in the game. The supplied pictures are in `v8/art` and were not uploaded.
- "Every mode" for admin tests means Qualifying and Practice: the game has no others.
