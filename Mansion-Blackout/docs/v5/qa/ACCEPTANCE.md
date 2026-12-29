# V5 acceptance and regression suite

Each line is a case. Record actual result separately for each. Use the existing automated runner for pure rules, independent Studio clients for perception and UI, server telemetry for timing, and isolated data for save failures. A model assertion cannot prove a person can click a button or move an avatar.

## Scope and migration

- A01 — Resolve the V4 root and a separate V5 destination. Verify all writable paths, sync mappings, Studio place and Git metadata belong to V5.
- A02 — Compare original V4 content before and after. No original tracked, untracked or place files changed.
- A03 — V4 data with previously spent trophies migrates once. Balance, levels, skins, entitlements and older receipts remain.
- A04 — A V5 player rejoins after earning both challenges. No duplicate completion or passive stacking.
- A05 — Read failure never overwrites an existing profile with zero or default items.
- A06 — Purchase Shout & Slap at 4 and 5 trophies. Denied then owned with the correct balance.
- A07 — Purchase Angel at 9 and 10. Rejoin and verify permanent selection.
- A08 — Purchase Extractor at 39 and 40. Repeated clicks cannot double-charge.
- A09 — Buy all from 55. Exactly zero remains. Lifetime wins stay unchanged.
- A10 — Concurrent purchase and V4 stat upgrade see the latest balance. No negative balance.
- A11 — Lost reply after purchase retries without another debit.
- A12 — Attempt to equip an unowned role and to switch while locked. No current-round mutation.
- A13 — Confirm all owned, only one equipped. Selecting None removes Hider actions.
- A14 — Preview roles in authorized dev Practice. No durable grant or challenge progress.

## Shout and contact

- B01 — Two buttons for Shout & Slap. Press Scream once. Observe a real animation and original sound.
- B02 — With base speed 16 measure 32 during the five-second window. At 5.000 restore 16.
- B03 — Two Hiders side by side. Only the screamer is visible to Beast until 3.000.
- B04 — Start scan during Scream. Expiring one grant preserves the other's remaining coverage.
- B05 — Freeze during sprint. No movement while frozen and no extra sprint time after thaw.
- B06 — Lose character or transform during effect. Clear prior grant, speed and audio.
- B07 — Punch over the distance limit or through a closed door. No damage and no landed-use loss.
- B08 — Three legal hits remove exactly 30%. Fourth contact on same actor fails.
- B09 — Two and three punch-equipped users exhaust their budget at 60% and 90% total damage.
- B10 — Four punch users land 3+3+3+1. Immediate Hiders win, one finalization.
- B11 — Duplicate action callbacks and two attempted final hits apply once.
- B12 — A Fist touch and Punch resolve by committed order. No simultaneous winners.
- B13 — Contact at the exact deadline fails. Earlier valid contact counts.
- B14 — Client attempts direct Beast HP writes, long-range actor IDs or oversized vectors. Server ignores them.

## Extractor and Mini Beast

- C01 — First click equips and opens aim. Release does not launch. A second click launches once.
- C02 — Touch cancel, UI focus loss and expired aim grant do not consume a valid future throw.
- C03 — Verify a gravity arc against a stationary fixture and a visibly descending miss down a corridor.
- C04 — Launch toward a distant target. Range and lifetime cap end flight without score.
- C05 — Closed cover or floor stops the syringe. An open doorway admits a real hit.
- C06 — Repeated misses and over ten attempts cause no ammunition loss or resource leak.
- C07 — Two users each hit twice. Neither transforms. Their counts are distinct.
- C08 — Simultaneous third contacts with identical timestamps break ties by stable server launch sequence.
- C09 — First claimant transforms once. Other live projectiles cannot award another seat.
- C10 — Owner is tagged before impact. No late conversion.
- C11 — Mini quits. Remaining Hider cannot reclaim the consumed seat.
- C12 — Confirm smaller silhouette, extra effects, faster movement, correct camera and no attack.
- C13 — Alert with no valid Hider in circle preserves readiness.
- C14 — Two targets in radius. Exactly the nearest living Hider is revealed for three seconds.
- C15 — Alert target changes role or leaves. Remove marker. No unintended global scan.
- C16 — Cast again at 4.999 and 5.000 seconds with a target. Deny then accept.
- C17 — Mini receives a win on Beast victory. Hider survival and knockout each produce a Mini loss.
- C18 — Final Hider converts. Resolve Beast victory if all previous removals were valid.
- C19 — Final Hider converts after another Hider forfeited. No false clean sweep.
- C20 — Rejoin next round. Previous role, injector count and claim do not persist.

## Angel

- D01 — Near main Beast allows arming. Outside circle, above another floor or near only Mini denies.
- D02 — Beast tag at 14.999s creates Angel. At 15.000s ordinary elimination.
- D03 — Voluntary reset, void or departure never creates Angel.
- D04 — Shielded and armed Hider receives a blocked attack. No transformation or extra tag.
- D05 — Last Hider becomes Angel. No endless support-only round.
- D06 — Wing animation plays in hover and travel. Body crosses walls without changing their collision.
- D07 — Verify 23× top speed, steering, brake, precision movement and arena boundary at low frame rate.
- D08 — Angel sees all active encounter actors. No lobby, separate King arena or departed target markers.
- D09 — A Beast or unauthorized spectator receives no Angel tracking stream.
- D10 — Angel cannot attack, block, trigger Beast circle or enter Scythe target lists.
- D11 — Outside-radius, eliminated, Mini and already shielded targets reject without consuming cooldown.
- D12 — Protect blocks Gun and Dash at 4.999s and permits a fresh valid hit at 5.000s.
- D13 — A room sweep with one protected target eliminates only unprotected eligible targets.
- D14 — Continuous Fist overlap respects shield, then rechecks true contact after expiry.
- D15 — Flame exposure resets on shield. No delayed burst from pre-shield exposure.
- D16 — A scripted lethal hazard cannot kill a protected Hider. A voluntary forfeit remains a forfeit.
- D17 — Recast at 34.999 and 35.000 seconds denies then accepts for an eligible target.
- D18 — Two Angels cast on one target simultaneously. Only one shield is applied and charged.
- D19 — A previously finalized tag cannot be undone by late Protect.
- D20 — Death, lobby return and a new round leave no flight constraints or private markers.

