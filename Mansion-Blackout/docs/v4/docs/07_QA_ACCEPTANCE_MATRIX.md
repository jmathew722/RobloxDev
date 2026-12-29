# 07 — V4 verification, balancing, defect repair and release acceptance

## 1. Evidence policy
Every acceptance case is a requirement to test, **not a claim already passed**. Actual V3 source and Studio environment may be unavailable initially. Distinguish source inspections/static checks, deterministic unit tests, real engine physics/animations, actual multiplayer role/privacy and UI, mock data vs isolated real store, official pass verification, Git and live publish. Do not mark real runtime PASS from a Markdown spec, screenshot, mocked ownership, guessed ID, fake test log or static build alone. Record actual commands/procedures, observed results, version, device/client count, evidence, PASS/FAIL/BLOCKED/NOT RUN in docs/V4_TEST_RESULTS.md and status. Fix reproducible bugs and rerun. Prioritize P0 security/data/collision/outcome, P1 functional UI/asset/performance. P2 polish measured. No "all bugs fixed" guarantee beyond tested matrix.

## 2. Requirement mapping
| Req | Creator change | Tests |
|---|---|---|
| R01 | Speed, Visibility, Hitbox0–5, 5 trophies per point, all75 | STAT / ECON |
| R02 | persistent trophies/threshold unlocks, Flamethrower35 | ECON / FLM |
| R03 | free Ice1%, Electric0.5% instead of trophies; existing wheel | RWD |
| R04 | Electric100 Robux, Ice existing pass, original cosmetic | SKIN |
| R05 | physical Admin Room, barrier code admin, Max Everything | ADM |
| R06 | Scythe forward dash 2s and original animation | DASH / ANI |
| R07 | Gun exact3/s hold, accessible | GUN |
| R08 | Fist continuous punching, actual contact | FST / ANI |
| R09 | Flame 3s charge, full energy meter, 5s recharge and tag | FLM |
| R10 | Flame destroy legitimate walls/props original VFX | DST |
| R11 | compact clean menu/stat/energy/shop/spectate | UI |
| R12 | fair balance, V3 regression, data security/cleanup | BAL / REG |
| R13 | actual verified compile/build/Git/push/Roblox publish | REL |

## 3. Hunter stats and economy
| Case | Setup/action | Expected |
|---|---|---|
| STAT-01 | New verified absent profile | all stats0/5, trophies0, defaults |
| STAT-02 | 5 trophies click Speed once | Speed1, trophies0, other levels0 |
| STAT-03 | 5 trophies click Visibility | one point only, server confirmed |
| STAT-04 | 5 trophies click Hitbox | one point only, other stats unchanged |
| STAT-05 | 4 trophies try upgrade | insufficient, no debit/level change |
| STAT-06 | 25 trophies from stat0 click5 valid times | exactly5/5, cost25, sixth denied |
| STAT-07 | 75 trophies purchase all15 points | all5/5, exact total75, no extras |
| STAT-08 | two concurrent stat requests with balance5 | at most one success, nonnegative balance |
| STAT-09 | duplicate request/callback retry after uncertain commit | same operation outcome, not second point |
| STAT-10 | negative/fractional client level or spoof price/other user/unknown stat | deny, server calculates cost/own profile |
| STAT-11 | profile ready, upgrade after round lock | reject or next-lobby only; current locked levels unchanged |
| STAT-12 | rejoin/resynchronize after upgrade | durable levels/balance retained |
| STAT-13 | Speed0 vs5 actual Beast movement | correct proposed upgradedBase, no Hider boost |
| STAT-14 | max Speed with Boost and Wallbreaker | priority1.25× or2× upgraded base, not compounded |
| STAT-15 | Visibility0 vs5 in actual outline environment | larger authorized environment range only, no ordinary Hider visuals |
| STAT-16 | Hitbox0 vs5 near-edge Gun | modest bounded improvement, actual body LOS and range maintained |
| STAT-17 | Hitbox5 Fist/Dash/Flame against wall/floor | no false through-wall/radius tags; actual contact/exposure |
| STAT-18 | role swaps, stale modifier, admin preview off | actual own base/levels restored, no Hider inherited stats |
| ECON-01 | V3 lifetime10 credits7 Fire owned | migrate once lifetime10 trophies7 owned Fire, levels0 |
| ECON-02 | already V4 spent trophies, rejoin | no refill from lifetime or duplicate migration |
| ECON-03 | old V2/V3 award receipt replay | not awarded again |
| ECON-04 | load fails with real existing data | unavailable, no zero overwrite |
| ECON-05 | concurrent award/stat/shop preference | merged latest record, no lost trophies/level/ownership |
| ECON-06 | Fire cost10, lifetime10 profile | spend10 once, Fist/lifetime unchanged |
| ECON-07 | Flamethrower balance34 vs35 | insufficient at34, owned debit35 at35 |
| ECON-08 | buy Flamethrower twice/retry | once debit only, second AlreadyOwned |
| ECON-09 | rejoin bought Flame | durable owned and Equip available |
| ECON-10 | public client fake owns Flame or price 0 | server denies spoof/unowned equip |
| ECON-11 | practice/dev max preview | no durable level/currency/skin/weapon mutation |
| ECON-12 | unsupported future/corrupt schema or rollback | safe unavailable/recovery, no blind downgrade/reset |

