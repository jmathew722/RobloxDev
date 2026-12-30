# 07 — ProBots: smarter imperfect NPCs

## Architecture and spawn
Introduce a distinct normal/pro skill profile in the existing NPC service rather than fork the entire bot code. Both profiles use shared observation, navigation, combat, round participation and cleanup. Use existing bot selection/fill controls to expose ProBot choice; if no selection exists, introduce a backward-compatible config or explicit admin/test setting with normal as default. Do not silently replace all normal bots or increase maximum players. Show type in existing lobby/scoreboard labels if compatible. No persistent player progression from per-round NPC loadouts.

Use role-specific states or utility scoring with clear transitions:
- Seekers: patrol → investigate → search → engage → reposition → recover. 
- Hiders: explore → hide → evade → recover → relocate. 
- Decision loop lower frequency than physics, jittered to avoid synchronized bots. One path request at a time, timeouts and fallback steering, no per-frame path recomputes. Cancel paths and actions on state/round/actor change.
- Use injectable RNG for repeatable testing and live independent randomness. Probabilistic choices, limited memory, imperfect observations, reaction delays and aim error. Avoid omniscience, teleporting, hidden data, unlimited abilities, cooldown cheating or superhuman target lock.
- Difficulty target is an intended human perception of 7.5–8/10; actual skill is adjusted via playtest. Do not claim a validated score without evidence.

## ProBot Seeker: exactly three predefined loadouts
Resolve actual weapon/ability slots in stage 00. Register exactly three hand-reviewed, legal presets using valid existing IDs/config; assign one randomly at round start/equip and keep stable during the round. Do not create new items merely to fit these examples. Proposed archetypes:
1. **Pressure:** Flamethrower + Sweep and legal mobility/vision slots if supported. Prefer sustained area denial and investigate recent evidence; charge behind cover if sensible.
2. **Pursuit:** Scythe + existing legal dash/pulse or mobility slots; use fast closed-distance actions when a valid target or evidence supports it.
3. **Balanced:** Existing ranged or default weapon + Pulse/Sweep or existing legal balanced abilities. Use methodical search and bursts.
If slot restrictions make a pairing illegal choose the closest valid existing alternatives and record actual IDs. No additional fourth preset, per-frame swapping, arbitrary random gear or bypass of round rules. Enforce role and registry validation; prove all three can be selected with controlled RNG.
- Use better patrol coverage, recent evidence weighting, route prediction based on observed movement only, wall-aware repositioning, tactical pulse/sweep usage, and cooldown/resource awareness. No aim at actual hidden position.
- Proposed reaction 0.25–0.65s and imperfect aim 3–10° based on legal observations; still varied speculative sectors when target unclear, nonzero decision latency, no perfect aim. A stronger bot should be smarter through decisions and movement, not cheating.
- Use the human combat API, 2s flame charge, 7s active, dash collision and 15s Sweep; plan within constraints. Cancel/redirect safely if conditions change.

## ProBot Hider: exactly one ability
- At round initialization choose one valid existing Hider ability from permitted registry options. If the game has permanent Taunt Roles (Shout/Punch), use only abilities legal in the assigned role/round. Do not grant permanent ownership or multiple abilities; clear temporary grants after round. Handle duplicate initialization idempotently.
- If Seeker visibly identifiable or sufficiently near under allowed threat sensing, immediately prioritize evasion after realistic reaction. Estimate threat from observed direction/area and choose reachable route that increases separation, breaks LOS, avoids dead ends and moves toward cover. If only proximity boolean exists, sample safe routes without precise unseen coordinates.
- Consider noise, map chokepoints and recent threats from available observations. Reroute when stuck or cover burns. Keep safe distances and avoid running directly toward observed Seeker except legitimate escape route necessity.
- Use assigned ability for tactical escape/defense when legal, not on a fixed cooldown spam loop; e.g., shout only if escape value outweighs reveal risk, punch only if cornered and in legal range. Preserve existing mechanics. If no threat, hide/relocate with randomized timing rather than endlessly running.
- Handle LOS loss with short memory; gradually stop fleeing and resume hiding if safe. Bots must not know future Seeker movements or concealed positions.
- Test one ability only, actual evasion in visible/proximity scenarios, no omniscient pursuit/evasion, recover after LOS breaks, obstacles, burning cover, and stable round cleanup.

## Performance and difficulty verification
Compare normal/pro in identical seeded map scenarios (search, chase, evasion, disabled LOS, obstacle). ProBot should generally react faster, choose more plausible routes, use abilities better and outperform normal without perfect tracking. Log decision stats and path recomputes. With Studio, run controlled five-actor mixed rounds and solicit playtester difficulty assessment; tune constants rather than introducing cheats.
