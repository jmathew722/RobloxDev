# 03 — Adaptive mansion, Hunter vision, scan and proximity circle

## 1. Map selection
3 players = Compact; 4 = Medium; 5 = LargerMedium. The locked roster count includes Hunter. Select at roster lock, not live player count later. Use original mansion kit pieces and style from V1 when present. Do not copy another game's level or assets. The old V1 design proposed 240×180 studs, two floors plus basement and 26+ areas; V2 must feel substantially smaller than that and than the actual oversized map.

### Proposed initial sizing and playtest targets
Map numbers are working blockout dimensions, excluding lobby/holding room; choose slightly different dimensions if actual V1 geometry and movement require it. Never uniformly scale furniture, doors, stairs or characters; reduce traversable wings and room count.
| Locked roster | Variant | Approx footprint | Active floors | Distinct rooms (not counting connectors) | Typical farthest connected spawn route at 16 studs/s (target, not measured) |
|---:|---|---|---:|---:|---|
| 3 | Compact | 85×65 studs | 1 | 6–8 | ~6–10 s |
| 4 | Medium | 115×85 studs | 1 plus small accessible upper wing if layout needs | 10–12 | ~10–15 s |
| 5 | LargerMedium | 145×105 studs | 2 compact levels | 14–17 | ~14–20 s |

Test actual walking route length, not Euclidean footprint. These are tuning targets, not claims measured in the game. If actual V1 is already smaller than a proposed footprint, reduce accordingly so all V2 variants are appropriately sized; document dimensions and route timings. Limit long empty halls/isolated wings. For 3 players the Hunter should be able to sweep areas within the 180-second game; Hiders still have meaningful cover and escape loops. 5-player layout remains larger-medium, not V1 huge.

### Room and route concept examples
Use existing original mansion pieces; illustrative adjacency, not a mandate to copy exact arrangement. Each layout contains at least one navigable loop, more than one approach into major central areas, cover in all major rooms, a few intentional short dead-end hide spots, legitimate stairs where needed.

**Compact (7 rooms):** Entry/Foyer — West Parlor — Library — Rear Study — Service Hall — Kitchen — Dining Room — Foyer loop; Library↔Study shortcut as geometry allows. Clearly distinct cover (sofas/bookshelves/cabinets). No basement/unused upstairs. Hider Spawn candidates at opposite rooms, Hunter staging separate. Hall is a named connector zone when not a room.
**Medium (11 rooms):** Foyer, Parlor, Library, Study, Dining, Kitchen, Pantry, Conservatory, Music Room, Gallery, Guest Room. Two circulation loops, at least two cross-wing shortcuts; if upper wing is used, provide safe stair and route alternatives or keep key areas on one floor to reduce chase dead ends.
**LargerMedium (15 rooms):** Ground: Foyer, Parlor, Dining, Kitchen, Pantry, Library, Study, Conservatory, Gallery. Upper compact wing: Music Room, Master Bedroom, Guest Room, Dressing Room, Game Room, Upper Lounge. Two usable vertical connections; no decorative inaccessible floors or huge empty basement. Keep escape/hide routes distinct.

### Map manifest
```luau
type RoomDefinition = {
    id: string, name: string, floorId: string,
    kind: "Room" | "Connector" | "Staging" | "Lobby",
    bounds: { {cframe: CFrame, size: Vector3} }, -- compound nonoverlap interior volumes
    adjacency: {string}, 
    spawnIds: {string},
}
type MapDefinition = {
    id: "Compact" | "Medium" | "LargerMedium",
    playerCount: number, roomDefinitions: {RoomDefinition},
    hiderSpawnIds: {string}, hunterSpawnId: string,
    hunterHoldingSpawnId: string,
}
```
Actual definitions can be generated in Luau or read from tagged Studio models. RoomBounds represent usable interior and partition membership, not loose axis-aligned boxes including adjacent rooms/floors. Tag/attribute geometry as current architecture permits: `VisionGeometry`, `VisionOccluder`, `ShotBlocker`, `RoomVolume`, `FloorId`, `RoomId`, `MapVariantId`, `HiderSpawn`, `HunterSpawn`, `StagingSpawn`. All room metadata server-owned. Do not let client-provided attributes determine hit/room validity. Visual and collision geometry may differ but must align at shot/occlusion tolerances.

### Room/floor membership (critical for Scythe)
- Server computes position of current active HumanoidRootPart (or trusted existing character root). Resolve using pre-indexed volumes or bounded spatial queries; transform position into each oriented room volume's local coordinates with CFrame and compare half-extents. For compound rooms, membership in any interior box of room is sufficient. Avoid accidental overlap; define deterministic half-open boundary or explicit doorway connector.
- Adjacent rooms, thresholds and stairs have distinct connector volumes or documented tie-break rules. **RoomSweep is valid only in a real `Room`**. In a Connector, doorway boundary, Lobby, Staging, unknown volume, or out-of-map region, refuse action without consuming ability cooldown and show "Enter a room." During windup require same authoritative room at resolution or cancel (cooldown policy in combat spec).
- Floor volumes/layer tags disambiguate vertical positions; never treat an upper Hider as same room due to shared X/Z. Design stairs with explicit floor transition zones; choose floor consistently while moving. Room membership must not be based on camera, name labels or nearest room center.
- Use same room ID for audio telegraph recipients and Scythe hit calculation; unknown membership fails closed (do not eliminate).
- Cover can be in same room; RoomSweep may tag a Hider behind furniture within that exact room by design. Adjacent rooms or another floor are never affected.

