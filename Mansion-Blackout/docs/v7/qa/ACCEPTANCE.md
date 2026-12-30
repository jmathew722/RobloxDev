# V7 • 156 acceptance cases

These cases start unverified. Use the isolated candidate, real team permissions and test profiles. Record environment, map, device, role, start condition, action, expected and observed result, evidence, status and repair or blocker for each ID. Include an additional row per distinct platform where needed. Do not mark integration or publication passed based on a portable test. Remote checks apply only within full release mode.

## A • Baseline, authority and progression

- [ ] A01 — Compare source manifests and Git state. Originals unchanged after isolated V7 run.
- [ ] A02 — Open complete candidate with all true map variants. Verify required scripts and collision definitions load once.
- [ ] A03 — Check release and test destinations. No inherited sync into an older project.
- [ ] A04 — Load new and legacy profiles. All old selections, trophies, lifetime wins, stats and entitlements remain intact.
- [ ] A05 — Simulate load failure. Never overwrite the old record with an empty profile.
- [ ] A06 — Attempt Flash Step at 9 and 10. Reject first. Second succeeds with zero remaining.
- [ ] A07 — Attempt Dead Zone at 19 and 20. Reject first. Second succeeds with zero remaining.
- [ ] A08 — Purchase both from 30. Exactly zero left. No lifetime debit.
- [ ] A09 — Repeat a purchase and retry a lost reply after reconnect. A single debit and durable ownership.
- [ ] A10 — Concurrent purchases from 20. No overspend and no unpaid grant.
- [ ] A11 — Dash accessible at zero balance. Existing equipped Taunt unchanged.
- [ ] A12 — Equip Dash then Flashbang. Only Flashbang remains equipped. Both remain accessible.
- [ ] A13 — Select weapon, circle and existing regular ability together. No duplicate weapon or circle.
- [ ] A14 — Preview Flash Step with default circle. Explain lack of damage, allow a deliberate choice and never auto-spend.
- [ ] A15 — Select Dead Zone while owning but not equipping Flash Step. Standard rate appears.
- [ ] A16 — Attempt a mid-round equip change and stale request after respawn. Neither changes the active loadout.
- [ ] A17 — Send invalid option and wrong encounter in controlled tests. No grants, damage or status.
- [ ] A18 — Rejoin at next lobby. Both trophy purchases persist and the locked selection is correct.

## B • Flash Step movement and controls

- [ ] B01 — At base speed 16 measure 24 on a flat route. Check ordinary speed returns next round.
- [ ] B02 — Switch eligible stat levels. The effective ordinary speed is multiplied once, never repeatedly.
- [ ] B03 — At 16 plus bomb slow expect 19.2. Leaving bomb restores 24.
- [ ] B04 — At 16 with separate B Circle 1.25× active expect 30. Selecting Dead Zone cannot produce that bonus.
- [ ] B05 — Hard movement lock overrides speed. Recompute current permitted value upon release.
- [ ] B06 — Test legitimate Wallbreaker while phasing. Destruction remains limited to its separate active window and approved assets.
- [ ] B07 — Try phone Gun hold and camera pan. No attack UI, projectile or recoil. Normal camera works.
- [ ] B08 — Try mouse, keyboard, gamepad and alternate weapon bindings. No attack for Flash Step.
- [ ] B09 — Contact a Hider with ordinary nondamaging circle. No Fist kill or direct damage.
- [ ] B10 — Traverse a wall beside ordinary Hider. Only Beast passes and wall remains.
- [ ] B11 — Traverse several approved partitions. No limit on count for Flash Step.
- [ ] B12 — Cross a closed approved interior door without opening or destroying it.
- [ ] B13 — Attempt an ordinary solid furniture prop. Preserve normal Beast collision.
- [ ] B14 — Ascend and descend each map's staircases and ramps, including landings. No missing support.
- [ ] B15 — Move into outer shell, lobby boundary, admin barrier and ceiling. No escape.
- [ ] B16 — Test a tagged partition touching an exterior corner. Protected collision prevails.
- [ ] B17 — Test unclassified solid and mixed floor/wall mesh. No unsafe traversal.
- [ ] B18 — Late body accessory and rig change leave intended collision permissions intact.
- [ ] B19 — Stop inside wall before phase ends. Safe supported recovery before collision restoration.
- [ ] B20 — End encounter while embedded and respawn as Hider. No stuck state or wall access.
- [ ] B21 — Switch to Gun in subsequent lobby. Right-side hold, aim and 3/s firing return.

