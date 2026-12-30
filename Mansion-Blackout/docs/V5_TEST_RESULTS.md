# V5 test results

126 cases from [ACCEPTANCE.md](v5/qa/ACCEPTANCE.md). Each is marked by the strongest evidence there is:

| State | Meaning | Cases |
|---|---|---|
| STUDIO | Passed in a running Studio game, by automatic test or by looking | 62 |
| PARTLY | Some of it passed in Studio or on inspection; the note says what is missing | 34 |
| RULES | Passed only as an offline rule test; not seen in a running game | 29 |
| NOT RUN | Not tested | 1 |

None failed. Nothing here was proved on the live game; the short live check is in [V5_RELEASE_REPORT.md](V5_RELEASE_REPORT.md).

## Final runs

After the last change to `src/`, no failures:

- Offline: rules 88, map 0 problems, selene, stylua and type check clean.
- One person: V4 shop 15, dash 12, flame 19; Taunt shop 14, Shout & Slap 25, Extractor 28, Angel 27, King's Challenge 19; solo 54, four bots 10, bots in trouble 10.
- Several people: matches of 3, 4 and 5 people 96; full-length match 16; `crew` mini 23. The full-length match first failed because Studio opened two of its three clients; the rerun passed.

Before the hold-to-shoot change (which only touches the Beast on a touch screen): `crew` knockout 27, angels 25; `beside` 15; `wishes` 7; `shield` 18; `late` 12; bots with 2 and 3; ten rounds 10; walk 6 and 2.

## Hold to shoot (added on request, 29 December 2026)

iPhone 7 size, emulated touch in Studio:

| Check | Result |
|---|---|
| Hold the right side | Fires three times a second until let go |
| Drag while holding | The view turns and the shots go on |
| Tap | One shot |
| SCAN, jump, left side of the screen | No shots |
| Flamethrower | Early release cancels; a full hold charges 3 s, burns 3 s; holding on its ring works |
| Thumbstick held while shots are sent | Walks at full speed (17) |
| Two real thumbs at once | **Not tested**: Studio cannot emulate two touches. The shots in the check above were sent by a script |

## Every case

