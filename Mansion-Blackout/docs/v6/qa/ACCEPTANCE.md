# V6 • 116 acceptance checks

Every row begins unverified. Use isolated profiles, production-equivalent code and actual device evidence. For each case record build, environment, preconditions, action, expected result, observed result, state, evidence and any fix. Split multi-device cases if results differ. Follow the selected mode. Mark publication checks out of scope for local-only runs.

## A • Source and integration

- [ ] A01 — Locate actual latest place and source. Verify the independent copy has every baseline room, asset and script.
- [ ] A02 — Compare before and after manifests. Original local files and Git metadata remain unchanged.
- [ ] A03 — Check source mapping. Every new production module is reachable from the real boot path.
- [ ] A04 — Start two encounters. Neither cast, timer, reveal nor result affects the other.
- [ ] A05 — Replay an earlier encounter token after respawn. No action or spend occurs.
- [ ] A06 — Simulate an end-of-round stall. Process a fuse due before deadline once and suppress one due exactly at deadline.
- [ ] A07 — Submit wrong role, malformed intent and stale generation fixtures. Each fails closed with no state mutation.
- [ ] A08 — Reconnect an authorized viewer. Receive only their current effects and remaining time.

## B • Touch and camera

- [ ] B01 — Human mobile Gun user enters Hunt. Separate shoot button and its invisible active area are absent.
- [ ] B02 — Left joystick first, right hold second. Both walking and firing continue.
- [ ] B03 — Right hold first, left drag second. Firing continues and movement starts.
- [ ] B04 — Drag the held finger horizontally and vertically. Camera follows once per delta and shot direction follows reticle.
- [ ] B05 — Quick 100 ms swipe pans with no shot. Sustained 140 ms hold begins the first shot under default settings.
- [ ] B06 — Start on left and cross the center. No shot. Start on eligible right and cross left. Original hold persists.
- [ ] B07 — Start on Jump, scan, class, chat, shop, scroll or other control. It never becomes a trigger by sliding.
- [ ] B08 — Add a second right finger. No double stream. Release original thumb. New finger cannot take over until re-pressed.
- [ ] B09 — Release joystick first. Gun continues. Release trigger first. Movement continues.
- [ ] B10 — End a touch over UI with processed status true. Trigger still stops.
- [ ] B11 — Open system menu, lose focus and return. Repeat after orientation change. No unrequested firing.
- [ ] B12 — Test safe areas on a small phone and tablet. Reticle and effective input split agree.
- [ ] B13 — Attempt hold in lobby, Hider, Mini, Angel, spectator and results. No Gun behavior.
- [ ] B14 — Enter blind state while already firing. Camera and shot stream keep responding.
- [ ] B15 — Start a fresh hold while blind. New trigger still works.
- [ ] B16 — Repeat ten equip and respawn cycles. One controller, one stream, no duplicate pan.
- [ ] B17 — Mouse and gamepad keep prior immediate trigger behavior. Hybrid switching does not duplicate.
- [ ] B18 — At 30 and 60 FPS compare five-second movement trials with identical conditions. Difference stays within 5% and no visible hitch.

## C • Weapon and movement

- [ ] C01 — Ten seconds of stable sustained fire from first shot gives nominal 30 shots with exclusive end.
- [ ] C02 — Repeated taps and device switching cannot bypass server cadence.
- [ ] C03 — A frame stall does not emit a catch-up burst. Release cannot sustain future shots.
- [ ] C04 — Fire at a wall from offset camera. Server blocks the shot at actual muzzle obstruction.
- [ ] C05 — Shoot and turn near an eligible target. Existing hitbox and Skull width apply once.
- [ ] C06 — Hold with base speed 16. No firing-only slowdown or facing lock.
- [ ] C07 — At normal 16 enter bomb radius. Speed becomes 12.8, then 16 on exit.
- [ ] C08 — B Circle boosted speed 20 becomes 16 inside. Lose boost while inside. Speed becomes 12.8.
- [ ] C09 — Change a movement buff during slow. Exit recomputes from current speed.
- [ ] C10 — Freeze overrides movement. When freeze ends resume legitimate active speed without resetting another status.
- [ ] C11 — Fist contact, Scythe dash/sweep and Flame controls work separately without hidden Gun shots.
- [ ] C12 — Check profiler during repeated shots. No synchronous per-shot asset loading or new input bindings.

