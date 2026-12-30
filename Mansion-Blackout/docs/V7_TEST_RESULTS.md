# V7 test results

156 cases from [ACCEPTANCE.md](v7/qa/ACCEPTANCE.md), each marked by the strongest evidence there is.

| State | Meaning | Cases |
|---|---|---|
| STUDIO | Passed in a running Studio game | 53 |
| PARTLY | Some of it passed or was read in the code; the note says what is missing | 57 |
| RULES | Passed only as an offline rule test | 35 |
| NOT RUN | Not tested | 11 |

No real phone or gamepad was used. The 30 M cases repeat V6; V8 then changes the Gun to one shot a second.

## Final runs

- Offline: rules 115, selene, stylua and type check clean. The supplied reference rules pass their own 192.
- New (`zones`): shop 15, drain 17, mates 12, last 8, dash 18, flash 20, alone 16, brains 3.
- V6 (`fields`): shop 12, bomb 33, tag 13, reset 8, shield 16, last 9, late 9, flash 23, brains 8, beast 17, gun 8.
- V5 and V4: shop 14, shout 25, extract 28, late 12, shield 18, angel 27, duel 19; shop 15, dash 12, flame 19.
- Several people: rounds of 3, 4 and 5: 96; `beside` 15; `wishes` 7; `crew` devices 29, mini 24 of 25 (a log line from Roblox itself in a test window). `crew` angels did not run in V7: Studio never opened its clients; `angel` and `mates` cover the change itself.
- `solo` 54, four times in a row after the fix below; bots 6; six rounds in a row 10; trouble 10.

**Found and fixed:** a bot Beast whose last sighting could not be reached stood still until it forgot, up to 14 seconds. It now looks elsewhere.

## Every case

