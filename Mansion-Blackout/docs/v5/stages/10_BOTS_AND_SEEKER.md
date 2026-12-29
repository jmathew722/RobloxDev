# 10 | Repair Hider NPCs and allow a human Seeker

## Lobby selection

Keep V3 Add Bot and Remove Bot, with the actual combined roster capped at five. When at least one bot is queued show **Play as Seeker** prominently before the round locks. Support Auto and Play as Hider too. This must work for ordinary players in bot Practice without a developer flag. With one human and bots, a Seeker request guarantees the human is the only main Beast. If the human selects Hider, choose a bot Beast. With several humans retain the first valid Seeker reservation, show the reserved slot to peers and let its holder clear it. If that user leaves, free the reservation. If no one reserves and everyone wants Hider, use an available bot. Otherwise use existing fair selection across eligible Auto choices.

Validate sender, lobby phase and queue on the server. Recheck at lock. Human players always displace bots before lock. If the last bot is displaced, cancel the Practice preference, inform requesters and use normal random assignment in Standard. Never allow a forced human Beast in a qualifying round. Lock the selected role for exactly one round, with humans given the usual loadout, stats and permissions. Clear reservation after use. One human + two bots selects Compact, one + three Medium, one + four LargerMedium. Late join spectates the locked round. Destroy pending jobs when the last human leaves.

## Make NPCs actually move

The acceptance criterion is observable translation, cover choice, fleeing and recovery. An animation, incremented lobby counter or repeated successful path computation alone is insufficient.

1. Check actual rig. All required joints and Humanoid, root, support collision and movement states exist. Root and accessories cannot be welded to anchored geometry. Clear staging locks at the correct phase. Confirm movement writer supplies a positive speed outside Freeze. Grant server physics ownership where appropriate for NPC assemblies. Inspect actual root position on server and independent observer.
2. Verify lifecycle. Register the actor before starting its brain. Launch exactly one active brain per actor generation. Start HideGrace movement immediately for Hiders. Releasing the Beast cannot invalidate the Hider loop by replacing a phase token. Rebind the correct hunt context on transition. Trace stop reasons explicitly.
3. Validate map metadata. Each room supplies accessible cover anchors, exit connections, alternate safe waypoints, route links and floor IDs. Raycast for floor support and actor clearance. Distinguish world bounds, closed doors and destroyed doorways. Reject anchors inside solids or a different encounter. Author missing anchors on all three maps.
4. Compute a reachable path using current supported PathfindingService and Humanoid movement or existing equivalent. Match agent radius/height to actual body. Skip the initial near-identical waypoint, emit jump only where required, advance on real arrival, handle blocked ahead and failed movement. Do not reset MoveTo to the same location each frame. Reject outdated path results after actor, goal or map revision changes.
5. Measure displacement toward the current waypoint. If moving but under one stud of progress over about 2 seconds, recheck freeze and obstruction, recompute a short alternative, then choose a different reachable cover if needed. Distinguish legitimate hiding from a stuck route. A bot that cannot move after bounded retries emits a diagnostic failure with map/room/anchor and returns to a valid connected goal. Do not teleport during play or treat AI failure as a valid Beast tag.
6. Use an update budget. Initial proposal four decision ticks per second per bot, one route request in flight per actor and at least 0.75s between routine recomputations. Stagger starts and coalesce repeated wall changes. Pause locomotion and deadlines while frozen as appropriate, then recompute from current position. Cancel paths, callbacks and action loops at actor cleanup.

## Hider decisions

| State | Decision | Exit |
|---|---|---|
| Spawn | Find reachable cover, avoid choosing a teammate's occupied spot | Valid path → Move |
| Move | Follow waypoint path, monitor legitimate danger and progress | Arrive → Hide, danger → Flee, stuck → Recover |
| Hide | Pause in real cover for a short varied interval. Look toward route exits | Reposition after 3–7s if useful or flee when threatened |
| Flee | Choose an exit using last seen Beast location and own danger state. Prefer a sight break and an alternate room | Safety → new cover, blocked → Recover |
| Frozen | Stop movement, suppress goal dispatch and action spam | Actual thaw → reconsider |
| Recover | Validate new nearby point, then reconnect to cover graph | Successful move or bounded diagnostic failure |
| Removed | Stop brain and clear reservations | No further activity |

Score hiding spots from reachable path cost, visual cover, two available exits, recent reuse and teammate occupancy. Use a bounded sample of candidates so all bots do not choose the same best point. No global position knowledge through walls. Use normal Hider line of sight, own circle alert, authorized visible cues and short last-known memory. Simulate role-specific Hider actions under explicitly selected Practice presets for QA. Default Hider bots can focus on hiding and fleeing. No profile, skin roll or purchase system for NPCs.

## Beast AI

Retain V4 blind rules in ordinary Practice. Patrol the navigable map, react to generic proximity, use manual scan at legal cadence and benefit from active Scream and Mini grants only during valid windows. Separate the perception interface from authoritative target validation. A bot brain should never receive a list of all hidden Hider positions merely to compute an aim direction. Retain short last-known information without tracking after expiry. In the King's Challenge only, use the distinct robot rules from stage 06. Isolate its tag ledger, target list and camera permissions.

## Demonstrate the repair

Run one human Seeker and two, three and four Hider bots. For each, record initial position, cumulative distance while moving, distinct visited anchors, chase response delay, route failures and eventual recovery. Start with an 8-stud movement target within ten seconds for unobstructed fixtures. During a threat test measure a response within about one second after legal observation, excluding frozen time. Inspect a genuine hide pause, blocked route, stairs, doorway and a newly destroyed passage. Test movement after a two-second freeze, after repeated rounds and after a human joins before lock. If a bot is still stationary, attach a trace of decision state, actual speed, path result and last valid step to the defect report.
