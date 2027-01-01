# V13 test results

31 December 2026, on the Mac, in Studio on an unpublished copy with the in-memory store. The V13 build contains V12.

## Offline

| Check | Result |
|---|---|
| `lune run tests/rules` | 162 passed, 0 failed |
| `lune run tests/visuals` | 334 passed, 0 failed |
| `lune run tests/map` | 0 problems |
| types, `selene`, `stylua --check` | clean |

## Live, one person with bots

All with 0 failed.

| Mode | Parts (passed) |
|---|---|
| `v13` | shop 14, armor 12, slash 11, caltrops 16, black 14, smash 21 |
| `v12` | flash 28, guard 10, floors 12, move 13, phase 16, break 12, catch 11, scythe 8, scan 6 |
| `fields` | shop 12, bomb 33, tag 14, reset 8, shield 16, last 9, flash 23, brains 10, beast 18, gun 8, late 9 |
| `zones` | shop 15, drain 17, mates 12, last 8, flash 20, alone 16, dash 18, brains 3 |
| `taunts` | shop 14, shout 37, extract 28, late 12, shield 18, angel 30, duel 19 |
| `v4` | shop 15, dash 12, flame 19 |
| `v8` | gun 18, entry 20, guide 20 |
| `v9` | fire 37, hiders 6, rounds 20, beast 23 |
| `v10` | fists 14, crew 13, house 25 |
| `v11` | skins 45, hands 55, menu 7 |
| others | solo 54, trouble 10, keep 55, soak 10, bots 6, 8 and 10, walk 2, 2 and 6 |

Screens: the Samurai's four buttons, the thumbstick and jump were looked at and measured on a simulated iPhone 7 and iPad (9th generation). Nothing overlaps.

## Live, several people

| Mode | People | Passed | Failed |
|---|---|---|---|
| `quest` | 3 | 17 | 0 |
| `trade`, with the Samurai | 2 | 45 | 0 |
| `crew` knockout, angels, mini | 5 | 27, 25, 23 | 0 |
| `crew` devices | 5 | 29, 29 | 0 |
| `beside` | 5 | 15 | 0 |
| `wishes` | 2 | 7 | 0 |
| rounds of 3, 4 and 5 | 3 to 5 | 96 | 0 |
| `full`, real timers | 3 | 16 | 0 |

## Failures on the way

- **Game:** four pictures in the armour asked for another material and wrote warnings. Fixed; the logs are clean.
- **Test only:** `crew devices` threw a Flashbang with one press, and the plain rounds counted a shot 1.6 studs off as a hit. V12 changed both rules on purpose. The tests were brought up to date and run again.
- **Test only:** in one of five further runs of `crew devices` the planter's client took longer to leave than the fuse had left, so the bomb went off. In the last two runs the server put them out and measured it: gone 1.3 s before, no blast. In another run the Beast's client showed the warning 0.6 s late; within 0.3 s in the others. A sixth run was given up: one client started two minutes late.

## Not run

- A real phone, tablet or gamepad.
- A real Robux purchase: the product does not exist.
- Trading against Roblox's real data stores and real policy answers.
- A full round on a live server. After publishing, the live game was joined once: the lobby loaded, the Taunt Roles menu opened with the Great Samurai card ("Robux: not set up yet"), and the client log showed no script errors.
