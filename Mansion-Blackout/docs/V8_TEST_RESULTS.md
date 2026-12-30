# V8 test results

203 cases from [ACCEPTANCE.md](v8/qa/ACCEPTANCE.md), each marked by the strongest evidence there is.

| State | Meaning | Cases |
|---|---|---|
| STUDIO | Passed in a running Studio game | 97 |
| PARTLY | Some of it passed or was read in the code; the note says what is missing | 69 |
| RULES | Passed only as an offline rule test | 28 |
| NOT RUN | Not tested | 9 |

**The Mac's screen was locked during all V8 tests.** Studio then draws nothing, so nobody has seen the new looks, lights, animations, icons or panels in the running game. No real phone, tablet or gamepad was used either.

## How it was tested

- **Normal build:** what needs no drawing, and everything with several people.
- **Test copy:** the same code, but its drawing steps run on the physics tick, so that buttons, arrows, guides and walking work without a picture. It proves what is computed, not how it looks. It is never shipped.
- **Control:** the same `fields` and `zones` parts were run on V7 under the locked screen. This is how two failures were found that were V8's own.

## Final runs

- After the lighting fix: rules 131, map 0 problems, `solo` 53 of 54; the failure is that sounds could not be loaded.
- Offline: rules 130, map 0 problems, selene, stylua and type check clean. The supplied reference rules pass their own 201.
- V8: `keep` 55, `trade` 34, `v8` gun 18, entry 20, guide 20.
- Test copy: `taunts` shop 14, shout 25, extract 28, late 12, shield 18, angel 27, duel 19; `v4` dash 12, flame 19; `fields` shop 12, bomb 33, tag 13, reset 8, shield 16, last 9, late 9, flash 23, brains 10, beast 17, gun 8; `zones` shop 15, drain 17, mates 12, last 8, dash 18, flash 20, alone 16, brains 3; `solo` 54.
- Several people, final code: `crew` mini 23, devices 29, angels 25 (the last in the test copy).
- Several people, before the last three small fixes: rounds of 3, 4 and 5: 96; `crew` knockout 27; `beside` 15; `wishes` 7. They could not be repeated: Studio's sign-in ran out and test players no longer joined.
- Real timers (`full`): 15 of 16. Intermission 15.15 s, head start 10.08 s, hunt 180.11 s. The one failure was a log line of Roblox's own menu.
- Lasting: 14 rounds 12 of 12, 16 rounds 10 of 10. After Studio's sign-in ran out: ten rounds 9 of 10 and `trouble` 9 of 10; the failure is that sounds could not be loaded. `bots` 6, `walk` 6.

## Still failing or open

- `v4 shop` 13 of 15: opening the Admin Room uses Roblox's own prompt, which never appears on a locked screen. V7 fails the same two under the lock and passes with a lit one.
- `crew mini` fails in the test copy (17 of 23) but passes twice in the normal build.
- `fields brains` once gave 9 of 10: the new check expected the bot's shot too soon. The check was corrected, and its last form was not run again.

## Found and fixed

- After an admin test was restarted or ended, its duel hall stayed open.
- A bot Beast shot with no reaction time at whoever entered its circle, even in the first instant of the hunt.
- With a wall right in front, a syringe could end 0.59 studs from its guide.
- Aiming at something out of reach showed the "in reach" color.
- The walking animation made garbage every frame.

## Every case

