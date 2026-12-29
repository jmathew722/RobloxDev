# 07 — V3 verification matrix, fixtures, performance and regression

## 1. Verification policy
Do not mark an item PASS because code compiles, a UI label exists, a fake pass ID is in config, or a mock test passes without necessary engine validation. Record actual static, unit, engine integration, multiplayer, persistence, marketplace target/configuration, published-version and Git evidence separately. Test real Roblox physics/camera/avatar/spatial query/audio in Studio when possible. User asks for full implementation and release, not just mockups. P0/P1 failures must be repaired or honestly marked BLOCKED; don't publish a known broken live update. Keep `docs/V3_TEST_RESULTS.md` and status tracker with commands/procedure, actual result, expected, artifact/build SHA, client count/device, status PASS / FAIL / BLOCKED / NOT RUN, evidence. Tests below are requirements, not results; no tests were executed by the spec author.

### Traceability
| Req | User request | Modules / test groups |
|---|---|---|
| R01 | Smaller top UI; hide and recover | TopDock/HUD/Input, UI-01..08 |
| R02 | Real clickable Spectate | Spectator/Camera/Vision, SP-01..08 |
| R03 | Default B Circle notification and 1.25× speed | Circle/Proximity/Movement, CIR-01..08 |
| R04 | 5-win Freeze Circle and 2s per entry | Circle/Movement/Profile, FRZ-01..09 |
| R05 | Uniform classic blocky Hider rig, Beast outfit | Avatar/Spawn/Loadout, AV-01..09 |
| R06 | Fire 10 credits, Ice 10 Robux | Shop/Profile/Marketplace, SHOP-01..13 |
| R07 | Add one bot up to five total | Bot/Actor/Round/UI, BOT-01..15 |
| R08 | Owner /dev all item preview | Dev/Entitlement/Practice, DEV-01..07 |
| R09 | Every third round free wheel, 1–5 odds and award | Round/Wheel/Progression, WHL-01..12 |
| R10 | Fist 10 wins, passive contact | ContactWeapon/Loadout/Hitbox, FST-01..10 |
| R11 | Wallbreaker 7 wins, 2× speed and destructible obstacles | ActiveAbility/Movement/Map/Vision, WB-01..14 |
| R12 | Data safe progression, preserve V2 | Profile/Round/Network, PROG-01..12 and REG-01..14 |
| R13 | Commit/push/publish actual authorized game | Release/Git/Studio, REL-01..08 |

## 2. UI and spectator
| Case | Setup / action | Expected |
|---|---|---|
| UI-01 | Desktop 16:9 active match, compare V2 | noticeably smaller top status dock, unobstructed game view, no redundant panels |
| UI-02 | Click Hide UI | nonessential dock/panels collapse; clearly reachable Show UI toggle and critical timer/action/danger remain |
| UI-03 | Click Show UI, repeat 10×, open shop then hide | restores correct controls; no modal focus trap, duplicate button or stale state |
| UI-04 | Phone portrait/landscape/tablet emulator | compact top status safe area, adequate touch targets; Shoot/Slash accessible, no joystick/jump overlap |
| UI-05 | Gamepad navigate toggle, shop, spectate, weapon actions | focus and input correct, hide/restore possible |
| UI-06 | Fist selected | no shoot/slash button; passive label, scan and equipped Wallbreaker available |
| UI-07 | Freeze/Boost/Wallbreaker + cooldowns simultaneously | concise correct time/alerts, non-color-only, no overlapping labels |
| UI-08 | Change role, respawn, results/wheel with hide preference | Show UI always available, correct role actions, no stale HUD |
| SP-01 | Lobby/nonparticipant while Hunt exists click Spectate | real native activation, validated server target, camera follows |
| SP-02 | No active round | disabled clear reason, no detached camera |
| SP-03 | Eliminated Hider spectates, next/prev | cycle active Hider/Beast, names/roles, valid controls |
| SP-04 | Active Beast/Hider tries button/remote | no access; server denies |
| SP-05 | Switch to bot Hider/Beast | current NPC model subject, appropriate POV |
| SP-06 | Beast spectator outside scan then scan/expiry | black/white only, no ordinary Hider visual, same timed reveal |
| SP-07 | Target leaves/eliminated or destroyed bot | reselect valid target/exit safely, no outdated generation |
| SP-08 | Exit, round end, next role, rapid switch | camera/visibility/input/audio restored, no attack as spectator |

