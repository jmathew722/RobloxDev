# V12 test results

31 December 2026, on the Mac, in Studio on an unpublished copy with the in-memory store.

## Offline

| Check | Result |
|---|---|
| `lune run tests/rules` | 155 passed, 0 failed |
| `lune run tests/visuals` | 334 passed, 0 failed |
| `lune run tests/map` | 0 problems |
| types, `selene src`, `stylua --check src tests` | clean |

## Live, one person with bots

All with 0 failed at the end.

| Mode | Parts (passed) |
|---|---|
| `v12` | flash 28, guard 10, floors 12, move 13, phase 16, break 12, catch 11, scythe 8, scan 6 |
| `fields` | bomb 33, tag 14, reset 8, shield 16, last 9, flash 23, brains 10, beast 18, gun 8, late 9 |
| `zones` | drain 17, mates 12, last 8, flash 20, alone 16, dash 18, brains 3 |
| `taunts` | shout 37, extract 28, late 12, shield 18, angel 30, duel 19 |
| `v4` | dash 12, flame 19 |
| `v8` | gun 18, entry 20, guide 20 |
| `v9` | fire 37, beast 23, hiders 6 |
| `v10` | fists 14, crew 13, house 25 |
| `v11` | skins 45, hands 55, menu 7 |
| `solo`, `trouble` | 54, 10 |

Six of these failed the first time, each because of the test and not the game: `floors`, `move`, `fields shield`, `fields beast`, `zones mates` and `v8 entry`. The last two expected rules that V12 changes. They were corrected and run again.

## Not run on V12 by itself

Tests with several people, `keep`, `soak`, `bots` and `walk` were left for the V13 build, which contains all of V12. A real phone and a gamepad were not tried.
