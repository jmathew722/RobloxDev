# Tests

## Offline

```bash
lune run tests/rules
lune run tests/map
```

## Live clients in Studio

```bash
rojo build test.project.json -o build/test.rbxlx
```

Open `build/test.rbxlx` and run one of these in the command bar.

```lua
-- one person with bots: shop, freeze, Fist, Wallbreaker, /dev, a bot Beast (about 3 minutes)
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "solo" }))
-- V4, one part at a time (about a minute each): shop, dash, flame, or touch (stays up with a Flamethrower, to try by hand)
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v4", part = "shop" }))
-- V5, one part at a time: shop, shout, extract, late, shield, angel or duel
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "taunts", part = "shop" }))
-- V6, one part at a time: shop, bomb, tag, reset, shield, last, late (with seconds = 12), flash, brains, beast, gun; touch and show stay up to look at
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "fields", part = "bomb" }))
-- V7, one part at a time: shop, drain, mates, last, flash, alone, dash, brains
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "zones", part = "drain" }))
-- V8, one part at a time: gun, entry or guide; then movement, collection, the eye and admin tests; then a trade between two people
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v8", part = "gun" }))
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "keep" }))
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion", mode = "trade" }))
-- V10, one part at a time: fists, crew (a ProBot's punches and Scream), house (count = 2 or 4: an Angel at every wall),
-- look (role = "Beast" or "Hider"; stays up for pictures): mode = "v10"
-- V9, one part at a time: fire, beast (only = 1, 2 or 3 for one ProBot set, normal = true for ordinary bots, stand = true to stand in the hall), hiders, rounds
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v9", part = "fire" }))
-- a person as the Beast against 2, 3 or 4 bots; bots fleeing, blocked and frozen; ten rounds without leaks (count = 24 for a surer answer about memory)
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "bots", count = 4, seconds = 35 }))
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "trouble" }))
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "soak" }))
-- five people; round is knockout, angels, mini or devices. Always start with 2: the test adds the last three itself
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion", mode = "crew", round = "mini" }))
-- a duel beside a real round (five people), and two people who both want to be the Beast
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion", mode = "beside" }))
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion", mode = "wishes" }))
-- rounds of 3, 4 and 5 (about 5 minutes)
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion" }))
-- one match of 3 with the real timers, and every sound (about 4 minutes)
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(3, { name = "mansion", mode = "full" }))
-- paths to every area and the stairs; variant is Compact, Medium or LargerMedium
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "walk", variant = "LargerMedium" }))
```

## V11

```lua
-- skins: every costume and level, as a Hider sees them. hands: every weapon with every skin. menu: Options > Graphics
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v11", part = "skins" }))
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v11", part = "hands" }))
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v11", part = "menu" }))
```

## V12

```lua
-- part: flash, guard, floors, move, phase, break, catch, scythe, scan
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v12", part = "flash" }))
```

## V13

```lua
-- part: smash, armor, slash, caltrops, black, shop (receipts are made up; nothing is bought)
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "v13", part = "smash" }))
-- three people, a round that counts: the quest, and what the Beast and others see
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(1, { name = "mansion", mode = "quest" }))
```

## Phone and tablet layout

Pick a device in Studio's device emulator, then run:

```lua
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "hud" }))
```

In the client view, switch screens from the command bar with `workspace:SetAttribute("Hud", "hunter")`. The values are `lobby`, `hunter`, `reveal`, `hider`, `watch` and `results`. Set `HudMenu` first to also open a menu (`Loadout`, `Shop`, `Stats`, `Bots`, `Spectate`, `Options` or `Info`), and `HudWeapon` to change weapon; `HudFlame` (`Charging`, `Firing`, `Spent`) fills the flame's bar; `HudWheel` = true makes `results` spin the wheel. Check that nothing overlaps the thumbstick or jump button on a small phone (iPhone 7) and a tablet (iPad).

Studio sometimes fails to open every test client; close it and run again.

Separate Studio windows can run different parts at the same time. Results are in [V13_TEST_RESULTS.md](V13_TEST_RESULTS.md).

Keep the screen on and unlocked: Studio draws nothing on a locked Mac, so buttons, arrows and prompts then fail for no fault of the game.