## C • Map rendering and concealment

- [ ] C01 — Capture Hider, ordinary Beast and enhanced Beast at matched viewpoints. Enhanced map is visibly clearer and still more limited than Hider view.
- [ ] C02 — Stair edges, corners, walls and doorway silhouettes remain readable on small device.
- [ ] C03 — Visibility stat affects environment only within intended bounds.
- [ ] C04 — Stand hidden Hider directly in front of enhanced Beast. No body, name, accessories or shadow leak.
- [ ] C05 — Repeat with NPC, equipped syringe, late cosmetic and layered clothing.
- [ ] C06 — Observe a Hider dashing while concealed. No trail, effect, animation or marker leaks.
- [ ] C07 — Stand half inside wall with Hider behind it. No visibility bypass from camera clipping.
- [ ] C08 — Activate scan and let it expire. Only permitted outlines for exact window.
- [ ] C09 — Overlap scan, Scream and Alert. Expiring one does not remove another valid grant.
- [ ] C10 — Plant V6 bomb. Its early concealment and final 3s reveal are preserved.
- [ ] C11 — Trigger Flashbang. Black layer hides all geometry, outlines and ring for 3.5s.
- [ ] C12 — Let scan expire during mask. No stale outline on return.
- [ ] C13 — Hider whiteout covers field and positional information for 3s. Legal actions remain usable.
- [ ] C14 — Spectate then return to play and lobby. No leaking enhanced map or stale actor markers.
- [ ] C15 — Stream or destroy a wall. Map layer updates once without cloning characters or losing concealment.

## D • Dead Zone timing and effects

- [ ] D01 — Use ordinary weapon. Full health sequence per second is 28, 24, 20, 16, 12, 8, 4, 0.
- [ ] D02 — Equip Flash Step. Sequence is 28, 21, 14, 7, 0.
- [ ] D03 — At 0.999 second no loss. At 1.000 exactly one step. Replaying time yields none.
- [ ] D04 — At 3.999 paired Hider has 7 units. At 4.000 one lethal result.
- [ ] D05 — At 6.999 ordinary Hider has 4 units. At 7.000 one lethal result.
- [ ] D06 — Enter at 12.35 and 12.90. Each actor receives a first hit one second after personal entry.
- [ ] D07 — Leave at 0.99 and re-enter. No partial second carries.
- [ ] D08 — Leave at 2.90 normal. 20 units remain. Re-enter and take five full seconds to die.
- [ ] D09 — At an exact due time with actor already outside, no new hit.
- [ ] D10 — Stay outside for 30s. No unintended regeneration or continuing drain.
- [ ] D11 — At exactly 20 studs on same floor take damage. At 20.001 stay safe.
- [ ] D12 — Behind an interior partition within 20 on same floor still counts. Directly upstairs does not.
- [ ] D13 — Climb stairs alongside the Beast. Both assigned the same continuous floor maintain exposure.
- [ ] D14 — Jump on the same floor. No artificial immunity reset.
- [ ] D15 — Inspect field on both sides. 40-stud diameter, follows owner and appears without targets.
- [ ] D16 — Check Hider status cue and source. Correct local value and no numbers above other actors.
- [ ] D17 — Check Beast view with one and three occupants. No identity, direction or tick count leak.
- [ ] D18 — Pairing disabled by choosing another circle. No Dead Zone damage from mere ownership.
- [ ] D19 — Each of four existing weapons uses ordinary tick amount. Legal instant attack remains lethal.
- [ ] D20 — Active shield disables exposure. Five seconds of immunity create no deferred hit.
- [ ] D21 — Shield expires while inside. Wait one whole second before damage resumes.
- [ ] D22 — Trigger lethal damage inside Angel arming interval. Exactly one Angel conversion.
- [ ] D23 — Lethal at exact Angel window end. Ordinary elimination only.
- [ ] D24 — Two simultaneous lethal ticks and one late physical death. Single settlement, correct counts.
- [ ] D25 — Convert to Mini before tick. Exposure cleared and no Beast field inherited.
- [ ] D26 — Deadline exactly equals lethal instant. Timeout takes precedence. One millisecond earlier still counts.
- [ ] D27 — Delayed frame crosses multiple ticks and an exit. Historical interval limits applied loss.
- [ ] D28 — Flashbang blackout does not suspend damage or timer. Ring returns on legitimate expiry.

