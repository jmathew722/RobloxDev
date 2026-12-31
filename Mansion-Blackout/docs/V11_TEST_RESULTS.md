# V11 test results

30 December 2026, on the Mac, in Studio on an unpublished copy with the in-memory store.

## Offline

| Check | Result |
|---|---|
| `lune run tests/rules` | 148 passed, 0 failed |
| `lune run tests/visuals` | 329 passed, 0 failed |
| `lune run tests/map` | 0 problems |
| `tools/visuals/test_realism.py` | 14 passed |
| `realism.py check` | 23 materials, 0 problems, 0 pictures missing |
| types, `selene src`, `stylua --check src tests` | clean |

## Live, one person with bots

| Mode | Parts (passed, all with 0 failed) |
|---|---|
| `v11` | skins 45, hands 55, menu 7 |
| `v10` | fists 14, crew 13, house 25 |
| `v9` | fire 37, hiders 6, rounds 20, beast 9 |
| `v8`, `keep` | gun 18, entry 20, guide 20; keep 55 |
| `v4` | shop 15, dash 12, flame 19 |
| `taunts` | shop 14, shout 37, extract 28, late 12, shield 18, angel 30, duel 19 |
| `fields` | bomb 33, tag 13, reset 8, shield 16, last 9, flash 23, brains 10, beast 17, gun 8 |
| `zones` | drain 17, mates 12, last 8, flash 20, alone 16, dash 18, brains 3 |
| `solo`, `trouble`, `soak`, `bots` (4) | 54, 10, 10, 10 |

## Live, several people

| Mode | Passed |
|---|---|
| `crew` mini, knockout, angels | 23, 27, 25 |
| `beside` | 15 |
| `trade` | 34 |
| `wishes` | 7 (the first try failed because the second player's window did not load) |
| rounds of 3, 4 and 5 | 96 |

This includes the three that V10 left open. After the last corrections (colours, Options menu) these were run again and passed: the three `v11` parts, `solo`, `keep`, `taunts` angel, `soak`. The others ran just before them.

The harness ignores two kinds of messages from Roblox: pictures refused because the test copy is not a published game, and new materials Roblox was still packing.

## Speed

16.67 to 16.69 ms a frame with the pictures on; V10 had 16.65. Both are the screen's 60 a second.

## Not run

`full` (real timers), `walk`, `v4` extras that stay open, `fields` late, a real phone, a gamepad, and the live game.
