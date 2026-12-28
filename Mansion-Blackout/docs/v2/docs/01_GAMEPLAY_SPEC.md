# 01 — Product specification and canonical rules

## 1. Product intent
Original supernatural mansion hide-and-seek. V2 should feel tighter, more dramatic, and easier to control than V1, while maintaining the unique black-on-white outline Hunter. Avoid adding unrelated survival objectives, progression currencies, loot, pay-to-win, role replacement, or complicated secondary systems.

### V1 → V2 delta
| V1 design | V2 replacement | Hard requirement? |
|---|---|---|
| Exactly five ready players | 3–5 ready, roster locked once a round starts | Yes |
| 300-second hunt | 180-second hunt | Yes |
| One huge multi-floor mansion | Compact / medium / larger-medium | Yes |
| Visible Hider silhouettes in line of sight | NO Hider rendering outside valid scan | Yes |
| 20s cooldown, 3s location snapshot | 20s cooldown, short live outline + location reveal | 20s yes; 3s duration proposed |
| No proximity detection | Visible shared circle and role-specific danger feedback | Yes |
| 1.25s gun delay | Rapid configurable repeat fire with improved hitboxes | Behavior yes; numerical tuning adjustable |
| Gun only | Gun OR free unlockable Scythe | Yes |
| Session-only/no wins | Persistent personal wins; 3 wins unlock Scythe | Yes |
| Eliminated players mostly wait | Role-aware spectating for all nonparticipants | Yes |
| Basic mood/audio | Two new tracks + adaptive tension/heartbeat/cues | Yes |
| Hider dark atmosphere | Cleaner, readable dark mode; keep Hunter look | Yes |

Terminology: **Hunter** = V1 Seeker (same role), **Hider** = surviving other player, **Spectator** = client not actively participating. Use one canonical internal role, ideally preserve existing `Seeker` enum if changing it would risk regressions; translate in display strings. No simultaneous Hunter and Seeker roles.

## 2. Proposed central config (one authoritative copy)
Use actual existing modules rather than blindly replacing them. Keep server-only values where needed and send only safe presentation fields. Version config and validate invariants on startup.

| Setting | Default | Units / rationale |
|---|---:|---|
| MinPlayers | 3 | Ready and connected with valid profile |
| MaxPlayers | 5 | Place capacity; enforce server roster even if misconfigured |
| IntermissionSeconds | 15 | V1 unchanged; allow negotiation while waiting |
| HideSeconds | 20 | V1 unchanged; separate from hunt countdown |
| HuntSeconds | **180** | Active round time |
| ResultsSeconds | 8 | V1 unchanged |
| ScanCooldownSeconds | **20** | From successful activation |
| ScanRevealSeconds | 3 | End sooner on expiry/round end; live visuals |
| ScanRefreshHz | 8 | Private bounded movement updates, interpolate |
| VisionDistance | 65 | Existing V1 default if actual value sane; do not reduce clear navigation arbitrarily |
| ProximityRadiusStuds | 20 | Horizontal same-floor distance, proposed |
| ProximityExitMarginStuds | 2 | Exit hysteresis |
| ProximityVerticalToleranceStuds | 8 | Max elevation delta on same floor, accounting for stairs policy |
| ProximityUpdateHz | 10 | Server cadence; no per-frame all-player query |
| ProximityAlertMinGapSeconds | 2 | Avoid repeated UI/sfx spam without suppressing state |
| GunCooldownSeconds | 0.30 | ~3.3 shots/s; server-enforced |
| GunMaxDistanceStuds | 90 | V1 reach default; tune smaller maps if needed |
| GunHitboxInflationStuds | 0.75 | Each side of canonical torso/character proxy; not arbitrary wall crossing |
| GunMaxHitboxRadiusStuds | 2.5 | Bound generous hit volume |
| ScytheUnlockWins | **3** | Lifetime personal credited wins |
| ScytheMeleeCooldownSeconds | 0.85 | Distinct from room ability |
| ScytheMeleeRangeStuds | 8 | Measured from server character |
| ScytheMeleeArcDegrees | 100 | Forward arc (50° half-angle) |
| ScytheRoomCooldownSeconds | 40 | Initial balance; separate cooldown |
| ScytheRoomWindupSeconds | 0.75 | Telegraphed, server-timed |
| ScytheRoomFirstReadyDelaySeconds | 10 | After hunt begins; avoid instant spawn sweep |
| AttackRecoverySeconds | 0.25 | Prevent simultaneous action/recovery exploits |
| HunterWalkSpeed | 17 | Preserve current if intentionally tuned |
| HiderWalkSpeed | 16 | Preserve current if intentionally tuned |
| FinalMinuteThreshold | 60 | Music intensity tier |
| FinalCountdownThreshold | 15 | Peak tension tier |
| AudioCrossfadeSeconds | 1.0 | Transition smoothly |
| DataStoreName | MansionBlackout_PlayerProfiles_v2 | Confirm actual existing key/schema before migration |
| DebugEnabled | false | Studio-only dev behavior |

Validation: MinPlayers=3, MaxPlayers=5, hunt=180, scan=20, unlock=3. ScanReveal shorter than cooldown, all numeric limits positive/finite, windup < cooldown. Match cap min/max consistent with maps. Treat the numbers for attack, radius, map and audio as prototypes: tune after measuring on devices. Do not weaken security or change creator-fixed numbers to address poor balance.