## E • Dash path and input

- [ ] E01 — Open floor. Move 20 studs forward over nominal 0.20s. No attack, no damage and no extra slot.
- [ ] E02 — Facing differs from camera. Follow accepted horizontal facing, no camera-pitch launch.
- [ ] E03 — One thin wall clears safely without destruction.
- [ ] E04 — One prop clears safely without pushing or destroying it.
- [ ] E05 — One wall with trim and multiple overlapping parts consumes a single pass.
- [ ] E06 — Two distinct walls stop before the second. First 4–7 and second 12–15 give 11.9 in expanded test lane.
- [ ] E07 — Prop then wall stops before wall. Wall then prop stops before prop.
- [ ] E08 — First 4–8 then 8.05–12 has no landing gap. Stop at 3.9.
- [ ] E09 — Thick obstacle from 5 to 22 ends Dash at 4.9. No embed or teleport beyond range.
- [ ] E10 — Two overlapping distinct groups cannot be passed together.
- [ ] E11 — First blocker is protected shell. Stop before it even with unused allowance.
- [ ] E12 — Hard barrier intersects an otherwise allowed wall. Stop on safe side of both.
- [ ] E13 — Door open consumes no pass. Closed eligible door counts once.
- [ ] E14 — Door closes during burst. Revalidate and stop safely. No second crossing.
- [ ] E15 — Very thin obstacle, grazing shoulder and angled wall each count under body sweep.
- [ ] E16 — No headroom beyond wall. Never end in a low ceiling.
- [ ] E17 — Unsupported gap, floor slab, vertical stairs and out-of-bounds destination rejected or clipped safely.
- [ ] E18 — Disconnected mislabeled object spans cannot cross two distinct barriers.
- [ ] E19 — Starting overlap or near-zero free progress rejects without spending cooldown.
- [ ] E20 — Freeze or immobilization blocks activation. No cooldown consumed.
- [ ] E21 — Queue duplicate records or hold down the button. One accepted movement at most.
- [ ] E22 — At 7.999 seconds refuse. At 8.000 allow a fresh valid activation.
- [ ] E23 — Desktop, controller and mobile use existing action mapping. No joystick lock or camera snap.
- [ ] E24 — Cross a live damage instant during Dash. No immunity, delayed damage or restored HP.
- [ ] E25 — Freeze, elimination, map change and transformation mid-burst clear constraints and restore current permissions.
- [ ] E26 — Lagged movement and a large frame interval cannot exceed range or skip the second wall.

## F • Cross-version, device and release

- [ ] F01 — Practice with human Beast against two, three and four bot Hiders. No stationary regression or persistent rewards.
- [ ] F02 — Bot target has identical field damage and uses legal escape routes.
- [ ] F03 — Bot Beast has no access to concealed Hider tracking and respects blackout.
- [ ] F04 — Separate King duel ignores all new equipment and fields.
- [ ] F05 — King bonus, Wild, wheel, shop, skin and replay receipts remain correct.
- [ ] F06 — Skull and attack width upgrades cannot grow the field, radius or Dash distance.
- [ ] F07 — Lethal tick cancels pending Self-Destruct, shared use remains spent.
- [ ] F08 — A lethal blast at exact shared due instant ends the encounter before later tick processing.
- [ ] F09 — Shout, Extractor, Angel, Flashbang and Self-Destruct still work individually.
- [ ] F10 — V6 Gun mobile hold and camera do not become stiff after using Flash Step.
- [ ] F11 — Five-person trace verifies real positions, equipment and one final result.
- [ ] F12 — Full 180s Hunt and ten repeated transitions clear movement, vision, rings and timers.
- [ ] F13 — Compare client/server frame timing and pooled object counts against baseline.
- [ ] F14 — Verify real phone controls separately from emulation. Record hardware limitations.
- [ ] F15 — Confirm candidate contains reviewed geometry, collision tags and assets without live debug fixtures.
- [ ] F16 — Verify final revision, remote SHA, actual CI status and no duplicate deployment action.
- [ ] F17 — Record official existing Roblox place and version and compare with intended target.
- [ ] F18 — Smoke-test fresh server and check recovery version. Original local sources unchanged.

