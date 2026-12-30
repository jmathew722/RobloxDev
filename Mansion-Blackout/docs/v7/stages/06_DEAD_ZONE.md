# 06 • Dead Zone server simulation

## Activate

At roster lock confirm the real main Beast, effective weapon and selected circle. On active Hunt create a single passive field for each eligible encounter. Never create one per limb, client, model or observer. It follows the current server-approved root and expires on loss of the main Beast, phase end or a terminal result. No additional attack or hold button. Keep the existing standard active abilities independent. No default speed boost, entry freeze or target visibility in this circle.

Use an integer 28-unit health representation or an equivalent normalized ledger. Route all reductions through the current authoritative outcome owner. Health remaining is 28 minus 4 per ordinary full second or 7 per paired full second. Clamp to zero. Damage is always a fixed fraction of maximum health. Never subtract a fraction of remaining health. Do not reset the main Beast punch pool. If the project has Humanoid auto-regeneration, prevent that regeneration from bypassing the Hider ledger for this mode without changing other modes.

## Eligibility and clocks

For each living Hider in the same encounter compute eligibility from accepted server poses, matching resolved floor, valid live role, active Hunt, absence of Protect and distance. Measure dx² + dz² ≤ 400 at the default radius. Ignore model bounding boxes and accessories. Include the exact edge. No line-of-sight test through same-floor partitions. No upstairs spill. Exclude the Beast, Mini, Angel, eliminated players, spectators and other arenas. Apply equally to human and bot Hiders. Spawn grace only follows an existing documented gameplay protection rule.

| Transition | Action |
|---|---|
| Outside to eligible at t | Set start=t and first due=t+1. No entry damage |
| Still eligible at due | Apply one loss at that exact server instant. Advance due by 1, independent of frame length |
| Leaves before or exactly at due | No tick at that due if outside at the sampled instant. Clear start and due. Keep remaining HP |
| Shield begins | Clear exposure. Store no debt. Treat immunity as a gap |
| Shield ends while inside | Start a new uninterrupted second at that time |
| Death, conversion, forfeit, generation change | Unregister exposure immediately, clear only this actor's owned transient data |
| No more living Hiders | Evaluate the authoritative win once after the current damage batch |

## Implementation detail

1. Sample all participants using the existing server simulation. At most four ordinary Hider targets exist. Avoid workspace-wide queries, per-actor wait loops, damage from Touched, client clocks or a global once-a-second tick. Each entrant has an independent origin and due time. For stability use elapsed milliseconds or a tested equivalent with exact second boundaries.
2. Maintain a short pose and state history across simulation steps. Feed transitions at shield, role, teleport, dash and map changes. For fast accepted paths, split at floor or obstacle transitions and use relative motion. On a continuous linear segment solve the threshold crossing of squared XZ distance against radius². A constant relative position needs no division. A tangential touch lasting zero seconds earns no tick. Never interpolate across teleport or invalidated character generations. When history is missing, avoid inventing unproven exposure.
3. Merge due ticks in time order with stage 01. At a late heartbeat evaluate each earlier due time against the corresponding valid history. Compute due losses from exact boundaries and advance the original due time. Do not inflict catch-up hits merely because a Hider happens to be inside now. Stop at a shield, gap, terminal instant, generation loss or HP zero. At full scale at most seven hits can defeat a fresh Hider.
4. For simultaneous due times build a distinct affected set from a stable snapshot. Apply all reductions to eligible identities, route zero-health transitions as Beast damage, handle Angel conversion, then resolve once. Defer cosmetic events and physical avatar deaths until after logical state mutation. Store receipt identity per encounter, exposure generation, actor and due index so replay cannot duplicate damage.
5. Send the current Hider only their own remaining health and exposure state. Derive UI countdown locally from authoritative timestamps. No reliable remote flood each heartbeat. Do not send target count, center-to-target vector, actor identity or a precise damage ping to the main Beast.

## Clock examples

A enters at 12.35, B at 12.90. At 13.35 only A has lost a step. Both are down one step by 13.90. A normal A at 19.35 is eliminated, B remains until 19.90. With Flash Step they would finish at 16.35 and 16.90 respectively. If B exits at 13.89, a first tick at 13.90 is illegal. A Hider with a shield from 14.0 to 19.0 restarts at 19.0 and cannot take the next hit before 20.0.

Test both current Hider human and NPC damage with no attack input from the Beast. Changing profile ownership mid-round cannot change damage. Normal instant-kill weapons continue to eliminate an unprotected Hider even after a single nonlethal tick.
