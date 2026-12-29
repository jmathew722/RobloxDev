# 00 | Audit, reproduction and integration map

## First session

During inspection, perform only the read-only inventory in this section, return findings in chat and stop. For execution, work at the root of the independent V5 copy. Keep the brief outside the mapped runtime. Inspect repository guidance, project and place files, modules, test runner, sync configuration, version control, release scripts and package locks. Capture the installed tools and versions. Confirm whether the architecture is file-based Rojo, Studio-built geometry plus synced code, a place export, or another supported workflow. A source-only build can lack real maps, avatar and animation assets. Compare a local copy against the known V4 place before deciding how to build.

Capture starting Git state and any pre-existing failures. Read production schema and key names from code without copying player data. Locate controller initialization and all bootstraps. Trace current Hunt, character and profile lifecycles through actual source. Identify unusual behavior before modifying it.

| Find in source | Investigate | Output |
|---|---|---|
| V4 start, roster and result writers | Calls assuming only two roles, Player-only arrays, active/alive counters, timeout path, Humanoid.Died | List sites to update and one designated finalization function |
| Profile and shop | V4 fields, old migration, unknown-field preservation, lock and receipt behavior, stale writes | Real field mapping and migration test fixtures |
| Bodies and camera | Fixed appearance override, avatar loading, rig animation, default nameplates, proxies and local transparency | Who owns appearance and who owns camera per state |
| Damage | Actual Gun, Fist, Scythe Dash, Room Sweep, Flame, NPC tag and environment fall calls | List every path that must consult protection |
| Vision | Scan grants, ring, user names, outlines, VFX, camera, spectator and bot AI | Recipient-specific access matrix |
| Bot navigation | Where a real NPC model is spawned and unanchored, its physics owner, navigation and cleanup | Baseline trace of failure and proof after repair |
| Deployment | Branch, upstream, pipeline, game title, creator, universe, place, prior version and test target | Reviewed nonsecret target record and recovery path |

## Reproduce reported failures

Run a one-human lobby with two queued Hider bots and select the human as Beast if possible. Before a selector exists, use the existing authorized test fixture. Trace one bot from spawn to first route, avoidance and arrival. Record rig root anchor, movement state, collision group, server position, requested goal, path status, last waypoint, round token, freeze expiry and progress age. Watch whether its movement loop starts or its only action is an idle animation. Record spectators, even if they should see no bot controls. Replay with four bots and across each map.

Capture lobby, Hider scene, Beast view and spectator in Studio with the same personal avatar. Identify every script recreating the forced yellow and blue rig, hiding UI only once, or re-enabling old controls on respawn. Reproduce a personal accessory spawning late in Beast view. Document actual baseline and untested paths separately.

## Baseline deliverables

Create docs/V5_REPOSITORY_MAPPING.md with actual paths and one owner per responsibility, docs/V5_STATUS.md from the template, and docs/V5_TEST_RESULTS.md with reproducible cases and commands. Preserve unaffected V4 behavior. Use a small isolated Studio fixture with two rooms, doorway, breakable wall, upper level, hiding spot and outer boundary to support later tests. Keep fixtures and forced roles out of live mode. Record the Studio workflow a second person can repeat. Continue to stage 01 once the architectural ownership is clear.