## 3. Circle and movement
| Case | Setup / action | Expected |
|---|---|---|
| CIR-01 | Default selected, no Hider in radius | base Beast speed, ring visible, no near alert |
| CIR-02 | Hider crosses exact R from outside | generic notification, 1.25× base speed, own danger audio |
| CIR-03 | Two/four Hiders inside | 1.25× only, no compounded speed or identity/count leak |
| CIR-04 | One leaves, last leaves R+margin | maintain boost until last eligible exit then base (or current Wallbreaker) |
| CIR-05 | Hover at boundary | hysteresis suppresses flicker, no repeated cue |
| CIR-06 | Same floor wall vs same XZ upper floor | wall near generic per rule, different floor ignored; no Fist/shoot through wall |
| CIR-07 | Occupant tagged/forfeits/reset and round end | clear occupancy/modifier promptly, no permanent speed |
| CIR-08 | Activate Wallbreaker while boosted, then expires | exactly 2× base not 2.5×; restore current 1.25 or base |
| FRZ-01 | Lifetime wins 4 vs 5 | locked/available on server, free, exclusive circle class |
| FRZ-02 | Hider enters selected Freeze circle | freezes exactly 2s server expiry, HUD/cue, no boost for Beast |
| FRZ-03 | Attempt move/jump client and NPC during freeze | actual movement suppressed; camera/look still usable, thaw correct |
| FRZ-04 | Hider stays inside after thaw | no repeated freeze/extension |
| FRZ-05 | Exit/reenter during immunity then after valid exit | no freeze during proposed 6s immunity; new eligible entry after immunity freezes 2s |
| FRZ-06 | Two Hiders enter separately/simultaneously | independent tokens/expiry, no hidden target position info |
| FRZ-07 | Hider tagged or resets mid-freeze | clear movement lock/visual/timer; no stuck next avatar |
| FRZ-08 | Round ends mid-freeze, stale expiry fires next match | token ignored, movement restored, no cross-round effect |
| FRZ-09 | Beast views frozen Hider outside scan | absolutely no ordinary frozen silhouette/ice FX/name reveal |

## 4. Fist
| Case | Setup / action | Expected |
|---|---|---|
| FST-01 | wins 9 vs 10, select Fist | server denies below threshold, free unlock at 10 |
| FST-02 | lock Fist | exactly Fist, no Gun/Scythe actions, no attack button |
| FST-03 | Hider walks into Beast actual canonical body contact | valid instant tag once, generic feedback |
| FST-04 | Beast runs into Hider | same physical contact tag |
| FST-05 | Hider near but not touching (ring/expanded Gun hull only) | no tag |
| FST-06 | Thin wall/closed door/upper floor between actors | no through-wall contact false positive |
| FST-07 | Fast movement at Wallbreaker 2×; plausible swept contact | legitimate tag not missed/tunneled, no teleport-based tag |
| FST-08 | Two simultaneous valid contacts and repeated Touched hints | atomic distinct tag(s), duplicate ignored, one result |
| FST-09 | Gun/Scythe selected, role Hider, hide/lobby/spectator | contact never tags |
| FST-10 | exact deadline/model reset/invalid actor/map | reject; no stale tag or post-deadline win |

## 5. Wallbreaker
| Case | Setup / action | Expected |
|---|---|---|
| WB-01 | wins 6 vs 7, select | locked vs free; independent extra ability, scan stays |
| WB-02 | valid press after first delay | server accepted, 2× base speed and active duration, cooldown timestamp |
| WB-03 | early/cooldown/repeat/unauthorized client | denied, no extra speed/destruction |
| WB-04 | boosted circle and Wallbreaker overlap | exact effective speed 2× base, then correct near/base on expiry |
| WB-05 | move toward marked interior wall segment | real authored collision/visibility removed at valid contact, passage walkable |
| WB-06 | run through eligible doors/props | only actual path-near allowed groups break, no distant/global deletion |
| WB-07 | hit unbreakable outer/floor/stair/structural/lobby/staging | no traversal/destruction of protected geometry, no outside exploit |
| WB-08 | stacked floors or protected blocker before target | no different-floor or beyond-blocker group deletion |
| WB-09 | force maximum cap per activation | bounded destruction, no further break beyond cap, clear feedback |
| WB-10 | expire midrun, try next intact wall | speed returns, no breaking after expiry, old destroyed obstacles remain absent that round |
| WB-11 | compare Beast outline/Hider visual and raycasts | destroyed group's outline/collision removed consistently, pre-break blockers stop gun/melee, post-break open passage normal |
| WB-12 | room membership and Scythe sweep after partition break | original canonical room volumes stable, no full map sweep, correct floors |
| WB-13 | bot path through newly valid opening | bounded path invalidation/recompute, no stale collision |
| WB-14 | abort/reset/new round, stale destroy event | original template untouched, fresh map geometry, modifiers cleared, no old-instance deletion |

