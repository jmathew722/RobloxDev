# 07 — Verification, acceptance matrix and release handoff

## 1. Verification discipline
A requirement is not PASS merely because there is a file with that name, a TODO, a mocked test, a build, or a plausible screenshot. Verify actual integration at the strongest level available. Distinguish:
- **Static:** actual Luau parsing/typecheck/lint, project mapping/build, dependency checks.
- **Deterministic unit:** pure state rules, geometry/math, cooldown, outcome, receipt dedup with injected fake clock/store.
- **Integration (Studio):** actual engine geometry, remotes, characters, camera/UI/audio, map collision and state.
- **Multiplayer (Studio server + clients):** independent local clients for role-specific camera, replication, permissions, 3/4/5-player matching, real client inputs and repeated rounds.
- **Private authorized persistence test:** actual DataStore in appropriate test environment; no production player data or unauthorized publication.
- **Content import/permission:** actual audio/asset ID approved for this experience, plays in Studio; do not mark new tracks PASS before real asset availability and playback.

If Studio executable/control is unavailable to Claude Code, complete source, build and offline tests; mark specific Studio tests BLOCKED/NOT RUN and provide exact steps in `docs/V2_TEST_RESULTS.md`. Do not fake runtime evidence, asset IDs, screenshots, timings, or pass counts. Fix failures that are reproducible. Record actual device/emulator, build version, server roster, test command or manual procedure, expected and observed result, evidence/log reference, status and owner.

## 2. Requirement traceability
| ID | Creator request | Core implementation owner | Tests |
|---|---|---|---|
| R01 | 3-minute game | RoundService, RoundRules, RoundController | ROUND-01..08 |
| R02 | 3/4/5 players map sizing | RoundService, MapService, RoomService, MapValidator | ROUND-01..05, MAP-01..09 |
| R03 | Invisible Hiders to Hunter; keep Hunter visuals | VisionController, HiderVisibilityController, VisionProxyRegistry | VIS-01..08 |
| R04 | 20s detection outlines/location | DetectionService, ScanController | SCAN-01..08 |
| R05 | Circle, Hunter notified, Hiders see circle and hear near music | ProximityService, ProximityController, AudioController | PROX-01..09, AUD-03..06 |
| R06 | Accessible Shoot button/rapid fire | InputController, WeaponController, WeaponService | GUN-01..12, UI-01..05 |
| R07 | Easier hitboxes | HitboxService, WeaponService | GUN-04..10 |
| R08 | Free Scythe 3 wins; two attacks; choose gun OR scythe | LoadoutService, ProgressionService, WeaponService, RoomService, loadout UI | SCY-01..12, WIN-01..08 |
| R09 | Surviving Hider +1, Hunter all tags +1 | RoundRules, RoundService, ProgressionService, ProfileService | WIN-01..12 |
| R10 | Spectator of Hunter/Hider when not active | SpectatorService, SpectatorController, CameraController, VisionController | SPEC-01..09 |
| R11 | Cleaner Hider dark mode, keep Hunter view | Theme, current lighting/client renderer | UI-06..08, VIS-01..08 |
| R12 | More soundtrack, dramatic proximity and final countdown | AudioController, SoundCatalog, approved assets | AUD-01..10 |
| R13 | Preserve working V1 and repeatable lifecycle | Every service/controller | REG-01..10 |

## 3. Detailed acceptance cases
Status field in implementation report: PASS / FAIL / BLOCKED / NOT RUN. Each case may be split into automated and runtime subcases.

### Round lifecycle / deadline
| Case | Setup / action | Expected |
|---|---|---|
| ROUND-01 | Server 1 then 2 ready clients | Waiting, no Hunt, no attacks |
| ROUND-02 | Exactly 3 ready; intermission expires | One Hunter, two Hiders; Compact; locked size 3 |
| ROUND-03 | Fourth ready joins before existing intermission expires | No reset merely for joining; roster size 4 → Medium |
| ROUND-04 | Fifth ready joins before lock | One Hunter, four Hiders; LargerMedium |
| ROUND-05 | Ready falls below 3 before lock; or loss during Prepare/Hide | Cancel safely, no award; return lobby |
| ROUND-06 | Start Hunt and observe real time | Server deadline exactly +180s; clients display 03:00→00:00, no cumulative drift |
| ROUND-07 | Try attack/scan in Hide; then Hunt; at 179.99s vs exactly 180.00s | Early denied; legitimate predeadline allowed; exact/late denied, resolve timer |
| ROUND-08 | Late join/return during Hunt, Hunter death/disconnect, Hider reset | Late join spectator/no map resize; Hunter abort; Hider forfeit; no replacement |
| ROUND-09 | Repeated rounds with 3 then 4 then 5 clients | map/roster/UI count recomputed only next lock; no old instances |
| ROUND-10 | Force map invalid/spawn fail in Studio test | abort cleanly before release; no wins/role leaks |