## 4. Rare awards and wheel
| Case | Setup/action | Expected |
|---|---|---|
| RWD-01 | enumerate RNG1..200 deterministic | Ice2, Electric1, trophies197 exactly |
| RWD-02 | boundaries1,2,3,4,200 | exact1%/0.5%/98.5% mapping |
| RWD-03 | ordinary qualifying winner candidate trophies | lifetime+m and trophies+m |
| RWD-04 | m1 new Ice | lifetime+1, earned Ice, trophies+0 |
| RWD-05 | m5 new Electric | lifetime+5, earned Electric, trophies+0 |
| RWD-06 | known already-earned Ice candidate | normal trophies+m, no duplicate/second draw |
| RWD-07 | verified platform Electric owner candidate | duplicate fallback trophies, no extra paid item |
| RWD-08 | pass service unavailable, new independent earned candidate | deterministic earned policy, no false paid entitlement |
| RWD-09 | duplicate finalize/receipt retry after new skin now owned | same recorded result, no extra trophies |
| RWD-10 | two concurrent reward commands same skin | one new grant, later atomic owned duplicate fallback, each valid lifetime once |
| RWD-11 | multiple winning Hiders on shared wheel | same multiplier, individual one candidate each |
| RWD-12 | Beast all-confirmed tags on wheel | one candidate/award, not per tag |
| RWD-13 | eliminated/forfeited/losing/spectator/late join | no candidate/durable reward |
| RWD-14 | Practice/bot/dev, abort/no contest | no qualifying rare draw/durable reward/counter advance |
| RWD-15 | qualifying rounds1..6 with intervening practice/abort | shared wheel only3,6 valid completions; separate practice cadence |
| RWD-16 | wheel pure odds1..100 | prior 60/25/9/5/1 exact |
| RWD-17 | valid winner disconnects after result, save retry | immutable same candidate/receipt, honest pending status |
| RWD-18 | client reroll/animation replay/skip/fake result | no grant/counter change, only server draw |
| RWD-19 | inspect shop/results odds and currency | free earn only, no paid spin, accurate candidate odds, duplicate fallback disclosed |
| RWD-20 | threshold crossed via rare +m lifetime | free prior unlocks preserved/unlock, no trophy granted for new rare |

