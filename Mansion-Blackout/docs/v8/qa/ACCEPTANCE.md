# V8 • 203 verification cases

Start with every row pending. Record actual revision, environment, prerequisites, expected and observed results, evidence and remediation per case. Repeat multi-device and multi-mode rows separately. A portable test is not a Studio or device result. Use isolated test profiles for economy and recovery. Publication checks apply only to full release mode.

## 00 AUDIT

- [ ] A01 — Original local projects and Git metadata match their baseline manifest.
- [ ] A02 — Actual source and Studio mapping include all mansion variants and lobby.
- [ ] A03 — Record current production feature gaps separately from design briefs.
- [ ] A04 — Capture movement, fire cadence and camera trace before repair in independent copy.
- [ ] A05 — Capture original Gun wall and Injector preview behavior on known fixture.
- [ ] A06 — Record approved assets and legacy entitlement sources without secrets.
- [ ] A07 — Check staging versus production targets and deployment triggers.
- [ ] A08 — Confirm no runtime references back to the original source.

## 01 AUTHORITY AND CLOCKS

- [ ] B01 — At time zero release Hiders only.
- [ ] B02 — At 9.999s block Beast movement, firing, charging, Scan and damage.
- [ ] B03 — At 10s begin Hunt exactly once and initialize existing occupants.
- [ ] B04 — At 190s timeout takes precedence over an equal-time hit.
- [ ] B05 — At 189.999s a valid terminal hit can win before timeout.
- [ ] B06 — Late join and spectator see correct remaining time.
- [ ] B07 — Bot Beast and human gates use identical authoritative clock.
- [ ] B08 — Cancel during countdown. No late release in another match.
- [ ] B09 — Old role, token, actor generation or action serial cannot change the match.
- [ ] B10 — Two simultaneous encounters maintain separate timers, cues and results.

## 02 MOBILE COMBAT

- [ ] C01 — Camera-only swipe under threshold emits no primary.
- [ ] C02 — Left-first joystick and right hold sustain movement, aim and automatic fire.
- [ ] C03 — Right-first contact followed by joystick gives identical control.
- [ ] C04 — Drag across midpoint while firing. Same finger retains pan and attack.
- [ ] C05 — Start on left and drag right. No accidental trigger.
- [ ] C06 — Jump, Scan, class buttons and chat cannot start an attack.
- [ ] C07 — Lift joystick first. Firing continues. Lift trigger first. Walking continues.
- [ ] C08 — Extra right finger cannot duplicate or inherit firing.
- [ ] C09 — Lift over UI, cancel, rotate, background and resume. No stuck action.
- [ ] C10 — Start and continue right hold while blind. No visual targeting aid.
- [ ] C11 — Three five-second trial pairs produce under 5% movement difference.
- [ ] C12 — Matched yaw has no blocking or doubled pan.
- [ ] C13 — Scythe right hold observes 2s charge-independent recovery. Separate sweep works.
- [ ] C14 — Flame needs 3s, releases immediately and respects recharge.
- [ ] C15 — Fist remains passive. Flash Step remains attack-free.
- [ ] C16 — Gun to passive to Gun requires a fresh touch.
- [ ] C17 — Desktop and controller remain functional with one trigger stream.
- [ ] C18 — Physical phone, small screen and tablet results separate from emulator.

## 03 GUN

- [ ] D01 — Ideal held Gun yields ten shots within ten seconds from first fire.
- [ ] D02 — Reject re-press at 999ms. Allow at 1000ms.
- [ ] D03 — Device switching or repeated requests do not reset cadence.
- [ ] D04 — No catch-up volley after a frame stall.
- [ ] D05 — Regular bot and King's robot obey identical Gun timing.
- [ ] D06 — Measure configured bullet speed and impact time at two known distances.
- [ ] D07 — No early hitscan damage while tracer travels.
- [ ] D08 — A thin wall stops shots at low FPS.
- [ ] D09 — Closed glass and solid props block. An open doorway allows a clear shot.
- [ ] D10 — Camera peeking around cover cannot shoot through a wall at the muzzle.
- [ ] D11 — Clip the muzzle through a wall. Bullet stops on the near side.
- [ ] D12 — Door closes before impact and blocks. Door opens before contact and allows flight.
- [ ] D13 — Wall tied with victim wins. Nearest eligible unblocked victim hit once.
- [ ] D14 — Max Hitbox and Skull cannot penetrate cover near an edge.
- [ ] D15 — A shield blocks the hit without a second victim or payout.
- [ ] D16 — End round mid-flight. No hit or callback in next encounter.