| ID | Expected | State | Evidence |
|---|---|---|---|
| A01 | Original local projects and Git metadata match their baseline manifest. | STUDIO | Checksums of the V4 and V5 folders match, except Git's own cache file in V5, which `git status` refreshed; V5, V6 and V7 are on their old commits with nothing changed |
| A02 | Actual source and Studio mapping include all mansion variants and lobby. | STUDIO | `walk`, and rounds of 3, 4 and 5 people on all three maps |
| A03 | Record current production feature gaps separately from design briefs. | STUDIO | V8_MAPPING.md |
| A04 | Capture movement, fire cadence and camera trace before repair in independent copy. | PARTLY | The code before the repair was read and its shot rate, walk and view compared in `fields gun`. No trace from a real phone |
| A05 | Capture original Gun wall and Injector preview behavior on known fixture. | PARTLY | The old instant shot and the missing guide were read in the code, not filmed |
| A06 | Record approved assets and legacy entitlement sources without secrets. | STUDIO | V8_MAPPING.md: passes, sounds and where each skin came from |
| A07 | Check staging versus production targets and deployment triggers. | STUDIO | Nothing publishes by itself: no CI and no sync. Target in V8_STATUS.md |
| A08 | Confirm no runtime references back to the original source. | STUDIO | Searched: no path to an older folder in the project |
| B01 | At time zero release Hiders only. | PARTLY | `full`: Beast sealed in for 10.08 s while others walk; not each start in one frame |
| B02 | At 9.999s block Beast movement, firing, charging, Scan and damage. | PARTLY | Every Beast action needs the hunt phase (rules). 9.999 s itself was not staged |
| B03 | At 10s begin Hunt exactly once and initialize existing occupants. | STUDIO | `full`, `v8 entry`: the first scan is ready with the hunt; those already inside count as entries |
| B04 | At 190s timeout takes precedence over an equal-time hit. | RULES | Order of time and end tested to the edge |
| B05 | At 189.999s a valid terminal hit can win before timeout. | RULES | Order of time and end tested to the edge |
| B06 | Late join and spectator see correct remaining time. | STUDIO | `crew`, spectators: one deadline sent to all |
| B07 | Bot Beast and human gates use identical authoritative clock. | STUDIO | `solo`, `bots`: the same phase and the same weapon code |
| B08 | Cancel during countdown. No late release in another match. | PARTLY | `trouble`: people leaving. A cancel in the very countdown was not staged |
| B09 | Old role, token, actor generation or action serial cannot change the match. | STUDIO | Round, revision and sequence are checked; `fields late`, rules |
| B10 | Two simultaneous encounters maintain separate timers, cues and results. | STUDIO | `beside`: a duel next to a real round |
| C01 | Camera-only swipe under threshold emits no primary. | RULES | 140 ms rule and drag |
| C02 | Left-first joystick and right hold sustain movement, aim and automatic fire. | PARTLY | `fields gun`: ten seconds of walking and firing. Emulated by one finger and by the client test of the controller, not by two real thumbs |
| C03 | Right-first contact followed by joystick gives identical control. | PARTLY | `fields gun`: ten seconds of walking and firing. Emulated by one finger and by the client test of the controller, not by two real thumbs |
| C04 | Drag across midpoint while firing. Same finger retains pan and attack. | RULES | `HoldRules`: the finger that began owns it; only from the right half |
| C05 | Start on left and drag right. No accidental trigger. | RULES | `HoldRules`: the finger that began owns it; only from the right half |
| C06 | Jump, Scan, class buttons and chat cannot start an attack. | PARTLY | Touches a button has taken are ignored; looked at in V6 on emulated phones |
| C07 | Lift joystick first. Firing continues. Lift trigger first. Walking continues. | PARTLY | Two separate touches in code. Emulated by one finger and by the client test of the controller, not by two real thumbs |
| C08 | Extra right finger cannot duplicate or inherit firing. | RULES | One owner at a time |
| C09 | Lift over UI, cancel, rotate, background and resume. No stuck action. | PARTLY | End, cancel, menu, focus and turning all release it in code; menu and round end run in Studio |
| C10 | Start and continue right hold while blind. No visual targeting aid. | PARTLY | `fields beast`: shots go on while blind; the arrow and guide are hidden |
| C11 | Three five-second trial pairs produce under 5% movement difference. | PARTLY | `fields gun`: 80.27 studs walking, 80.27 while firing. One pair of runs, by an emulated walk |
| C12 | Matched yaw has no blocking or doubled pan. | PARTLY | The touch is never taken, so the camera gets all of it. Not measured by finger |
| C13 | Scythe right hold observes 2s charge-independent recovery. Separate sweep works. | STUDIO | `v4 dash`: every 2 s, sweep apart from it |
| C14 | Flame needs 3s, releases immediately and respects recharge. | STUDIO | `v4 flame` |
| C15 | Fist remains passive. Flash Step remains attack-free. | STUDIO | `zones flash`, `solo`: no button, no trigger |
| C16 | Gun to passive to Gun requires a fresh touch. | PARTLY | The hold ends with the weapon or round; not tried by finger |
| C17 | Desktop and controller remain functional with one trigger stream. | PARTLY | Mouse and keys in Studio; gamepad bindings read in code only |
| C18 | Physical phone, small screen and tablet results separate from emulator. | NOT RUN | No physical phone or tablet was available |
| D01 | Ideal held Gun yields ten shots within ten seconds from first fire. | STUDIO | `fields gun`: ten shots in 9.97 s |
| D02 | Reject re-press at 999ms. Allow at 1000ms. | PARTLY | `v8 gun`: none at 0.55 s, one after a second. 999 ms by rule |
| D03 | Device switching or repeated requests do not reset cadence. | STUDIO | Hammering the remote gave 2 of at most 3; the server keeps the time |
| D04 | No catch-up volley after a frame stall. | PARTLY | A late shot starts a new second in code; no stall was forced |
| D05 | Regular bot and King's robot obey identical Gun timing. | STUDIO | `solo`, `taunts duel`: the same number for all |
| D06 | Measure configured bullet speed and impact time at two known distances. | STUDIO | `v8 gun`: two distances, nobody hit at the click, both hit on time |
| D07 | No early hitscan damage while tracer travels. | STUDIO | `v8 gun`: two distances, nobody hit at the click, both hit on time |
| D08 | A thin wall stops shots at low FPS. | STUDIO | A wall 0.2 studs thick stops it, by ray from step to step whatever the frame rate |
| D09 | Closed glass and solid props block. An open doorway allows a clear shot. | PARTLY | Glass and walls stop it, an opening lets it by. Each piece of furniture was not tried |
| D10 | Camera peeking around cover cannot shoot through a wall at the muzzle. | STUDIO | `v8 gun`: nothing passes the wall in front of the muzzle |
| D11 | Clip the muzzle through a wall. Bullet stops on the near side. | STUDIO | `v8 gun`: nothing passes the wall in front of the muzzle |
| D12 | Door closes before impact and blocks. Door opens before contact and allows flight. | STUDIO | `v8 gun`: both ways |
| D13 | Wall tied with victim wins. Nearest eligible unblocked victim hit once. | RULES | First thing met, wall wins a tie |
| D14 | Max Hitbox and Skull cannot penetrate cover near an edge. | PARTLY | Aimed at a wall edge: the wall wins. With every stat and Skull at once by rule |
| D15 | A shield blocks the hit without a second victim or payout. | STUDIO | `taunts shield` |
| D16 | End round mid-flight. No hit or callback in next encounter. | STUDIO | `v8 gun`: the end takes bullets and their pictures |
| E01 | Regular circle entry triggers the nearby alert and 1.25× boost once. | STUDIO | `v8 entry` |
| E02 | Arrow points east on east entry even if Hider runs north. | STUDIO | `v8 entry` |
| E03 | Beast turns and moves. Direction remains relative to fixed mark. | STUDIO | `v8 entry` |
| E04 | At 2.999s visible. At 3s gone. | PARTLY | `v8 entry`: gone by itself after about 3 s; the exact millisecond by the end time sent |
| E05 | A brief exit retains only the original historical arrow. | STUDIO | `v8 entry` |
| E06 | A new genuine entry replaces just that Hider's cue. | STUDIO | `v8 entry` |
| E07 | Two entrants have independent private directions and expiry. | STUDIO | `v8 entry` |
| E08 | Boundary jitter does not spam alerts or stack speed. | STUDIO | `v8 entry` |
| E09 | Last exit clears boost. Remaining occupant keeps boost. | STUDIO | `v8 entry` |
| E10 | Dash across full circle in one step yields correct interpolated entry. | RULES | The crossing point, not the end of the step |
| E11 | Moving Beast crosses a stationary Hider. Correct fixed point captured. | STUDIO | `v8 entry` |
| E12 | Different floors and unrelated encounters do not trigger. | PARTLY | Floors by rule; a duel beside a round in `beside` |
| E13 | Death or conversion removes affected cue and occupancy. | PARTLY | `v8 entry`: goes when they are caught. Turning into an Angel or Mini uses the same call |
| E14 | Dead Zone and Freeze never receive regular B arrow. | PARTLY | Only the Boost circle records entries (code); `zones drain` shows its own ring |
| E15 | Blackout hides cue. Expired arrows stay gone. | PARTLY | The time runs on behind a mask (code); not seen |
| E16 | Main Beast cannot see a new model, name or live trail from cue alone. | STUDIO | The cue holds a place and a number, no key and no name |
| E17 | Valid Scan consumed at time zero. Reject at 9.999 and accept at 10. | STUDIO | `v8 entry`: refused 0.6 s early, accepted when ready |
| E18 | Empty valid Scan consumes cooldown. Invalid command does not. | PARTLY | Empty and refused scans by rule and code |
| E19 | Concurrent outline grants expire independently. No extra reveal after mask. | PARTLY | `crew devices`, `fields beast`: grants end one by one |
| E20 | Bot chases only authorized fixed entry or active reveal. | PARTLY | `fields brains`: the bot goes by the entry point and now waits 0.3 to 0.8 s first (found and fixed) |
| F01 | Aim opens guide without shooting. Throw commits exactly once. | STUDIO | `v8 guide`, `taunts extract` |
| F02 | Cancel restores movement and removes guide. | PARTLY | Cancel in `taunts extract`; guide gone when caught |
| F03 | Left stick, camera and Jump work throughout aim. | PARTLY | `v8 guide`: walks and jumps while aiming. Not by touch |
| F04 | Level aim visibly rises then falls. | RULES | Flight and pitch |
| F05 | Static shots at 8, 20, 35 and maximum range agree within 0.5 stud. | STUDIO | `v8 guide`: 0.000 studs apart at 8, 20, 34 and out of reach |
| F06 | Stair and lower-floor target agree with preview. | PARTLY | The same flight for any height; stairs themselves were not tried |
| F07 | Low ceiling or nearer wall clips the trajectory. | STUDIO | `v8 guide`: low ceiling 0.002, right behind a wall under 0.5 (was 0.59: found and fixed) |
| F08 | Rotating or moving updates origin and destination. | PARTLY | Worked out anew every frame; moving throws were not measured |
| F09 | Out-of-range and near-vertical aim stay finite with honest markers. | STUDIO | `v8 guide`: straight up and out of reach. Aiming at nothing in reach now shows amber (fixed) |
| F10 | Max Skull width and wall block agree on preview and server. | PARTLY | Guide and server share one function with Skull's width; not run with Skull |
| F11 | Unlimited throws remain bounded by legitimate action timing. | STUDIO | `taunts extract`, rules |
| F12 | Third valid hit converts once even with simultaneous contenders. | STUDIO | `crew mini`, two throwers; ties by rule |
| F13 | Mask, conversion, death and round end clean up guidance. | PARTLY | Caught and round end run; mask in code |
| G01 | Top-right eye fits small and notched screens. | PARTLY | Placed from the safe area; `keep` finds it. Not seen on a notched phone |
| G02 | Hide removes ordinary lobby panels and input capture. | STUDIO | `keep`: ten times, after a round, nothing doubled |
| G03 | Show restores usable lobby in one tap. | STUDIO | `keep`: ten times, after a round, nothing doubled |
| G04 | Mouse and controller activate once and preserve focus. | PARTLY | Mouse; the focus is cleared in code. No gamepad |
| G05 | Respawn while hidden retains restore control. | STUDIO | `keep`: ten times, after a round, nothing doubled |
| G06 | Required Hunt actions remain after hiding lobby. | STUDIO | `keep`: the round shows its own buttons |
| G07 | Trade button opens roster. Spectate and Add Bot remain reachable. | PARTLY | Opens in `trade` and `keep`. Not looked at |
| G08 | Hidden UI cannot confirm or obscure pending trade consent. | STUDIO | `trade`: hidden, there is only a dot, and nothing can be confirmed |
| G09 | Orientation change repositions eye without covering platform controls. | NOT RUN | Turning a phone needs a lit screen |
| G10 | Ten lobby transitions leave no duplicate buttons. | STUDIO | `keep`: ten times, after a round, nothing doubled |
| H01 | Walk, strafe, reverse, turn, stop, jump and landing blend on supported rigs. | PARTLY | `keep`: 90% speed in 0.02 to 0.04 s, stop in 0.03 to 0.05 s. How the blends look was not seen |
| H02 | Actual account avatars preserved in lobby and Hider roles. | STUDIO | `keep`, `solo`: own avatar back after each round |
| H03 | Beast and Mini locomotion visibly distinct. | PARTLY | Different numbers for each; not seen |
| H04 | Angel wings and movement continue under new controller. | STUDIO | `taunts angel` 27, `crew angels` 25 |
| H05 | Robots animate instead of sliding along paths. | STUDIO | `keep`: legs and arms of a bot swing |
| H06 | Diagonal movement does not multiply permitted speed. | PARTLY | Roblox limits it; one direction at a time was measured |
| H07 | Analog magnitude, stair ascent, low headroom and platforms remain usable. | PARTLY | Stairs in `walk`; a half-pushed stick was not tried |
| H08 | At base 16 normal speed, B boost 20 and Flash Step 24 or 30 as appropriate. | STUDIO | `zones flash` 24, `keep`, `v8 entry` 1.25; combined by rule. This Beast walks at 17 |
| H09 | Freeze, planting, Dash and bomb slow overrides remain correct. | STUDIO | `fields`, `zones dash`, `solo` |
| H10 | No recoil-induced movement lock or aim jitter. | STUDIO | `fields gun`: the same walk with and without firing |
| H11 | Hidden body, footstep VFX and accessory animation do not betray Hiders. | PARTLY | Tied to the drawn body; not looked at from the Beast's side in V8 |
| H12 | R6/R15 where supported and remote clients display correct track layers. | PARTLY | R15 avatars and the block figure (R6 joints). An R6 avatar was not tried |
| H13 | Reset and re-equip do not accumulate tracks. | STUDIO | `soak`: ten rounds, no track left; one walker for each body |
| I01 | Compare every recorded lobby and map viewpoint against baseline. | NOT RUN | Needs pictures of the running game; the screen was locked |
| I02 | Floor grains, tile seams, stair nosing and room identity remain readable. | PARTLY | Lobby and Beasts drawn offline from their real parts and corrected; not seen in the game |
| I03 | Visual trim has no impact on Dash group count or navigation. | RULES | Same count of solids, outlines, lights and spawns as V7 on all three maps |
| I04 | Low mobile quality preserves landmarks and hiding readability. | NOT RUN | Needs a lit screen |
| I05 | Hider, standard Beast and Flash Step lighting remain distinct. | PARTLY | Hider rooms and standard Beast seen with the new lighting; Flash Step not |
| I06 | Regular has detailed hood, mask and collar with no default kill effect. | PARTLY | All five drawn offline from their real parts, from three sides; the crown was too dark and is now lighter |
| I07 | Fire, Ice and Electric each have recognizable profiles at distance. | PARTLY | All five drawn offline from their real parts, from three sides; the crown was too dark and is now lighter |
| I08 | Dark Lord has distinct crown and red crystal detail. | PARTLY | All five drawn offline from their real parts, from three sides; the crown was too dark and is now lighter |
| I09 | Weapon attachment alignment survives all skins and animations. | PARTLY | Fixed to the body in code; not seen |
| I10 | No skin changes damage, reach, hitboxes or physical movement. | STUDIO | Only looks; no part of an outfit collides or can be hit |
| I11 | No unapproved textures or missing assets ship. | STUDIO | No new image, mesh or sound is used |
| J01 | New user has both permanent defaults. | STUDIO | `keep`, rules |
| J02 | Each previously owned non-default skin backfills correct gem once. | RULES | One pair for each old skin, once, also after it was traded away |
| J03 | Repeat migration and rejoin after trading. No duplicate item issuance. | RULES | One pair for each old skin, once, also after it was traded away |
| J04 | Legacy paid and earned overlap cannot mint an extra pair. | RULES | One pair for each old skin, once, also after it was traded away |
| J05 | Load failure preserves old record and blocks writes. | RULES | Unreadable saves are left alone |
| J06 | First approved Dark Lord purchase grants a pair for one configured debit. | STUDIO | `keep`: 30 trophies once, pressed twice pays once |
| J07 | Insufficient funds or lost-response retry cannot double-charge. | STUDIO | `keep`: 30 trophies once, pressed twice pays once |
| J08 | Ice and Electric receipts, earned drops and entitlement policy remain correct. | PARTLY | Receipts and rare drops by rule and `v4 shop`. No real purchase was made |
| J09 | Equip Fire + Plasma Matter and persist across rejoin. | STUDIO | `keep`, rules |
| J10 | Change only skin, then only gem. Other slot remains stable. | STUDIO | `keep`, rules |
| J11 | All 25 skin and gem combinations work including defaults. | RULES | All 25 pairs |
| J12 | Only transferred copy arrives. No automatic paired grant on trade. | STUDIO | `trade`, rules |
| J13 | Last copy traded reverts affected slot. Duplicate ownership retains valid choice. | STUDIO | `trade`, rules |
| J14 | No mid-round outfit or effect change from stale equip response. | PARTLY | Refused in a round (server); not raced |
| K01 | Regular gem produces no extra effect on every skin. | PARTLY | No event for the plain gem (code) |
| K02 | Fire curls, Freeze shards, Plasma orbit and Red Crystal crown are distinct. | NOT RUN | Needs a lit screen |
| K03 | Gun, Scythe, Flame, Fist and lethal Dead Zone produce chosen effect once. | PARTLY | `keep`: one flash for one catch. Not with each weapon |
| K04 | Multi-target sweep produces one valid event per removal. | PARTLY | One event for each person removed by the Beast (code) |
| K05 | No effect for shield rejection, nonlethal hit or Angel conversion. | PARTLY | Sent only for a real catch; shield and Angel not looked at |
| K06 | No effect for suicide, collateral, disconnect, timeout or reset. | PARTLY | One event for each person removed by the Beast (code) |
| K07 | Repeated death callback cannot replay the visual. | STUDIO | `keep`: the same one again does nothing |
| K08 | Blackout and hidden positions remain private. | PARTLY | The Beast gets a flash at the edge and nothing in the world |
| K09 | Reduced FX and quality settings keep visual readable. | PARTLY | Reduced effects in code; not seen |
| K10 | Inspect all ten icons at 48, 72 and 128 pixels. | NOT RUN | Icons are drawn in the game itself; needs a lit screen |
| K11 | All artwork IDs authorized and correct in actual experience. | NOT RUN | The supplied pictures were not uploaded: that is permanent and needs the owner's yes |
| K12 | Effects disappear promptly without physics, rewards or leaked emitters. | PARTLY | `soak`: nothing left after ten rounds, though without a gem on each |
| L01 | Invite one eligible human from lobby and explicitly accept. | STUDIO | `trade`, two real clients |
| L02 | Reject self, bots, hidden profiles, busy players and opted-out partners. | PARTLY | `trade`, two real clients: self, invites off. Busy people by code |
| L03 | Decline, timeout and rate limits behave cleanly. | PARTLY | `trade`, two real clients: decline and the wait after it. The 30 s timeout by code |
| L04 | Regular skin and default gem cannot enter either offer, including aliases. | STUDIO | `trade`, two real clients |
| L05 | Each allowed non-default skin and gem can be offered independently. | STUDIO | `trade`, two real clients: exact copies with their origin |
| L06 | Mixed offers identify exact copies and original acquisition restrictions. | STUDIO | `trade`, two real clients: exact copies with their origin |
| L07 | No currencies, tools, abilities or passes in offer slots. | STUDIO | `trade`, two real clients |
| L08 | Restricted account or policy lookup failure prevents unsafe transfer. | STUDIO | `trade`, two real clients: a refused policy blocks bought items. Failure counts as no |
| L09 | Both participants see the same canonical item lists and identities. | STUDIO | `trade`, two real clients |
| L10 | Any edit clears locks and prior confirmations on both sides. | STUDIO | `trade`, two real clients |
| L11 | Stale offer version and double-tap do not confirm. | STUDIO | `trade`, two real clients |
| L12 | Three seconds of review required after both parties lock. | STUDIO | `trade`, two real clients |
| L13 | A single approval never commits. Both approved revision required. | STUDIO | `trade`, two real clients |
| L14 | Cancel before decision returns to lobby safely. | PARTLY | By code and rules; the way back to the lobby runs in `trade` |
| L15 | Hidden UI, roster lock and phone scrolling cannot bypass consent. | PARTLY | `trade`, two real clients: hidden interface. Scrolling on a phone was not tried |
| M01 | Store immutable transaction once. Retry finds the same receipt. | RULES | Power cut at every single write, whoever comes back first |
| M02 | Reserved copies cannot be equipped or offered elsewhere. | STUDIO | `trade`, two real clients: nothing on hold can be used or traded |
| M03 | Concurrent negotiations cannot reserve the same ID. | RULES | Races, refusals and strangers |
| M04 | Decline after first reservation safely aborts. | RULES | Races, refusals and strangers |
| M05 | Cancel racing durable commit results in one terminal decision. | RULES | Races, refusals and strangers |
| M06 | Disconnect before decision cancels or resolves the existing decision. | RULES | Power cut at every single write, whoever comes back first |
| M07 | Disconnect after commit completes when the participant is offline. | RULES | Power cut at every single write, whoever comes back first |
| M08 | Restart after journal creation and after each reservation. | RULES | Power cut at every single write, whoever comes back first |
| M09 | Restart after durable commit and after each participant apply. | RULES | Power cut at every single write, whoever comes back first |
| M10 | Restart after completion and before client acknowledgement. | RULES | Power cut at every single write, whoever comes back first |
| M11 | Run recovery with either participant loading first. | RULES | Power cut at every single write, whoever comes back first |
| M12 | Throttle, stale writer and lease expiry never create two usable copies. | RULES | Power cut at every single write, whoever comes back first |
| M13 | Policy revoked before commit blocks transaction. | PARTLY | Asked again before the commit (code) |
| M14 | Failure with unknown journal stays pending until reconciled. | RULES | Power cut at every single write, whoever comes back first |
| M15 | Compare total copies by item ID before and after each fault. | STUDIO | `trade`, two real clients: eight copies before and after the cut; rules at every write |
| M16 | Replay successful result without regranting a traded pass-derived item. | RULES | Power cut at every single write, whoever comes back first |
| M17 | Disable new trading while allowing in-flight recovery. | STUDIO | `trade`, two real clients: the switch closes tables; the one under way is finished |
| N01 | Ordinary user and preview-only player cannot start admin commands. | STUDIO | `keep`: asked again for each command |
| N02 | Server permission loss invalidates further use. | STUDIO | `keep`: asked again for each command |
| N03 | Run every registered challenge in each supported host mode. | STUDIO | `keep`: King and Wild, each as Qualifying and Practice. The game has no other modes |
| N04 | Invoke from lobby, Practice, Hunt, intermission and spectator. | PARTLY | Lobby and during a round. Spectating by the same path |
| N05 | Occupied roster queues safely instead of disrupting ongoing round. | PARTLY | Waits until its player is free |
| N06 | Admin King duel preserves Punch and one-per-second Gun. | PARTLY | The usual hall and robot: `taunts duel` 19 |
| N07 | Admin Wild attempt exercises win streak and reset without permanent changes. | STUDIO | `keep`: won, lost and started again; the save did not change |
| N08 | Other players join admin test only by opt-in. | STUDIO | Nobody can join one: it is alone by design |
| N09 | Restart, exit and disconnect release scoped resources. | STUDIO | `keep`. The hall stayed after a restart or End (found and fixed) |
| N10 | No admin trial rewards, receipts, wins or live progress writes. | STUDIO | `keep`: won, lost and started again; the save did not change |
| N11 | Ordinary challenges can still award real progress. | STUDIO | `taunts duel`, rules |
| O01 | Re-run V5 Taunts, V6 hazards and V7 Flash Step, Dead Zone and Dash. | STUDIO | All parts of `taunts`, `fields`, `zones` pass on the final code |
| O02 | Run all map sizes with moving Hider bots and selectable human Seeker. | STUDIO | `bots`, `solo`, rounds of 3 to 5 |
| O03 | Verify solo duel and ordinary match cannot affect each other. | STUDIO | `beside` 15 |
| O04 | Ten lifecycle loops show no lasting inputs, effects, lamps or connection growth. | STUDIO | `soak`: 10, 14 and 16 rounds |
| O05 | Full 10s head start plus 180s Hunt observed with surviving Hider. | STUDIO | `full`: 15.15, 10.08 and 180.11 s |
| O06 | Record Studio, true multiplayer and real phone results separately. | PARTLY | Written apart below. No real phone |
| O07 | Review before/after rendering and frame-time evidence. | NOT RUN | The screen was locked |
| O08 | Record exact automated tests and failed-case reruns. | STUDIO | Below |
| P01 | Final artifact has approved assets, mapped code, no privileged fixtures. | STUDIO | No test script in the place file |
| P02 | Check migration rollback and recovery with old server coexistence. | PARTLY | By rule: older servers leave newer saves alone. No old server was run next to it |
| P03 | Confirm intended creator, universe, place, automation and recovery version. | STUDIO | V8_STATUS.md |
| P04 | Verify staged paths, commit and remote or merged SHA. | STUDIO | Final report |
| P05 | Observe CI, deployment status and official Roblox version separately. | PARTLY | The repository has no CI. Creator Hub shows version 20, published 2026-12-30 |
| P06 | Verify fresh server or record an explicit blocker. | NOT RUN | Published as version 20; no live server was joined |
| P07 | Compare original project manifest after all work. | STUDIO | As A01, at the end |