## 5. Skin and marketplace
| Case | Setup/action | Expected |
|---|---|---|
| SKIN-01 | Electric original model/asset in normal view | distinctive original electric cosmetic, no copied art |
| SKIN-02 | compare all skins physical rig/WalkSpeed/hitbox | identical gameplay/collision/ability stats, no paid advantage |
| SKIN-03 | earn Ice via reward, no game pass | durable earned Equip on rejoin |
| SKIN-04 | earn Electric via reward, no game pass | durable earned Equip, no prompt |
| SKIN-05 | actual verified Ice pass config | correct existing experience/pass ID, base10 Robux, displayed verified price |
| SKIN-06 | actual verified Electric pass config | correct experience/pass ID, base100 Robux, approved icon, actual price |
| SKIN-07 | nonowner explicit Buy click/cancel official prompt | no auto purchase, no entitlement on cancel |
| SKIN-08 | actual legitimate pass owner or supported platform verified test | server official ownership allows select; no false earned flag |
| SKIN-09 | spoof finished event/client owns claim/wrong ID | no entitlement without trusted verification |
| SKIN-10 | platform timeout/cached pending | fail closed for pass-only, earned still works, correct fallback |
| SKIN-11 | missing/wrong pass/price/permissions | unavailable, no prompt and publish blocker, exact setup |
| SKIN-12 | admin preview Ice/Electric without ownership | visual preview Practice only, actual owned state false |
| SKIN-13 | own both earned and pass | one skin equip choice, no duplicate grants or sale |
| SKIN-14 | role swap/spectator/vision | normal Hider no cosmetic Beast residual; Beast hidden Hiders unchanged |

## 6. Gun, Dash, Fist and animation
| Case | Setup/action | Expected |
|---|---|---|
| GUN-01 | server accepts first shot + next attempts before 1/3s | reject too early; min gap exact1/3 |
| GUN-02 | held valid trigger steady 3s | accepted timestamps ≤3 per half-open second, continuous |
| GUN-03 | lag/late requests | no accumulated burst/faster rate, one current shot max |
| GUN-04 | release/cancel/focus loss/Hide UI/role/end | stops; no stuck held firing |
| GUN-05 | mouse, touch hold, controller | actual accessible and responsive trigger |
| GUN-06 | duplicated Tool button/event or wrong weapon | no double fire, correct exclusive action |
| GUN-07 | scan-visible Hider behind wall / level5 Hitbox | no wall shot, validated actual sample |
| GUN-08 | valid near-edge/current model vs stale target | correct server forgiveness, no duplicate tag |
| GUN-09 | invalid phase/aim NaN/extra payload/spam | reject boundedly, no crash |
| DASH-01 | equipped Scythe primary input | actual short forward dash, old stationary slash removed |
| DASH-02 | second try1.99s then2.0s | denied before, accepted at/after2 if valid |
| DASH-03 | two Hiders contacted along actual traveled path | each valid tag once, no remote victim list |
| DASH-04 | Hider near path but no contact | no tag (small valid tolerance only) |
| DASH-05 | intact wall/closed door/prop between, end before wall | stops at blocker; no contact beyond |
| DASH-06 | stacked floor/stairs/outer boundary | no unsafe vertical/outside clip |
| DASH-07 | obstacle legitimately destroyed prior | can dash through actual clear opening, normal validation |
| DASH-08 | active Wallbreaker or sweep cast conflict | deny overlapping per policy, no multiplied dash |
| DASH-09 | max speed + Boost | fixed dash envelope, restore correct boosted/base afterward |
| DASH-10 | deadline/abort/reset mid-dash | cancel movement and tags instantly, cooldown scoped |
| DASH-11 | existing secondary room sweep | correct separate action/cooldown/room volumes, no expansion via wall break |
| DASH-12 | animation missing/played by client | no fake tag, report asset blocker, action authority intact |
| FST-01 | lifetime9 vs10 | Fist threshold preserved; exclusive |
| FST-02 | active Fist idle/walking | original continuous punch loop, no attack button |
| FST-03 | Hider touches Beast actual body | immediate valid tag regardless of animation keyframe |
| FST-04 | Beast touches Hider during movement | same actual valid contact, not only Hider initiated |
| FST-05 | near but not contact, high Hitbox lvl5 | no ranged/radius tag |
| FST-06 | wall/floor separates; cosmetic fist reaches visually | no contact tag through obstacle |
| FST-07 | Wallbreaker fast movement plausible swept contact | valid instant tag, no teleport or tunneling abuse |
| FST-08 | other weapon equipped or in Hide/Lobby/Spectate | no passive tags |
| FST-09 | repeated contact/multiple targets/deadline | dedup, before deadline only, one round outcome |
| FST-10 | role/character swap/cleanup | punch loop stops, no residual motion/effect |
| ANI-01 | actual approved Scythe/Fist animations | correct rig/tracks play, original assets verify |
| ANI-02 | continuous Flame charge/fire/recharge visual states | correct timing, loop only active, original model/VFX |
| ANI-03 | move/rotate/boost/respawn/spectate | blend/stop/reapply generation-safe, no duplicate tracks |
| ANI-04 | Beast looks at Hider affected by fire/Fist/dash outside scan | no ordinary Hider effect, silhouette or marker, generic feedback only |
| ANI-05 | missing animation or VFX asset approval | graceful safe state, explicit blocker, no fake production ID |