## 04 TRACKING

- [ ] E01 — Regular circle entry triggers the nearby alert and 1.25× boost once.
- [ ] E02 — Arrow points east on east entry even if Hider runs north.
- [ ] E03 — Beast turns and moves. Direction remains relative to fixed mark.
- [ ] E04 — At 2.999s visible. At 3s gone.
- [ ] E05 — A brief exit retains only the original historical arrow.
- [ ] E06 — A new genuine entry replaces just that Hider's cue.
- [ ] E07 — Two entrants have independent private directions and expiry.
- [ ] E08 — Boundary jitter does not spam alerts or stack speed.
- [ ] E09 — Last exit clears boost. Remaining occupant keeps boost.
- [ ] E10 — Dash across full circle in one step yields correct interpolated entry.
- [ ] E11 — Moving Beast crosses a stationary Hider. Correct fixed point captured.
- [ ] E12 — Different floors and unrelated encounters do not trigger.
- [ ] E13 — Death or conversion removes affected cue and occupancy.
- [ ] E14 — Dead Zone and Freeze never receive regular B arrow.
- [ ] E15 — Blackout hides cue. Expired arrows stay gone.
- [ ] E16 — Main Beast cannot see a new model, name or live trail from cue alone.
- [ ] E17 — Valid Scan consumed at time zero. Reject at 9.999 and accept at 10.
- [ ] E18 — Empty valid Scan consumes cooldown. Invalid command does not.
- [ ] E19 — Concurrent outline grants expire independently. No extra reveal after mask.
- [ ] E20 — Bot chases only authorized fixed entry or active reveal.

## 05 EXTRACTOR

- [ ] F01 — Aim opens guide without shooting. Throw commits exactly once.
- [ ] F02 — Cancel restores movement and removes guide.
- [ ] F03 — Left stick, camera and Jump work throughout aim.
- [ ] F04 — Level aim visibly rises then falls.
- [ ] F05 — Static shots at 8, 20, 35 and maximum range agree within 0.5 stud.
- [ ] F06 — Stair and lower-floor target agree with preview.
- [ ] F07 — Low ceiling or nearer wall clips the trajectory.
- [ ] F08 — Rotating or moving updates origin and destination.
- [ ] F09 — Out-of-range and near-vertical aim stay finite with honest markers.
- [ ] F10 — Max Skull width and wall block agree on preview and server.
- [ ] F11 — Unlimited throws remain bounded by legitimate action timing.
- [ ] F12 — Third valid hit converts once even with simultaneous contenders.
- [ ] F13 — Mask, conversion, death and round end clean up guidance.

## 06 LOBBY UI

- [ ] G01 — Top-right eye fits small and notched screens.
- [ ] G02 — Hide removes ordinary lobby panels and input capture.
- [ ] G03 — Show restores usable lobby in one tap.
- [ ] G04 — Mouse and controller activate once and preserve focus.
- [ ] G05 — Respawn while hidden retains restore control.
- [ ] G06 — Required Hunt actions remain after hiding lobby.
- [ ] G07 — Trade button opens roster. Spectate and Add Bot remain reachable.
- [ ] G08 — Hidden UI cannot confirm or obscure pending trade consent.
- [ ] G09 — Orientation change repositions eye without covering platform controls.
- [ ] G10 — Ten lobby transitions leave no duplicate buttons.

## 07 MOVEMENT