### Maps and room boundaries
| Case | Setup / action | Expected |
|---|---|---|
| MAP-01 | Validate all 3 layout manifests | unique rooms/floors, connected graph, sufficient spawns, correct map selection |
| MAP-02 | Compare active footprints/rooms to actual V1 | V2 significantly smaller; Compact < Medium < LargerMedium; no V1 unused wings active |
| MAP-03 | Walk every required room and connector | no blocked doorway, intersecting wall, trap spawn, accidental outside map |
| MAP-04 | Walk loops and vertical routes | usable circulation and intentional cover; stair/floor labels match |
| MAP-05 | Record walking route/time and hiding spots | report actual routes, times, map dimensions, meaningful cover; tune against target |
| MAP-06 | Place two players at opposite sides of room threshold | deterministic distinct membership; connector not sweep room |
| MAP-07 | Same XZ on adjacent floors | separate room/floor; no cross-floor sweep/proximity |
| MAP-08 | Room query with rotated/compound bounds and missing metadata | correct local-bounds test; unknown fails closed |
| MAP-09 | Cleanup and next round | previous map/collision/proxy/spawns removed; doors reset; no duplicated instance |

### Hunter vision and reveal
| Case | Setup / action | Expected |
|---|---|---|
| VIS-01 | Hunter looks at empty V1-style room | black canvas, crisp white architecture, same desired visual identity |
| VIS-02 | Hider stands directly in front of Hunter, scan inactive | no body, silhouette, face, name, healthbar, clothes, shadow, decal, reflection, accessory or location indicator |
| VIS-03 | Hiders move behind/around walls, through doorway, across stairs | no ordinary Hider visual, environment depth/doors/stairs remain readable |
| VIS-04 | Test different supported avatar rigs/accessories/tools/emotes | all hidden baseline, Hider own view remains normal |
| VIS-05 | Character changes/descendant added during role | new effects hidden, no one-frame leak or original world flash |
| VIS-06 | Hunter scan ends, target removed, switch role | all scan proxies/markers cleared; no lingering invisibility on Hider/lobby |
| VIS-07 | Hunter POV spectator | same baseline no Hiders; no full-color fallback |
| VIS-08 | Simulate delayed initialization/map rebuild | fail-closed black Hunter view until correct; cleanup after error; no leaked avatars |

| Case | Setup / action | Expected |
|---|---|---|
| SCAN-01 | Hunt starts, valid Q/touch/gamepad scan | immediately ready; 20s server cooldown starts |
| SCAN-02 | 2/3/4 live Hiders spread rooms/floors beyond visual distance | all exact positions plus moving outlined shape; floor/direction context |
| SCAN-03 | Hider moves/jumps during 3s window | live outline/location follows (smooth update); not old static pin |
| SCAN-04 | 3s expiry without ScanEnd event; replay old frames | local expiry removes everything; stale data ignored |
| SCAN-05 | Scan at +19.99s and +20s | first rejected; second accepted if Hunt active |
| SCAN-06 | Target tagged/forfeits mid-reveal | target removed; active others remain only to expiry |
| SCAN-07 | Hider/lobby/active non-Hunter sends RequestScan; packet inspection | rejected; no exact scan payload to active Hiders or general broadcast |
| SCAN-08 | Gun aims at revealed Hider behind wall; Hunt ends mid-scan | no wall tag; reveal/cooldown cleared at phase exit |

### Proximity
| Case | Setup / action | Expected |
|---|---|---|
| PROX-01 | Hider at R+0.1, move to exactly R then closer on same floor | outside initially; enter at <= R; Hunter generic nearby and Hider own tier |
| PROX-02 | Jitter around R and R+exitMargin | stable hysteresis; exit only past exit threshold; no spam |
| PROX-03 | Hiders on opposite sides of same-floor wall within radius | generic near alert; geometry may occlude visual ring; no through-wall exact marker |
| PROX-04 | Hider directly above/below different floor with same XZ | no near because floor/elevation invalid |
| PROX-05 | Multiple Hiders enter, one leaves, last leaves | Hunter true until last leaves; no count/identity/direction leaked |
| PROX-06 | Hunter moves, turns, climbs stairs | ring centered following Hunter; correct floor/transition; no z-fighting/physical blocker |
| PROX-07 | Hider sees ring normally, Hunter sees own ring/indicator | both roles visible as intended, no marker outside scan |
| PROX-08 | Hider inside eliminated or disconnects, or round ends | clear near state, cue/danger fade, ring removed when Hunt ends |
| PROX-09 | Ring present during shot/room query | ring noncolliding/nonqueryable, doesn't obstruct gameplay |

