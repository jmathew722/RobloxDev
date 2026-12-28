# Tests

## Offline

```bash
lune run tests/rules
lune run tests/map
```

`tests/rules` covers the state machine, winner and tie rules, aim checks, cooldowns and rate limiting. `tests/map` walks an avatar-sized grid through the whole mansion and checks rooms, doors, stairs, spawns and cover.

## Five real clients in Studio

```bash
rojo build test.project.json -o build/test.rbxlx
```

Open `build/test.rbxlx` and run this in Studio's command bar. It plays three rounds in about a minute and a half, with shortened phases.

```lua
print(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(4, { name = "bta" }))
```

For stairs and routes, with one player:

```lua
print(game:GetService("StudioTestService"):ExecutePlayModeAsync({ name = "bta", mode = "walk" }))
```

## Results, 28 December 2026

| Check | Result |
|---|---|
| Rules | 18 of 18 passed |
| Map | 0 problems, 51 areas |
| Type check, lint, format | clean |
| Five-client run, three rounds | 53 of 53 passed, 6 of them about sound |
| Path to all 51 areas; all four stairs walked both ways | 10 of 10 passed |
| Seeker view, figures, markers, role card | looked at in Studio, desktop and iPhone 13 size |
| Mouse, Q, and both touch buttons | pressed in Studio, requests reached the server |
| Each sound, and the off switch | output level measured in Studio; loudest peak 0.84 of 1 |
| Frame rate in the Seeker view | 60 FPS on a Mac with about 3,000 parts in view |

## Still to do by hand

- [ ] Play a full match at real length with five people
- [ ] Gamepad buttons (bound, never pressed)
- [ ] A real phone, for frame rate and thumb reach
- [ ] Listen to the sounds in a real match and judge the mix
- [ ] A slow connection
- [ ] Every room on foot, looking for awkward corners
