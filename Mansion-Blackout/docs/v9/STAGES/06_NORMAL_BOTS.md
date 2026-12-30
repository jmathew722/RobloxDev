# 06 — Nerf normal bot Seekers

The current normal bot Seeker feels too precise, especially when Hiders cross the proximity circle. Make it resemble an imperfect human searching and making guesses, not a tracking turret. Do not simply reduce damage or globally nerf all AI/game weapons.

## Perception and search
- Use explicit observations with source, observed area/bearing, timestamp, uncertainty and expiration. Legal sources: existing proximity cue, allowed pulse, valid line-of-sight/visibility per role, permitted game feedback. A hidden target's actual live position must never feed aiming or pursuit decisions.
- Crossing circle triggers awareness, not instant target acquisition. Queue randomized reaction delay (initial 0.7–1.3s), then choose a search direction or nearby plausible sector. If proximity gives only a boolean, sample a bearing broadly; do not derive exact direction from hidden coordinates.
- Sample aim in reachable plausible areas, take imperfect bursts or occasional speculative shots; use randomized offsets and search pauses. For a legally visible target, allow aiming with lagged observation, angle error (~8–18° initial) and limited turn rate; no lock-on snap. If evidence expires, resume patrol/search. Do not fire regardless of game constraints.
- Aim errors must vary per decision/session, not a fixed offset players can exploit. Add configurable deliberate misses/hesitation and decision interval. Avoid spam; use existing ammo, weapon charge and cooldown logic. Keep the bot capable of winning; do not force every shot to miss.
- Separate normal-bot tuning from ProBot profile. Normal Hiders retain existing behavior unless shared bug requires repair.

## Acceptance instrumentation
Under controlled seeded simulation, log evidence source, delay, chosen bearing, shot count and hit outcome without exposing hidden targets to selection logic. Run at least 50 qualifying decisions in repeatable scenarios when tooling supports it; report observed direction variation, immediate snap count (must be 0), and compare hit-rate/latency to baseline. Human playtest must show more fair escapes and believable searching. Do not invent numerical results if environment unavailable.
