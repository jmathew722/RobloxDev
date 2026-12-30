# V10 acceptance matrix

Filled in on 30 December 2026. "Seen" means looked at in a picture of the running game. **Nothing here was tried on a real phone, with a gamepad or on a live server.** Test names are explained in [../TEST_PLAN.md](../TEST_PLAN.md).

| ID | Test | Required result | Result | Evidence |
|---|---|---|---|---|
| F01 | Equip Seeker Fist | Exactly two smaller skin-matched arms, old animation restored or documented equivalent | PASS | `v10` fists: two hands, one of each, 72–75% of the old size. Seen with four skins. |
| F02 | Hold attack | Alternating continuous punches consistent with legal weapon cadence | PASS | `v10` fists: they take turns, never both out. The Fist hits by touch, so there is no attack button to hold: it punches all the time it is equipped. Tag timing is untouched. |
| F03 | Release or interrupt attack | Return to idle promptly, no stale animation/damage | PASS | `v10` fists: nothing left when the round ends or another weapon is taken. The picture can never tag: tags are judged on the server by touch. |
| F04 | Compare weapon baseline damage, rate, range | No gameplay nerf/buff from cosmetic work | PASS | No weapon number in `Config.luau` changed; `fields` tag 13 and the "bodies must really touch" rule still pass. |
| F05 | Multiple skins/viewports | Compact arms, unobstructed aim and HUD | PASS | Seen on a simulated iPhone 17 Pro with the default, Fire, Ice and Dark Lord skins: clear of the crosshair and SCAN. |
| F06 | Swap/death/spectate/reset | No orphaned one-arm model or animation | PASS | `v10` fists goes through all five weapons and the round end: one picture each time, no loose fists. |
| S01 | Scream t=3.99 and 4.0s | Boost active before 4s, expires at 4s | PASS | `taunts` shout: still fast at 3.93 s, walking at 4.08 s. The rule tests check the exact limit. |
| S02 | Compare other Scream settings | Speed multiplier, reveal, cooldown unchanged | PASS | `taunts` shout: 2× speed, seen for 3 s, the cooldown holds. The numbers are V9's. |
| S03 | Overlap speed modifiers/interruption | Only own modifier removed; no residual speed | PASS | `taunts` shout: frozen in the middle, thawed into what is left, then back to 16. Caught while screaming: nothing left over. |
| P01 | Eligible Hider granted Punch | Five available uses; no persistent ownership changes | PASS | `taunts` shout: five to use. `taunts` shop: ownership as before. |
| P02 | Five accepted punches then sixth | Five consumed at most; sixth blocked | PASS | `taunts` shout: five land, the sixth does nothing. |
| P03 | Beast inside short radius, aim off-center | Automatic valid hit without precision aiming | PASS | `taunts` shout: lands facing it, with the back to it, and to either side. |
| P04 | Beast outside radius / behind wall | No damage, no chase/teleport | PASS | `taunts` shout: too far and through a wall do nothing, use no punch, and move nobody. |
| P05 | Valid hit compared to baseline | Same per-hit damage, single application | PASS | `taunts` shout: health falls by exactly 1 each time, as in V9. |
| P06 | Rapid duplicate/spam/invalid role | No duplicate hits/counter underflow | PASS | `taunts` shout: six repeated, stale, wrong-role and malformed requests change nothing. |
| P07 | HUD, re-equip, respawn, round reset | Correct counter; no accidental refill; new eligible round resets | PASS | `taunts` shout: the count after every punch. `v9` rounds and the rule tests: a new round starts fresh. Nobody respawns inside a round. |
| P08 | ProBot Hider granted Punch/Scream | Same legal counters, durations and target constraints | PASS | `v10` crew: a ProBot has five punches, no sixth, the same reach and the same 4 s. |
| A01 | Enter Angel with wings | Polished layered wings, correct attachment and allowed visibility | PASS | Seen: closed, spread in slow flight, on the back of the body. `v10` house: no wings left afterwards. |
| A02 | Idle, flight, slow, bank | Smooth wing animation; no collision or camera obstruction | PASS | Seen idle, slow and at speed; wings have no collision and fade near the camera. How the beat *feels* is for a person to judge. |
| A03 | Tap Slow, release, tap again | First tap stays slow after release, second restores normal | PASS | Tried with Shift and with a simulated finger: on after letting go, off at the second tap. |
| A04 | Hold Slow and rapid taps | One activation per intended tap; no auto-repeat/stale response | PASS | A 1.5 s hold with a simulated finger switched it once. Rule test: one tap, one change. |
| A05 | Compare normal/slow speed and brightness | Exact baseline values unchanged | PASS | Rule test and `Config.luau`: 368 and 29.44 studs/s. Brightness code unchanged. |
| A06 | Role change, HUD toggle, respawn | No leaked ability/input; correct mode state | PASS | `v10` house: an ordinary body in the lobby, not gliding, no wings. `taunts` angel 30. |
| B01 | Outward movement at exterior doors/windows | Remains inside, corrects without tunneling | PASS | `v10` house tour in all three houses: the body was outside in 0 frames. |
| B02 | Roof, below floor, corners, high-speed diagonal | No exterior/void movement | PASS | The same tour, thrown 400 studs out, 90 up and 60 down: back inside. Rule test: every direction, any speed. |
| B03 | Camera zoom/offset/rotation at boundary | No exterior/void view or camera clipping outside | PASS | `v10` house tour: the camera was outside in 0 frames, and the outer walls were never faded. |
| B04 | Legal rooms, stair/hall transitions | Angel moves throughout allowed interior | PASS | Rule test: every room can be reached from every other. The tour visits at least four at full speed. |
| B05 | All layout sizes, new round/map reset | Correct per-map bounds; no stale metadata | PASS | `v10` house in Compact, Medium and LargerMedium; the limits are worked out from the map in play. |
| B06 | Burn props near perimeter | No external opening or lost boundary | PASS | `v10` house: everything breakable is destroyed, the outer shell still stands whole, and the tour passes again. |
| B07 | Low FPS/lag/correction/invalid pose | Safe recovery, no jitter loops or escape | PASS | `v10` house: a device frozen for 0.5 s comes back inside, no shaking when still. A real bad connection was not tried. |
| T01 | Inspect walls/floors/wood/decor materials | Richer coherent visual detail, no missing/stretched assets | PASS | Seen in the foyer, dining room and upper hall. Built-in materials only: [../V10_MATERIALS.md](../V10_MATERIALS.md). Two poor ones (knitted curtains, dead leaves) were found this way and replaced. |
| T02 | All roles / all map variants | Identity, layout, brightness, visibility retained | PASS | Map check: 0 problems, same solid parts. Seen as Beast (outline view) and Angel, in Compact and LargerMedium; Medium only by measurement. Lighting was not touched. |
| T03 | Animated weapons/abilities/appropriate decor | Smooth and budgeted; no timing/collision changes | PASS | `v10` fists and house; `v4` dash and flame timing the same. Ambient movement stops on low quality and with reduced motion. |
| T04 | V9 burning props with upgraded assets | Entire decorative prop chars/removes/restores correctly | PASS | `v9` fire: furniture burns as a whole and is back for the next round. |
| T05 | Representative mobile/performance check | No major introduced regression; evidence or explicit pending | BLOCKED | Measured on the Mac only: 16.65 ms a frame in V10, 16.72 in V9 (both at the 60-a-second limit). The graphics chip works about a quarter longer, 11.8 against 9.4 ms, with 17% more triangles. **A real phone is still to do.** |
| R01 | V9 weapon, dash, Sweep and flamethrower rules | All unchanged except requested fists | PASS | `v4` dash and flame, `v9` fire and beast, `v8` gun, all `fields` and `zones`. |
| R02 | ProBot, normal bot, lobby/round/spectator | Earlier systems still operate | PASS | `v9` beast and hiders, `bots`, `solo`, rounds of 3, 4 and 5. `beside` still to be repeated: see the test results. |
| R03 | Inventory/shop/skins/awards/data | No resets or unrelated changes | PASS | `v4`, `taunts`, `fields` and `zones` shop, `trade`, `wishes`, `keep`. Saving code unchanged; tests use invented profiles. |
| R04 | Repeated rounds and reconnect | No leaked state, tasks, visuals or listeners | PASS | `v9` rounds: five in a row. `soak`, `trouble`. Leaving and coming back on a live server was not tried. |
| R05 | Build/test review | Actual commands/results, introduced failures fixed | PASS | All commands and results: [../V10_TEST_RESULTS.md](../V10_TEST_RESULTS.md). |

## Still to do by hand

0. Sign in to Studio again, then repeat `crew` mini, `crew` knockout and `beside`.
1. On a real iPhone, in the large house: does it run smoothly as Angel, Hider and Beast?
2. As Angel on the phone: SLOW stays on after letting go, and the wings look right.
3. With a gamepad: LT switches Slow.
4. On the live game after publishing: two people, one round, then leave and come back.
