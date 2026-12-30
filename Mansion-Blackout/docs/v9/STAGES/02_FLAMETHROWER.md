# 02 — Flamethrower upgrade

## State timeline
At t=0 trigger pressed: enter charging, bar fills from 0 to 1 over exactly 2s; no damage before charge reaches 2s. At t=2: begin sustained firing automatically if trigger remains held and state is valid. At t=9: stop automatically, remaining bar empty, enter release-required. Continuing to hold does not auto-loop. Release then re-hold to start the next charge. If released during charging, reset; if released during active fire, cancel immediately and require a new full charge. Handle touch cancel and focus/gamepad disconnect like release.

## Combat
- Increase actual server gameplay range and matching visible reach; start at 1.5× existing range (36 studs fallback), configurable. Avoid visual/gameplay mismatch.
- Attach an original cone/stream emitter at muzzle aligned to server-valid attack aim. Use a bounded collection of overlap/raycast tests representing a spatial cone; avoid tiny single-line flame. Ensure no damage through walls or occluding solid geometry. Reuse filtered raycasts/collision groups and ignore actor/viewmodel and purely cosmetic parts.
- Deduplicate by target model each tick; only eligible living targets receive existing damage path. Do not double hit multi-part characters; no unintended team/self damage.
- Use stable tick cadence (proposed 0.15s), not render frame. No pre-charge hits, no post-expiry hits, no duplicate tasks if input repeated. Stop if actor no longer eligible.
- Query approved props in the same actual flame footprint and ignite through stage 03 API, not by deleting from raw raycast results.
- Maintain consistent hit behavior for AI, mouse, touch and gamepad. Bots must charge and hold just like players.
- Aim while firing must remain responsive but constrained by existing game rules. Never anchor damage to cosmetic first-person viewmodel position.

## Checks
At 1.99s no damage/active flame; at 2.00s eligible flame. At 8.99s from press still eligible; at 9.00s ends. Test early release, repeated start, death, swap, round end, occlusion, edge of cone, longer range vs V8, lagged client and multiple targets. Test that fire stream reach corresponds to hits.