### Gun and forgiving hitbox
| Case | Setup / action | Expected |
|---|---|---|
| GUN-01 | Mouse tap then hold; gamepad trigger | immediate shot + rapid repeat at server cooldown; release stops |
| GUN-02 | Mobile tap, hold, swipe/cancel, role switch | thumb reachable; no joystick/jump overlap; no stuck firing |
| GUN-03 | Spam requests faster than 0.30s or stale round | rate limit + cooldown, no extra shots, no crash |
| GUN-04 | Aimed centered at live Hider, scan inactive | valid blind tag, no baseline reveal |
| GUN-05 | Aim grazing inflated hitbox just outside torso, unobstructed | forgiving valid tag within cap; true farther miss stays miss |
| GUN-06 | Expanded proxy intersects wall; actual Hider fully behind | no tag (must confirm actual body LOS) |
| GUN-07 | Closed door/furniture/floor; open doorway | blockers stop tag; unobstructed open doorway permits |
| GUN-08 | Two Hiders along same ray; nearest valid target | one tag max, no wall penetration, no duplicate |
| GUN-09 | Out of range, NaN/inf/zero/wrong-type vector, extra payload | rejected or legal miss as appropriate; cheap safe validation |
| GUN-10 | Character respawn, accessories, moving target under latency | valid actual rig hits, no huge cosmetic hitbox, no old target |
| GUN-11 | Client sends own target/damage/position, wrong weapon or Hider | reject; server derives result |
| GUN-12 | Hit same Hider multiple times and final valid tag | one ledger entry, result once, generic feedback only |

### Scythe and loadouts
| Case | Setup / action | Expected |
|---|---|---|
| SCY-01 | Profile 0/2 wins, try select Scythe remote | locked; Gun available; no Robux or purchase |
| SCY-02 | Earn confirmed 3rd win then lobby | permanent unlock; select Scythe; preference confirmed |
| SCY-03 | Hunter starts with chosen Scythe, try Gun remote/backpack trick | one Scythe only, Gun disabled; Hiders have neither |
| SCY-04 | Try swap during locked round | rejected; no duplicate tools or input |
| SCY-05 | Melee near in forward arc | valid tag; cooldown enforced |
| SCY-06 | Hider behind Hunter/outside reach/behind solid blocker | no melee tag |
| SCY-07 | RoomSweep in room with 2+ live Hiders and cover | telegraph then all same-room targets tagged, no props/other room affected |
| SCY-08 | Hider across doorway connector/next room/other floor | survives; no cross-room or cross-floor damage |
| SCY-09 | Empty room valid sweep; connector invalid sweep | empty consumes valid cooldown; connector refused without cast |
| SCY-10 | Hider leaves/enters room during windup | membership at contact; leaving survives, entering eligible |
| SCY-11 | Hunter leaves room/round expires/character reset mid-windup | cancel batch, keep cooldown if applicable, no late tags |
| SCY-12 | RoomSweep tags all remaining and ledger all locked confirmed | one Hunter win, not count per target; batch atomic |

### Wins / persistence
| Case | Setup / action | Expected |
|---|---|---|
| WIN-01 | All Hiders survive at 0:00 | each active Hider +1; Hunter zero |
| WIN-02 | Some eliminated, others survive | only living Hiders +1 |
| WIN-03 | Hunter confirms all tags before deadline | Hunter +1 only |
| WIN-04 | Last Hider disconnects after partial tags | no Hunter credit; separate forfeits |
| WIN-05 | Hunter abort, setup invalid, active Hider reset | no abort credit; reset Hider not awarded |
| WIN-06 | Finalize called twice, duplicate result received | award list once, same receipt dedup |
| WIN-07 | Profile save timeout after committed update; retry same op | durable wins increases once |
| WIN-08 | Reach exactly 3 wins across roles, reconnect | persistent Scythe unlocked; preference correctly restored |
| WIN-09 | Concurrent profile operations / preference write | no lost wins, merge receipts, no blind overwrite |
| WIN-10 | DataStore load fails; actual previous wins exist | not reset to zero; marked unavailable; not ready |
| WIN-11 | Player disconnects after award finalization before save | award still attempted with same receipt; UI not falsely claims durable |
| WIN-12 | Malicious remote add wins or duplicate unlock | no such trusted client path; unauthorized request rejected |

