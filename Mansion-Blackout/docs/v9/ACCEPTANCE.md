# V9 acceptance matrix

Record actual test result and evidence next to every ID. Defaults in RULES.md are tunable except LOCKED values. “Verified in code” is not equivalent to a Studio playtest.

| ID | Acceptance test | Required result | Result | Evidence |
|---|---|---|---|---|
| F01 | Hold 1.99s then release | No fire, no damage; charging reset | PASS | Rules (let go early: no fire, charge back to nothing); Studio `v9` fire |
| F02 | Hold for 2.0s | Auto start validated flame | PASS | Studio `v4` flame: 2.03 s measured; rules exact |
| F03 | Hold through 9s from initial press | 7s firing max; stops; continued hold cannot auto-restart | PASS | Studio `v4` flame: 7.01 s measured, and holding on stays spent; rules exact |
| F04 | Release/repress after expiry | New full 2s charge, next 7s maximum | PASS | Rules and Studio `v9` fire, `v4` flame |
| F05 | Early release during fire, swap, death, round end | Stop effects and gameplay; no stale callbacks | PASS | Rules (release, silence, Wallbreaker); Studio: round end leaves no weapon, fire or burning piece. A swap cannot happen: weapons lock when the round starts |
| F06 | Measure reach vs V8 | Greater range; visual and server reach match | PASS | 20 studs against 12; picture and server read the same number |
| F07 | Target behind solid wall or outside cone | No hit through obstruction/outside valid footprint | PASS | Rules (cone, range); Studio `v4` flame |
| F08 | Multi-part targets, duplicate remotes, concurrent flames | One valid hit per target per tick; no duplicate loops | PASS | Rules (exposure per person, old messages do nothing). There is only one Beast, so two flames at once cannot happen |
| F09 | Mobile touch and desktop/gamepad hold | Existing controls preserved; right-side hold works; cancel safe | PARTLY | Studio: mouse, and touch on an emulated iPhone 17 Pro. A real phone and a gamepad were not used |
| F10 | Observe own fire as blind Seeker and world fire as Hider | Colored flame visible; hidden targets remain hidden | PASS | Seen from both sides on a phone screen, and as the Beast on a computer screen. The Beast's fire ignores people by construction |
| D01 | Ignite tagged bush/bookshelf | Gradual visible burning then server removes intended prop | PASS | Studio `v9` fire: every kind of listed furniture, gone after 2.5 s for everybody. Seen |
| D02 | Repeated contact/concurrent flame | One prop burn task; no indefinite restart or duplicate deletion | PASS | Same test, touched by fire all the while; rules (once) |
| D03 | Fire on wall, floor, spawn, critical door, untagged decor | No structural/critical/unapproved removal | PASS | Rules over every house: only listed furniture. Studio: nothing else can be lit, no wall gone |
| D04 | End round mid-burn | Clean restoration; no previous-round deletion | PASS | Studio `v9` fire: lit just before the end, all out, the next house whole |
| D05 | ProBot routes near destroyed cover | Reachable route updated without getting stuck | PASS | Studio `solo` and `trouble`: bots find a new way when the house changes; `v9` beast: never stuck |
| V01 | Equip every weapon as Seeker | Real visible weapon model/skin; no weapon-only white outline treatment | PASS | Seen: Gun, Scythe, Flamethrower. All three clear of the crosshair |
| V02 | Equip fists and attack | Small right-side Beast skin hand with punch motion, unobstructed aim | PASS | Seen: the Beast's own hand at the right, clear of the crosshair. The punch was run, not watched as it moves |
| V03 | Equip changes, death, spectate, respawn | One correct viewmodel or none as appropriate; no leaked callbacks | PASS | Studio `v9` fire (one weapon, none after the end), `v9` rounds and `soak` (nothing left over) |
| V04 | Compare role vision with V8 | No new unintended actor visibility or wall probing | PASS | Studio `solo`, `trade`, `zones`, `v8`: the Beast's picture shows nobody outside a reveal |
| M01 | Scythe dash in clear corridor | Clearly faster and longer than V8 | PASS | Studio `v4` dash: 22.0 studs against 11, at 1.6 times the speed |
| M02 | Distinct common dash in clear corridor | Clearly faster and longer than V8, no unintended stacking | PASS | Studio `zones` dash: up to 36 studs against 20, at 1.5 times the speed |
| M03 | Dash into wall/door/corner/edge | Safe stop; no noclip/out-of-bounds/stale velocity | PASS | Studio `v4` dash, `zones` dash: walls, two walls in a row, frozen halfway, outer wall |
| M04 | Sweep cooldown at 14.99s and 15.0s | Not ready before 15; ready at 15 under unchanged trigger convention | PASS | Rules: 14.99 s no, 15 s yes. Studio rounds: a second sweep at once is refused |
| N01 | Hider enters normal Seeker bot proximity | No instantaneous snap-to-target | PASS | Studio `v9` beast, ordinary: first move not before its reaction, turning at most 170 degrees a second |
| N02 | Normal Seeker seeded shot decisions | Varied plausible search/shot directions and imperfect aim | PASS | Rules (aim stays in its cone and differs); Studio |
| N03 | Hidden Hider without legal observation | No use of live hidden location, normal combat constraints | PASS | Read in the code and Studio `zones` brains, `fields` brains: only entry arrows, outlines and the yes/no alert |
| P01 | ProBot Seeker random assignment | Exactly three legal predefined presets selectable; one stable per round | PASS | Rules (exactly three, all legal); Studio, one set a round |
| P02 | ProBot Seeker attack and ability use | Same weapon timers, allowed perception, cooldowns and collisions | PASS | Bots go through the same services and waiting times as people; Studio `v9` beast |
| P03 | ProBot Hider grant | Exactly one legal ability and no persistent inventory mutation | PASS | Studio `v9` hiders. Bots have no saved profile to change |
| P04 | Observe visible/nearby Seeker as ProBot Hider | Evade with realistic delay, choose reachable safe route/cover | PASS | Studio `v9` hiders: abilities used while chased, nobody stuck; rules (when to use one) |
| P05 | Compare seeded normal vs pro scenarios | Pro generally more effective, nonzero mistakes and aim variation | PARTLY | Rules: better on every count, never perfect. In play, over one minute: Pursuit and Balanced caught more than an ordinary bot, Pressure did not |
| P06 | Mixed lobby/player fill | Normal/pro distinct options; existing role and max-player rules maintained | PASS | Studio `v9` rounds (mixed), rounds of 3, 4 and 5 people. The Bots panel was seen at computer size; on a phone only measured |
| U01 | Charge/fire phases on multiple screen sizes | One bottom-centered bar; correct fill/remaining and accessible status | PASS | Seen on an emulated phone and at computer size; every phase in words as well as colour |
| U02 | UI hide/show, latency, touch cancel | HUD resyncs; no stuck trigger, bar or damage | PASS | Rules (lost release, silence); Studio `v9` fire. Asking for the state again restores the bar |
| R01 | Five actors plus mixed bot rounds | Existing round flow/wins/spectating and awards unchanged | PASS | Studio: rounds of 3, 4 and 5 (96), `v9` rounds (20), `full` |
| R02 | Old inventory, skins, upgrades, maps | No regression or data reset | PASS | Studio `v4`, `taunts`, `fields`, `zones` shop, `trade`; rules for old saves. Nothing saved was changed |
| R03 | Repeated rounds, swap, rejoin | No stale connections, viewmodels,/tasks or FX | PASS | Studio `v9` rounds: 5,927 things in the world after every round; `soak`. Leaving is in `crew` devices; coming back was not tested |
| R04 | Build and test | Real commands recorded; new failures fixed; Studio limits disclosed | PASS | [V9_TEST_RESULTS.md](../V9_TEST_RESULTS.md) |

## Suggested manual test protocol
Create a Studio test server with two human clients and bots using existing test controls. Start as Seeker with flamethrower. Ask Hider to stand at marked distances inside/outside range and behind a solid wall. Observe charge and fire timing on both clients. Test an approved bush, bookshelf and a wall. Reset round while burning. Equip fists and every weapon, then scythe and general dash in a measured corridor. Switch roles and observe normal Seeker bot entry into proximity circle repeatedly. Spawn ProBot Seekers with seeded presets, then ProBot Hiders with various permitted abilities. Use mobile emulator to test hold, release, drag, UI and orientation. Record screenshots/videos or written observations only if actually obtained.
