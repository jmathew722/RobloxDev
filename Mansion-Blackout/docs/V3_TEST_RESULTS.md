# V3 test results, 29 December 2026

| Check | Result |
|---|---|
| `lune run tests/rules` | 47 of 47 passed |
| `lune run tests/map` | 0 problems in all three maps; breakable walls: 40, 71 and 159 |
| Type check, lint, format | clean |
| Real clients: rounds of 3, 4 and 5 (shortened timers) | 87 of 87 passed |
| Real clients: one 3-player match at real timers | 16 of 16 passed: intermission 15.1 s, hide 20.0 s, hunt 180.0 s, all 21 sounds load |
| One person with bots | 52 of 52 passed |
| Pathfinder to every area, both staircases (largest map) | 6 of 6 passed: 19 areas in the largest map, stairs up and down |
| Every menu and round screen on an iPhone 7 | looked at: nothing overlaps the thumbstick, jump or Roblox buttons |
| Tablet (iPad, 10th generation) | Loadout, Options and the Beast's screen looked at; button positions measured, no overlaps |
| Desktop | lobby, Loadout, Beast's screen and Info looked at |

## What the solo test covers

Adding and removing bots and the cap of five; practice saves nothing; Fire refused at 9 credits and bought once at 10; Ice worn only by an owner of the pass; the Fire costume has no collision; Freeze timing, immunity and new entry; Wallbreaker at 34 studs per second, breaking the wall in the way, walking through the hole, and the outline losing the same piece; only marked pieces break; Fist needs contact; the map is whole again next round; a stranger cannot use `/dev`; a bot Beast explores, scans and never gets stuck.

## Not tested

| What | Why | Risk |
|---|---|---|
| Another account buying the Ice pass | needs a real purchase; the owner already has the pass | the skin might not unlock right away; it is checked again on joining |
| Upgrading a real V2 save in the live DataStore | tests must not touch live data. The upgrade rules are tested outside Roblox | a failed load makes rounds practice; it never overwrites |
| Frame rate on a real phone, especially after many walls break | needs a device; Studio numbers would mislead | unknown |
| Gamepad | no controller here; the bindings are only checked in code | unknown |

Failures found and fixed on the way: in the live game Roblox's chat window took the clicks meant for Loadout and Shop (Studio never shows it, so version 13 went out with this and was replaced); Roblox's player list covered the Info and Hide UI buttons on desktop; the role card was much too large; `/dev` did nothing because the place used the old chat system.