## D • Shop and roles

- [ ] D01 — Load a real-shaped legacy fixture. Old ownership, perks, selected role and unknown keys survive.
- [ ] D02 — Buy Self-Destruct at 14 and 15. First is refused. Second unlocks with zero left.
- [ ] D03 — Buy Flashbang at 9 and 10. First is refused. Second unlocks with zero left.
- [ ] D04 — Buy both with 25. Balance becomes zero. Lifetime wins unchanged.
- [ ] D05 — Replay a purchase after lost response. No second debit.
- [ ] D06 — Concurrently buy both with 15. Cannot overspend or receive unpaid items.
- [ ] D07 — Simulate failed load and failed save. Never overwrite progress with a blank record.
- [ ] D08 — Rejoin and inspect both permanent roles. Equip one and verify a single locked active slot.
- [ ] D09 — Attempt selection changes after roster lock. Current abilities remain immutable.
- [ ] D10 — Inspect lobby copy at small width. Costs, ally risk, shared cap and durations are legible.

## E • Self-Destruct

- [ ] E01 — Two qualified Hiders activate in same server step. One field and exactly one accepted use.
- [ ] E02 — Invalid placement followed by valid plant from another Hider. Valid plant can succeed.
- [ ] E03 — After consumption another user tries later. Denied until next encounter. A parallel match retains its slot.
- [ ] E04 — Planter tries movement, jump, dash and knockback. Site stays fixed and camera still pans.
- [ ] E05 — At 1.999 s no bomb-specific reveal. At 2.000 s main Beast sees planter, marker and 3 s countdown.
- [ ] E06 — Scan before warning. When one grant ends the other can still authorize visibility.
- [ ] E07 — Main Beast enters before reveal and slows without receiving the early marker.
- [ ] E08 — At 4.999 s field active. At 5.000 s one blast and immediate owner elimination.
- [ ] E09 — Place Beast exactly 18 studs away. Half-max damage applies. At 18.001 no damage.
- [ ] E10 — Move from inside to outside just before detonation. Only burst-time position matters.
- [ ] E11 — Main Beast upstairs directly above is safe. Same-floor internal wall does not block blast.
- [ ] E12 — Main Beast HP at 10, 7, 5 and 2 becomes 5, 2, 0 and 0.
- [ ] E13 — A blast plus five valid punches across two Hiders triggers one knockout.
- [ ] E14 — Unprotected friendly inside dies. Outside Hider survives. No extra Beast weapon kill.
- [ ] E15 — Protected ally survives. At exact shield end a fresh blast can eliminate.
- [ ] E16 — Protected Hider cannot plant. Armed planter cannot receive Protect. Denials do not spend additional charges.
- [ ] E17 — Armed Angel Hider dies to collateral without conversion. Already active Angel remains.
- [ ] E18 — Mini in range loses active support. No second seat or duplicate result.
- [ ] E19 — Beast tags planter during wind-up. Field cancels, shared slot stays used, no delayed explosion.
- [ ] E20 — Reset, quit and character invalidation release lock and slow with correct removal causes.
- [ ] E21 — No victim except owner inside. Owner still dies at detonation.
- [ ] E22 — Replayed timer or physical death callback cannot double damage or pay twice.
- [ ] E23 — Check visual at ground and from upper floor. Center, 36-stud diameter and visible expiry agree.
- [ ] E24 — Inspect props and terrain after burst. No accidental Roblox explosion damage or lingering collisions.

## F • Flashbang