## 6. Standard avatars and cosmetic fairness
| Case | Setup / action | Expected |
|---|---|---|
| AV-01 | Three humans with different personal avatars enter | same blocky yellow/blue/green Hider rig, no personal UGC |
| AV-02 | Bot Hider next to human | same body dimensions/style, bot label only in authorized UI |
| AV-03 | selected Beast Default | distinct original outfit, correct rig animation, no body advantage |
| AV-04 | select owned Fire and then Ice | cosmetic variants look different; same collider/base/circle/ability |
| AV-05 | role swaps Beast→Hider | standard noob, no previous outfit/VFX/tool |
| AV-06 | Hider character respawn/descendants and lobby reset | consistent avatar, correct actor generation/no unexpected appearance leak |
| AV-07 | Beast view direct Hider LOS outside scan | no shape, clothes, face, accessory, shadows, particles, name, outline |
| AV-08 | scan while Hider moving, bot and human | correct standardized outlined model for all active only, expiry hides |
| AV-09 | compare Gun forgiving, Scythe and Fist contact with all skins | collision/hit rules same, decorative accessories ignored |

## 7. Shop and ownership
| Case | Setup / action | Expected |
|---|---|---|
| SHOP-01 | profile lifetime10 credits9 Buy Fire | insufficient credits, no debit/ownership |
| SHOP-02 | credits10 buy explicitly | one atomic debit 10, durable Fire owned, lifetime unchanged |
| SHOP-03 | credits12 buy | credits2, correct owned; Fist thresholds still lifetime |
| SHOP-04 | duplicate click/concurrent sessions/timeout after commit | at most one successful debit, retry sees owned |
| SHOP-05 | unknown item, client price zero, wrong phase/other user | reject, no arbitrary debit/grant |
| SHOP-06 | rejoin after Fire purchase | ownership persists, choose Fire, no second purchase |
| SHOP-07 | Ice game pass actual experience ID and base price | verified actual correct product, 10 Robux configured, actual displayed price accurate |
| SHOP-08 | nonowner clicks Ice Buy, cancels official prompt | no auto purchase, no entitlement |
| SHOP-09 | authorized actual owner or supported test ownership flow | trusted official ownership grants Equip; no credit spend |
| SHOP-10 | spoof purchase-finished and client booleans or wrong pass | no entitlement without verified server ownership |
| SHOP-11 | ownership API fails/propagation | pending/unavailable conservatively, fallback skin, recheck; never fake ownership |
| SHOP-12 | pass missing/wrong universe/price mismatch | no prompt/broken monetization; release blocker and exact owner setup |
| SHOP-13 | preview Fire/Ice via /dev | no spend, no platform owner flag, only temporary Practice |

## 8. Bots
| Case | Setup / action | Expected |
|---|---|---|
| BOT-01 | 1 human, Add Bot click once | count2, actual queue +1, no start until 3 |
| BOT-02 | second click | total3, Compact practice intermission can start |
| BOT-03 | 1+4 filled | exactly5, LargerMedium, button disabled, no sixth |
| BOT-04 | 2+2 / 2+3 / 3+2 / 4+1 | total correctly, matching variant, one Beast |
| BOT-05 | concurrent Add spam at 4 | at most one added to cap, no duplicate keys |
| BOT-06 | human joins before lock with full queue | trim bots human priority, cap unchanged |
| BOT-07 | active round late real join | spectator, locked roster/maps unchanged |
| BOT-08 | Remove Bot queue below3 before lock | cancel intermission safely; no active removal |
| BOT-09 | practice Human Beast vs bot Hiders | bots seek cover/reposition/flee, valid attacks, timeout/win |
| BOT-10 | practice bot Beast vs human Hider | patrol, legitimate scan and limited perception/attack, no omniscient tracking |
| BOT-11 | NPC freeze, Fist, Scythe room and scan | same rules and rig, no fake Player assumption |
| BOT-12 | bots navigate doors/stairs/destructed openings | bounded paths, handle blocked/stuck, no teleport outside |
| BOT-13 | bot fails spawn/death not valid tag / Beast fails | abort/forfeit/no contest appropriate, no phantom confirmed tag |
| BOT-14 | last real player leaves | abort, NPC tasks/models removed, no endless bot-only matches |
| BOT-15 | practice result then all-human qualifying | no durable practice credits/wins, separate wheel cadence, no bot profile writes |

