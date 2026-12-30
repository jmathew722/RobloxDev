# 05 • Spatial fields and warnings

## One spatial definition

Compute placement from the accepted actor's current grounded server pose. Validate active map bounds and support underfoot. Resolve stairs and mezzanines using the map's real playable floor/zone metadata. On ramps assign a stable continuous zone to adjacent walkable segments where possible. If no metadata exists, add explicit per-map volume assignments and tests at boundaries. Never allow an upstairs player directly over the marker to count. Reject ambiguous or invalid placements before spending use. Static markers on disappearing props are unsafe, so require an underlying stable playable floor. Use fixed world center, validated floor ID and horizontal radius. No attachment to a moving limb.

For each candidate require same encounter, map instance, relevant role and valid character generation. Evaluate squared horizontal distance using the authoritative root center, dx² + dz² ≤ radius². Match nominal radius exactly. No accessory, humanoid scale, Skull, wall penetration bonus or previous occupancy extends the boundary. Ordinary internal walls do not stop these radial effects. Keep this rule visible in test notes. Intersect the visual footprint with playable extent where needed without changing eligibility. The floor directly below the same center is a separate domain.

## Device scheduling

At a maximum of five participants a simple bounded scan of roster entries is enough. Use the existing simulation heartbeat and an authoritative absolute clock. Avoid whole-workspace descendant searches, unbounded remote streams and individual wait loops. Compare actual status on each simulation update. Send state on transition or repair, never send every timer frame. Maintain distinct cleanup handles per device. Despawning one marker cannot clear a concurrent indicator.

- Bomb from acceptance to expiry shows a medium amber broken ring to eligible Hiders, a fixed symbol at the source and remaining seconds. Mark the owner distinctly. Conceal that source from the main Beast and Mini until the final three seconds unless a separate V5 reveal is valid. Main Beast slow can occur earlier. Before reveal no spatial countdown sound, billboard, attachment or replicated visual gives away its center.
- In the final three seconds grant a timed planter outline to the main Beast and show ring, location and countdown. Respect the existing black world and use white high-contrast linework. End only this grant when interrupted. Do not remove unrelated scan or Mini Alert grants.
- Flash shows the larger cool double outline and radial sweep immediately to match actors including Beast. Show the fixed device and timer, never reveal a moving caster's body or live direction. Render difference clearly without relying on hue alone.
- During blackout or whiteout suppress every world marker locally while actual clocks, input and legal actions continue. Never extend a warning that elapsed under a mask. Avoid exact spatial audio on a concealed bomb. Honor existing sound levels and mute preferences.

## Local rendering

Use non-colliding, non-queryable, non-touching original effects on each eligible client. Follow project styling and pooling. Ground a thin segmented ring slightly above the floor with stable normals. Compare diameter to 36 and 52 studs at default settings. For wall-separated sections keep the edge legible without clipping onto the floor above. Use a radial shrinking time arc with integer seconds rounded upward while positive. Destroy all visuals on a terminal event. Contacts and targeting never rely on a visual part or Touched.

Check multiple fields in the same area, teleports out before burst, streaming-enabled clients, one client joining late, adjacent rooms and parallel Practice or duel scenes. Verify no early marker is visible in the Beast's replicated visual state.