### Physical layout validation
Before cloning/releasing: required map variant exists and correct player count; room IDs unique, no harmful overlapping membership, valid floor IDs, adjacency graph connected, enough nonintersecting valid Hider spawns (2/3/4) separated from holding area, doors passable, stairs walkable, blockers aligned, no outside route, no trap spawns. MapValidator must report failures with specific room IDs/parts. Manual Studio walking tests verify collision/route loops, hiding behind props, no tall jump exploit, ring visible where intended, scan floor labels and room boundaries. A static graph cannot prove walkability.

Hold Hunter in valid staging room through hide phase, with weapon/scan disabled. Position Hiders in distinct valid areas, not all in one room; no spawn directly exposed to Hunter release. Enable only this map's active collision, cover, spawns, outline proxies and room membership. Old inactive wings live only in templates/unselected assets, not Workspace or active room list. Lobby remains separate and readable. Destroy/return old map safely after round; reset dynamic doors and props.

## 2. Hunter normal perception — signature design
The user explicitly likes the existing Hunter visual style. Preserve successful environment rendering: black canvas, crisp white outlines of walls, furniture, doors, stairs; existing camera navigation, style and scale if good. Do not replace with generic full-color dark filter or redesign Hunter HUD unnecessarily. Change only what is required for absolute baseline Hider invisibility, cleaner scan/ring feedback and controls.

**Critical baseline:** active Hunter must not see any Hider at any distance, line of sight or room. Unlike V1, even a visible Hider standing one stud away is visually absent. Do not show white avatar silhouettes, nameplates, healthbars, Billboards, accessories, tools, body parts, clothing decals, face textures, particles/trails, shadows, reflections, glows, highlights, missed-attack target markers, hitbox debugging or carried-object traces. The Hunter can still navigate geometry, collide/move according to game rules, shoot blind, and use generic proximity and scan. Do not reveal normal bodies or exact position just because an attack hit/missed. Elimination feedback may say "Hider tagged" and decrement count; no persistent target marker or name.

### Implementation strategy
1. Audit how V1 black outline system works: native view + overlay, ViewportFrame proxy world, wireframe geometry, Highlight use, LocalTransparencyModifier, rendering camera and character registry. Document every source of target visuals.
2. Maintain separate environment proxy registry and **character reveal registry**. Default Hider proxies do not exist or are hidden. Avoid automatically registering every tagged Workspace model as vision geometry. Explicit whitelist of actual map environment, own weapon effects (without target data), ring and permitted scan markers.
3. If the existing system is a full-screen black ViewportFrame/overlay, keep its depth-correct opaque occluders and white environmental outlines. Baseline only clones static/dynamic environment needed; no Hider proxies. If native world contributes any pixels, ensure all relevant Hider descendants and their effects are locally hidden to Hunter with the supported engine API; preserve previous values and process DescendantAdded/character changes during the round. Avoid server transparency that would hide Hiders from themselves/others.
4. Suppress accidental rendering from Humanoid display, Billboards, Highlight, particle emitters, beams/trails, tools, decals/textures, layered clothing/accessory meshes, surface appearance effects and world shadow/reflection path. Use actual API-supported techniques; test real avatars including accessories. If a full-screen viewport makes original avatar shadows impossible to see, document that and test no underlying pixels leak.
5. Hide normal-world rendering during Hunter mode initialization (black fail-closed until view ready). If scan begins before view ready, render only when both authorized and valid; never temporarily switch to full world. On late join, respawn, role swap, map change or spectating Hunter, initialize same suppression.
6. Avoid avatar-to-avatar collisions if existing player collision unintentionally blocks invisible Hiders and reveals exact position unfairly; consider collision group that preserves world collision and prevents active player body bumping, **only if** consistent with game feel and test. Do not change actual hit detection by making everything non-queryable; use server target proxies.
7. Cleanly restore local visibility and effects when viewing Hider, lobby, result or leaving Hunter mode. Ensure original values (not blindly zero) are restored, no duplicate proxies, no stale highlights/reveals.
8. Test both first-person Hunter and Hunter spectator renderer. Real Roblox clients still receive replicated characters; this is ordinary-client gameplay privacy, not a guarantee against modified clients. Never implement an unnecessary constant Hider coordinate RemoteEvent.

