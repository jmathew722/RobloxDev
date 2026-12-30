# Visual and compatibility rules

## Locked gameplay baselines
- Preserve the current game and all prior systems. Specifically: V9 flame charge 2 s / active 7 s / longer reach, approved props burn gradually and restore; colored Seeker weapon visibility; longer faster dash/scythe and 15 s Sweep; distinct normal/ProBot behavior; 3 predefined ProBot Seeker presets, one valid ability per ProBot Hider.
- V10 two smaller fists with previous alternating attack motion, Hider Scream boost 4 s duration, five Hider Punch uses per round, same damage and short legal auto-target range; Angel normal and slow speeds and brightness unchanged, tap Slow toggle and interior camera containment.
- Existing Fire, Ice, Electric and default skin IDs, ownership, unlock requirements, drop rates, costs, equip rules and effects that have gameplay meaning remain unchanged. Names Inferno/Glacial/Overcharge are proposed art-direction aliases only, not data migrations or new shop items.
- Render only permitted objects/effects for each role. Do not add through-wall effects, light-based hidden target revelation, hit indicators, new aim assistance, screen-space cues or latency advantage.

## Proposed initial visual budget (verify actual devices)
| Target | Starting recommendation |
|---|---|
| Environmental PBR | 1024² default; 512² small objects; 2048² exception on prominent hero surfaces |
| Character/weapon | Reusable atlases; 1024² default, 2048² for justified hero model; lower alternatives for mobile if worth memory tradeoff |
| Material library | 16–24 semantic families initially, expand only when necessary |
| Quality modes | Low / Medium / High / Auto (Auto only if reliable device/quality signal) |
| Texture reuse | Same maps referenced for repeated parts; no per-instance asset duplication |
| Effects | Pool and cap active emitters/trails; near-distance high-tier effects and low-tier silhouettes |
| Performance goals | Aim for stable 30 FPS on representative low-end mobile and 60 FPS desktop where practical; no >10% p95 frame-time regression vs comparable V10 test without investigation |

These resolution/FPS/material-count numbers are recommendations, not Roblox hard limits or verified performance. Determine platform-supported formats/limits from current docs and test. Maintain V10 lighting/brightness and Blackout visibility; visual richness comes primarily from textures, geometry detail and controlled local effects. Any lighting change must be demonstrated not to violate visibility or brightness; no global lighting/exposure rewrite.
