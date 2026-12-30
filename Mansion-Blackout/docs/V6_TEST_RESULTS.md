# V6 test results

116 cases from [ACCEPTANCE.md](v6/qa/ACCEPTANCE.md). Each is marked by the strongest evidence there is:

| State | Meaning | Cases |
|---|---|---|
| STUDIO | Passed in a running Studio game, by automatic test or by looking | 47 |
| PARTLY | Some of it passed in Studio or on inspection; the note says what is missing | 43 |
| RULES | Passed only as an offline rule test; not seen in a running game | 19 |
| LIVE | Confirmed on the remote | 2 |
| NOT RUN | Not tested | 5 |

"Emulated" means Studio's device emulator with one finger. No real phone and no real gamepad were used.

## Final runs

- Offline: rules 107, selene, stylua and type check clean. The supplied reference rules pass their own 190 checks.
- One person, on the last game code: `fields` shop 12, bomb 33, tag 13, reset 8, shield 16, last 9, late 9, flash 23, brains 8, beast 17, gun 8; V4 shop 15, dash 12, flame 19; V5 shop 14, shout 25, extract 28, late 12, shield 18, angel 27, duel 19; solo 54; bots with 2, 3 and 4; trouble 10.
- Several people: `crew` devices 29, mini 25, angels 25, knockout 26 of 27; `beside` 15; `full` 16. The one failure is a log line from Roblox itself in a test window ("Failure to Start CoreScript module TopBar").
- Earlier in V6, before the last bot fix: `wishes` 7, rounds of 3, 4 and 5 people 96.
- 24 rounds in a row: the same object counts every round, memory level. A run of 10 had failed its memory check; the longer run shows that was the collector's timing.

**Found by these runs and fixed:** a Hider bot pressed against the kitchen counter could find no path out and stood there for a whole hunt. It now steps clear first. `bots` with 4 starts one on that spot.

## Every case

Names in `code` are test parts; see [TEST_PLAN.md](TEST_PLAN.md).