## 7. Flamethrower and destruction
| Case | Setup/action | Expected |
|---|---|---|
| FLM-01 | purchase35 and select exclusively | confirmed owned/equipped, no other weapon primary |
| FLM-02 | begin charge, observe first2.99s | no tag/flame emission/destruction, charging progress |
| FLM-03 | hold through exactly3s | accepted transition firing, bar drains from full |
| FLM-04 | release/cancel before charge complete | return Ready, no banked charge, no tag |
| FLM-05 | duplicate Begin/stale sequence/hold spoof | no faster or multiple charge loops |
| FLM-06 | full firing duration (proposed3s) | energy timestamp drains, exact empty stops |
| FLM-07 | release early during emission | stop immediately, begin same5s recharge per policy |
| FLM-08 | attempt fire during recharge at4.99s | denied, zero emission/tag |
| FLM-09 | at5s recharge complete | full Ready; new release/repress +3s charge required |
| FLM-10 | hold continuously across depletion/recharge | no unintended auto burst, clear release/repress state |
| FLM-11 | valid Hider in range continuous proposed exposure | one valid non-graphic tag via same ledger |
| FLM-12 | Hider dodges before exposure / out of range | no tag or lingering burn timer |
| FLM-13 | wall/door/floor blocks Hider, Hitbox5 | no tag through intact blocker |
| FLM-14 | several targets in cone, eligible current exposure | each valid distinct tag once, no whole-room/mid-deadline |
| FLM-15 | malformed aim, wrong weapon/role, active Wallbreaker | server reject, no client energy/destruction |
| FLM-16 | role/deadline/reset/lag/lost input | cancel charge/emission, no old delayed tag, next appropriate round full |
| FLM-17 | mobile/controller bottom meter and release | responsive actual control, correct state/time, no overlap joystick |
| FLM-18 | bot Beast authorized Practice Flame preset | same charge/recharge and limited perception, no bypass |
| DST-01 | flame actually hits authored eligible interior wall continuous exposure | marks group once, real collision/visual removed |
| DST-02 | short transient contact below exposure | no premature destruction |
| DST-03 | protected floor/outer/lobby/admin/stairs/staging | never broken, no outside exploit |
| DST-04 | distant wall/behind intact protected blocker/different floor | no off-path destruction |
| DST-05 | group cap6 per firing segment | bounded destruction, no additional breaks, clear state |
| DST-06 | flame after valid opening | later tick can reach actual clear path, not instant full map chain |
| DST-07 | concurrent/stale Wallbreaker and Flame events | atomic one group state, old map ignored |
| DST-08 | Beast outline and Hider world after destruction | synced collision/visual/vision, no ghost wall or invisible collision |
| DST-09 | Gun/Dash/Fist after break; Scythe room boundary | current blockers respected, stable canonical room ID |
| DST-10 | original fracture/dissolve VFX | noncolliding pooled debris, no damage/hidden position leak |
| DST-11 | Bot nav path after destruction | bounded recompute, no stuck or protected traversal |
| DST-12 | max break in three map sizes, repeated rounds | fresh original template untouched, floor/escape routes viable |