## 9. Developer access
| Case | Setup / action | Expected |
|---|---|---|
| DEV-01 | verified creator /dev in lobby | actual server authorized toggle; all item previews accessible |
| DEV-02 | ordinary player types /dev or spoofs remote/attributes | server denies, no grants |
| DEV-03 | owner attempts in active locked round | denied/deferred, no mode/gear mutation |
| DEV-04 | preview Fist/Freeze/Wallbreaker/Fire/Ice | exclusive slots still, Practice only, no ownership/credits |
| DEV-05 | practice win with dev override | no persistent award, no qualifying counter |
| DEV-06 | /dev off/reconnect | actual real unlocked choices restored, no retained privilege |
| DEV-07 | production build inspect/test | no arbitrary admin/backdoor, broad debug toggles, fake UserIds, forced wheel remote or secret config leak |

## 10. Wheel / progression
| Case | Setup / action | Expected |
|---|---|---|
| WHL-01 | enumerate RNG integers 1..100 pure mapping | exact counts 60/25/9/5/1; boundary 60/61/85/86/94/95/99/100 correct |
| WHL-02 | qualifying completions 1,2,3,4,5,6 | only 3 and 6 wheel, others 1 |
| WHL-03 | after completion2, abort/no contest | no count advance/draw, next valid completion3 wheel |
| WHL-04 | practice/dev games between qualifying | separate counter/preview, no qualifying advance |
| WHL-05 | wheel returns 5, multiple surviving Hiders | each eligible +5 lifetime and +5 credits; losing Beast 0 |
| WHL-06 | wheel returns 4 with all confirmed tags | Beast +4 only, no per-tag multiple |
| WHL-07 | eliminated/forfeited/spectator/Bot/aborted | zero durable credit, no ineligible reward |
| WHL-08 | duplicate finalization, retry, reconnect | same immutable multiplier/receipt; draw/counter only once |
| WHL-09 | client animation replay/skip/alter wheel request | same exact server result, no extra award |
| WHL-10 | reduced motion / hidden UI / narrow phone | clear actual winning segment/result/odds, restore preference |
| WHL-11 | verify free mechanic | no purchase/reroll/odds boost/Robux, accurate probabilities exposed |
| WHL-12 | 2→7 wins via +5 | Scythe, Freeze, Wallbreaker unlocked once, no Fist until10 |
| PROG-01 | V2 profile wins 8 preferred Scythe | migrate once lifetime8 credits8, valid preference/receipts preserved |
| PROG-02 | V3 Fire bought, credits0, lifetime10 reload | no credit reinitialization, Fire and Fist remain |
| PROG-03 | profile load timeout with existing wins | unavailable, no zero overwrite, no qualifying if unknown |
| PROG-04 | concurrent profile award and Fire purchase/preference | merged fields, no lost wins, no negative credits |
| PROG-05 | uncertain committed award then retry same receipt | amount credited once both fields |
| PROG-06 | V2 duplicate old receipt after migration | not re-awarded |
| PROG-07 | threshold check 0/2/3/4/5/6/7/9/10 | exactly expected free unlocks |
| PROG-08 | selection/spoof/wrong slot/current round | server validates, one per slot, lock stable |
| PROG-09 | selected Ice transient ownership failure | conservative fallback, not erase valid earned wins/preference |
| PROG-10 | human disconnect after immutable eligible outcome before save | same receipt queued/retry best-effort, honest pending status |
| PROG-11 | bot and developer-only actor test | no real profiles written |
| PROG-12 | backward/rollback schema compatibility | no old code resets V3 data; documented safe roll-forward/backout |

