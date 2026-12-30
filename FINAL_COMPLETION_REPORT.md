# Final completion report: V6, V7 and V8

**Finished, pushed and published.** The owner published V8 on 2026-12-30 as version 20, which includes V6 and V7. Nobody has played the live version for a check yet.

**One warning first:** the Mac's screen was locked during the V8 tests. The rules and behavior were tested, but nobody has yet seen the new looks in the running game, and no real phone was used.

## State

| | V6 | V7 | V8 |
|---|---|---|---|
| Branch, commit | `V6`, `f5032f7` | `V7`, `038ea30` | `V8`, `c33c07c` |
| Stages | all | 14 of 14 | 16 of 16 built; 6 wait for eyes, a phone or a live check |
| Checks | 116 | 156 | 203 |
| Passed in Studio | 47 | 53 | 97 |
| Passed as an offline rule | 19 | 35 | 28 |
| Partly | 43 | 57 | 69 |
| Not run | 5 (and 2 need the live game) | 11 | 9 |

Fully verified in V7 and V8: 213 of 359 checks, 59%. Another 126 are partly verified and 20 were not run. The lists: [V7](Mansion-Blackout/docs/V7_TEST_RESULTS.md), [V8](Mansion-Blackout/docs/V8_TEST_RESULTS.md).

V8 replaces one V7 check: M19 asked for 30 shots in ten seconds; now it is ten (D01, passed: 10 in 9.97 s). All other V7 and V6 test parts were run again on V8 and pass.

## New in V8

- One shot a second, as a bullet that takes time and never goes through a wall.
- 10 second head start, scan every 10 seconds, and an arrow to where somebody entered the Beast's circle.
- A throw guide that ends exactly where the syringe does.
- An eye button that hides the lobby interface.
- New walking animations, five redrawn Beasts with the new Dark Lord (30 trophies), five gemstones, a reworked lobby and house.
- Trading skins and gemstones, safe against crashes in the middle.
- Developers can try challenges without anything being saved.

## Bugs repaired

- A bot Beast shot with no reaction time at whoever came near.
- A throw could end 0.6 studs from its guide beside a wall, and the guide showed "in reach" when it was not.
- After an admin test the duel hall stayed open.
- A bot Beast stood still when its last sighting could not be reached (V7).
- The new walking animation wasted memory every frame.

## Performance

Ten rounds in a row leave the same number of objects on server and client. Frame rate was not measured: that needs a lit screen.

## Still to do by a person

1. Unlock the screen and look at the lobby, house, Beasts, gem effects and trading window.
2. On a phone: walk with one thumb while firing and turning with the other. Also a gamepad, if used.
3. Sign in to Studio again: its session ran out during the tests.
4. Play the live version once. Trading may have to be declared in Roblox's experience questionnaire.
5. Decide: merge V8 into `main`; upload the scream and the ten icon pictures (uploads are permanent); keep trading on (`Config.TradingEnabled`).

## Files

New modules are listed in [V8_MAPPING.md](Mansion-Blackout/docs/V8_MAPPING.md), every change in `git diff V7..V8`. Place file: `Mansion-Blackout/place/Mansion-Blackout.rbxl`, sha256 `958ae9d566134a46bc07f5118f1536253005202e60f9d912f4db1fff1dc39f2c` (with the lighting fix; version 20 was `01385512…`).