| ID | Expected | State | Evidence |
|---|---|---|---|
| A01 | Locate actual latest place and source. Verify the independent copy has every baseline room, asset and script. | STUDIO | Separate clone on branch V6 from the released V5; every V5 test part still passes |
| A02 | Compare before and after manifests. Original local files and Git metadata remain unchanged. | STUDIO | V4 source, place and Git data match checksums taken before the work; see V6_RELEASE_REPORT.md |
| A03 | Check source mapping. Every new production module is reachable from the real boot path. | STUDIO | Type check clean, and every new module runs in the tests |
| A04 | Start two encounters. Neither cast, timer, reveal nor result affects the other. | PARTLY | A server runs one round and one duel at a time: `beside`. Not tried with a device lying in the round |
| A05 | Replay an earlier encounter token after respawn. No action or spend occurs. | PARTLY | Old round, revision and sequence numbers are refused (V5 `late`, rules). Not replayed for the two new roles |
| A06 | Simulate an end-of-round stall. Process a fuse due before deadline once and suppress one due exactly at deadline. | RULES | Due before the end goes off however late; due at the end never does |
| A07 | Submit wrong role, malformed intent and stale generation fixtures. Each fails closed with no state mutation. | PARTLY | Rules for wrong role and ended round; malformed calls to the shared role remote were tested in V5 |
| A08 | Reconnect an authorized viewer. Receive only their current effects and remaining time. | PARTLY | `devices`: asking for the state again keeps the mask. A real reconnect was not run |
| B01 | Human mobile Gun user enters Hunt. Separate shoot button and its invisible active area are absent. | STUDIO | iPhone 7 emulation: no fire button; holding on the empty screen fires, SCAN does not |
| B02 | Left joystick first, right hold second. Both walking and firing continue. | PARTLY | Rules, and each finger by itself in emulation. Studio cannot hold two |
| B03 | Right hold first, left drag second. Firing continues and movement starts. | PARTLY | As B02 |
| B04 | Drag the held finger horizontally and vertically. Camera follows once per delta and shot direction follows reticle. | STUDIO | Emulated: dragging a held finger turns the view and the shots go on |
| B05 | Quick 100 ms swipe pans with no shot. Sustained 140 ms hold begins the first shot under default settings. | STUDIO | Emulated: a 116 ms touch fires nothing; a hold fires. 140 ms exactly by rules |
| B06 | Start on left and cross the center. No shot. Start on eligible right and cross left. Original hold persists. | STUDIO | Emulated, both directions |
| B07 | Start on Jump, scan, class, chat, shop, scroll or other control. It never becomes a trigger by sliding. | PARTLY | SCAN tried in emulation; the other controls by the same rule only |
| B08 | Add a second right finger. No double stream. Release original thumb. New finger cannot take over until re-pressed. | RULES | One finger owns the trigger |
| B09 | Release joystick first. Gun continues. Release trigger first. Movement continues. | RULES | Letting go of another finger changes nothing |
| B10 | End a touch over UI with processed status true. Trigger still stops. | NOT RUN | The code stops on every touch end, processed or not; not tried |
| B11 | Open system menu, lose focus and return. Repeat after orientation change. No unrequested firing. | NOT RUN | The code stops on menu, lost focus and turning the device; not tried |
| B12 | Test safe areas on a small phone and tablet. Reticle and effective input split agree. | PARTLY | iPhone 7 and iPad looked at in emulation |
| B13 | Attempt hold in lobby, Hider, Mini, Angel, spectator and results. No Gun behavior. | PARTLY | A Hider has only its own button; the other roles by reading the code |
| B14 | Enter blind state while already firing. Camera and shot stream keep responding. | PARTLY | `beast`: shots go on through the burst. Fired through the attack action, not a finger |
| B15 | Start a fresh hold while blind. New trigger still works. | PARTLY | `beast`: a fresh hold fires while blind. Not with a finger |
| B16 | Repeat ten equip and respawn cycles. One controller, one stream, no duplicate pan. | PARTLY | 24 rounds leave the same number of objects. Not with touch |
| B17 | Mouse and gamepad keep prior immediate trigger behavior. Hybrid switching does not duplicate. | PARTLY | Mouse and attack action tested; no real gamepad, no switching in mid-hold |
| B18 | At 30 and 60 FPS compare five-second movement trials with identical conditions. Difference stays within 5% and no visible hitch. | PARTLY | `gun`: 16.00 against 16.00 studs a second. Not repeated at 30 FPS |
| C01 | Ten seconds of stable sustained fire from first shot gives nominal 30 shots with exclusive end. | STUDIO | `gun`: 30 shots in 9.95 s. V5 managed 28 |
| C02 | Repeated taps and device switching cannot bypass server cadence. | STUDIO | `gun`: hammering the remote is no faster |
| C03 | A frame stall does not emit a catch-up burst. Release cannot sustain future shots. | PARTLY | `gun`: none after letting go. A frame stall was not staged |
| C04 | Fire at a wall from offset camera. Server blocks the shot at actual muzzle obstruction. | PARTLY | Unchanged from V5, where it was tested; not repeated |
| C05 | Shoot and turn near an eligible target. Existing hitbox and Skull width apply once. | PARTLY | Unchanged from V5; not repeated |
| C06 | Hold with base speed 16. No firing-only slowdown or facing lock. | STUDIO | `gun` |
| C07 | At normal 16 enter bomb radius. Speed becomes 12.8, then 16 on exit. | STUDIO | `bomb`, `tag`: 12.8 inside, 16 after |
| C08 | B Circle boosted speed 20 becomes 16 inside. Lose boost while inside. Speed becomes 12.8. | PARTLY | `bomb`: 20 becomes 16. Losing the boost while inside by rules |
| C09 | Change a movement buff during slow. Exit recomputes from current speed. | RULES | Speed is always worked out afresh |
| C10 | Freeze overrides movement. When freeze ends resume legitimate active speed without resetting another status. | STUDIO | `bomb`: a freeze is still a freeze, and thaws into the slow |
| C11 | Fist contact, Scythe dash/sweep and Flame controls work separately without hidden Gun shots. | STUDIO | V4 dash and flame, V5 parts |
| C12 | Check profiler during repeated shots. No synchronous per-shot asset loading or new input bindings. | NOT RUN | No profiler run |
| D01 | Load a real-shaped legacy fixture. Old ownership, perks, selected role and unknown keys survive. | RULES | A V5 save, with unknown keys |
| D02 | Buy Self-Destruct at 14 and 15. First is refused. Second unlocks with zero left. | STUDIO | `shop` |
| D03 | Buy Flashbang at 9 and 10. First is refused. Second unlocks with zero left. | STUDIO | `shop` |
| D04 | Buy both with 25. Balance becomes zero. Lifetime wins unchanged. | RULES | tests/rules.luau |
| D05 | Replay a purchase after lost response. No second debit. | RULES | tests/rules.luau |
| D06 | Concurrently buy both with 15. Cannot overspend or receive unpaid items. | STUDIO | `shop` |
| D07 | Simulate failed load and failed save. Never overwrite progress with a blank record. | RULES | tests/rules.luau |
| D08 | Rejoin and inspect both permanent roles. Equip one and verify a single locked active slot. | PARTLY | Buying and equipping tested; rejoining with a real save was not |
| D09 | Attempt selection changes after roster lock. Current abilities remain immutable. | PARTLY | Locked at the start of the round in V5 tests; not repeated for the new roles |
| D10 | Inspect lobby copy at small width. Costs, ally risk, shared cap and durations are legible. | STUDIO | Looked at on an emulated phone |
| E01 | Two qualified Hiders activate in same server step. One field and exactly one accepted use. | STUDIO | `devices`: two press together, one plants |
| E02 | Invalid placement followed by valid plant from another Hider. Valid plant can succeed. | PARTLY | `tag`: refused in the air and while frozen, then accepted, for the same Hider |
| E03 | After consumption another user tries later. Denied until next encounter. A parallel match retains its slot. | STUDIO | `bomb`, `devices`. A server has only one round |
| E04 | Planter tries movement, jump, dash and knockback. Site stays fixed and camera still pans. | PARTLY | `bomb`: rooted. Dash and knockback do not exist for Hiders; the camera was not measured |
| E05 | At 1.999 s no bomb-specific reveal. At 2.000 s main Beast sees planter, marker and 3 s countdown. | STUDIO | `bomb`: unseen at 1.85 s, seen for the last 3 s. The exact edge by rules |
| E06 | Scan before warning. When one grant ends the other can still authorize visibility. | STUDIO | `beast`: a tag ends the bomb and not the scan |
| E07 | Main Beast enters before reveal and slows without receiving the early marker. | STUDIO | `bomb`, `beast` |
| E08 | At 4.999 s field active. At 5.000 s one blast and immediate owner elimination. | STUDIO | `bomb`: nothing at 4.7 s, off at 5 s. The exact edge by rules |
| E09 | Place Beast exactly 18 studs away. Half-max damage applies. At 18.001 no damage. | RULES | tests/rules.luau |
| E10 | Move from inside to outside just before detonation. Only burst-time position matters. | PARTLY | Positions are read once, at the blast; crossing the edge just before was not staged |
| E11 | Main Beast upstairs directly above is safe. Same-floor internal wall does not block blast. | PARTLY | Another floor is safe (`bomb`, for a Hider). The Beast above, and the wall, by rules |
| E12 | Main Beast HP at 10, 7, 5 and 2 becomes 5, 2, 0 and 0. | STUDIO | 10 to 5 and 5 to 0 in Studio; 7 and 2 by rules |
| E13 | A blast plus five valid punches across two Hiders triggers one knockout. | RULES | tests/rules.luau |
| E14 | Unprotected friendly inside dies. Outside Hider survives. No extra Beast weapon kill. | STUDIO | `bomb` |
| E15 | Protected ally survives. At exact shield end a fresh blast can eliminate. | PARTLY | `shield`: a protected ally lives. The exact end by rules |
| E16 | Protected Hider cannot plant. Armed planter cannot receive Protect. Denials do not spend additional charges. | STUDIO | `shield` |
| E17 | Armed Angel Hider dies to collateral without conversion. Already active Angel remains. | PARTLY | `shield`: an Angel is untouched. An armed one by rules |
| E18 | Mini in range loses active support. No second seat or duplicate result. | STUDIO | `shield`: the Mini loses its powers. Seat and result by rules |
| E19 | Beast tags planter during wind-up. Field cancels, shared slot stays used, no delayed explosion. | STUDIO | `tag` |
| E20 | Reset, quit and character invalidation release lock and slow with correct removal causes. | STUDIO | `reset`, `devices` |
| E21 | No victim except owner inside. Owner still dies at detonation. | RULES | tests/rules.luau |
| E22 | Replayed timer or physical death callback cannot double damage or pay twice. | RULES | tests/rules.luau |
| E23 | Check visual at ground and from upper floor. Center, 36-stud diameter and visible expiry agree. | PARTLY | Looked at from the ground; not from the floor above |
| E24 | Inspect props and terrain after burst. No accidental Roblox explosion damage or lingering collisions. | STUDIO | `bomb`: no Explosion is made and nothing is left |
| F01 | Place at time zero. Main Beast sees fixed marker and warning circle immediately without caster tracking. | STUDIO | `flash`, `beast` |
| F02 | Caster runs out. Device does not follow and caster is safe. | PARTLY | `flash`: the caster can walk. Not walked clear of it before the burst |
| F03 | Caster stays within range. Whiteout includes caster. | STUDIO | `flash` |
| F04 | At 1.999 s no mask. At 2 s exactly one snapshot. | STUDIO | `flash` |
| F05 | Test 26 and 26.001 studs on same floor. Only the edge and inside count. | RULES | tests/rules.luau |
| F06 | A different floor is safe. Interior wall on same floor does not block. | RULES | tests/rules.luau |
| F07 | Enter just before impact and leave just after. Remain affected for full duration. | PARTLY | Who is hit is decided once, at the burst; leaving just after was not staged |
| F08 | Enter just after burst. No retroactive effect. | PARTLY | As F07, for entering |
| F09 | Main Beast sees black at 5.499 s from plant and normal allowed world at 5.5 s. | STUDIO | `flash`, `devices`: the Beast sees again last. The exact time by rules |
| F10 | Other affected subjects see white at 4.999 s and normal view at 5.0 s. | STUDIO | `flash`, `devices`. The exact time by rules |
| F11 | Inspect outlines, avatars, enemy labels, direction arrows, Angel markers and ring VFX. No world leaks. | PARTLY | Both sheets looked at: only controls show. Not looked at with every marker up at once |
| F12 | While masked use jump, camera, Gun, active weapon and legal power controls. No new freeze or speed loss. | PARTLY | `beast`: shooting and walking. Jump and the other weapons were not tried under it |
| F13 | Protect blocks lethal attacks only. Flash still applies. | RULES | tests/rules.luau |
| F14 | Scan during blackout expires on schedule. Recover only still-valid grants. | PARTLY | Scan and mask end separately by design; not staged together |
| F15 | Two different users flash one second apart. Later expiry wins without adding durations or strobing. | STUDIO | `flash`: the second extends the first without a gap |
| F16 | Repeat activation by same caster fails. Another equipped Hider retains their cast. | STUDIO | `flash` |
| F17 | Eliminate the caster after placement with others alive. Device still bursts. | STUDIO | `flash` |
| F18 | End match during fuse or mask. No residual effect or lobby flash. | STUDIO | `late` |
| F19 | Deliver burst 0.4s late. Beast has 3.1s remaining. Already expired delivery renders nothing. | PARTLY | The mask ends at a time the server gives, so a late one is shorter; lateness was not simulated |
| F20 | Enable reduced brightness. World is fully obscured for identical duration with no rapid flashes. | STUDIO | `flash`: grey, and it hides just as much |
| F21 | Multiple simultaneous rings clean up independently. No extra frame of visible world in continuous coverage. | PARTLY | `flash`: no gap between two masks. Two rings at once not looked at frame by frame |
| F22 | Mini and Angel inside receive white. Spectators and unrelated duel see no personal mask. | PARTLY | `devices`: a spectator sees none. Mini and Angel by rules |
| G01 | Last Hider sacrifices against Beast at 5 HP. Hider side wins and planter receives one eligible result. | PARTLY | `last`: the win, in Practice. The saved result by rules |
| G02 | Last Hider misses. Surviving Beast wins if legitimate removals only. | RULES | tests/rules.luau |
| G03 | A forfeit prevents a clean sweep when no Hider remains. No invented kill or extra payout. | RULES | tests/rules.luau |
| G04 | A nonlethal planter gets no survival win if others survive. Existing King bonus still applies when eligible. | RULES | tests/rules.luau |
| G05 | Replay the same result after save retry. No second wheel, skill, trophy or streak update. | RULES | tests/rules.luau |
| G06 | One eligible 5× result advances Wild once. King bonus stays flat even with skin replacement. | STUDIO | `crew` knockout |
| G07 | Practice uses both abilities with zero ordinary permanent rewards. | STUDIO | `last`, `bomb` |
| G08 | King arena remains one Hider with Punch against Gun robot. No V6 controls or shared locks. | STUDIO | V5 duel, `beside` |
| G09 | Human chooses Seeker against two, three and four moving bots. Confirm all map sizes and avatar behavior. | STUDIO | `bots` with 2, 3 and 4 |
| G10 | Hider bots evade visible fields and resume hiding. No navigation deadlock. | STUDIO | `brains`, `bots`. A bot that could stand stuck at the kitchen counter was found and fixed |
| G11 | Beast bot slows inside, cannot track hidden planter early and loses visual tracking under mask. | PARTLY | `brains`: a Beast bot runs from a flash; slow in `bomb`. Losing sight under a mask by reading the code |
| G12 | Check all V5 roles, transitions, Spectate and personal avatar restoration after a masked match. | PARTLY | All V5 parts pass; the own avatar after a match in which someone was masked was not looked at |
| G13 | Run ten rounds with interrupted effects. No growing count of instances, callbacks or statuses. | STUDIO | 24 rounds: same object counts every round, memory level |
| G14 | Complete one real 180-second Hunt. Verify deadline, eligibility, cleanup and re-entry. | STUDIO | `full`: a real 180 s hunt, without the new devices in it |
| H01 | Match release artifact to tested source, map, required assets and permissions. Verify no test fixtures ship. | PARTLY | The release build comes from the tested source and holds no test files; its final check belongs to the joint release |
| H02 | Review device evidence, blocked tests and known defects before production. | PARTLY | Emulated phone and tablet only; open points are in V6_STATUS.md |
| H03 | Verify target owner, universe, place, rollback version, upstream and auto-publish trigger. | PARTLY | Place, universe and the version to go back to (19) are known. Nothing publishes by itself |
| H04 | Verify staged diff contains only intended changes and obtain actual commit SHA. | LIVE | Only V6 files were staged; the commit is on branch V6 |
| H05 | Check remote or merge SHA and CI state independently. | LIVE | The remote branch has the same commit. The repository has no CI |
| H06 | Check one official new place version against the intended artifact. No duplicate publication. | NOT RUN | V6 is not published by itself: the owner publishes V6, V7 and V8 together |
| H07 | Join a fresh server and record smoke result or concrete access blocker. | NOT RUN | As H06 |
| H08 | Compare original project manifest and verify rollback plan retains purchased roles. | PARTLY | The V4 folder was compared; going back is explained in V6_RELEASE_REPORT.md, not rehearsed |
