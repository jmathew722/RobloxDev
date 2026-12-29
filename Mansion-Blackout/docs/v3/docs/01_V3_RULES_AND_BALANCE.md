# 01 — Canonical V3 gameplay rules, economy and balance

## 1. V2 carry-forward
One Beast (Hunter/Seeker) versus 2–4 Hiders; choose roles among locked eligible participants. Existing V2 terms and internal enums should be migrated minimally, not renamed across the whole project without reason. Original mansion, black/white Beast environment outlines, ordinary Hider models completely invisible to Beast outside timed scan, manual scan at exact 20-second cooldown (V2 3-second live reveal default), shared proximity circle, Hider suspense sound, compact adaptive layouts, weapon validation and spectator POV all stay. Active Hunt = exactly 180 seconds; separate lobby/intermission, hiding phase and results remain. Retain original/authorized soundtrack rotation. Existing creator-provided title style preserved.

V3 additions take precedence over V2 exclusions on shops, monetization, bots, new weapons and regular abilities. Do not add further paid mechanics, shops, unrelated currencies, abilities, classes or copied assets.

## 2. Loadout axes (independent, exclusive within axis)
| Slot | Choices | Unlock | What it means |
|---|---|---|---|
| Weapon | Gun | Always free | V2 rapid ranged tag |
| Weapon | Scythe | Lifetime wins >= 3 | V2 slash + room sweep |
| Weapon | Fist | Lifetime wins >= 10 | Passive valid contact elimination; no attack action |
| B Circle class | B Circle / Boost Circle | Always free | Generic occupancy alert + 1.25× speed while near |
| B Circle class | Freeze B Circle | Lifetime wins >= 5 | Generic occupancy alert + per-entry freeze 2s; no Boost perk |
| Extra ability | None | Always | No additional active power |
| Extra ability | Wallbreaker | Lifetime wins >= 7 | Temporary 2× speed and break eligible interior obstacles |
| Core ability | Detection / Scan | Always | Same V2 20s cooldown; not a selectable item |
| Beast skin | Default | Always | Original Beast outfit |
| Beast skin | Fire Beast | Spend 10 earned win credits once | Cosmetic only |
| Beast skin | Ice Beast | Own 10-Robux game pass | Cosmetic only |

All choices server validated in lobby/intermission, locked at roster lock and applied only if selected as Beast. Hiders have no Beast weapon, extra ability, skin or circle. One weapon, one class, one optional extra active ability, one cosmetic. Do not give both circle passives or weapon attacks; keep scan regardless. A purchase/unlock in lobby applies to future locked round, not midmatch. Fist with either circle and Wallbreaker permitted by design; balance with bounded modifiers and cooldowns rather than arbitrary stacking. Bots equip bounded default choices, no profile/purchase; see bot spec.

## 3. Proposed tunable values
User-specified exact numbers are bold. All other numbers are initial defaults in central config, tune on actual playtest and document.
| Parameter | Default | Units |
|---|---:|---|
| Min total participants | **3** | real humans + bots; at least 1 human |
| Max total participants / place humans cap | **5** | roster cap, separate actual player slot cap |
| Hunt duration | **180** | seconds |
| Intermission / Hide / Results | 15 / 20 / 8 | seconds, preserve V2 |
| Scan cooldown / reveal | **20** / 3 | seconds |
| Circle radius / exit margin | 20 / 2 | studs, V2 default |
| Circle same-floor vertical tolerance | 8 | studs |
| Circle sample rate | 10 | Hz server, preserve V2 |
| Beast base speed / Hider base speed | 17 / 16 | studs/sec if existing V2 tuning not intentional |
| Boost multiplier | **1.25** | base speed, not compounded |
| Freeze unlock | **5** | lifetime wins |
| Freeze duration | **2.0** | seconds, exact authoritative expiry |
| Re-entry immunity after thaw | 6 | seconds, proposed; no repeated freeze while still inside |
| Fist unlock | **10** | lifetime wins |
| Fist contact sample rate | 15–20 | Hz + optional Touched hint, bounded max 4 candidates |
| Fist contact tolerance | 0.15 | studs beyond canonical body hull, not gun inflated volume |
| Wallbreaker unlock | **7** | lifetime wins |
| Wallbreaker speed multiplier | **2.0** | base speed |
| Wallbreaker duration | 5 | seconds, proposed |
| Wallbreaker cooldown | 45 | seconds from valid activation, proposed |
| Wallbreaker first ready delay | 10 | seconds after hunt, proposed |
| Wallbreaker query rate | 15 | Hz or bounded swept check on movement |
| Wallbreaker per activation break cap | 24 | authored segment/prop groups, proposed |
| Fire cost | **10** | spendable earned win credits |
| Ice pass base price | **10** | Robux, configured platform price verified |
| Wheel interval | **3** | completed qualifying rounds, per server session |
| Wheel animation duration | 3 | seconds visual only |
| Gun cooldown | 0.30 | seconds, keep V2 |
| Scythe unlock | **3** | lifetime wins, keep V2 |
| Dev mode public allowed | false | authorized developer command only |
| Bots grant persistent rewards | false | Practice |
| Debug test paths in normal production | false | explicit allowlisted /dev separate |

With base Beast speed 17, Boost = 21.25 studs/s, Wallbreaker = 34 studs/s. No multiplying 1.25 × 2 = 2.5; Wallbreaker priority overrides Boost, then returns to correct current Boost/base. Freeze on Hider sets effective movement/jump to zero for full 2s (server enforcement; bots paused), restores prior valid modifiers afterward. Never restore a stale prior speed over newer state. See powers.

