# 12 • Multiplayer, mobile and balance gates

## Required play sessions

| Run | Scenario | Evidence |
|---|---|---|
| One | Human Seeker in Practice against moving bots on each map. Compare normal weapon, Flash Step with standard circle and Flash Step plus Dead Zone | Route times, speed, actual bot movement, stair and wall traces. No attack UI with Flash Step |
| Two | Two independent clients plus eligible actors. Synchronized captures of a Hider in an enhanced room, crossing a partition, inside the field, using Dash, then revealed briefly | Render comparison before, during and after the grant. Zero Hider leakage |
| Three | Five-person match. One Beast and Hiders with Dash, Angel, Self-Destruct and Flashbang. Use repeated matches for incompatible role combinations | Per-actor HP, warning and escape timing, interrupted blast, blackout with live ticks and a clean result |
| Four | Touch device with two thumbs, then controller and desktop. Alternate Gun and Flash Step in consecutive matches | Real camera response, no stuck fire, Dash reach and cooldown visibility, input cleanup |
| Five | Full 180-second Hunt plus at least ten repeated round lifecycles including interruptions | Object and connection counts, no leftover vision, stale ring, leaked speed or unexpected death |
| Six | King duel running independently beside ordinary game | No field bleed, accidental equipment, extras or progress contamination |

Use independent clients for visibility. A local camera switch alone cannot prove what a second player receives. Preserve actual hardware evidence separately from emulator results. Check phone portrait if supported, small landscape and tablet safe areas. Log resolution, FPS, camera mode and device type. Do not fabricate physical phone coverage.

## Balance and performance

Record first acquisition time, time in radius, legal escapes, mean duration of pursuits, repeated exit behavior, nearest safe obstacle, Dash success by map and attempted crossings rejected. A base 16 Hider moves 16 studs per second and a base 16 Flash Step Beast moves 24 before buffs. In a straight line its 8 studs/s advantage closes a 20-stud gap in 2.5 seconds. A Dash from the exact center may finish on the inclusive 20-stud boundary. The button is an escape opportunity, not a guarantee. Check this physically on the moving Beast. Preserve the requested speed, damage and prices. Tune optional distance, ring size, visibility falloff and cooldown only with reported evidence.

Capture baseline and V7 frame timings on the same device. Compare timed broad-phase queries, raycast counts, moving group updates, connection counts and effect budgets. Limit work by current participants and active fields. Avoid scanning all map descendants every frame. No per-frame network spam, dropped inputs, persistent growth, missed exact hits or player-revealing VFX. Reproduce under network delay and streaming. Observe that a late client sees only the remaining status.

Verify every applicable QA ID. Block production if critical evidence for safety, movement, secrecy, purchases or round correctness is missing. An unresolved exterior escape, hidden Hider visible to Beast, double charge, health reset exploit, deadlock or permanent controls bug is release-blocking. Preserve evidence for all failures. In local mode deliver a complete candidate and stop before remote actions.