### Spectating and UI
| Case | Setup / action | Expected |
|---|---|---|
| SPEC-01 | Eliminated Hider | spectator automatically if targets remain, no attack |
| SPEC-02 | Lobby/late join during Hunt | opt-in spectator, cycle live targets |
| SPEC-03 | Active Hider or Hunter requests spectate | denied by server and controls absent |
| SPEC-04 | Switch Hider POV ↔ Hunter POV | correct normal vs outline vision, no old overlays |
| SPEC-05 | Hunter POV spectating during and after scan | only same timed permitted outlines; expires; cannot activate scan |
| SPEC-06 | Target removed/leaves, rapid next/prev | reselect valid target, no stale detached cam |
| SPEC-07 | All live targets gone/round results | exit to safe normal camera |
| SPEC-08 | New round assigns previous spectator as Hunter/Hider | local subject/vision restored, only role controls active |
| SPEC-09 | Spectator attacks/proximity/room volume | not active, no target/credit/proximity influence |
| UI-01 | Desktop, gamepad, touch supported inputs | Shoot/Slash/Sweep/Scan accessible; role-specific |
| UI-02 | Phone portrait/landscape and tablet emulator | safe area, thumb reach, no overlapping joystick/jump/timer |
| UI-03 | 3/4/5 player rounds | dynamic remaining count denominators and map UI |
| UI-04 | Fast fire/cooldown and network delay | readiness reconciles to server, no false hit |
| UI-05 | Switch loadout, scan + proximity simultaneously | HUD coherent; no dual actions |
| UI-06 | Hider dark view, walk doors/stairs/cover | clear navigation with suspense; no unintended darkness/clipping |
| UI-07 | Reduced effects/mute/high contrast | danger still indicated via text/icon; playable |
| UI-08 | Role changes/results | correct UI only, no camera/UI/audio residue |

### Audio
| Case | Setup / action | Expected |
|---|---|---|
| AUD-01 | Confirm actual asset catalog and permission | existing + two genuinely new original/authorized tracks playable; IDs not invented |
| AUD-02 | Normal hunt/lobby/hide | correct calm bed and rotation; no music duplication |
| AUD-03 | Hider enters circle | near stinger once, tense music/heartbeat ramps |
| AUD-04 | Hover radius/close tier/exit | smooth gains, no stinger spam; heartbeat fades |
| AUD-05 | Two Hiders, one inside radius | only near Hider gets own proximity sound; Hunter generic cue |
| AUD-06 | 60s / 15s countdown while near/not near | dramatic appropriate bed; heartbeat only near; no reset per tick |
| AUD-07 | Rapid accepted shots, scan, Scythe slash/sweep | cues audible with no clipping/stack runaway or hidden-location leak |
| AUD-08 | Mute audio, switch input | visual warnings remain, settings work |
| AUD-09 | Eliminated, spectator target changes, results, new round | no lingering hunt danger stem; correct reset |
| AUD-10 | Missing/unapproved asset | graceful fallback/log; report BLOCKED import, not PASS |

### Regression/security/performance
| Case | Setup / action | Expected |
|---|---|---|
| REG-01 | Complete 3-player match with Gun | end-to-end functional |
| REG-02 | Complete 4-player match and 5-player match | correct maps, both win types, spectating |
| REG-03 | Several consecutive rounds, change roles/loadout | no duplicate controllers/remotes/tools/music/ring/proxies |
| REG-04 | Client sends illegal/malformed/spam remote | no crash, unauthorized effect or persistence |
| REG-05 | Simulated network delay and stale packets | correct deadline/action rules, safe UI and recovery |
| REG-06 | Multiple avatar generations and player leave/join | no old references, valid cleanup |
| REG-07 | Low-end/mobile emulator/profile (actual available) | record frame time, memory/object count, network rate; no runaway per-frame scans |
| REG-08 | Compare V1 environment/appearance and camera | preserve Hunter visual direction and original gameplay signature |
| REG-09 | Audio and map cleanup after repeated matches | no growing instance count or unbounded tasks |
| REG-10 | Build/sync fresh editable place | no require/path/bootstrap errors, valid project mapping, documented actual Studio settings |