- [ ] H01 — Walk, strafe, reverse, turn, stop, jump and landing blend on supported rigs.
- [ ] H02 — Actual account avatars preserved in lobby and Hider roles.
- [ ] H03 — Beast and Mini locomotion visibly distinct.
- [ ] H04 — Angel wings and movement continue under new controller.
- [ ] H05 — Robots animate instead of sliding along paths.
- [ ] H06 — Diagonal movement does not multiply permitted speed.
- [ ] H07 — Analog magnitude, stair ascent, low headroom and platforms remain usable.
- [ ] H08 — At base 16 normal speed, B boost 20 and Flash Step 24 or 30 as appropriate.
- [ ] H09 — Freeze, planting, Dash and bomb slow overrides remain correct.
- [ ] H10 — No recoil-induced movement lock or aim jitter.
- [ ] H11 — Hidden body, footstep VFX and accessory animation do not betray Hiders.
- [ ] H12 — R6/R15 where supported and remote clients display correct track layers.
- [ ] H13 — Reset and re-equip do not accumulate tracks.

## 08 ART DIRECTION

- [ ] I01 — Compare every recorded lobby and map viewpoint against baseline.
- [ ] I02 — Floor grains, tile seams, stair nosing and room identity remain readable.
- [ ] I03 — Visual trim has no impact on Dash group count or navigation.
- [ ] I04 — Low mobile quality preserves landmarks and hiding readability.
- [ ] I05 — Hider, standard Beast and Flash Step lighting remain distinct.
- [ ] I06 — Regular has detailed hood, mask and collar with no default kill effect.
- [ ] I07 — Fire, Ice and Electric each have recognizable profiles at distance.
- [ ] I08 — Dark Lord has distinct crown and red crystal detail.
- [ ] I09 — Weapon attachment alignment survives all skins and animations.
- [ ] I10 — No skin changes damage, reach, hitboxes or physical movement.
- [ ] I11 — No unapproved textures or missing assets ship.

## 09 COSMETICS

- [ ] J01 — New user has both permanent defaults.
- [ ] J02 — Each previously owned non-default skin backfills correct gem once.
- [ ] J03 — Repeat migration and rejoin after trading. No duplicate item issuance.
- [ ] J04 — Legacy paid and earned overlap cannot mint an extra pair.
- [ ] J05 — Load failure preserves old record and blocks writes.
- [ ] J06 — First approved Dark Lord purchase grants a pair for one configured debit.
- [ ] J07 — Insufficient funds or lost-response retry cannot double-charge.
- [ ] J08 — Ice and Electric receipts, earned drops and entitlement policy remain correct.
- [ ] J09 — Equip Fire + Plasma Matter and persist across rejoin.
- [ ] J10 — Change only skin, then only gem. Other slot remains stable.
- [ ] J11 — All 25 skin and gem combinations work including defaults.
- [ ] J12 — Only transferred copy arrives. No automatic paired grant on trade.
- [ ] J13 — Last copy traded reverts affected slot. Duplicate ownership retains valid choice.
- [ ] J14 — No mid-round outfit or effect change from stale equip response.

## 10 GEM EFFECTS

- [ ] K01 — Regular gem produces no extra effect on every skin.
- [ ] K02 — Fire curls, Freeze shards, Plasma orbit and Red Crystal crown are distinct.
- [ ] K03 — Gun, Scythe, Flame, Fist and lethal Dead Zone produce chosen effect once.
- [ ] K04 — Multi-target sweep produces one valid event per removal.
- [ ] K05 — No effect for shield rejection, nonlethal hit or Angel conversion.
- [ ] K06 — No effect for suicide, collateral, disconnect, timeout or reset.
- [ ] K07 — Repeated death callback cannot replay the visual.
- [ ] K08 — Blackout and hidden positions remain private.
- [ ] K09 — Reduced FX and quality settings keep visual readable.
- [ ] K10 — Inspect all ten icons at 48, 72 and 128 pixels.
- [ ] K11 — All artwork IDs authorized and correct in actual experience.
- [ ] K12 — Effects disappear promptly without physics, rewards or leaked emitters.

## 11 TRADE INTERFACE