## 4. Round state and modes
```
Waiting (eligible humans + queued bots <3)
 -> Intermission (lobby Add Bot and selections permitted)
 -> LockRoster (all 3..5 slots, one Beast, map size from locked total)
 -> Prepare (spawn standardized rigs, validate map/ownership)
 -> Hide (20s; no hunting powers)
 -> Hunt (180s) -> Finalize (immutable ledger/result)
 -> Results (wheel if third completed match, personal result)
 -> Cleanup -> Waiting / Intermission
```
Human capacity in Roblox settings remains 5; NPCs do not consume platform player slots. At lock: prioritize human candidates, then fill queued bots up to capacity. If human joins lobby before lock, reduce bots as necessary; if valid round locked, join spectates, no slot replacement or map resize. Bots removed/added only next round. If a player leaves during setup/hide, cancel and repair queued composition; active Hunter/Beast human leaves/reset abort; active Hider human leaves/reset forfeit; bot failure has distinct non-confirmed removal state and may abort/no-contest rather than grant phantom win. Do not award a tag for failed AI or disconnected actor.

### Match modes
- **Qualifying / Standard:** 3–5 eligible ready humans, zero bots, no active dev override. Lifetime awards and credits, wheel progression, normal matches.
- **Practice:** at least one human and at least one AI participant, or an authorized dev testing override/forced role. Same gameplay, timer, maps, winner logic, UI, wheel preview on every third completed Practice round, but no durable wins/credits/unlocks. Show 'Practice — wins not saved' clearly before roster locks and in results. Use separate cadence/counter and fake result amounts for UX, never mutate production profile. Developer may preview locked items; no ownership grant.
- Capture mode at roster lock; do not change from practice to qualifying after bots die/leave or dev toggles. A dev command during active match cannot enable privileges; default defer/deny until lobby. If an authorized override somehow active during a would-be qualifying lock, classify Practice before any actions.
- Aborted/NoContest rounds are not completed qualifying rounds for wheel; don't consume counter or grant awards. One valid resolved winner outcome counts. Practice count separate even if humans run standard after it; no practice farming triggers standard wheel.

### Bot participant fairness
Bots can be Beast or Hider, default uniform pick among locked actors including bots (optional owner practice force role, never standard). If user is only human, provide a simple practice role preference (Auto/Human Beast/AI Beast when viable) to test both. Human slots prioritized, no bot public player account impersonation. Bots use same standardized rig, tag, circle, freeze, contact and ability gating. No DataStore profile for bots.
### Outcome and credits
Existing V2 ledger still canonical. All personally confirmed Beast tags of locked Hiders (including bots in practice) => Beast wins; on normal deadline with living Hider(s) => each alive Hider wins; forfeit isn't tag, abort/no contest zero. Winning **human** participants in qualifying match each receive same round award multiplier, not multiple awards per tag. Bots receive no profile awards. Eligibility computed before persistence; leaving after finalization doesn't cancel a valid award.

## 5. Wheel contract preview
| Multiplier | Exact chance | Integer draw 1–100 |
|---:|---:|---|
| 1× | 60% | 1–60 |
| 2× | 25% | 61–85 |
| 3× | 9% | 86–94 |
| 4× | 5% | 95–99 |
| 5× | 1% | 100 |

Server draws only once during immutable finalization of every third qualifying completed round (3, 6, 9...). Non-spin rounds grant 1×. Draw has no relation to UI animation; client receives result. Wheel free, no buy/retry, odds visible. Expected awarded wins on wheel round per eligible winner = 1.62; normal rounds remain 1. Actual observed frequency will vary. A round with no rightful winner cannot advance counter or trigger reward. Keep separate server-session counters; do not claim cross-server global cadence. In practice same visual mechanic every 3rd completed practice round with clearly simulated awards, zero durable progression. See economy and wheel spec.

## 6. Profile and shop concept
`lifetimeWins` monotonically increases from confirmed winning awards and determines 3/5/7/10 unlocks forever. `winCredits` increases by exactly the same award amount; spending 10 in shop on Fire does not reduce lifetime wins or revoke items. Original V2 wins migrate to both lifetime and initial credits once, preserving history and preventing repeat credit on reload. Existing profile schema may differ: inspect/migrate properly. Ice purchase uses Roblox platform, independent of credits and progression. No real-money advantage, only optional cosmetic. Never silently charge a player or creator.

## 7. Player-facing flow
Lobby top dock: small time/status, real clickable Spectate if eligible, Add Bot until 5 total with count and practice label, Shop/Loadout and Hide UI. Player sets Beast weapon, class, active ability and skin; UI shows thresholds and lifetime wins/credits distinct. Hide UI toggles nonessential dock and panels, not emergency restore or essential state/danger. Confirm purchase or explicit buy action, never automatic.
Role reveal: standardized noob for Hider, chosen original Beast outfit for Beast; show compact role/loadout.
Hunt: compact top timer/remaining count, Beast ring alert/cooldown, freeze/Wallbreaker feedback, scan. Fist passive status instead of primary attack; Gun/Scythe touch attack accessible.
Results: team outcome, your award, every-third shared wheel animation selecting exact server result, persistent saving status, new unlocks, separate Practice label. Exit to lobby and allow next selections. Sound cues original/authorized; keep V2 adaptive tension.

## 8. Decisions needing creator verification
Not user-specified: Fire spendable credits vs lifetime total, default circle replaced by Freeze rather than stacking boost, practice mode non-progressing, duration/cooldown/immune values, wheel odds for 1–3 and per-server cadence, draw at results, immutable map structural exclusions, original Beast/skin aesthetic, owner-only temporary /dev. These defaults deliberately protect fair progression and working maps. If creator requests a different rule, update config/spec, tests and release notes consistently; do not silently vary fixed requirements.