## 4. Suggested test fixtures and deterministic checks
- Inject fake server clock into pure RoundRules, cooldown and scan functions; test exact floating boundaries; avoid sleeping 180s in unit tests. One real Studio full-length 180-second round required to measure timer drift when available.
- Small map fixture: RoomA/RoomB adjacent separated by wall and door, connector, second floor directly above, moving avatars, ring. Verify occlusion, actual hitbox edge, proximity same floor, sweep boundary, invisible avatar rig/accessories and scan outlines. Keep fixture outside production content (Studio-only).
- Fake profile storage supports read errors, transform replay, atomic commit then simulated network timeout, duplicate award, concurrent preference update and malformed old schema. Test normal V2 profile plus actual V1 migration if present.
- Unit tests for maps: requested roster size selects exactly fixed variant, sufficient spawns, no duplicate room IDs, invalid adjacency and boundary volume, floor resolution, life cycle reset.
- Unit tests for proximity aggregate state with 2–4 Hiders, hysteresis entry/exit, floor mismatch, elimination, target invalidation.
- Tests for loadout selection permission and network input after changing round ID, role, status or character generation.
- Preserve existing test runner; if none exists, make reproducible test modules and documented Studio/test runner invocation. Do not install tools without considering project constraints or invent test outputs.

## 5. Roblox Studio manual checklist (for user or Claude Code if available)
1. Open actual project in Studio (existing Rojo sync/build or editable place workflow). Validate Explorer mapping, no Output errors. Configure experience/player cap to five where manual settings needed; enable intended device support. Use Studio local test server; don't publish.
2. Start server + **3 clients**. Run real 180-second match. Observe role allocation and Compact footprint. Hunter screenshot/video test with Hider directly visible to Hider client's camera but absent in Hunter view. Activate scan; observe real moving outlines for ~3s, cooldown 20s, no wall tag. Move Hider through circle; verify independent audio/indicator and Hunter neutral alert. Tag or survive; inspect correct results.
3. Start **4 clients**; Medium layout, walk all paths. Use spectator after eliminating player. Test scan while spectating Hunter and return to new round. Test Hider survivor scoring. Repeat with 5 clients.
4. Start **5 clients**; LargerMedium layout, upper/lower membership, multiple Hiders enter ring. Use Studio-gated test profiles with 2 then 3 wins to exercise real loadout selection. Test Scythe melee + RoomSweep multiple Hiders, adjacent room/floor, exits during windup. Ensure no Gun attacks in Scythe mode.
5. Add/remove clients during intermission/hunt, target reset/leave, close Hunter client. Verify cancel/abort/forfeit and spectator fallback.
6. Use device emulator/input test for phone landscape/portrait, tablet, gamepad. Record actual Shoot placement, button sizes, touch hold/release and accessibility. Profile actual client view/proxy cost and server event rates if tools available.
7. For persistence use authorized isolated test store (or fake adapter for offline); validate rejoin and duplicate receipt. Do not touch real player data.
8. Import and assign actually approved audio with proper permissions; test playback, crossfade, heartbeat near/exit, final minute/15s, role changes. If missing asset, report clear manual action.
9. Repeat matches without restarting server; compare instance count/memory/connections and logs before/after cleanup. Fix critical issues before considering release.

## 6. Release gates
**P0 blockers:** no valid 3/4/5-player match; timer wrong; Hunter can see living Hider outside scan; scan leaks beyond interval; incorrect hit through walls or room outside boundary; wrong loadout/double weapon; invalid/duplicate wins; Scythe unlocked without 3 wins; failed data safety; spectator accessible to active player; stale round mutation; major map collision/spawn failure; crash on malformed remote. Do not label release ready if unresolved.
**P1 blockers:** inaccessible fire on supported device, unusable map/lighting, proximity alert/ring incorrect, audio assets not integrated/permission blocked, spectator camera unstable, repeated cleanup failures. Track each explicitly; fix or request exact manual input.
**P2 refinements:** aesthetics, minor balance, measured audio levels and optional polish. Changes should not sacrifice P0/P1.
Don't publish or spend Robux. Return actual repo paths, changed modules, source-to-place workflow, editable .rbxl/.rbxlx if build actually supports it, exact available test commands, real evidence, known limitations and open issues. Distinguish verified build/sync from live multiplayer test, and actual asset import from production briefs. Keep original V1 source/history and rollback instructions. If Studio/source/tooling is unavailable, deliver only what is genuinely completed and specific creator actions to unblock.

## 7. Report template
```md
# V2 implementation report
- Actual repository / branch:
- Baseline project and V1 preserved:
- Build/sync workflow:
- Implemented milestones:
- Changed source/assets/docs:
- Hard requirements acceptance: R01...R13 status + evidence
- Tests: command / date / observed result / status
- Studio 3/4/5-client results (separate):
- DataStore tests (mock vs authorized live):
- Map actual dimensions, room counts and measured walk times:
- Audio catalog asset IDs and permissions/playback status:
- Balance values changed from V2 defaults and reason:
- Known limitations (e.g. client replication and persistence outages):
- BLOCKED/NOT RUN tests + exact manual actions:
- Rollback/revert guidance; no publish performed:
```
