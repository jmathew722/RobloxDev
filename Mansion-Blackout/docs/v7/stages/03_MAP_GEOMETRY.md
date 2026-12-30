# 03 • Authoritative map semantics

## One vocabulary for all mansion variants

Inspect Compact, Medium and LargerMedium separately and any actual equivalents. Create a server-owned registry per map instance from existing tags, model boundaries or reviewed metadata. Keep visual categories separate from collision permissions. Semantic classification is part of the map build. Apply it to generated rooms, replacements, streamed descendants, closed doors, broken walls and moving props. Rebuild the affected entry when state changes. Do not infer safety solely from part thickness, material, names, color or a local client's streamed subset.

| Geometry | Flash Step | Dash | Notes |
|---|---|---|---|
| Interior wall and attached solid trim | Cross | One group | All pieces of that one structural partition share an authored local group ID |
| Closed interior door | Cross if explicitly marked as interior partition | One closed door group | Open clear doorway consumes nothing. Runtime hinge remains intact |
| Approved solid furniture or prop | Ordinary collision | One object group | Only the Hider Dash is granted object traversal |
| Stair treads, ramps, floors and landings | Solid and walkable | Use as support, never cross through the slab | Keep original Humanoid step handling |
| Ceilings, exterior walls, roof, void barrier, locked lobby or admin barrier, encounter boundaries | Solid | Hard stop before entry | Safety overrides every visual or parent tag |
| Cosmetic noncolliding detail, particles, rings, avatar accessories | No obstruction | Ignore, no allowance spent | Keep actual damaging and targeting queries separate |
| Unknown solid, unclassified moving platform or missing metadata | Solid | Hard stop | Log fixture location for manual classification |

## Group and support rules

1. Assign a stable obstacle key scoped to map instance and structural object, e.g. a wall model plus its attached baseboard. An authored door and adjacent wall remain distinct unless they really form one permitted crossing. Separate walls in the same Room folder must have distinct keys. Do not group all touching parts, all pieces of a room, or two wall sheets separated by open space. Reject disconnected groups in map validation. If a single giant mesh forms both floor and wall, split collision proxies or author faithful independent collision volumes before granting access.
2. Floor IDs describe walkable surfaces, not a fixed world-Y guess. Resolve using authoritative downward support probes plus per-map room volumes or navigation labels. Exclude characters, cosmetic effects and vertical wall faces. Keep the actor on their last valid supported floor for ordinary short airborne motion within the same legal volume. No jumping to evade the zone using a transient nil floor.
3. Define exactly one effective floor at each stair sample. Use the mapped lower half until the transition plane and upper half from that plane, with deterministic boundary ownership. Match the visual ring to this definition. Do not damage an upstairs Hider directly above the Beast. Brief floor transitions must not reset exposure when both actors remain legally co-located through the crossing.
4. At an outer corner, hard shell collision takes precedence over an overlapping interior pass tag. If the map relies on exterior walls removed by other powers, add a separately reviewed structural boundary that is never passable. Validate room bounds against the actual mansion shape, not a coarse bounding rectangle alone.
5. For Roblox PhysicsService, inspect current group count and all group pair behavior before adding any. Configure the matrix once, without rewriting unrelated pairs. A BasePart has one CollisionGroup. Preserve team, projectile, NPC and accessory collision behavior through explicit equivalent groups or existing proxy design. If group capacity is limited use reviewed partition proxies. Do not disable world collision globally or change shared CanCollide for one actor.

## Validation fixture

Author a single wall crossing with thin trim, two nearly touching parallel walls, a hollow model, an oblique partition, closed and open door, movable prop, low ceiling, support slab, top stair landing, stair sidewall, gap, outer shell and protected room. Mark expected classifications directly in the test file. Test from both sides and with maximum allowed character proxy size. Verify no globally changed collision behavior for a simultaneous ordinary Hider. Produce a per-map coverage report of traversable groups, exceptions and invalid mixed groups. Any ambiguous solid stays solid until resolved.