- [ ] L01 — Invite one eligible human from lobby and explicitly accept.
- [ ] L02 — Reject self, bots, hidden profiles, busy players and opted-out partners.
- [ ] L03 — Decline, timeout and rate limits behave cleanly.
- [ ] L04 — Regular skin and default gem cannot enter either offer, including aliases.
- [ ] L05 — Each allowed non-default skin and gem can be offered independently.
- [ ] L06 — Mixed offers identify exact copies and original acquisition restrictions.
- [ ] L07 — No currencies, tools, abilities or passes in offer slots.
- [ ] L08 — Restricted account or policy lookup failure prevents unsafe transfer.
- [ ] L09 — Both participants see the same canonical item lists and identities.
- [ ] L10 — Any edit clears locks and prior confirmations on both sides.
- [ ] L11 — Stale offer version and double-tap do not confirm.
- [ ] L12 — Three seconds of review required after both parties lock.
- [ ] L13 — A single approval never commits. Both approved revision required.
- [ ] L14 — Cancel before decision returns to lobby safely.
- [ ] L15 — Hidden UI, roster lock and phone scrolling cannot bypass consent.

## 12 TRADE SETTLEMENT

- [ ] M01 — Store immutable transaction once. Retry finds the same receipt.
- [ ] M02 — Reserved copies cannot be equipped or offered elsewhere.
- [ ] M03 — Concurrent negotiations cannot reserve the same ID.
- [ ] M04 — Decline after first reservation safely aborts.
- [ ] M05 — Cancel racing durable commit results in one terminal decision.
- [ ] M06 — Disconnect before decision cancels or resolves the existing decision.
- [ ] M07 — Disconnect after commit completes when the participant is offline.
- [ ] M08 — Restart after journal creation and after each reservation.
- [ ] M09 — Restart after durable commit and after each participant apply.
- [ ] M10 — Restart after completion and before client acknowledgement.
- [ ] M11 — Run recovery with either participant loading first.
- [ ] M12 — Throttle, stale writer and lease expiry never create two usable copies.
- [ ] M13 — Policy revoked before commit blocks transaction.
- [ ] M14 — Failure with unknown journal stays pending until reconciled.
- [ ] M15 — Compare total copies by item ID before and after each fault.
- [ ] M16 — Replay successful result without regranting a traded pass-derived item.
- [ ] M17 — Disable new trading while allowing in-flight recovery.

## 13 ADMIN CHALLENGES

- [ ] N01 — Ordinary user and preview-only player cannot start admin commands.
- [ ] N02 — Server permission loss invalidates further use.
- [ ] N03 — Run every registered challenge in each supported host mode.
- [ ] N04 — Invoke from lobby, Practice, Hunt, intermission and spectator.
- [ ] N05 — Occupied roster queues safely instead of disrupting ongoing round.
- [ ] N06 — Admin King duel preserves Punch and one-per-second Gun.
- [ ] N07 — Admin Wild attempt exercises win streak and reset without permanent changes.
- [ ] N08 — Other players join admin test only by opt-in.
- [ ] N09 — Restart, exit and disconnect release scoped resources.
- [ ] N10 — No admin trial rewards, receipts, wins or live progress writes.
- [ ] N11 — Ordinary challenges can still award real progress.

## 14 VERIFICATION

- [ ] O01 — Re-run V5 Taunts, V6 hazards and V7 Flash Step, Dead Zone and Dash.
- [ ] O02 — Run all map sizes with moving Hider bots and selectable human Seeker.
- [ ] O03 — Verify solo duel and ordinary match cannot affect each other.
- [ ] O04 — Ten lifecycle loops show no lasting inputs, effects, lamps or connection growth.
- [ ] O05 — Full 10s head start plus 180s Hunt observed with surviving Hider.
- [ ] O06 — Record Studio, true multiplayer and real phone results separately.
- [ ] O07 — Review before/after rendering and frame-time evidence.
- [ ] O08 — Record exact automated tests and failed-case reruns.

## 15 RELEASE

- [ ] P01 — Final artifact has approved assets, mapped code, no privileged fixtures.
- [ ] P02 — Check migration rollback and recovery with old server coexistence.
- [ ] P03 — Confirm intended creator, universe, place, automation and recovery version.
- [ ] P04 — Verify staged paths, commit and remote or merged SHA.
- [ ] P05 — Observe CI, deployment status and official Roblox version separately.
- [ ] P06 — Verify fresh server or record an explicit blocker.
- [ ] P07 — Compare original project manifest after all work.
