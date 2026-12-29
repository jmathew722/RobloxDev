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
-- rounds of 3, 4 and 5 (about 5 minutes)
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion" }))
-- one match of 3 with the real timers, and every sound (about 4 minutes)
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(3, { name = "mansion", mode = "full" }))
-- paths to every area and the stairs; variant is Compact, Medium or LargerMedium
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "walk", variant = "LargerMedium" }))
```

## Phone and tablet layout

Pick a device in Studio's device emulator, then run:

```lua
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "hud" }))
```

In the client view, switch screens from the command bar with `workspace:SetAttribute("Hud", "hunter")`. The values are `lobby`, `hunter`, `reveal`, `hider`, `watch` and `results`. Set `HudMenu` first to also open a menu (`Loadout`, `Shop`, `Bots`, `Spectate`, `Options` or `Info`), and `HudWeapon` to change weapon; `HudWheel` = true makes `results` spin the wheel. Check that nothing overlaps the thumbstick or jump button on a small phone (iPhone 7) and a tablet (iPad).

Studio sometimes fails to open every test client; close it and run again.

Results are in [V3_TEST_RESULTS.md](V3_TEST_RESULTS.md).