## 3. State machine
```
BOOT
 -> WAITING (ready < 3)
 -> INTERMISSION (ready >= 3)
 -> LOCK_ROSTER (3..5; select map size exactly once)
 -> PREPARE (map/spawn/role creation; fail closed)
 -> HIDE (20 s; Hunter isolated; action requests rejected)
 -> HUNT (180 s; Hunter released; normal game)
 -> ROUND_END (immutable result, award eligibility computed once)
 -> RESULTS (8 s; persist awarded wins / UI)
 -> CLEANUP
 -> WAITING or INTERMISSION
```

Use server monotonic time for decisions and a synchronized server timestamp for client countdown (e.g., Workspace:GetServerTimeNow()). Hunt deadline = actual Hunt entry time + 180. Display ceil(max(0, deadline-now)), formatted mm:ss. Lobby, hide and results do not consume hunt time. Do not decrement counters with repeated task.wait(1); deadlines avoid drift.

### Readiness and roster locking
- Candidate must be connected, loaded character valid, in lobby/nonparticipant, eligible profile loaded, no ongoing round, within cap. If V1 defines additional safe readiness, preserve it.
- Intermission starts at 3, **does not restart** just because a fourth or fifth player arrives. At countdown end select all eligible up to five; randomize only if rare misconfigured capacity >5, maintain fair queue. If eligible drops below 3 before lock cancel cleanly. Use capacity 5 in Studio experience settings.
- Lock once; use locked size (total participants incl. Hunter) for map, exactly one Hunter uniformly randomly selected among locked roster; remaining Hiders. Preserve any intentionally existing anti-repeat policy only if already validated and documented.
- Late joins wait/spectate. Do not replace a leaving Hider or resize the live map. Role selection and loadout lock are immutable until cleanup.
- During setup/hide a lost participant or invalid character cancels match: no wins. Show reason, unfreeze/restore everyone; retry with eligible roster only.
- Hunt start requires all locked participants ready at the release instant; no invisible stuck avatars; cleanly abort otherwise.
- Active Hider death/reset or disconnect = FORFEITED, not a valid Hunter elimination. Active Hunter disconnect/reset/death = abort with no wins, unless an existing legitimate recovery mechanism guarantees zero information advantage and is explicitly tested; default abort.
- Eliminated Hider is moved out of active area or detached from active character as existing mechanics permit, has zero ability authority, sees elimination message then spectator. Never respawn into current hunt. The round clock continues.
- If all Hiders are validly eliminated by Hunter before deadline, resolve Hunter victory immediately. If all no longer active but one or more forfeited, resolve NO_CONTEST (or equivalent "round ended, no Hunter win") rather than grant undeserved Hunter win. If time expires with at least one living/connected active Hider and Hunter has not aborted, award each still-active Hider; eliminated and forfeited receive none. If no active remain at deadline apply same all-tagged vs no-contest rule.
- At or after hunt deadline reject combat/scan requests and resolve timer before further action. A valid attack strictly before deadline counts; the windup completion instant is the room ability's hit time. Tie at exact deadline goes to surviving Hiders.
- Round outcome, awards and phase mutation must be atomic with no yields in critical step. Persistence is subsequent async work; no new combat during resolution.
- Cleanup destroys per-round runtime map, tools, hitbox proxies, ring, scan displays, spectator camera subscriptions, sound layers, remote state, timers and player status; return lobby bodies; preserve lifetime profile and next-round weapon preferences.

### Outcomes (examples)
| Locked size | End condition | Award |
|---|---|---|
| 3: 1 Hunter + 2 Hiders | Both tagged by Hunter | Hunter +1 only |
| 3 | 1 tagged, 1 alive at 0:00 | Living Hider +1 only |
| 4: 1 + 3 | All 3 alive at 0:00 | All 3 Hiders +1 each |
| 4 | 2 tagged, 1 disconnects | No contest; no award |
| 5: 1 + 4 | 2 tagged, 2 alive at 0:00 | 2 surviving Hiders +1 each |
| 5 | 4 all tagged (gun or Scythe) | Hunter +1 only |
| Any | Hunter leaves or round setup invalid | Abort; no award |
| Any | Simultaneous tag duplicate or receipt replay | Award exactly once per eligible player |

Round history may count forfeits and confirmed tags separately; UI must never call a forfeit a successful Hunter elimination.

## 4. Match experience
**Lobby:** normal view, count e.g. 2/3 needed, 3/5 ready, intermission, wins, weapon selection; Spectate entry if active round exists. Show Scythe locked 0/3…3/3; selected preference. No purchases button.
**Role reveal:** Hunter sees selected weapon and 20-second scan instruction; Hiders see objective and radius danger tip.
**Hide grace:** Hiders explore/hide; Hunter held, weapons/scan disabled. Keep existing outline visual if appropriate, but no target reveals.
**Hunt:** 03:00 countdown; role-specific controls; Hiders survival music and danger cues; Hunter remaining Hiders, cooldowns and nearby alert. No public target coordinates.
**End:** explicit team result, personal status and +1 if awarded, save state if pending; automatically transition. Offer spectator target cycling while an active round remains; stop spectating when results begin.
**Repeat:** no stale state or loadout entitlement leaks. Allow a new preference selection between matches.

## 5. Priorities
P0 correctness: round timing, map sizes, no ordinary Hider visuals to Hunter, scan window, server combat/awards, persistence/entitlement, cleanup.
P1 playability: easy fire, proximity, mobile/gamepad, Scythe effects, spectator, hider readability, dramatic audio.
P2 tuning: room density, attack and audio balance, device optimization based on playtest. No P2 cosmetic changes may mask P0 failures.
