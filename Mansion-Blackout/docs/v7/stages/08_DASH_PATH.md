# 08 • Hider Dash path solver

## Preconditions

Only an eligible living Hider with Dash locked can start a burst. Validate active Hunt, same arena, current generation, no active movement transaction, grounded support, normal phase, elapsed cooldown and no hard root, freeze, planting lock, seat, prohibited traversal or active role transition. Legal Flashbang blindness does not prevent use. Under one-role rules Dash cannot coexist with a second equipped Hider action. A shield provided by someone else does not forbid Dash.

Use server-accepted facing at button press, projected to horizontal and normalized. Use the actual rig forward basis on touch, keyboard and gamepad, not the camera's vertical pitch, tap location or arbitrary destination supplied by the client. Reject a near-zero or nonfinite vector. Lock heading for the burst. Default maximum horizontal displacement 20 studs. Vertical following is limited to ordinary supported walkable surfaces. No vertical wall climbing, aerial skips, floor drops or elevation teleports.

## Plan with body volume

Use the same canonical avatar-independent gameplay proxy as V6. Consider full width, headroom, facing and foot clearance. A center ray alone misses collisions at a shoulder. Check initial overlap separately because shape casts can miss initially intersecting parts. Registered effects, characters and nonblocking decorations follow the existing player collision policy. Every physical blocker must be classified by stage 03. An unknown solid is a stop.

1. Validate a supported, unembedded starting pose. If already inside a blocking group, reject and run existing correction. Retain a safe starting pose. Build a swept bounding volume along the intended route. Use appropriate Roblox spatial queries on the server, such as bounded overlap broad phase, Blockcast or Spherecast plus exact authored proxy checks. Keep collision filtering consistent between server plan and execution. Include thin obstacles. Do not assume broad-phase bounds alone are a true hit for meshes, wedges or doors.
2. Enumerate candidate intersections in order of distance along forward motion. Shape casts report one first hit. Supplement them with a bounded list of nearby authored blockers and entry/exit tests for each group. For simple boxes use a ray against boxes expanded by avatar support extents along each axis. For complex parts use authored convex proxies or conservative swept checks. Never jump in one-stud increments to find thin walls. Reject an incomplete query or too many unknown overlapping parts, without blindly approving the rest of the path.
3. Produce forbidden center intervals [near, far] along a supported path using full-body geometry and margin. For each *connected* logical obstacle merge overlapping component intervals of the same authored group. Expand for shoulders only once. Do not merge two distinct groups just because their padded intervals overlap. Two disconnected spans with the same invalid group ID are separate obstacles. Sort by entry, break equal distances with protected surfaces first. Hard geometry and missing support always override a pass allowance.
4. With no obstacle, stop at the furthest valid supported center within range. If the first encountered interval is hard, stop a small margin before it. With one passable group, compute the earliest safe pose beyond its far side. If that position exceeds the remaining range, overlaps any other blocker, lacks headroom or support, or requires crossing a second object, stop before the first group. Never finish embedded.
5. After a legal crossing keep moving in the original direction until range or the first further obstruction. Stop before the next blocker. If there is no usable space between barriers retreat the planned endpoint to the near side of the first. Validate the complete body volume at the result plus a legal support and encounter region. No moving through a second obstacle under any fallback.
6. Use a small configurable clearance, initially 0.1 studs after body expansion. Recheck actual fit. Reject a path with less than 0.5 stud of safe progress and do not spend its cooldown. For a valid shortened travel show a short motion and charge the normal cooldown. Keep the approved movement inside the normal legal map footprint at every intermediate step. Unsupported gaps end the route.

## Golden distances after body expansion

Use one straight supported lane, range 20 and skin 0.1. Intervals below already account for the body and are measured from the original center, before adding skin. The fixtures use flat ground.

| Input intervals | End distance | Passes | Explanation |
|---|---:|---:|---|
| No obstacle | 20 | 0 | Full travel |
| A 4–7 | 20 | 1 | Exit available |
| A 4–7, B 12–15 | 11.9 | 1 | Stop before B |
| A 4–8, B 8.05–12 | 3.9 | 0 | No room for a safe center between |
| A 5–22 | 4.9 | 0 | Thick wall consumes remaining range |
| Protected 7–8 | 6.9 | 0 | Never spend a pass on the shell |
| A 3–6, protected 5–9 | 2.9 | 0 | Cannot exit A without entering protected geometry |
| A 4–7, A trim 6–8 | 20 | 1 | One connected logical group |
| Prop 0.4–22 | 0 | 0 | Too little safe travel, reject |

A plan is valid for a specific map revision, actor generation and present obstacles. Hand the path, optional single approved group, last clear support and precise end to stage 09. Never give the client permission to select which object is crossed.
