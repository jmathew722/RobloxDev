# V10 test results

Every case with its evidence is in [v10/ACCEPTANCE.md](v10/ACCEPTANCE.md): 39 pass, 1 is waiting for a real phone.

**Not used:** a real phone, a gamepad, a live server.

## Runs on V10

| Test | Passed | Failed |
|---|---|---|
| Offline rules / map check | 148 / no problems | 0 |
| selene, stylua, type check | clean | 0 |
| `v10` fists, crew | 14, 13 | 0 |
| `v10` house: Compact, Medium, LargerMedium | 25, 25, 25 | 0 |
| `taunts` shop, shout, extract, late, shield, angel, duel | 14, 37, 28, 12, 18, 30, 19 | 0 |
| `v4` shop, dash, flame | 15, 12, 19 | 0 |
| `fields` shop, bomb, tag, reset, shield, last, late, flash, brains, beast, gun | 12, 33, 13, 8, 16, 9, 9, 23, 10, 17, 8 | 0 |
| `zones` shop, drain, mates, last, flash, alone, dash, brains | 15, 17, 12, 8, 20, 16, 18, 3 | 0 |
| `v8` gun, entry, guide | 18, 20, 20 | 0 |
| `v9` fire, beast, hiders, rounds | 37, 23, 6, 20 | 0 |
| `solo`, `bots` (4), `trouble`, `soak` | 55, 10, 10, 10 | 0 |
| `walk`: Compact, Medium, LargerMedium | 2, 2, 6 | 0 |
| `keep` | 55 | 0 |
| `trade`, two people | 34 | 0 |
| `crew` devices, angels | 29, 25 | 0 |
| `wishes` | 7 | 0 |
| `crew` knockout | 26 | 1, a fault of the test, **not repeated yet** |
| `beside` | 14 | 1, an error of Roblox's own menus, **not repeated yet** |
| `crew` mini | **did not run** | the test players never loaded |
| Rounds of 3, 4 and 5 people | 96 | 0 |
| `full`: real timers and every sound, three people | 16 | 0 |

The last change to the game (leaves and cushions turn clear with the piece in an Angel's way) touches only an Angel's camera. After it `v10` house, `taunts` angel and the tests for several people were run; the others ran shortly before it.

## What did not pass at first

- **`keep`, 12 failures**, in V8 and V9 as well. Not the locked Mac, as those reports say: Roblox now reads the stick earlier in a frame than the test pushed it. The test is corrected and passes in full.
- **`v4` flame, one check now and then**, in V9 as well (1 run in 3). A bot stood 20.8 studs from the Beast, where one who has been inside 20 still counts until 21. It stands farther off now.
- **`v10` fists** measured the Gun, because a round starts on it. The test takes the Fist first.
- **`taunts` shout**, "nobody is pulled along": it measured a bot still settling on the floor.

## Still to repeat

Roblox signed Studio out on this Mac during the last tests, and new test players cannot join until the owner signs in again.

- **`crew` mini** (two people race for the one Mini seat): "five players load" failed while two test windows shared the Mac's memory. V10 did not touch the Mini. It passed 23 of 23 in V9.
- **`crew` knockout:** the test still expected V9's 3+3+3+1 punches. The run gave 4+4+2, which is a right knockout under the new rule. It now has each Hider try six times and expects 5+5; that version has not been run. The limit of five itself is tested in `taunts` shout and `v10` crew.
- **`beside`:** Roblox's own top bar and player list failed to start for one test player. The harness now sets errors of Roblox's own menus aside, and nothing else.

## Speed on this Mac

The same 14 rooms of LargerMedium, 350 frames each, in Studio:

| | V9 | V10 |
|---|---|---|
| Whole frame | 16.72 ms | 16.65 ms |
| Processor, drawing | 16.2 ms | 16.0 ms |
| Graphics chip | 9.4 ms | 11.8 ms |
| Triangles | 126,707 | 148,059 |
| Draw calls | 37 | 36 |

Both run at the screen's 60 a second. The graphics chip works about a quarter longer in V10. What that means on a phone is not known until one is tried.

## Place file

`place/Mansion-Blackout.rbxl`, sha256 `cf38b326ac8646fbb61712c6ab5b15c06c36e8df33ade6100a3ad9f166dd6181`. It holds no test scripts.
