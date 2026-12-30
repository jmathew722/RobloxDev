# V9 test results

Every case with its evidence is in [v9/ACCEPTANCE.md](v9/ACCEPTANCE.md). "Rules" are offline tests, "Studio" is a running game with the real scripts, "seen" means looked at in a picture of the running game.

**Not used:** a real phone, a gamepad, a live server. The Mac was locked for most of the run; pictures of the game could still be taken.

## Runs on V9

| Test | Passed | Failed |
|---|---|---|
| Offline rules / map check | 142 / no problems | 0 |
| selene, stylua, type check | clean | 0 |
| `v9` fire | 37 | 0 |
| `v9` beast: three ProBot sets / ordinary bots | 23 / 9 | 0 |
| `v9` hiders | 6 | 0 |
| `v9` rounds: five in a row | 20 | 0 |
| `v4` shop, dash, flame | 15, 12, 19 | 0 |
| `solo` | 54 | 0 |
| `taunts` shop, shout, extract, late, shield, angel, duel | 14, 25, 28, 12, 18, 27, 19 | 0 |
| `fields` shop, bomb, tag, reset, shield, last, late, flash, brains, beast, gun | 12, 33, 13, 8, 16, 9, 9, 23, 10, 17, 8 | 0 |
| `zones` shop, drain, mates, last, flash, alone, dash, brains | 15, 17, 12, 8, 20, 16, 18, 3 | 0 |
| `v8` gun, entry, guide | 18, 20, 20 | 0 |
| `trade`, two people | 34 | 0 |
| `bots` (4), `trouble`, `soak`, `walk` | 10, 10, 10, 6 | 0 |
| Rounds of 3, 4 and 5 people | 96 | 0 |
| `crew` mini, devices, knockout | 23, 29, 27 | 0 |
| `beside`, `wishes` | 15, 7 | 0 |
| `full`: real timers and every sound, three people | 16 | 0 |
| `keep` | 42 | 13 |

## What did not pass at first

- **`keep`, 13 failures.** All need a walking figure or a drawn button, which Studio does not give on a locked Mac. V8 fails the same 13 on the same Mac. To be repeated with the screen unlocked.
- **Several people.** `wishes`, `beside`, `crew` devices and knockout failed at first with "five players load" or "Player1 disconnected". Four hung test programs of earlier runs were still open; once they were closed, all of these passed in full, some after another try because Studio did not open every test player.
- **`fields` bomb.** One timing check was 0.02 s over its limit once, and passed on the rerun.
- **`solo`.** "The bot Beast explores" failed once because the Beast had found everybody before it walked 25 studs. The check now allows that.
- Studio's sign-in ran out during the tests, which makes Roblox's own sounds fail to load. The harness now sets those errors aside and nothing else.

After the last small change to the game (a bot gives up a place it cannot reach) these were run again: rules, `v9` fire and beast, `solo`, `bots`, `trouble`, `full`, `walk`, `crew`, `beside`, `wishes`, `taunts` angel, `fields` reset, last, late and shop, `zones` last and alone. The others ran shortly before it.

## Place file

`place/Mansion-Blackout.rbxl`, sha256 `fca0d7e38bd840c742900a85b2e4870a0762715f9c8a5b62e5d1042ba64b7c1e`. It holds no test scripts.
