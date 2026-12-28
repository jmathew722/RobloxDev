# V2 test results, 28 December 2026

| Check | Result |
|---|---|
| `lune run tests/rules` | 34 of 34 passed |
| `lune run tests/map` | 0 problems in all three maps |
| Type check, lint, format | clean |
| Live clients: rounds of 3, 4 and 5 (shortened timers) | 87 of 87 passed |
| Live clients: one 3-player match at real timers | 15 of 16. Intermission 15.1 s, hide 20.1 s, hunt 179.9 s, all 19 sounds load. The failure: one client's log had errors from Roblox's own player list (`CoreGui`), none from game code |
| Pathfinder to every area | Compact 7, Medium 12, LargerMedium 19: all reached |
| Both staircases walked up and down | passed |
| Hunter view, scan layer, Hider view, lobby | looked at in Studio, desktop size |

## Maps

| Variant | Size (studs) | Floors | Rooms (not halls) | Parts |
|---|---|---|---|---|
| Compact (3) | 84 x 64 | 1 | 6 | 1,228 |
| Medium (4) | 114 x 84 | 1 | 11 | 1,832 |
| LargerMedium (5) | 144 x 104 | 2 | 15 | 3,826 |

The DataStore was never written by a test: Studio uses memory.
