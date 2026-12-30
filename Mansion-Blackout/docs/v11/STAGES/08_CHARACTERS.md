# 08 — Premium character skins (existing economy, original designs)

## Visual identity and mapping
Audit real skin registry and character rig first. Design original costumes compatible with recognizable Roblox proportions and existing avatar shape, joints and animations. Do not replace players with photorealistic humans or reuse specific existing game characters. Names below are art directions, not new inventory IDs.

| Existing entry | Proposed cosmetic look | Materials | Original FX |
|---|---|---|---|
| Default Beast / Shadow Hunter | Hooded dark hunter, layered jacket/armor, subtle accent | Matte charcoal leather, brushed metal, woven fabric | restrained idle cloth/pose, subtle equipped effects |
| Fire / Inferno | Obsidian plates with glowing ember seams | Dark stone/metal, original lava accents | limited ember motes, brief matching attack trail where permitted |
| Ice / Glacial | Faceted frost armor, frosted trim | Frosted translucent-look surfaces controlled by role | subtle frost motes, cool trails |
| Electric / Overcharge | Streamlined black armor, electric accent strips | Brushed metal, dark textile | bounded original sparks/arcs, no strobe |
| Existing Hiders | Familiar blocky characters, cleaner clothing, face and material detail | Soft textiles and original skin/cloth shading | existing role animations only |
| Any other real skin | Preserve its identity and enhance material/attachment detail | approved reusable PBR | theme-matched only where legal |

- Map existing stable skin IDs one-to-one to visual definitions. Preserve unlock requirements (including actual Fire win threshold and Ice/Electric drop/purchase values as discovered), inventory/ownership, prices, award logic, stats, hitboxes and role abilities. Do not introduce cosmetic rarity changes, new paid items or new persistent fields merely for V11.
- Build on current rig and existing animations. Model original hood/armor/cloth accessories with appropriate pivots, attachments, joints, UV atlas, consistent scale and weighted deformation where applicable. Prefer lower mesh counts and accessory geometry that is massless, noncolliding/nonqueryable and doesn't affect reach/camera. No oversized shoulder/wings or transparent skins that make actors harder to notice.
- Use approved material instances/SurfaceAppearance on meshes, skin-specific color maps and normal/roughness maps. Keep face readability, hands coordinated with weapon and overall silhouette. Avoid real human likeness, unlicensed faces, additive world lights and hidden information leaks. Do not use another game's costume as a template.
- SkinVisualRegistry resolves existing equipped skin ID + role + local quality to permitted assets. Server keeps existing ownership verification; client cannot grant ownership or impersonate via local selection. Use existing equip/preview flow, fallback valid default if asset unavailable. If shop already shows thumbnails/preview, update approved cosmetic preview images/models only, not catalog data or selection.
- Add original idle animation embellishments (subtle cloak sway, armor settling) if they don't change gameplay movement or exposure. Maintain existing run, jump, attack tracks/animation cadence; do not make a skin more difficult to hit or identify. No skin-specific damage/hit effects unless existing.
- Coordinate skin weapons and Angel separately in stages 09/10. Verify existing V10 dual fists skin color and two arms visually match character. Validate all skins on authorized devices, in Hider/Seeker/spectator views, equip/swap/rejoin/respawn, skin inventory round-trip; no duplicate accessories, missing textures or role leaks.