## 8. Admin and UI
| Case | Setup/action | Expected |
|---|---|---|
| ADM-01 | lobby waiting area actual authored annex | clearly labeled navigable room/barrier/pedestal/exit |
| ADM-02 | legitimate touch/approach actual barrier | native code dialog, not fake label |
| ADM-03 | verified creator wrong code | denied, no passage |
| ADM-04 | verified creator correct literal admin | private trusted permit, own passage success |
| ADM-05 | ordinary public user exact correct code | denied auth, remains blocked, no access/max |
| ADM-06 | spoof token, other sender, expired/remote location | deny; no passage or profile write |
| ADM-07 | authorized player crosses, others follow | per-user passage only, barrier solid for others |
| ADM-08 | actual click central Max Everything | trusted preview all items and stats5, exclusive slots retained |
| ADM-09 | unauthorized physically inside / sends max remote | deny, safe return, no durable grant |
| ADM-10 | inspect profile/paid ownership after max | unchanged, preview distinct, Practice |
| ADM-11 | enter/leave, /dev toggle off/reconnect | real levels/ownership restored; permit resets |
| ADM-12 | active phase/admin outside lobby/last round token | denied/deferred, no active round mutation |
| ADM-13 | Flame/Wallbreaker near protected admin geometry | cannot affect room/barrier/button |
| ADM-14 | release inspect configs and UI logs | trusted allowlist, no arbitrary public unlock, no raw code logging/account credential prompt |
| UI-01 | actual Stats top button click | three 0–5 rows, trophy/lifetime balance clear |
| UI-02 | click Upgrade, pending/max/insufficient | actual validated spend feedback, no duplicate activation |
| UI-03 | Hide/Show, modal close, recover | compact top, restore always visible, no trapped controls |
| UI-04 | real Shop cards and Buy/Equip Fire/Flame/Ice/Electric | proper own price/odds/status, no auto-prompt |
| UI-05 | mobile portrait/landscape/tablet | top safe area, bottom meter/large thumb actions, no joystick/jump overlap |
| UI-06 | gamepad navigate all controls and admin dialog | actual focus and cancel, correct permission |
| UI-07 | Fist/Scythe/Gun/Flame role HUD switch | correct only relevant actions and meter, no old Slash/Shoot for Fist |
| UI-08 | wheel + rare reward, hidden UI/reduced motion | fixed server outcome, same skip result, no duplicate |
| UI-09 | actual Spectate and eligible target cycling incl bots | V3 valid restricted Beast vs Hider POV, restore |
| UI-10 | Add Bot cap/Practice banner and admin preview label | real click, correct counts/no saved rewards |
| UI-11 | long labels and loading/error states | readable, no clipping/overlap, noncolor-only |
| UI-12 | repeat rounds/avatar changes | no stale meter, overlay, focus, dialog, animation or trigger |

