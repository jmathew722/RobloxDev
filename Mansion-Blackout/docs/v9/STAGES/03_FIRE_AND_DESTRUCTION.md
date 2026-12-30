# 03 — Visible fire and destructible decor

## Fire rendering
The Seeker's blackout effect must not reduce their own fire to a white outline or hide it. Hiders and permitted spectators must see ongoing fire in world space. Preserve blackout for everything else; this change must not illuminate/reveal hidden Hiders through walls or change the Pulse rules.
- Build a fire stream with orange/red/yellow particles, short translucent core, fading sparks and subtle smoke. Use existing original assets if available. Match actual attack direction, range, start and stop. Optional attached sounds only if present/authorized; no new music required.
- Apply viewmodel effects locally for responsiveness; server-confirmed activation drives world effects. No duplicate first-person/world stream overlapping on the owner camera. Respect vision layering and occlusion. Keep other players from seeing ghost flames after stop.
- Inspect how blackout is implemented (Highlight, lighting, viewport, post-processing, etc.). Use supported rendering paths to selectively exempt the weapon/fire; never turn off vision for the whole scene. If a local proxy is needed, it must display only own permitted effects, not invisible world targets.
- Pool or reuse emitters; bound particles, lights and emit rate. Avoid world-lighting that reveals more geometry than intended. Make mobile-friendly quality fallback without losing charge/attack feedback.

## Burnable props
- Explicit opt-in only using existing tag/attribute system or a dedicated CollectionService tag (e.g. V9Burnable). Tag approved bushes, nonstructural decorative bookshelves, loose crates/furniture, etc., per map audit. A name match alone cannot authorize destruction.
- Reject structural walls, load-bearing pieces, floors, ceilings, doors critical to navigation, spawn/objective items, map boundaries and player models even if tagged accidentally. Separate decorative prop model from structural descendants; if inseparable, skip and log.
- Registry maps tagged parts to canonical prop model; one burn state per prop: unburned → burning → removed. On first valid hit, server marks ignited and broadcasts a timestamp. Burn proceeds visually (glow, char, smoke, shrinking/fading if suitable), then server removes or disables the entire approved prop at completion (~2.5s default). No instant disappearance at first contact. Repeated contact must not duplicate timers or reset ignition indefinitely.
- Disable collision/query only at intended final stage (or controlled late fade), not early enough to allow weird traversal. Update pathfinding behavior to allow newly opened cover routes. Respect floor/support and avoid physics debris hazards.
- On round reset restore every approved prop from clean map template/state. Cancel old-generation burn tasks before newly cloned props appear. Never permanently mutate source templates or save burning to player data.
- Late-joining/spectating clients receive current burn state and render correct progression; replicate gameplay removal server-side. No client-triggered direct deletion remote.
- Test bush/bookshelf removal, repeated hits, partial models, blocked wall behind prop, structural tag mistake, round reset, concurrent flames, memory/instance cleanup.