## M • Mandatory mobile Gun repair, first and final builds

Repeat using the real Gun before and after Flash Step integration. Capture phone and simulated results separately. Mark failures or missing hardware explicitly.

- [ ] M01 — Human mobile Gun user enters Hunt. Separate shoot button and its invisible active area are absent.
- [ ] M02 — Left joystick first, right hold second. Both walking and firing continue.
- [ ] M03 — Right hold first, left drag second. Firing continues and movement starts.
- [ ] M04 — Drag the held finger horizontally and vertically. Camera follows once per delta and shot direction follows reticle.
- [ ] M05 — Quick 100 ms swipe pans with no shot. Sustained 140 ms hold begins the first shot under default settings.
- [ ] M06 — Start on left and cross the center. No shot. Start on eligible right and cross left. Original hold persists.
- [ ] M07 — Start on Jump, scan, class, chat, shop, scroll or other control. It never becomes a trigger by sliding.
- [ ] M08 — Add a second right finger. No double stream. Release original thumb. New finger cannot take over until re-pressed.
- [ ] M09 — Release joystick first. Gun continues. Release trigger first. Movement continues.
- [ ] M10 — End a touch over UI with processed status true. Trigger still stops.
- [ ] M11 — Open system menu, lose focus and return. Repeat after orientation change. No unrequested firing.
- [ ] M12 — Test safe areas on a small phone and tablet. Reticle and effective input split agree.
- [ ] M13 — Attempt hold in lobby, Hider, Mini, Angel, spectator and results. No Gun behavior.
- [ ] M14 — Enter blind state while already firing. Camera and shot stream keep responding.
- [ ] M15 — Start a fresh hold while blind. New trigger still works.
- [ ] M16 — Repeat ten equip and respawn cycles. One controller, one stream, no duplicate pan.
- [ ] M17 — Mouse and gamepad keep prior immediate trigger behavior. Hybrid switching does not duplicate.
- [ ] M18 — At 30 and 60 FPS compare five-second movement trials with identical conditions. Difference stays within 5% and no visible hitch.
- [ ] M19 — Ten seconds of stable sustained fire from first shot gives nominal 30 shots with exclusive end.
- [ ] M20 — Repeated taps and device switching cannot bypass server cadence.
- [ ] M21 — A frame stall does not emit a catch-up burst. Release cannot sustain future shots.
- [ ] M22 — Fire at a wall from offset camera. Server blocks the shot at actual muzzle obstruction.
- [ ] M23 — Shoot and turn near an eligible target. Existing hitbox and Skull width apply once.
- [ ] M24 — Hold with base speed 16. No firing-only slowdown or facing lock.
- [ ] M25 — At normal 16 enter bomb radius. Speed becomes 12.8, then 16 on exit.
- [ ] M26 — B Circle boosted speed 20 becomes 16 inside. Lose boost while inside. Speed becomes 12.8.
- [ ] M27 — Change a movement buff during slow. Exit recomputes from current speed.
- [ ] M28 — Freeze overrides movement. When freeze ends resume legitimate active speed without resetting another status.
- [ ] M29 — Fist contact, Scythe dash/sweep and Flame controls work separately without hidden Gun shots.
- [ ] M30 — Check profiler during repeated shots. No synchronous per-shot asset loading or new input bindings.