## 9. Balance, V3 regression and release
| Case | Setup/action | Expected |
|---|---|---|
| BAL-01 | all three map sizes, stat0 vs5 | measure actual path/visibility/tag rates, mild useful scaling no unfair reach |
| BAL-02 | Gun vs dash vs Fist vs Flame in real rounds | meaningful distinct counterplay, hard numbers preserved |
| BAL-03 | Flame max exposure/destruction with other loadouts | charge/recharge and caps prevent endless fire/map erase |
| BAL-04 | highest allowed upgraded Beast speed/ability combos | no stacked/exploit teleport, floor/route safe |
| BAL-05 | cosmetic paid/earned and default same loadout | identical stats and hitboxes |
| BAL-06 | measured Hider survival and Beast tags across 3/4/5 | document actual balance tuning of non-fixed values; no invented data |
| REG-01 | real 3-human Standard, then4, then5 | correct maps one Beast and 180s Hunt |
| REG-02 | V3 black/white view direct Hider LOS | no ordinary Hider or FX, only authorized scan |
| REG-03 | scan exactly20s cooldown, live timed outline across floors | preserved, no wall tag, clear expiry |
| REG-04 | default B Circle 1.25× near and own Hider audio | correct upgraded base and no target info leak |
| REG-05 | Freeze Circle at5, 2s entry and no indefinite refreeze | same V3 behavior, modifier cleanup |
| REG-06 | Wallbreaker at7, 2× and actual breakables | same protected/shared map registry, no duplicate destruction |
| REG-07 | solo/multihuman bots up to5, actual roles and limited AI | Practice no saved rewards, actual AI with new weapon gates |
| REG-08 | bot/Hider/Beast elimination, leave/reset, late join | valid ledger/forfeit/abort and spectator |
| REG-09 | actual V3 soundtrack/proximity/final countdown | original authorized audio, no stacking or protected soundtrack |
| REG-10 | actual avatars and room sweep, map floor/room boundaries | V3 preserved, no new collision failure |
| REG-11 | malformed/spam/stale remotes incl upgrade/admin/flame | bounded deny, no leakage/data privilege |
| REG-12 | several repeated matches with all weapons and admin off | no task/animation/collision/energy/UI/map memory growth |
| REG-13 | lower-end/mobile profile actual performance | record frame/server time/instance count, capped queries/VFX |
| REG-14 | exact deadline for final contact/charge/dash/destruction | no late actions/wins; correct outcome |
| REG-15 | profile migration rollback/backward readers | no old version resetting new fields or paid/earned ownership |
| REL-01 | actual repo/branch/remote/user changes/secret review | correct target, no unrelated loss or secrets |
| REL-02 | actual build/static/unit results | valid source/project, actual evidence |
| REL-03 | actual Studio3/4/5 + mobile/bot/game mechanics tests | critical functional tests pass or publish blocked |
| REL-04 | actual original assets, Ice/Electric IDs/base price/permissions | configured verified actual experience, no fake IDs |
| REL-05 | data migration and reward/spend idempotence gate | durable tests safe, no destructive production operation |
| REL-06 | final editable build artifact/version and SHA | verified complete world + actual committed source match |
| REL-07 | stage review and actual meaningful commit | verified SHA, no unrelated files/secrets |
| REL-08 | approved branch push/PR/CI | remote SHA verified, no force or branch bypass |
| REL-09 | actual published correct existing Roblox place/version | official receipt/verification, no wrong/new experience |
| REL-10 | live smoke and rollback report | actual result/blocked precise, known limitations, no fake success |

## 10. Fixtures and runtime test sequence
1. Collect baseline actual V3 bugs/issues and output; reproduce before changing using independent clients when available. Log priority, steps, expected vs observed, actor/maps/settings. Fix and rerun exact repro plus regression. Do not claim "all bugs" beyond tested cases.
2. Deterministic pure clock/RNG tests: 15 upgrades/cost75, stat effects, atomic spends, two award distributions, wheel cadence, exact 1/3/2/3/5-second boundaries, state transitions, duplicate receipts and phase gating. Inject fake clock/store/RNG only in test harness, not production remotes. 
3. Engine fixture in private Studio: adjacent rooms with intact/protected wall, marked interior group and prop, doorway, same XZ upper floor, standard rig human and NPC. Test actual Gun/Dash/Fist/Flame contact/occlusion, destroy visual/collision, outline refresh/path invalidation, canonical room sweep. Mark admin lobby protected. 
4. Actual Studio 3-,4-,5-human rounds separately incl full180s timer, all map sizes, independent client hidden visuals, speed/stat0 vs5, real menu upgrades and controls, rarity deterministic isolated seed and wheel cadence. Run bot-inclusive Practice (including Beast bot) and actual /dev/admin owner & ordinary player tests. 
5. Profile fake adapter plus isolated authorized real test path: migration actual legacy fixture, concurrent spends/awards, uncertain commit/replay, earned skin fallback, rejoin. No production reset, don't spend actual Robux to test. Actual official game-pass configuration and legitimate supported ownership/prompt cancel verification, approved original assets and file IDs.
6. Actual device emulator desktop/mobile/controller/portrait/landscape; click native Admin password/central button, Stats purchase, Shop, Spectate, Add Bot, Hide/Show, gun hold, Dash and Flame hold/release, bottom bar. Record real observed timestamps/outputs, correct role state. Stress repeated rounds, measure performance and original audio/animation cleanup. 
7. Release gates: fix P0/P1, verify exact build/target, commit/push authorized then supported Roblox publish if ready. If actual Studio/ownership/deploy not available, finish verified code checks and report blocked specific tests and owner action. Do not label release ready merely because tests specified or unit passes.