## 11. V2 regression and production release
| Case | Setup / action | Expected |
|---|---|---|
| REG-01 | real 3-human qualifying match | Compact, one Beast +2, 180-second Hunt |
| REG-02 | 4-human match | Medium, one+3 |
| REG-03 | 5-human match | LargerMedium, one+4 |
| REG-04 | scan 20s cooldown, moving outline through walls 3s, exact expiry | retained, no normal Hider visuals |
| REG-05 | rapid Gun accessible hold/release, forgiving hitbox | valid near-edge, no wall tag, no abuse |
| REG-06 | Scythe melee and room sweep | correct arc/LOS and exact room, no other-floor tag |
| REG-07 | V2 same-floor proximity/audio and dramatic final countdown | correct own danger, no spam/position leak, authorized tracks |
| REG-08 | late join/reset/leave/deadline | same V2 rules, correct abort/forfeit/eligibility |
| REG-09 | several consecutive matches incl. Practice and new map destruction | no growing NPC/map/VFX/task count, no stale UI/ownership/speed |
| REG-10 | malformed or spam remotes, stale round IDs | reject cheaply, no data leakage or state mutation |
| REG-11 | low-end/mobile profile actual game | compact HUD and rendering smooth enough; measured FPS/frame time/network/path/memory, no runaway scans |
| REG-12 | role swap and spectator audio/camera/vision | proper restoration, no hidden info leak |
| REG-13 | full qualifying win all tags / survivors under wheel | correct amounts/idempotence, no duplicated rewards |
| REG-14 | actual fresh build/sync/editable Studio place | correct mapping/content, no bootstrap/require/runtime errors |
| REL-01 | actual git baseline/status/remote/branch audit | correct repo target, unrelated changes preserved, no secrets |
| REL-02 | static/build/unit + Studio 3/4/5 and bot/device matrix | evidence recorded; P0/P1 gates pass or no live publish |
| REL-03 | actual data/asset/pass verification | migration safe, approved audio/assets, exact intended Ice pass target/base price |
| REL-04 | build artifact from verified final source | editable valid place/build, checksum or artifact identity and commit correspondence |
| REL-05 | stage related implementation files and commit | actual commit SHA/status/diff verified, no unrelated files/secret |
| REL-06 | push authorized branch/remote | actual remote branch/commit confirmation, no force/bypass |
| REL-07 | publish supported authorized verified existing target | actual correct universe/place/version evidence, no new/wrong experience |
| REL-08 | live smoke, report and rollback readiness | verified live version/functionality without buying items, honest blockers and recovery steps |

## 12. Suggested fixture suite
- Pure injected clock/RNG: movement priority, radius edge/hysteresis, freeze timer/immunity, wheel mapping/counters, award receipt, thresholds.
- Two-room + doorway + protected outer wall + upstairs fixture with marked breakable interior/prop, ordinary solid wall and canonical room volumes. Standard rig both human/NPC. Actual Roblox spatial queries/contact, V2 Gun blockers, Fist hull, Wallbreaker sweep, room membership before/after, scan outline proxy updates. Validate wall collision actually removed and source template untouched; no through-floor break.
- Fake atomic profile adapter reproduces V2 and V3 schemas, transform rerun, unavailable read, uncertain commit after write, concurrent preference/award/fire purchase, no negative credits, ownership retry. Real isolated authorized DataStore test as appropriate; no destructive production tests.
- Marketplace adapter fake Owned/NotOwned/Unavailable/cancel/wrong ID then authorized creator configuration and actual supported platform owner/prompt test (no required purchase). Verify pass actual sale config/price and live UI; don't substitute fake pass for production.
- Bot test server: verify movement/path states, brain only allowed perception, NPC hit/scan/freeze, map changed path, no active bot after cleanup. At least one full practice match with human Beast and one with AI Beast, not just spawned dummy.
- UI independent clients + device emulator, verify actual native click event Spectate/Hide/Add/Buy and recovery. Capture observed output/video/log if tool permits. 
- Preserve existing installed test runner. Use exact tool commands discovered from repo (Rojo build, Luau/type/lint/test frameworks if installed) and record. No inventing output or installing unsupported tool just to claim validation.

## 13. Manual Studio / release gate sequence
1. Open verified editable project via actual existing development workflow; check Output and settings cap5, input/platform support, supported avatar style, correct map templates, secure profile adapter.
2. Run local server with3,4,5 real clients independently (separate clients for vision/permissions) plus scenarios with1–4 humans and queued bots. At least one real full 180s Hunt. Run active role both ways, actual Spectate button, compact UI toggle and top layout, no reveal outside scan.
3. Test real powers: default 1.25 while near and loss, freeze actual movement 2s with repeat guard, Fist true contact not near sphere, Wallbreaker 2× plus actual collision destruction and outline sync then reset next match. All maps and protected geometry. 
4. Configure isolated profile test fixtures 0→3→5→7→10, Fire purchase, wheel cadence and exact odds via fake deterministic unit; run multi human win, retry receipts. Test actual profile migration in private environment with copied/isolated data only.
5. Verify original skin art and rig; confirm game pass in verified experience base price10, no own purchase required; test legitimate owner or supported test prompt cancel, denied spoof. Check platform state and requested shop. 
6. Run authorized /dev on/off and ordinary user command denial. Practice zero durable awards. Test bots actual movement and no protagonist omniscience.
7. Regression audio, scan, gun, scythe, room/floor, avatar camera, performance. Repeat round to ensure no task leak. 
8. Only after release-critical checks pass use release workflow. If Studio/API/dashboard not available, code/build/static tests can finish and commit/push authorized changes; **do not publish** until critical live evidence and paid config verified. Report precise owner action required, not a fake pass.
