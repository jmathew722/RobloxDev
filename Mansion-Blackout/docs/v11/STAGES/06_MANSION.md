# 06 — Mansion-wide environment realism

Apply curated material registry consistently in all current layouts, beginning with test room/representative hallway. Preserve actual collision geometry and maps.

- Walls: dark walnut/oak panels where existing design fits; neutral plaster/stone elsewhere; tasteful optional trim/baseboards with original lightweight geometry only where it cannot obscure routes or interaction. Preserve visually readable edges and wall silhouettes in blackout.
- Floors: parquet/herringbone where wood, marble/stone for entry/large formal spaces if consistent with source layout; tile patterns at human scale and clean transitions between rooms. No incorrect texture stretching across huge parts, visible seams, z-fighting or overdone reflectivity. Preserve floor material physics and footsteps rules.
- Stairs, ceilings, windows, doors: continuous matching wood/stone/metal, no changed opening widths or colliders; retain Angel opaque boundary treatment, no new void/exterior sightlines. Exterior structures remain protected/nonburnable. Do not create an entirely new floor plan or outside area.
- Use neutral, physically plausible PBR values and original accents; no heavy global shadows/bloom/exposure/brightness changes, per V10. Local cosmetic lights only if existing visibility rules allow and measured harmless. Do not introduce moving shadows that leak Hider locations.
- Validate each surface at typical Seeker/Hider camera distances and mobile settings. Review color consistency, seam scale, wall occlusion, floors/roof, map route distances and chase performance. Keep materials consistent across repeated map instances and reset. Add map coverage report of semantic material assignments and existing fallback count.
- Capture before/after hallway, library, stairs, entry and other actual rooms across small/medium/large variants when Studio available. Report any unresolved visual import rather than substituting unrelated images.