- [ ] F01 — Place at time zero. Main Beast sees fixed marker and warning circle immediately without caster tracking.
- [ ] F02 — Caster runs out. Device does not follow and caster is safe.
- [ ] F03 — Caster stays within range. Whiteout includes caster.
- [ ] F04 — At 1.999 s no mask. At 2 s exactly one snapshot.
- [ ] F05 — Test 26 and 26.001 studs on same floor. Only the edge and inside count.
- [ ] F06 — A different floor is safe. Interior wall on same floor does not block.
- [ ] F07 — Enter just before impact and leave just after. Remain affected for full duration.
- [ ] F08 — Enter just after burst. No retroactive effect.
- [ ] F09 — Main Beast sees black at 5.499 s from plant and normal allowed world at 5.5 s.
- [ ] F10 — Other affected subjects see white at 4.999 s and normal view at 5.0 s.
- [ ] F11 — Inspect outlines, avatars, enemy labels, direction arrows, Angel markers and ring VFX. No world leaks.
- [ ] F12 — While masked use jump, camera, Gun, active weapon and legal power controls. No new freeze or speed loss.
- [ ] F13 — Protect blocks lethal attacks only. Flash still applies.
- [ ] F14 — Scan during blackout expires on schedule. Recover only still-valid grants.
- [ ] F15 — Two different users flash one second apart. Later expiry wins without adding durations or strobing.
- [ ] F16 — Repeat activation by same caster fails. Another equipped Hider retains their cast.
- [ ] F17 — Eliminate the caster after placement with others alive. Device still bursts.
- [ ] F18 — End match during fuse or mask. No residual effect or lobby flash.
- [ ] F19 — Deliver burst 0.4s late. Beast has 3.1s remaining. Already expired delivery renders nothing.
- [ ] F20 — Enable reduced brightness. World is fully obscured for identical duration with no rapid flashes.
- [ ] F21 — Multiple simultaneous rings clean up independently. No extra frame of visible world in continuous coverage.
- [ ] F22 — Mini and Angel inside receive white. Spectators and unrelated duel see no personal mask.

## G • Outcome, bots and regression

- [ ] G01 — Last Hider sacrifices against Beast at 5 HP. Hider side wins and planter receives one eligible result.
- [ ] G02 — Last Hider misses. Surviving Beast wins if legitimate removals only.
- [ ] G03 — A forfeit prevents a clean sweep when no Hider remains. No invented kill or extra payout.
- [ ] G04 — A nonlethal planter gets no survival win if others survive. Existing King bonus still applies when eligible.
- [ ] G05 — Replay the same result after save retry. No second wheel, skill, trophy or streak update.
- [ ] G06 — One eligible 5× result advances Wild once. King bonus stays flat even with skin replacement.
- [ ] G07 — Practice uses both abilities with zero ordinary permanent rewards.
- [ ] G08 — King arena remains one Hider with Punch against Gun robot. No V6 controls or shared locks.
- [ ] G09 — Human chooses Seeker against two, three and four moving bots. Confirm all map sizes and avatar behavior.
- [ ] G10 — Hider bots evade visible fields and resume hiding. No navigation deadlock.
- [ ] G11 — Beast bot slows inside, cannot track hidden planter early and loses visual tracking under mask.
- [ ] G12 — Check all V5 roles, transitions, Spectate and personal avatar restoration after a masked match.
- [ ] G13 — Run ten rounds with interrupted effects. No growing count of instances, callbacks or statuses.
- [ ] G14 — Complete one real 180-second Hunt. Verify deadline, eligibility, cleanup and re-entry.

## H • Build and publication

- [ ] H01 — Match release artifact to tested source, map, required assets and permissions. Verify no test fixtures ship.
- [ ] H02 — Review device evidence, blocked tests and known defects before production.
- [ ] H03 — Verify target owner, universe, place, rollback version, upstream and auto-publish trigger.
- [ ] H04 — Verify staged diff contains only intended changes and obtain actual commit SHA.
- [ ] H05 — Check remote or merge SHA and CI state independently.
- [ ] H06 — Check one official new place version against the intended artifact. No duplicate publication.
- [ ] H07 — Join a fresh server and record smoke result or concrete access blocker.
- [ ] H08 — Compare original project manifest and verify rollback plan retains purchased roles.
