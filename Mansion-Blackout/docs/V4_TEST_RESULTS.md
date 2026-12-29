# V4 test results, 29 December 2026

| Check | Result |
|---|---|
| `lune run tests/rules` | 57 of 57 passed |
| `lune run tests/map` | 0 problems in all three maps; breakable walls: 40, 71 and 159 |
| Type check, lint, format | clean |
| Real clients: rounds of 3, 4 and 5 (shortened timers) | 96 of 96 passed |
| Real clients: one 3-player match at real timers | 16 of 16 passed: intermission 15.1 s, hide 20.0 s, hunt 180.0 s, all 23 sounds load |
| One person with bots | 54 of 54 passed |
| V4 shop and Admin Room | 15 of 15 passed |
| V4 Scythe dash | 12 of 12 passed |
| V4 Flamethrower | 19 of 19 passed |
| Pathfinder to every area, both staircases | 10 of 10 passed over the three maps |
| Menus, Admin code question, flame meter, rare-skin card on an emulated iPhone 17 Pro | looked at: nothing overlaps the thumbstick, jump or Roblox buttons |
| Desktop: lobby bar, Shop, Stats. Tablet (iPad, 10th generation): lobby bar only | looked at |

All Studio tests except the pathfinder ran on the final code; nothing in the maps changed after the pathfinder run.

## Measured

| What | Limit | Measured |
|---|---|---|
| Gun | 3 shots a second | 5 shots in a 1.5 s hold, none early |
| Dash | 10 to 12 studs, every 2 s | 10.8 studs; refused inside 2 s; stops at a wall |
| Flame | charge 3 s, flame 3 s, recharge 5 s | 3.03 s, 3.08 s, 5.00 s |
| Stats at 5 | | walk 19.1 (from 17), outlines 90 studs (from 65) |
| Rare drop | 1% and 0.5% | exactly 2 and 1 in all 200 draws |

## What the tests cover that is new

A stranger with the right code is refused at the Admin Room, and put back if inside another way; a preview saves nothing; a rare skin replaces the trophy but never the win, and pays trophies if already owned; five survivors of a 5x wheel round each get five wins; losers are not told about a draw; stats and items are bought once however often the button is pressed; V2 and V3 records upgrade once; the dash cannot pass walls or tag behind them; the flame breaks only marked pieces and the map is whole again next round.

## Not tested

| What | Why | Risk |
|---|---|---|
| Another account buying Ice or Electric | needs a real purchase | the skin might not unlock right away; it is checked again on joining |
| Upgrading a real V3 record in the live DataStore | tests must not touch live data; the upgrade rules are tested outside Roblox | a failed load makes rounds practice, it never overwrites |
| Frame rate and loading time on a real phone | needs a device | unknown |
| Gamepad | no controller here; the bindings are only checked in code | unknown |

## Failures on the way

- The first two 5-player runs failed: players on the largest map fell through floors that had not loaded on their device. Fixed, then passed.
- One solo run failed two Freeze checks because a bot had already been frozen before the check began. The test now parks the bots first.
- Twice Studio did not start all its test clients; those runs were repeated.