| ID | Expected | State | Evidence |
|---|---|---|---|
| A01 | Compare source manifests and Git state. Originals unchanged after isolated V7 run. | STUDIO | V4 to V6 folders match checksums taken earlier; see V7_STATUS.md |
| A02 | Open complete candidate with all true map variants. Verify required scripts and collision definitions load once. | STUDIO | Rounds of 3, 4 and 5 people on all three maps: `run` 96 |
| A03 | Check release and test destinations. No inherited sync into an older project. | STUDIO | Separate clone, branch V7. Nothing syncs into the older folders |
| A04 | Load new and legacy profiles. All old selections, trophies, lifetime wins, stats and entitlements remain intact. | RULES | Saves of versions 2 to 6 read back whole. No real saved profile was used |
| A05 | Simulate load failure. Never overwrite the old record with an empty profile. | RULES | A profile it does not understand is left alone |
| A06 | Attempt Flash Step at 9 and 10. Reject first. Second succeeds with zero remaining. | STUDIO | `shop` |
| A07 | Attempt Dead Zone at 19 and 20. Reject first. Second succeeds with zero remaining. | STUDIO | `shop` |
| A08 | Purchase both from 30. Exactly zero left. No lifetime debit. | PARTLY | `shop` buys each at its exact price; both from one balance of 30 by the same rule |
| A09 | Repeat a purchase and retry a lost reply after reconnect. A single debit and durable ownership. | PARTLY | `shop`: pressing twice pays once. Reconnecting with a real save was not run |
| A10 | Concurrent purchases from 20. No overspend and no unpaid grant. | RULES | One purchase at a time per profile |
| A11 | Dash accessible at zero balance. Existing equipped Taunt unchanged. | STUDIO | `shop` |
| A12 | Equip Dash then Flashbang. Only Flashbang remains equipped. Both remain accessible. | PARTLY | One role per slot by rule; this exact order was not run |
| A13 | Select weapon, circle and existing regular ability together. No duplicate weapon or circle. | PARTLY | `flash` wears weapon and circle together |
| A14 | Preview Flash Step with default circle. Explain lack of damage, allow a deliberate choice and never auto-spend. | STUDIO | `shop` |
| A15 | Select Dead Zone while owning but not equipping Flash Step. Standard rate appears. | PARTLY | `drain` uses the Gun: step 4. Owning without wearing has no path into the round |
| A16 | Attempt a mid-round equip change and stale request after respawn. Neither changes the active loadout. | PARTLY | Loadout is locked at the start (V5 tests). Not repeated for the new items |
| A17 | Send invalid option and wrong encounter in controlled tests. No grants, damage or status. | PARTLY | Loadout is locked at the start (V5 tests). Not repeated for the new items |
| A18 | Rejoin at next lobby. Both trophy purchases persist and the locked selection is correct. | RULES | Rejoining with a real save was not run |
| B01 | At base speed 16 measure 24 on a flat route. Check ordinary speed returns next round. | STUDIO | `flash`: 24 |
| B02 | Switch eligible stat levels. The effective ordinary speed is multiplied once, never repeatedly. | RULES | All four speeds by rule |
| B03 | At 16 plus bomb slow expect 19.2. Leaving bomb restores 24. | RULES | All four speeds by rule |
| B04 | At 16 with separate B Circle 1.25× active expect 30. Selecting Dead Zone cannot produce that bonus. | RULES | All four speeds by rule |
| B05 | Hard movement lock overrides speed. Recompute current permitted value upon release. | RULES | All four speeds by rule |
| B06 | Test legitimate Wallbreaker while phasing. Destruction remains limited to its separate active window and approved assets. | NOT RUN | Wallbreaker while inside a wall was not tried |
| B07 | Try phone Gun hold and camera pan. No attack UI, projectile or recoil. Normal camera works. | PARTLY | No button and no trigger (`flash`, and looked at). Not with a finger |
| B08 | Try mouse, keyboard, gamepad and alternate weapon bindings. No attack for Flash Step. | PARTLY | The attack action and the raw remote do nothing |
| B09 | Contact a Hider with ordinary nondamaging circle. No Fist kill or direct damage. | STUDIO | `alone`: standing in the ring without the Dead Zone hurts nobody |
| B10 | Traverse a wall beside ordinary Hider. Only Beast passes and wall remains. | PARTLY | The Beast passes and the wall stays. A Hider beside it was not staged |
| B11 | Traverse several approved partitions. No limit on count for Flash Step. | PARTLY | By collision group: only inner wall parts are passable. Walked end to end on the compact map; not each case |
| B12 | Cross a closed approved interior door without opening or destroying it. | NOT RUN | The house has open doorways, no doors |
| B13 | Attempt an ordinary solid furniture prop. Preserve normal Beast collision. | PARTLY | Furniture keeps its ordinary group; not walked into on purpose |
| B14 | Ascend and descend each map's staircases and ramps, including landings. No missing support. | PARTLY | By collision group: only inner wall parts are passable. Walked end to end on the compact map; not each case |
| B15 | Move into outer shell, lobby boundary, admin barrier and ceiling. No escape. | STUDIO | `flash`, `alone`: held against both outer walls |
| B16 | Test a tagged partition touching an exterior corner. Protected collision prevails. | PARTLY | By collision group: only inner wall parts are passable. Walked end to end on the compact map; not each case |
| B17 | Test unclassified solid and mixed floor/wall mesh. No unsafe traversal. | PARTLY | By collision group: only inner wall parts are passable. Walked end to end on the compact map; not each case |
| B18 | Late body accessory and rig change leave intended collision permissions intact. | PARTLY | By collision group: only inner wall parts are passable. Walked end to end on the compact map; not each case |
| B19 | Stop inside wall before phase ends. Safe supported recovery before collision restoration. | STUDIO | `flash`: the hunt ends inside a wall; put beside it with an ordinary body. Next round as a Hider not run |
| B20 | End encounter while embedded and respawn as Hider. No stuck state or wall access. | STUDIO | `flash`: the hunt ends inside a wall; put beside it with an ordinary body. Next round as a Hider not run |
| B21 | Switch to Gun in subsequent lobby. Right-side hold, aim and 3/s firing return. | STUDIO | `fields gun` after it: 30 shots in 9.95 s |
| C01 | Capture Hider, ordinary Beast and enhanced Beast at matched viewpoints. Enhanced map is visibly clearer and still more limited than Hider view. | PARTLY | `flash` counts the lit surfaces and the view was looked at; no matched set of pictures |
| C02 | Stair edges, corners, walls and doorway silhouettes remain readable on small device. | PARTLY | Looked at in one room |
| C03 | Visibility stat affects environment only within intended bounds. | RULES | Sight is the larger of the stat and 80 |
| C04 | Stand hidden Hider directly in front of enhanced Beast. No body, name, accessories or shadow leak. | STUDIO | `flash`: no figure in the Beast's view. Bots only |
| C05 | Repeat with NPC, equipped syringe, late cosmetic and layered clothing. | STUDIO | `flash`: no figure in the Beast's view. Bots only |
| C06 | Observe a Hider dashing while concealed. No trail, effect, animation or marker leaks. | STUDIO | The Dash cue is never sent to the Beast's side |
| C07 | Stand half inside wall with Hider behind it. No visibility bypass from camera clipping. | NOT RUN | tests/rules.luau |
| C08 | Activate scan and let it expire. Only permitted outlines for exact window. | PARTLY | V5 and V6 parts still pass; not repeated with Flash Step on |
| C09 | Overlap scan, Scream and Alert. Expiring one does not remove another valid grant. | PARTLY | V5 and V6 parts still pass; not repeated with Flash Step on |
| C10 | Plant V6 bomb. Its early concealment and final 3s reveal are preserved. | PARTLY | V5 and V6 parts still pass; not repeated with Flash Step on |
| C11 | Trigger Flashbang. Black layer hides all geometry, outlines and ring for 3.5s. | PARTLY | `fields flash` still passes; the ring is in the hidden layer by reading the code |
| C12 | Let scan expire during mask. No stale outline on return. | PARTLY | `fields flash` still passes; the ring is in the hidden layer by reading the code |
| C13 | Hider whiteout covers field and positional information for 3s. Legal actions remain usable. | PARTLY | `fields flash` still passes; the ring is in the hidden layer by reading the code |
| C14 | Spectate then return to play and lobby. No leaking enhanced map or stale actor markers. | PARTLY | Clearing is tested; spectating and broken walls were not repeated |
| C15 | Stream or destroy a wall. Map layer updates once without cloning characters or losing concealment. | PARTLY | Clearing is tested; spectating and broken walls were not repeated |
| D01 | Use ordinary weapon. Full health sequence per second is 28, 24, 20, 16, 12, 8, 4, 0. | STUDIO | `drain`: 28, 24 ... caught at 7 |
| D02 | Equip Flash Step. Sequence is 28, 21, 14, 7, 0. | STUDIO | `last`, `flash`: four seconds |
| D03 | At 0.999 second no loss. At 1.000 exactly one step. Replaying time yields none. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D04 | At 3.999 paired Hider has 7 units. At 4.000 one lethal result. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D05 | At 6.999 ordinary Hider has 4 units. At 7.000 one lethal result. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D06 | Enter at 12.35 and 12.90. Each actor receives a first hit one second after personal entry. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D07 | Leave at 0.99 and re-enter. No partial second carries. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D08 | Leave at 2.90 normal. 20 units remain. Re-enter and take five full seconds to die. | STUDIO | `drain` |
| D09 | At an exact due time with actor already outside, no new hit. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D10 | Stay outside for 30s. No unintended regeneration or continuing drain. | STUDIO | `drain` |
| D11 | At exactly 20 studs on same floor take damage. At 20.001 stay safe. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D12 | Behind an interior partition within 20 on same floor still counts. Directly upstairs does not. | STUDIO | `mates`: a floor above is safe |
| D13 | Climb stairs alongside the Beast. Both assigned the same continuous floor maintain exposure. | RULES | Same floor test as the circle |
| D14 | Jump on the same floor. No artificial immunity reset. | RULES | Same floor test as the circle |
| D15 | Inspect field on both sides. 40-stud diameter, follows owner and appears without targets. | STUDIO | `drain`: ring from the start, own marks only |
| D16 | Check Hider status cue and source. Correct local value and no numbers above other actors. | STUDIO | `drain`: ring from the start, own marks only |
| D17 | Check Beast view with one and three occupants. No identity, direction or tick count leak. | PARTLY | The Beast is sent nothing about steps; read in the code, ring seen in `flash` |
| D18 | Pairing disabled by choosing another circle. No Dead Zone damage from mere ownership. | STUDIO | `alone` |
| D19 | Each of four existing weapons uses ordinary tick amount. Legal instant attack remains lethal. | PARTLY | With the Gun; other weapons share the step |
| D20 | Active shield disables exposure. Five seconds of immunity create no deferred hit. | STUDIO | `mates` |
| D21 | Shield expires while inside. Wait one whole second before damage resumes. | STUDIO | `mates` |
| D22 | Trigger lethal damage inside Angel arming interval. Exactly one Angel conversion. | STUDIO | `mates`: worn out while armed becomes an Angel |
| D23 | Lethal at exact Angel window end. Ordinary elimination only. | RULES | tests/rules.luau |
| D24 | Two simultaneous lethal ticks and one late physical death. Single settlement, correct counts. | STUDIO | `last`: everyone at once, one result |
| D25 | Convert to Mini before tick. Exposure cleared and no Beast field inherited. | PARTLY | Mini is not a Hider and is skipped; not staged |
| D26 | Deadline exactly equals lethal instant. Timeout takes precedence. One millisecond earlier still counts. | RULES | tests/rules.luau |
| D27 | Delayed frame crosses multiple ticks and an exit. Historical interval limits applied loss. | RULES | Exact edges by rules; `drain` covers leaving and coming back |
| D28 | Flashbang blackout does not suspend damage or timer. Ring returns on legitimate expiry. | PARTLY | Masks do not touch the drain; not staged |
| E01 | Open floor. Move 20 studs forward over nominal 0.20s. No attack, no damage and no extra slot. | PARTLY | `dash`: 20 studs. Always through a wall, never on open floor |
| E02 | Facing differs from camera. Follow accepted horizontal facing, no camera-pitch launch. | PARTLY | Follows the body; a different camera was not staged |
| E03 | One thin wall clears safely without destruction. | STUDIO | `dash` |
| E04 | One prop clears safely without pushing or destroying it. | PARTLY | One wall with its trim counts once. Furniture by rules |
| E05 | One wall with trim and multiple overlapping parts consumes a single pass. | PARTLY | One wall with its trim counts once. Furniture by rules |
| E06 | Two distinct walls stop before the second. First 4–7 and second 12–15 give 11.9 in expanded test lane. | STUDIO | `dash`: stopped by the second wall. The exact figures by rules |
| E07 | Prop then wall stops before wall. Wall then prop stops before prop. | RULES | tests/rules.luau |
| E08 | First 4–8 then 8.05–12 has no landing gap. Stop at 3.9. | RULES | tests/rules.luau |
| E09 | Thick obstacle from 5 to 22 ends Dash at 4.9. No embed or teleport beyond range. | RULES | tests/rules.luau |
| E10 | Two overlapping distinct groups cannot be passed together. | RULES | tests/rules.luau |
| E11 | First blocker is protected shell. Stop before it even with unused allowance. | RULES | tests/rules.luau |
| E12 | Hard barrier intersects an otherwise allowed wall. Stop on safe side of both. | RULES | tests/rules.luau |
| E13 | Door open consumes no pass. Closed eligible door counts once. | NOT RUN | The house has no doors |
| E14 | Door closes during burst. Revalidate and stop safely. No second crossing. | NOT RUN | The house has no doors |
| E15 | Very thin obstacle, grazing shoulder and angled wall each count under body sweep. | RULES | tests/rules.luau |
| E16 | No headroom beyond wall. Never end in a low ceiling. | PARTLY | No floor counts as a hard edge; not staged |
| E17 | Unsupported gap, floor slab, vertical stairs and out-of-bounds destination rejected or clipped safely. | PARTLY | No floor counts as a hard edge; not staged |
| E18 | Disconnected mislabeled object spans cannot cross two distinct barriers. | RULES | tests/rules.luau |
| E19 | Starting overlap or near-zero free progress rejects without spending cooldown. | RULES | tests/rules.luau |
| E20 | Freeze or immobilization blocks activation. No cooldown consumed. | PARTLY | Refused by rule; not staged |
| E21 | Queue duplicate records or hold down the button. One accepted movement at most. | STUDIO | `dash`: two presses, one move; refused again before 8 s, accepted after |
| E22 | At 7.999 seconds refuse. At 8.000 allow a fresh valid activation. | STUDIO | `dash`: two presses, one move; refused again before 8 s, accepted after |
| E23 | Desktop, controller and mobile use existing action mapping. No joystick lock or camera snap. | PARTLY | Through the real action, not a finger or a pad |
| E24 | Cross a live damage instant during Dash. No immunity, delayed damage or restored HP. | PARTLY | A Dash settles what is due first; not staged |
| E25 | Freeze, elimination, map change and transformation mid-burst clear constraints and restore current permissions. | STUDIO | `dash`: frozen halfway, never in the wall |
| E26 | Lagged movement and a large frame interval cannot exceed range or skip the second wall. | PARTLY | The server moves the body; no lag was simulated |
| F01 | Practice with human Beast against two, three and four bot Hiders. No stationary regression or persistent rewards. | STUDIO | `bots` with 4, `solo` with 2; 3 in V6 |
| F02 | Bot target has identical field damage and uses legal escape routes. | STUDIO | `brains` |
| F03 | Bot Beast has no access to concealed Hider tracking and respects blackout. | STUDIO | Outlines only, as in V6 |
| F04 | Separate King duel ignores all new equipment and fields. | STUDIO | `beside`, `duel` |
| F05 | King bonus, Wild, wheel, shop, skin and replay receipts remain correct. | STUDIO | `solo`, `v4 shop`, `taunts shop` |
| F06 | Skull and attack width upgrades cannot grow the field, radius or Dash distance. | RULES | tests/rules.luau |
| F07 | Lethal tick cancels pending Self-Destruct, shared use remains spent. | STUDIO | `mates` |
| F08 | A lethal blast at exact shared due instant ends the encounter before later tick processing. | RULES | tests/rules.luau |
| F09 | Shout, Extractor, Angel, Flashbang and Self-Destruct still work individually. | STUDIO | All V5 and V6 parts |
| F10 | V6 Gun mobile hold and camera do not become stiff after using Flash Step. | PARTLY | The Gun is unchanged; no phone |
| F11 | Five-person trace verifies real positions, equipment and one final result. | STUDIO | `run`: 96, five people |
| F12 | Full 180s Hunt and ten repeated transitions clear movement, vision, rings and timers. | PARTLY | Six rounds in a row. A full three minutes was last run in V6 |
| F13 | Compare client/server frame timing and pooled object counts against baseline. | PARTLY | Object counts level; no profiler |
| F14 | Verify real phone controls separately from emulation. Record hardware limitations. | NOT RUN | No phone here |
| F15 | Confirm candidate contains reviewed geometry, collision tags and assets without live debug fixtures. | PARTLY | Release build has no test scripts |
| F16 | Verify final revision, remote SHA, actual CI status and no duplicate deployment action. | STUDIO | Pushed; the remote was read back. No CI in this repository |
| F17 | Record official existing Roblox place and version and compare with intended target. | NOT RUN | Not published: the owner publishes V6 to V8 together |
| F18 | Smoke-test fresh server and check recovery version. Original local sources unchanged. | NOT RUN | Not published: the owner publishes V6 to V8 together |
| M01 | Human mobile Gun user enters Hunt. Separate shoot button and its invisible active area are absent. | STUDIO | V6 emulation, code unchanged |
| M02 | Left joystick first, right hold second. Both walking and firing continue. | PARTLY | V6: each finger alone; Studio cannot hold two |
| M03 | Right hold first, left drag second. Firing continues and movement starts. | PARTLY | V6: each finger alone; Studio cannot hold two |
| M04 | Drag the held finger horizontally and vertically. Camera follows once per delta and shot direction follows reticle. | STUDIO | V6 emulation |
| M05 | Quick 100 ms swipe pans with no shot. Sustained 140 ms hold begins the first shot under default settings. | STUDIO | V6 emulation, code unchanged |
| M06 | Start on left and cross the center. No shot. Start on eligible right and cross left. Original hold persists. | STUDIO | V6 emulation |
| M07 | Start on Jump, scan, class, chat, shop, scroll or other control. It never becomes a trigger by sliding. | PARTLY | As in V6_TEST_RESULTS.md |
| M08 | Add a second right finger. No double stream. Release original thumb. New finger cannot take over until re-pressed. | RULES | tests/rules.luau |
| M09 | Release joystick first. Gun continues. Release trigger first. Movement continues. | RULES | tests/rules.luau |
| M10 | End a touch over UI with processed status true. Trigger still stops. | NOT RUN | tests/rules.luau |
| M11 | Open system menu, lose focus and return. Repeat after orientation change. No unrequested firing. | NOT RUN | tests/rules.luau |
| M12 | Test safe areas on a small phone and tablet. Reticle and effective input split agree. | PARTLY | As in V6_TEST_RESULTS.md |
| M13 | Attempt hold in lobby, Hider, Mini, Angel, spectator and results. No Gun behavior. | PARTLY | As in V6_TEST_RESULTS.md |
| M14 | Enter blind state while already firing. Camera and shot stream keep responding. | PARTLY | As in V6_TEST_RESULTS.md |
| M15 | Start a fresh hold while blind. New trigger still works. | PARTLY | As in V6_TEST_RESULTS.md |
| M16 | Repeat ten equip and respawn cycles. One controller, one stream, no duplicate pan. | PARTLY | As in V6_TEST_RESULTS.md |
| M17 | Mouse and gamepad keep prior immediate trigger behavior. Hybrid switching does not duplicate. | PARTLY | As in V6_TEST_RESULTS.md |
| M18 | At 30 and 60 FPS compare five-second movement trials with identical conditions. Difference stays within 5% and no visible hitch. | PARTLY | V6 `gun`, repeated in V7: same speed firing or not. No 30 FPS run |
| M19 | Ten seconds of stable sustained fire from first shot gives nominal 30 shots with exclusive end. | STUDIO | `fields gun` |
| M20 | Repeated taps and device switching cannot bypass server cadence. | STUDIO | `fields gun` |
| M21 | A frame stall does not emit a catch-up burst. Release cannot sustain future shots. | PARTLY | None after letting go; no stall staged |
| M22 | Fire at a wall from offset camera. Server blocks the shot at actual muzzle obstruction. | PARTLY | Unchanged since V5 |
| M23 | Shoot and turn near an eligible target. Existing hitbox and Skull width apply once. | PARTLY | Unchanged since V5 |
| M24 | Hold with base speed 16. No firing-only slowdown or facing lock. | STUDIO | V6 parts, repeated |
| M25 | At normal 16 enter bomb radius. Speed becomes 12.8, then 16 on exit. | STUDIO | V6 parts, repeated |
| M26 | B Circle boosted speed 20 becomes 16 inside. Lose boost while inside. Speed becomes 12.8. | STUDIO | `fields bomb` |
| M27 | Change a movement buff during slow. Exit recomputes from current speed. | RULES | tests/rules.luau |
| M28 | Freeze overrides movement. When freeze ends resume legitimate active speed without resetting another status. | STUDIO | V6 parts, repeated |
| M29 | Fist contact, Scythe dash/sweep and Flame controls work separately without hidden Gun shots. | STUDIO | `v4` dash and flame |
| M30 | Check profiler during repeated shots. No synchronous per-shot asset loading or new input bindings. | NOT RUN | No profiler run |
