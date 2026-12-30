# V7 implementation contract

## Scope and order

Start with START_HERE.md. Use the creator's current selected mode throughout. If no mode is chosen, inspect only. Source folders, place files, Git metadata and unrelated work in earlier local versions stay unchanged. Only run full release when the user explicitly selects that mode. Keep incoming repo instructions. Match actual conventions and installed tool versions. Do not assume a repo, game ID, remote, deployment pipeline, file structure, model name, physics service wrapper or authoritative release branch from this brief.

## First implementation priority • Simultaneous mobile movement, aiming and shooting

Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation. Full instructions are in the mobile section of stages/00_AUDIT.md. If phone access is missing, continue the rest of the work and keep phone verification pending.

## Desired player experience

The Beast silently crosses interior walls at 1.5× speed, sees a clearer mansion, walks upstairs and cannot attack with Flash Step. The environment alone becomes easier to read. A visible medium Dead Zone ring deals timed damage to Hiders. Its faster rate comes only from the confirmed Flash Step pairing. A Hider equips Dash in the one Taunt slot and crosses at most one obstacle in a medium forward burst. Everyone understands what happened on touch, desktop and controller.

## Delivery rules

- Read RULES.md and the entire numbered sequence before changes. Where the current project differs from the assumed V6 baseline, preserve existing behavior outside explicit changes and record missing dependencies. Use real source as authoritative for paths and integration. Keep unrelated missing historical features out of this release. If only instructions are present, never manufacture a replacement game and call it the user's build.
- Map responsibilities to existing owners. Keep a single round authority, authoritative character movement path, camera stack, economy writer, damage resolver and result pipeline. Add tested adapters around actual controls instead of introducing competing loops or global overrides. New modules must be loaded and reachable in the built place.
- Before wiring combat, demonstrate a small playable path through a partition, upstairs and beside another player whose normal collision remains intact. Then prove concealment, timed health, radius rendering, pairing and Dash. Include mobile play.
- Treat client input as requests. Server validates current role, ownership, phase, encounter, allowed equipment, time, life, movement and legal geometry. Do not rely on client-supplied targets, damage, position, map tags, cooldowns or counts. Grant no permanent testing rights. Keep test fixtures and debug state out of production.
- Preserve 180-second Hunt, map selection, one main Beast, existing powers, skins, progression, effects, bot practice, isolation of King's Challenge, personal avatar rules, V6 mobile firing, original audio and action-only match interface. No new paid product.
- Use STATUS.md as the initial docs/V7_STATUS.md in the separate copy. Record discoveries in docs/V7_MAPPING.md and tests in docs/V7_TEST_RESULTS.md. Write down actual before and after behavior. Keep failed attempts with their precise fix and rerun. Resume only in the selected mode.
- Use the portable tests for calculations and transition examples. Replace the filesystem harness with project tests for Roblox. Run the actual integrated checks. Preserve existing test workflows. Do not count simulation assertions as live engine, device or publication results.
- Work through every available task. If a device, build, permission or actual place is missing, continue independent tasks, state exactly what remains unverified and avoid unsupported success claims.

## Completion evidence

Return the independent root and baseline, changed files and mapped services, final tuning values, observed tests split by environment, remaining blockers, release artifact and revision, remote branch and verified SHA, CI/review state, Roblox creator/universe/place/version, live smoke result and rollback plan. A local file save, generated notes or Git push does not establish Roblox publication.