## Challenges

- E01 — Start King's Challenge without owning Shout. Teleport to a separate arena with exactly one robot Beast.
- E02 — Only unlimited Punch is available. No Scream, stat buffs, Skull, shop, spectator help or gear.
- E03 — Robot uses regular Gun with V4 rate and obstruction. No aiming through walls.
- E04 — Land ten legal hits with more than three attempts. Checkmark and King's Foot permanently saved.
- E05 — Robot tags first or timer expires. Fail and offer a working Retry.
- E06 — Repeated tenth hit, rejoin and replay grant only one perk.
- E07 — Disconnect, second start request and failed spawn clean only the intended encounter.
- E08 — Run duel while a normal round is active. No cross-targets, hidden markers, wheel advancement or rewards.
- E09 — King's Foot paid to a qualifying starting Hider even after ordinary elimination if they stay.
- E10 — King's Foot plus 5× normal wheel win gives six trophies.
- E11 — King's Foot plus rare replacing a 5× payout gives one trophy and five lifetime wins.
- E12 — Starting Beast, quitting, bot Practice and duel give zero bonus.
- E13 — Mini and Angel still qualify for the starting-Hider bonus if present through resolution.
- E14 — Wild never starts before explicit activation. A late activation cannot capture an existing victory.
- E15 — Win, win, loss. Reset to zero. Next attempt requires Restart.
- E16 — Win, Practice, abort, win, win. Complete once with persistent Skull.
- E17 — 5× wheel or new skin counts as one Wild win. No streak advance from trophy-only loss.
- E18 — Quit a committed qualifying match. Fail the attempt. Rejoin and verify.
- E19 — Rejoin after two wins. Third personal win completes. Late receipt from older attempt cannot reset it.
- E20 — Win through Mini team and Angel team rules. Losing side fails the active attempt.
- E21 — Check lateral width 4 → 4.4 on a representative fixture. Stage and reload never compound.
- E22 — Verify near-edge hits on Gun, dash and Fist with Skull at V4 Hitbox levels 0 and 5.
- E23 — Flame and Injector widths widen while reach, gravity and obstruction remain correct.
- E24 — Check Punch, sweep, scan, Alert, Protect and Freeze. No wider room or support radius.
- E25 — Verify all paid and earned skins preserve identical gameplay geometry.

## Avatars, interface, AI and regression

- F01 — Two personal human avatars appear in lobby, same identities when hiding.
- F02 — Late appearance and layers never reapply a basic noob rig or override a new Beast form.
- F03 — Beast and Mini keep readable silhouettes. After return every human gets their own avatar.
- F04 — Personal hats, wings, shadows, tools and names remain hidden in ordinary Beast view.
- F05 — Main Beast sees current environment outlines and timed grants only. A late spectator cannot retain a previous grant.
- F06 — Ordinary Hider has no permanent dock, clock, stats, counters, currency or open modal.
- F07 — Each role displays only usable actions, active aim information and relevant contextual cues.
- F08 — Inspect phone portrait, landscape and tablet controls, touch cancel and gamepad focus.
- F09 — Transition mid-button hold. No accidental shot, throw, cast or hidden input overlay.
- F10 — Lobby and results controls restore after match. Prior dev and spectator permissions remain correct.
- F11 — One human selects Seeker with two, three and four bots. Confirm exact human assignment each time.
- F12 — Request Hider with bots. Confirm one functioning bot Beast.
- F13 — Five eligible humans displace all bots. No forced selection remains in Standard.
- F14 — Multiple human requests compete for one Practice slot. One accepted, others see clear status.
- F15 — Hider bots physically move in Hide and Hunt. Record position and cover arrival on every layout.
- F16 — A threatened Hider flees, breaks sight and makes a second cover decision.
- F17 — Blocking a route triggers recovery. Destroying cover triggers bounded path recalculation.
- F18 — Freeze halts a bot. Thaw resumes legal navigation with no permanent anchor.
- F19 — Blind Beast bot responds to authorized Scream or Alert and stops tracking when it expires.
- F20 — Confirm three human sizes, full Hunt, manual Scan and proximity, V4 stats and ability cooldowns.
- F21 — Gun 3/s, dash 2s, instant Fist, 3s Flame charge, 5s recharge and map reset pass.
- F22 — Wheel, skin candidates, old purchases, earned ownership and pending-save recovery pass.
- F23 — Inspect circuit of ten rounds for task, camera, animation, input, path and map leaks.
- F24 — Confirm original music, warning cues, mute alternatives and restrained new effects in real runtime.
- F25 — Verify malformed input and stale role, map or character packets cannot act.

## Release evidence

- G01 — Project opens as an editable complete place with real maps and approved assets.
- G02 — Real test report distinguishes portable rules, Studio multiplayer and live evidence.
- G03 — Review target IDs, creator, release triggers, safe profile rollout and recovery version.
- G04 — Review stage paths and relevant source changes in V5 only. Confirm Git commit SHA.
- G05 — Confirm remote branch SHA and CI state, including release automation status.
- G06 — Confirm actual V5 place version and tested artifact against the official publication result.
- G07 — Join a fresh server if accessible. Report live smoke result separately.
- G08 — Verify the original V4 Downloads project is unchanged after the separate execution.