| ID | Expected | State | Evidence |
|---|---|---|---|
| A01 | Resolve the V4 root and a separate V5 destination. Verify all writable paths, sync mappings, Studio place and Git metadata belong to V5. | STUDIO | Separate clone on branch V5; see V5_REPOSITORY_MAPPING.md |
| A02 | Compare original V4 content before and after. No original tracked, untracked or place files changed. | PARTLY | V4 folder checksums; recorded in V5_RELEASE_REPORT.md |
| A03 | V4 data with previously spent trophies migrates once. Balance, levels, skins, entitlements and older receipts remain. | RULES | tests/rules.luau |
| A04 | A V5 player rejoins after earning both challenges. No duplicate completion or passive stacking. | RULES | tests/rules.luau |
| A05 | Read failure never overwrites an existing profile with zero or default items. | RULES | tests/rules.luau |
| A06 | Purchase Shout & Slap at 4 and 5 trophies. Denied then owned with the correct balance. | STUDIO | taunts shop |
| A07 | Purchase Angel at 9 and 10. Rejoin and verify permanent selection. | PARTLY | Purchase tested; rejoining with a real saved profile not run |
| A08 | Purchase Extractor at 39 and 40. Repeated clicks cannot double-charge. | PARTLY | Purchase tested; rejoining with a real saved profile not run |
| A09 | Buy all from 55. Exactly zero remains. Lifetime wins stay unchanged. | STUDIO | taunts shop, and rules |
| A10 | Concurrent purchase and V4 stat upgrade see the latest balance. No negative balance. | RULES | tests/rules.luau |
| A11 | Lost reply after purchase retries without another debit. | RULES | tests/rules.luau |
| A12 | Attempt to equip an unowned role and to switch while locked. No current-round mutation. | PARTLY | A locked weapon tested; a locked role by rules only |
| A13 | Confirm all owned, only one equipped. Selecting None removes Hider actions. | STUDIO | taunts shop, and rules |
| A14 | Preview roles in authorized dev Practice. No durable grant or challenge progress. | PARTLY | Rules, and Practice rounds grant nothing in Studio |
| B01 | Two buttons for Shout & Slap. Press Scream once. Observe a real animation and original sound. | PARTLY | Buttons and animation; the sound is the earlier one, not an original recording |
| B02 | With base speed 16 measure 32 during the five-second window. At 5.000 restore 16. | STUDIO | taunts shout |
| B03 | Two Hiders side by side. Only the screamer is visible to Beast until 3.000. | STUDIO | taunts shout |
| B04 | Start scan during Scream. Expiring one grant preserves the other's remaining coverage. | STUDIO | taunts shout |
| B05 | Freeze during sprint. No movement while frozen and no extra sprint time after thaw. | STUDIO | taunts shout |
| B06 | Lose character or transform during effect. Clear prior grant, speed and audio. | STUDIO | taunts shout |
| B07 | Punch over the distance limit or through a closed door. No damage and no landed-use loss. | STUDIO | taunts shout |
| B08 | Three legal hits remove exactly 30%. Fourth contact on same actor fails. | STUDIO | taunts shout |
| B09 | Two and three punch-equipped users exhaust their budget at 60% and 90% total damage. | RULES | tests/rules.luau |
| B10 | Four punch users land 3+3+3+1. Immediate Hiders win, one finalization. | STUDIO | crew knockout |
| B11 | Duplicate action callbacks and two attempted final hits apply once. | RULES | tests/rules.luau |
| B12 | A Fist touch and Punch resolve by committed order. No simultaneous winners. | RULES | tests/rules.luau |
| B13 | Contact at the exact deadline fails. Earlier valid contact counts. | RULES | tests/rules.luau |
| B14 | Client attempts direct Beast HP writes, long-range actor IDs or oversized vectors. Server ignores them. | STUDIO | taunts shout |
| C01 | First click equips and opens aim. Release does not launch. A second click launches once. | STUDIO | taunts extract, late and crew mini |
| C02 | Touch cancel, UI focus loss and expired aim grant do not consume a valid future throw. | PARTLY | Cancel tested; losing focus and an expired aim not |
| C03 | Verify a gravity arc against a stationary fixture and a visibly descending miss down a corridor. | RULES | tests/rules.luau |
| C04 | Launch toward a distant target. Range and lifetime cap end flight without score. | RULES | tests/rules.luau |
| C05 | Closed cover or floor stops the syringe. An open doorway admits a real hit. | STUDIO | taunts extract, late and crew mini |
| C06 | Repeated misses and over ten attempts cause no ammunition loss or resource leak. | RULES | tests/rules.luau |
| C07 | Two users each hit twice. Neither transforms. Their counts are distinct. | STUDIO | taunts extract, late and crew mini |
| C08 | Simultaneous third contacts with identical timestamps break ties by stable server launch sequence. | RULES | tests/rules.luau |
| C09 | First claimant transforms once. Other live projectiles cannot award another seat. | STUDIO | taunts extract, late and crew mini |
| C10 | Owner is tagged before impact. No late conversion. | STUDIO | taunts extract, late and crew mini |
| C11 | Mini quits. Remaining Hider cannot reclaim the consumed seat. | STUDIO | taunts extract, late and crew mini |
| C12 | Confirm smaller silhouette, extra effects, faster movement, correct camera and no attack. | STUDIO | crew mini; not looked at closely on every device |
| C13 | Alert with no valid Hider in circle preserves readiness. | STUDIO | taunts extract, late and crew mini |
| C14 | Two targets in radius. Exactly the nearest living Hider is revealed for three seconds. | STUDIO | taunts extract, late and crew mini |
| C15 | Alert target changes role or leaves. Remove marker. No unintended global scan. | STUDIO | crew mini |
| C16 | Cast again at 4.999 and 5.000 seconds with a target. Deny then accept. | STUDIO | taunts extract, late and crew mini |
| C17 | Mini receives a win on Beast victory. Hider survival and knockout each produce a Mini loss. | PARTLY | The win in Studio; both losses by rules |
| C18 | Final Hider converts. Resolve Beast victory if all previous removals were valid. | RULES | tests/rules.luau |
| C19 | Final Hider converts after another Hider forfeited. No false clean sweep. | RULES | tests/rules.luau |
| C20 | Rejoin next round. Previous role, injector count and claim do not persist. | STUDIO | crew mini |
| D01 | Near main Beast allows arming. Outside circle, above another floor or near only Mini denies. | PARTLY | Allowed and refused in Studio; another floor by rules |
| D02 | Beast tag at 14.999s creates Angel. At 15.000s ordinary elimination. | STUDIO | taunts angel; the exact limit by rules |
| D03 | Voluntary reset, void or departure never creates Angel. | RULES | tests/rules.luau |
| D04 | Shielded and armed Hider receives a blocked attack. No transformation or extra tag. | RULES | tests/rules.luau |
| D05 | Last Hider becomes Angel. No endless support-only round. | STUDIO | taunts angel, shield and crew angels |
| D06 | Wing animation plays in hover and travel. Body crosses walls without changing their collision. | STUDIO | taunts angel, shield and crew angels |
| D07 | Verify 23× top speed, steering, brake, precision movement and arena boundary at low frame rate. | PARTLY | Speed, walls and braking; not at a low frame rate |
| D08 | Angel sees all active encounter actors. No lobby, separate King arena or departed target markers. | STUDIO | taunts angel, shield and crew angels |
| D09 | A Beast or unauthorized spectator receives no Angel tracking stream. | STUDIO | taunts angel, shield and crew angels |
| D10 | Angel cannot attack, block, trigger Beast circle or enter Scythe target lists. | PARTLY | Main paths in Studio, the rest by rules |
| D11 | Outside-radius, eliminated, Mini and already shielded targets reject without consuming cooldown. | PARTLY | Main paths in Studio, the rest by rules |
| D12 | Protect blocks Gun and Dash at 4.999s and permits a fresh valid hit at 5.000s. | PARTLY | Fist and Flame against a shield; Gun and dash by rules |
| D13 | A room sweep with one protected target eliminates only unprotected eligible targets. | RULES | tests/rules.luau |
| D14 | Continuous Fist overlap respects shield, then rechecks true contact after expiry. | STUDIO | taunts angel, shield and crew angels |
| D15 | Flame exposure resets on shield. No delayed burst from pre-shield exposure. | STUDIO | taunts angel, shield and crew angels |
| D16 | A scripted lethal hazard cannot kill a protected Hider. A voluntary forfeit remains a forfeit. | STUDIO | A fall is rescued |
| D17 | Recast at 34.999 and 35.000 seconds denies then accepts for an eligible target. | STUDIO | taunts angel, shield and crew angels |
| D18 | Two Angels cast on one target simultaneously. Only one shield is applied and charged. | STUDIO | taunts angel, shield and crew angels |
| D19 | A previously finalized tag cannot be undone by late Protect. | STUDIO | taunts angel, shield and crew angels |
| D20 | Death, lobby return and a new round leave no flight constraints or private markers. | STUDIO | taunts angel, shield and crew angels |
| E01 | Start King's Challenge without owning Shout. Teleport to a separate arena with exactly one robot Beast. | STUDIO | taunts duel and crew knockout |
| E02 | Only unlimited Punch is available. No Scream, stat buffs, Skull, shop, spectator help or gear. | STUDIO | taunts duel and crew knockout |
| E03 | Robot uses regular Gun with V4 rate and obstruction. No aiming through walls. | PARTLY | Main path in Studio, the rest by rules |
| E04 | Land ten legal hits with more than three attempts. Checkmark and King's Foot permanently saved. | STUDIO | taunts duel and crew knockout |
| E05 | Robot tags first or timer expires. Fail and offer a working Retry. | STUDIO | Losing and Retry in Studio; the timer by rules |
| E06 | Repeated tenth hit, rejoin and replay grant only one perk. | RULES | tests/rules.luau |
| E07 | Disconnect, second start request and failed spawn clean only the intended encounter. | PARTLY | Main path in Studio, the rest by rules |
| E08 | Run duel while a normal round is active. No cross-targets, hidden markers, wheel advancement or rewards. | STUDIO | beside |
| E09 | King's Foot paid to a qualifying starting Hider even after ordinary elimination if they stay. | RULES | tests/rules.luau |
| E10 | King's Foot plus 5× normal wheel win gives six trophies. | STUDIO | taunts duel and crew knockout |
| E11 | King's Foot plus rare replacing a 5× payout gives one trophy and five lifetime wins. | RULES | tests/rules.luau |
| E12 | Starting Beast, quitting, bot Practice and duel give zero bonus. | RULES | tests/rules.luau |
| E13 | Mini and Angel still qualify for the starting-Hider bonus if present through resolution. | RULES | tests/rules.luau |
| E14 | Wild never starts before explicit activation. A late activation cannot capture an existing victory. | STUDIO | taunts duel and crew knockout |
| E15 | Win, win, loss. Reset to zero. Next attempt requires Restart. | RULES | tests/rules.luau |
| E16 | Win, Practice, abort, win, win. Complete once with persistent Skull. | RULES | tests/rules.luau |
| E17 | 5× wheel or new skin counts as one Wild win. No streak advance from trophy-only loss. | STUDIO | taunts duel and crew knockout |
| E18 | Quit a committed qualifying match. Fail the attempt. Rejoin and verify. | RULES | tests/rules.luau |
| E19 | Rejoin after two wins. Third personal win completes. Late receipt from older attempt cannot reset it. | RULES | tests/rules.luau |
| E20 | Win through Mini team and Angel team rules. Losing side fails the active attempt. | RULES | tests/rules.luau |
| E21 | Check lateral width 4 → 4.4 on a representative fixture. Stage and reload never compound. | RULES | tests/rules.luau |
| E22 | Verify near-edge hits on Gun, dash and Fist with Skull at V4 Hitbox levels 0 and 5. | PARTLY | Rules, and the shape each attack uses read in the code |
| E23 | Flame and Injector widths widen while reach, gravity and obstruction remain correct. | PARTLY | Rules, and the shape each attack uses read in the code |
| E24 | Check Punch, sweep, scan, Alert, Protect and Freeze. No wider room or support radius. | PARTLY | Rules, and the shape each attack uses read in the code |
| E25 | Verify all paid and earned skins preserve identical gameplay geometry. | PARTLY | Rules, and the shape each attack uses read in the code |
| F01 | Two personal human avatars appear in lobby, same identities when hiding. | PARTLY | Partly in Studio, the rest by rules |
| F02 | Late appearance and layers never reapply a basic noob rig or override a new Beast form. | NOT RUN | A deliberately late avatar was not arranged |
| F03 | Beast and Mini keep readable silhouettes. After return every human gets their own avatar. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F04 | Personal hats, wings, shadows, tools and names remain hidden in ordinary Beast view. | PARTLY | Partly in Studio, the rest by rules |
| F05 | Main Beast sees current environment outlines and timed grants only. A late spectator cannot retain a previous grant. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F06 | Ordinary Hider has no permanent dock, clock, stats, counters, currency or open modal. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F07 | Each role displays only usable actions, active aim information and relevant contextual cues. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F08 | Inspect phone portrait, landscape and tablet controls, touch cancel and gamepad focus. | PARTLY | Phone and tablet layouts and touch cancel looked at; a real gamepad was not used. The game is landscape only |
| F09 | Transition mid-button hold. No accidental shot, throw, cast or hidden input overlay. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F10 | Lobby and results controls restore after match. Prior dev and spectator permissions remain correct. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F11 | One human selects Seeker with two, three and four bots. Confirm exact human assignment each time. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F12 | Request Hider with bots. Confirm one functioning bot Beast. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F13 | Five eligible humans displace all bots. No forced selection remains in Standard. | PARTLY | Partly in Studio, the rest by rules |
| F14 | Multiple human requests compete for one Practice slot. One accepted, others see clear status. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F15 | Hider bots physically move in Hide and Hunt. Record position and cover arrival on every layout. | PARTLY | Partly in Studio, the rest by rules |
| F16 | A threatened Hider flees, breaks sight and makes a second cover decision. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F17 | Blocking a route triggers recovery. Destroying cover triggers bounded path recalculation. | PARTLY | A blocked route yes; destroyed cover no |
| F18 | Freeze halts a bot. Thaw resumes legal navigation with no permanent anchor. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F19 | Blind Beast bot responds to authorized Scream or Alert and stops tracking when it expires. | PARTLY | Partly in Studio, the rest by rules |
| F20 | Confirm three human sizes, full Hunt, manual Scan and proximity, V4 stats and ability cooldowns. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F21 | Gun 3/s, dash 2s, instant Fist, 3s Flame charge, 5s recharge and map reset pass. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F22 | Wheel, skin candidates, old purchases, earned ownership and pending-save recovery pass. | PARTLY | Partly in Studio, the rest by rules |
| F23 | Inspect circuit of ten rounds for task, camera, animation, input, path and map leaks. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| F24 | Confirm original music, warning cues, mute alternatives and restrained new effects in real runtime. | PARTLY | All 34 sounds load; nobody listened to them |
| F25 | Verify malformed input and stale role, map or character packets cannot act. | STUDIO | solo, bots, trouble, wishes, soak, flame, dash and matches of 3 to 5 |
| G01 | Project opens as an editable complete place with real maps and approved assets. | STUDIO | Built with Rojo; these files |
| G02 | Real test report distinguishes portable rules, Studio multiplayer and live evidence. | STUDIO | Built with Rojo; these files |
| G03 | Review target IDs, creator, release triggers, safe profile rollout and recovery version. | PARTLY | See V5_RELEASE_REPORT.md |
| G04 | Review stage paths and relevant source changes in V5 only. Confirm Git commit SHA. | PARTLY | See V5_RELEASE_REPORT.md |
| G05 | Confirm remote branch SHA and CI state, including release automation status. | PARTLY | See V5_RELEASE_REPORT.md |
| G06 | Confirm actual V5 place version and tested artifact against the official publication result. | PARTLY | See V5_RELEASE_REPORT.md |
| G07 | Join a fresh server if accessible. Report live smoke result separately. | PARTLY | See V5_RELEASE_REPORT.md |
| G08 | Verify the original V4 Downloads project is unchanged after the separate execution. | PARTLY | See V5_RELEASE_REPORT.md |
