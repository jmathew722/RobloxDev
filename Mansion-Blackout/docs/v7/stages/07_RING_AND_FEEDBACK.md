# 07 • The visible field and fair feedback

## Art and positioning

- [ ] Draw a client-local world ring around the actual main Beast for that Beast and every active Hider, with the same replicated radius and server-approved center. Default radius 20 studs means diameter 40. Use the existing ring renderer if possible. Show the ring continuously while the circle is active, even if no Hider is inside. No changing intensity tied to occupancy on Beast view.
- [ ] Use a narrow outer outline plus a broken inner band and a gentle inward motion so it reads differently from a V6 bomb or Flashbang. Suggested style is muted crimson with pale inner marks in ordinary vision and a white distinct double line in low-light Beast view. A paired field can use four evenly spaced glyphs and the normal field seven, indicating full-health duration, never live victim count. Make contrast and shape useful for colorblind players.
- [ ] Adaptively sample floor projections and split segments at unsupported areas, stairs and boundaries. Avoid drawing in midair across an upper landing or on ceilings. Keep the visible boundary aligned with the authoritative XZ circle at floor height. The same-floor rule continues behind internal partitions. Hide unrelated floors rather than projecting the ring onto every surface. Do not introduce body collisions or query hits.
- [ ] Interpolate the known Beast center through the existing movement presentation. Do not animate radius changes for dramatic effect if they would mislead a player about entry. For high latency, use authoritative entry/exit state for local feedback even if rendered motion has interpolation error. Verify an edge-crossing capture.

## Local health cue

A Hider inside the danger field needs to know whether to leave. Use an unobtrusive transient arc or small segmented world-safe status near their own permitted action button or lower screen, clear of both thumbs. Show remaining hits calculated as ceiling(current health units / current step) and an active one-second progress arc. Never label remaining hits as exact safe seconds for a partial interval. Use a brief indication on damage, fade after leaving and keep state ready on re-entry. If protected show shield state rather than a damage countdown. A user with no equipped action still receives the personal cue. No permanent scoreboard, roster or large health bar. No public overhead HP.

Keep the main Beast ring visually constant as hidden Hiders cross it. Use a local softened tick for victims only if the game has an authorized cue. No networked directional particle or sound on the hidden character. Respect volume and reduced motion. Gameplay can be understood with audio muted. Suppress all positional feedback under the white or black mask and rebuild from current state when it clears. Leave ordinary non-positional controls usable.

## Cost and cleanup

Pool components per viewer. Recalculate heavy ground samples at a bounded rate or when surface context changes. Update cheap transforms with the camera's visual pass. Test on a low-end mobile quality setting. Record active ring instances and connections across ten rounds. Dispose when the field owner leaves, the round ends, viewer changes or the map is retired. An interrupted transition must not leave the previous ring in a new arena.