## 3. Global scan power-up
Preserve manual activation (desktop Q, gamepad/touch accessible). Ready immediately upon Hunt start (unless existing intentional initial delay is documented; default ready). Server `now >= nextScanAt` required; successful activation:
- `nextScanAt = now + 20` (seconds).
- `expiresAt = min(now + 3, huntDeadline)` (short reveal default).
- assign unique scan sequence; notify Hunter privately; active Hiders get generic scan warning without positions.
- Include **all living active Hiders** on current map, any floor and beyond ambient vision distance. Show moving white/cool accent outlines of their entire proxy body silhouette in addition to position marker and offscreen direction/floor indication. Hiders moving during scan must show live position, not a static old pin.
- Reveals may be through walls/floors during this time only; outline-rendering layer should remain readable over occluded room geometry, e.g., explicitly rendered reveal proxy/marker with status and floor label, not normal-world full color. Use a tested Roblox render method; do not claim ViewportFrame/Highlight works in a way unsupported by engine. If exact see-through mesh outline cannot be rendered in current architecture, build and validate a separate screen-space outlined avatar proxy fixture; make failure visible and fix, do not silently replace requested outline with a static dot.
- Send bounded private scan updates at ~8 Hz or use already replicated character proxies under timed authorization. Interpolate client rendering; do not extrapolate beyond expiry or send regular locations after it. Remove target on valid elimination/forfeit/disconnect immediately.
- No normal Hider rendering even during scan: only explicit outline and location layer. No shot bypass, teleport or room-effect exception.
- At expiry or phase exit, clear scan layer and target data locally even if no ScanEnd arrives; reject old frames with roundId, scanSeq, frameSeq and expiresAt. cooldown HUD uses server nextScanAt. 19.99s repeat rejected; 20s accepted only if Hunt live.
- Private spectator Hunter POV may mirror permitted scan presentation only while viewing Hunter and within that exact reveal window; no camera swap to Hider mid-scan accidentally retaining scan overlays. No active Hider receives scan positions.
- No continuous exact-location feed outside valid scan. No nameplates needed; opaque target tokens/floor labels suffice.

## 4. Shared proximity circle
A visible ring centered on the active Hunter is distinct from the scan. Default radius **20 studs** (tunable), horizontal planar XZ radius; same floor, with |vertical difference| ≤ 8 studs to avoid upstairs false alerts. During stairs/floor transitions use stable authoritative FloorId + transition tolerance, and document actual tested behavior. No alert through different floors; walls on same floor may allow a near alert by design (presence only). The radius geometry is identical for both sides.
- Hiders see the circle on/near the floor when visible under their normal scene/camera occlusion; no through-wall location marker or global Hunter tracking. Use noncolliding, non-queryable, anchored/local visual geometry or beams/segments supported by the actual renderer. Offset just above surface; account for stairs/elevation, avoid z-fighting and overlay through ceilings. Follow Hunter smoothly. Must not block moves, shots or room queries.
- Hunter sees their own radius perimeter/near-state in existing outline renderer plus generic HUD. If first-person camera cannot see all perimeter, keep subtle near-state indicator; still render ring when visible. Do not change Hunter camera for ring.
- Local Hunter ring renders neutral outside threat; near state tint/brightness/label changes; Hider ring can subtly intensify locally when that Hider is inside. No arrow, exact distance, Hider count, direction, or outline from proximity alone. Ring does not reveal targets.
- Server sample active positions at 10 Hz using trusted current characters, map and floor membership. For each Hider track boolean inside, enter/exit thresholds, last state, optional danger tier. Enter at <= R, exit > R+2, exact boundaries included consistently. Immediately clear on eliminated/forfeited/disconnected/different floor/invalid character/hunt end regardless of hysteresis. Tier can be NEAR / CLOSE based on Hider's own distance, not sent to Hunter. Hunter state = any live Hider inside; send only transitions or occasional bounded recovery snapshot. If multiple Hiders are near, no identity/count changes leaked to Hunter.
- Notify Hunter once per aggregate false→true event with generic "Someone is nearby" HUD and subtle sound. While true use persistent indicator, not repeated spam. Rate-limit cue at 2s but state remains correct. When Hider exits all, clear; reentry after gap triggers cue.
- Individual Hider gets danger stinger and heartbeat/tense layer on entry, higher tier as Hunter closes, fade out as they leave; do not send other Hiders' tier or Hunter world coordinates in this event. Hider own warning text/icon complements audio/mute accessibility.
- During Hide/Results/Lobby: no active detection circle/alerts. Spectator following an active Hider can view normal rendered ring but no custom private player alerts unless intended as that POV presentation; never award or send active controls.
- Implementation must make circle geometry non-queryable so weapon rays never hit its parts. Project-specific visual-only proxy exclusion and cleanup necessary.
- Test exactly inside/on/outside radius, wall on same floor, upper floor above Hunter, slopes/stairs, two Hiders entering/leaving separately, moving Hunter, scan overlap, role swap, eliminated Hider, and end mid-alert.
