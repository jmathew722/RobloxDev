# V10 acceptance matrix
Record PASS/FAIL/BLOCKED and evidence for every item. Studio-dependent checks require Studio evidence, not merely code inspection.

| ID | Test | Required result |
|---|---|---|
| F01 | Equip Seeker Fist | Exactly two smaller skin-matched arms, old animation restored or documented equivalent |
| F02 | Hold attack | Alternating continuous punches consistent with legal weapon cadence |
| F03 | Release or interrupt attack | Return to idle promptly, no stale animation/damage |
| F04 | Compare weapon baseline damage, rate, range | No gameplay nerf/buff from cosmetic work |
| F05 | Multiple skins/viewports | Compact arms, unobstructed aim and HUD |
| F06 | Swap/death/spectate/reset | No orphaned one-arm model or animation |
| S01 | Scream t=3.99 and 4.0s | Boost active before 4s, expires at 4s |
| S02 | Compare other Scream settings | Speed multiplier, reveal, cooldown unchanged |
| S03 | Overlap speed modifiers/interruption | Only own modifier removed; no residual speed |
| P01 | Eligible Hider granted Punch | Five available uses; no persistent ownership changes |
| P02 | Five accepted punches then sixth | Five consumed at most; sixth blocked |
| P03 | Beast inside short radius, aim off-center | Automatic valid hit without precision aiming |
| P04 | Beast outside radius / behind wall | No damage, no chase/teleport |
| P05 | Valid hit compared to baseline | Same per-hit damage, single application |
| P06 | Rapid duplicate/spam/invalid role | No duplicate hits/counter underflow |
| P07 | HUD, re-equip, respawn, round reset | Correct counter; no accidental refill; new eligible round resets |
| P08 | ProBot Hider granted Punch/Scream | Same legal counters, durations and target constraints |
| A01 | Enter Angel with wings | Polished layered wings, correct attachment and allowed visibility |
| A02 | Idle, flight, slow, bank | Smooth wing animation; no collision or camera obstruction |
| A03 | Tap Slow, release, tap again | First tap stays slow after release, second restores normal |
| A04 | Hold Slow and rapid taps | One activation per intended tap; no auto-repeat/stale response |
| A05 | Compare normal/slow speed and brightness | Exact baseline values unchanged |
| A06 | Role change, HUD toggle, respawn | No leaked ability/input; correct mode state |
| B01 | Outward movement at exterior doors/windows | Remains inside, corrects without tunneling |
| B02 | Roof, below floor, corners, high-speed diagonal | No exterior/void movement |
| B03 | Camera zoom/offset/rotation at boundary | No exterior/void view or camera clipping outside |
| B04 | Legal rooms, stair/hall transitions | Angel moves throughout allowed interior |
| B05 | All layout sizes, new round/map reset | Correct per-map bounds; no stale metadata |
| B06 | Burn props near perimeter | No external opening or lost boundary |
| B07 | Low FPS/lag/correction/invalid pose | Safe recovery, no jitter loops or escape |
| T01 | Inspect walls/floors/wood/decor materials | Richer coherent visual detail, no missing/stretched assets |
| T02 | All roles / all map variants | Identity, layout, brightness, visibility retained |
| T03 | Animated weapons/abilities/appropriate decor | Smooth and budgeted; no timing/collision changes |
| T04 | V9 burning props with upgraded assets | Entire decorative prop chars/removes/restores correctly |
| T05 | Representative mobile/performance check | No major introduced regression; evidence or explicit pending |
| R01 | V9 weapon, dash, Sweep and flamethrower rules | All unchanged except requested fists |
| R02 | ProBot, normal bot, lobby/round/spectator | Earlier systems still operate |
| R03 | Inventory/shop/skins/awards/data | No resets or unrelated changes |
| R04 | Repeated rounds and reconnect | No leaked state, tasks, visuals or listeners |
| R05 | Build/test review | Actual commands/results, introduced failures fixed |

## Manual instructions if Studio unavailable
Use Studio Test > Start local server with multiple clients. Exercise fists as Seeker, then Hider abilities, then Angel at all map boundaries. Repeat with mobile emulator and multiple map sizes. Record current vs previous speed/damage/timing, screenshots of wings/materials and actual FPS/memory if measured. Repeat a round with existing V9 flame/destruction and ProBots. Do not mark PASS without observed evidence.
