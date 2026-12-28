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
-- rounds of 3, 4 and 5 (about 5 minutes)
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { name = "mansion" }))
-- one match of 3 with the real timers, and every sound (about 4 minutes)
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(3, { name = "mansion", mode = "full" }))
-- paths to every area and the stairs; variant is Compact, Medium or LargerMedium
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "mansion", mode = "walk", variant = "LargerMedium" }))
```

Studio sometimes fails to open every test client; close it and run again.

Results are in [V2_TEST_RESULTS.md](V2_TEST_RESULTS.md).
