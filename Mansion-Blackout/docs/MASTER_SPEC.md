# MANSION: BLACKOUT — Claude Code Master Prompt & Build Plan

> This is the original V1 spec, kept for history. `docs/v2/` is the current specification and wins wherever they differ.

**Version:** 1.0 — initial playable prototype  
**Engine:** Roblox Studio / Luau  
**Genre:** Asymmetric multiplayer hide-and-seek suspense  
**Working title:** MANSION: BLACKOUT (temporary; verify naming availability before publishing)  
**Match size:** Exactly 5 players, 1 seeker + 4 hiders  
**Changed 28 December 2026 by the owner:** 3 to 5 players, 1 seeker and everyone else hides. This replaces every "exactly five" below.

## How to use this document

Copy **Part I — Master implementation prompt** into Claude Code while it is open in the Roblox project repository. If starting from an empty directory, let Claude Code scaffold the repository using the structure specified. Then use the individual prompts in Part II, in order, to implement and verify each milestone separately. The master prompt is the source of truth; the individual prompts are execution checkpoints, not separate conflicting specifications.

The goal is a genuinely playable game, not a concept mockup, UI-only demo, or a collection of disconnected scripts. Claude Code should inspect and use the real local project, maintain an implementation checklist, and add working files rather than merely describe code.

---

## Reference research and creative direction

**Reference:** Roblox's *Flee the Facility*, by A.W. Apps, is a useful example of asymmetrical multiplayer suspense: a single Beast pursues a group of Survivors; Survivors work on computer objectives and unlock exits, while the Beast catches and confines them, creating opportunities for teamwork and rescue. Its tension comes from the unequal roles, enclosed map layouts, readable interactions, timed stakes, and a clear transition between lobby, match, and results.

**Research status:** This is a high-level comparison based on known gameplay, not a fresh hands-on playtest or a live inspection of the current Roblox version. Live web research was unavailable when this document was prepared. Treat the following as design reference points, not as claims about current balance, specific levels, interface details, or exact mechanics. Before implementing, Claude Code should verify relevant public Roblox documentation and, where public internet access is available, review the official reference game description. Do not download, inspect, or reuse private game code or ripped assets.

Reference links for verification:
- [Official Flee the Facility Roblox experience](https://www.roblox.com/games/893973440/Flee-the-Facility)
- [Roblox Creator documentation](https://create.roblox.com/docs)
- [Roblox client-server model](https://create.roblox.com/docs/projects/client-server)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [Raycasting](https://create.roblox.com/docs/workspace/raycasting)
- [ViewportFrame UI rendering](https://create.roblox.com/docs/ui/viewport-frames)
- [Rojo documentation](https://rojo.space/docs/)

**What we are borrowing as inspiration:** A 1-versus-4 structure, multiplayer suspense, clearly defined objectives, role reveals, indoor pursuit, hiding opportunities, a polished game loop, and a simple, accessible Roblox art direction.

**What makes our project original:** A sprawling mansion rather than an industrial facility, an outline-only seeker visual mode, a rechargeable non-graphic tag gun, and a global detection pulse every 20 seconds. Survival against restricted perception is the centerpiece. There are no computer hacking tasks, freeze pods, hammer attacks, copying of named maps, exact layouts, game UI, branding, dialogue, music, textures, models, or other recognizable assets from the reference experience.

### Product decisions

The creator explicitly requested the five-player structure, random seeker, huge mansion, black vision with white outlines, a gun, and a recurring all-player detection ability. The rest of this document proposes adjustable defaults for the very first prototype; keep them in configuration, not scattered across scripts.

| Rule | MVP default |
|---|---|
| Players | Exactly five per match |
| Seeker | Uniformly random among five eligible players per round |
| Hiders | The remaining four players |
| Intermission | 15 seconds, once five players have loaded |
| Hide grace period | 20 seconds; seeker confined and unable to fire or scan |
| Hunt duration | 300 seconds (5 minutes) |
| Hider objective | Survive until the hunt ends |
| Seeker objective | Tag all four hiders before the timer ends |
| Weapon | Stylized, non-graphic one-hit tag blaster; server-validated |
| Shot cooldown | 1.25 seconds; unlimited recharge, no reload system in MVP |
| Weapon maximum reach | 90 studs, tunable |
| Seeker view | First-person; entirely black background, white geometry outline; limited to 65 studs |
| Detection | Manual scan, initially ready when hunt begins; 20-second cooldown starts on activation |
| Scan reveal | 3 seconds; exact saved position of each living hider, visible through walls; not continuous tracking |
| Elimination | One confirmed tag; remove hider from play and show them a spectator/results screen |
| Hider camera | Standard Roblox third-person, zoom capped to avoid excessive wall peeking |
| Match outcome | Seeker wins if all active hiders are tagged; surviving hiders win on timer expiry |
| Style | Original stylized gothic estate, eerie but readable, no blood or realistic injury |
| Platforms | Keyboard/mouse, gamepad, and touch |

The prototype deliberately excludes secondary objectives, extra seeker abilities, different weapons, leveling, cosmetics, shops, monetization, procedural room rearrangement, NPCs, complicated hiding animations, revives, and cross-server matchmaking. The architecture must leave extension points for them without implementing them prematurely.

---

# PART I — MASTER IMPLEMENTATION PROMPT

> Begin copying from here if you want to give Claude Code the complete build specification.

## 1. Role and mission

You are my senior Roblox game engineer, Luau architect, technical game designer, level designer, multiplayer systems engineer, and QA lead.

Build an original, production-minded Roblox game codenamed **MANSION: BLACKOUT**. It is a five-player asymmetric hide-and-seek game set entirely inside a gigantic multi-floor mansion. One randomly selected player becomes the Seeker and the other four become Hiders. The Seeker has fundamentally limited perception: they cannot see the normal colorful 3D Roblox world and must navigate a black view containing white outlines of nearby environmental geometry and visible players. They carry a stylized tag gun and must eliminate the Hiders before the round timer expires. Every 20 seconds the Seeker can use a global detection ability to briefly reveal every remaining Hider's position anywhere in the mansion.

Use the broad suspense, teamwork, asymmetric roles, and indoor chase feel of Flee the Facility as a genre reference, but build an original title, setting, layout, visual identity, interface, mechanics, assets, and code. Do not copy the game's levels, Beast design, computer objectives, capture pods, exact HUD, music, art, source or copyrighted assets. No graphic gore or realistic injuries.

Implement all critical systems in functional Luau. Work incrementally, preserving working code between milestones. Do not stop after creating a README or listing future work.

### Execution rules

1. Inspect the repository and any existing Roblox place/source files before making changes. Read existing CLAUDE.md, AGENTS.md, package configs, and Git state. Preserve the creator's work. If repo is empty, scaffold it.
2. Use Roblox Studio APIs supported by the installed environment; verify uncertain APIs against official Roblox Creator documentation when available. Do not invent Roblox classes or engine properties.
3. Prefer typed Luau (`--!strict`) for core gameplay and explicit interfaces. No third-party packages unless there is a clear justification and the dependency is documented/pinned.
4. Use Rojo to map the repository to an editable Roblox place. Do not assume a Studio control plugin or programmatic playtest tool exists. If Roblox Studio is not available to the terminal, produce the place-building steps and distinguish offline checks from actual Studio multiplayer tests.
5. Keep all match outcomes, player roles, scoring, weapons, ability cooldowns, damage/tag results, and timestamps server-authoritative. LocalScripts handle presentation and inputs only.
6. Avoid infinite WaitForChild hangs, unbounded concurrent tasks, per-frame whole-map scanning, excessive remote traffic, and duplicate connections. Every service and controller needs an explicit lifecycle and cleanup.
7. No external analytics, APIs, accounts, paid assets, or secrets in MVP. All test/developer utilities must be disabled in production. Never silently publish the game or spend Robux.
8. Fix blockers as you work. After each milestone report the files changed, commands actually run, results, untested items, and exact Studio steps needed. Never claim to have run a runtime test you could not perform.

## 2. Experience and core loop

The game starts in a waiting lobby physically separated from the mansion. Players can move normally and see how many of the five slots are occupied. No weapons or seeker vision are permitted in the lobby.

### Round state machine

Implement a single authoritative state machine:

```
Boot
  -> WaitingForPlayers (0–4 players)
  -> Intermission (five ready, loaded players)
  -> AssignRoles
  -> HidePhase (20 s)
  -> HuntPhase (300 s)
  -> RoundEnd
  -> Cleanup
  -> WaitingForPlayers / Intermission
```

- Set the Roblox place's maximum player count to five in Studio's experience settings. Document this manual setup if it cannot be applied through source files. Server should still enforce roster limits if misconfigured.
- A match locks a roster of exactly five distinct, connected players whose characters are ready.
- Intermission resets/cancels if anyone becomes unavailable. Do not start on four or start with unspawned characters.
- Uniformly randomly select one eligible player as Seeker; assign the other four as Hiders. No chosen-by-client role values. Consecutive same-Seeker rounds are allowed by true random selection; optional anti-repeat weighting can be added later only if approved.
- Send each player a clear role presentation. Give the Hiders a head start. The Seeker is placed inside a sealed holding room or staging area, frozen or otherwise unable to leave until HuntPhase.
- On HuntPhase start, release the Seeker and start the round deadline from server time. Enable the gun and detection ability. All Hiders may move and hide normally.
- A Hider hit by a valid tag becomes Eliminated once only. No normal respawn into the active mansion. Present an elimination message and a restricted spectator/results view.
- The Seeker wins when all four Hider slots have been eliminated by valid tags, forfeits, or other documented outcomes and no eligible Hider remains.
- If at least one Hider remains active at the hunt deadline, surviving Hider(s) win. Display the team outcome and individual status separately.
- A Seeker disconnect/death that cannot be recovered safely aborts the round rather than choosing a replacement and leaking information. Cancel gracefully, show a clear message, return all connected players to lobby.
- A Hider who disconnects during hunt forfeits their slot; count separately from tag eliminations. A Hider who disconnects during setup cancels the round. A Hider character death/reset during hunt should be recorded as a forfeit, not a way to escape elimination. Disable normal reset via supported client UI if appropriate, but do not rely on that for correctness.
- Any new or returning player during an active round waits in the lobby. They cannot replace locked roster slots.
- Exact tie rule: on a shot request at or after the server hunt deadline, reject the shot and resolve the timer first. A validated tag strictly before the deadline may resolve the Seeker victory. RoundEnd is idempotent.
- After results (8-second default), clear all temporary effects and all role state, remove weapon tools, clear camera overrides, destroy round-only objects, respawn or teleport players to lobby, and restore normal input/vision. Start another match only when five ready players exist.

### Player state (authoritative)

Maintain a per-player record indexed by UserId; never store sensitive truth solely on client objects.

```luau
type PlayerRole = "None" | "Seeker" | "Hider"
type PlayerStatus = "Lobby" | "Active" | "Eliminated" | "Forfeited" | "Spectator"

type Participant = {
    userId: number,
    role: PlayerRole,
    status: PlayerStatus,
    joinedRoundId: string?,
    lastShotTime: number?,
    nextScanTime: number?,
    eliminationTime: number?,
}
```

Server round context should contain unique round ID, state, locked roster, seeker UserId, hider ID set, deadline timestamps, eliminated/forfeited IDs, and a completion reason. Never reuse stale round state. Inject a clock and random picker into pure logic modules where possible to support deterministic testing.

## 3. Mansion level design

Build a **large, original, immersive mansion**, not a single small house. For MVP, generate an editable, deterministic blockout from Luau or use original Studio models authored in the repository. The goal is a recognizable playable mansion with many actual hiding and navigation choices. Geometry can be created using Roblox Parts, Models, Union-free simple geometry, and original curated props. Do not depend on random marketplace free models or required external asset IDs.

### Proposed scale

- Approximate footprint: 240 × 180 studs, tune after testing with default character size.
- Two full floors plus a basement; each level has a distinct identity.
- Recommended room height: 14–16 studs; hall widths: 10–14 studs.
- At least 26 distinct rooms/areas, not counting duplicate straight corridors and closets.
- At least two independent traversable vertical connections; design stairs and landings without camera snagging.
- Ceilings, walls, doors, floor slabs and furnishings must physically block movement/shot line of sight where appropriate.
- Two or more escape routes from major high-traffic areas, with some intentional short dead-end hide niches.
- Distinct landmarks so Hiders can quickly orient themselves and Seeker can infer room shape despite outline-only perception.
- A separate lobby and secure Seeker start compartment as part of the match world's design, not an exploitable hideout.

### Example floor plan (original; adjust for playability)

| Floor | Rooms and landmarks |
|---|---|
| Ground | grand entrance, dual-wing foyer, ballroom, sunroom, dining hall, kitchen, pantry, library, parlor, office, conservatory, service hall |
| Upper | long gallery, master bedroom, guest rooms A/B, study, sewing room, balcony hall, dressing room, linen closet, game room, music room |
| Basement | wine cellar, boiler room, laundry, storage vault, workshop, servants' corridor, utility room, secondary stair landing |

Build the actual mansion as connected navigable geometry. Provide rooms with doors/passages, interconnected corridors, furniture, pillars, bookshelves, sofas, tables, wardrobes, decorative alcoves, service passages, and visual obstructions. Hiders should be able to physically conceal themselves behind objects. All hiding spots must be reachable and escapable; no collisionless wall hiding, unbounded map gaps, or props that trap avatars. Interactive doors and closets are optional after basic map connectivity is established. If doors are implemented, their authoritative position/collision and seeker's proxy outline must stay synchronized.

### Level architecture

- A data-driven layout manifest defines room IDs, room bounds, floor ID, material and accent, intended connections, spawn candidates and concealment props.
- Define original navigation loops on each floor and multiple routes between floors.
- Generate wall openings without overlaying full collidable walls on top of doorways; generate stairs with suitable rise/run for Roblox Humanoids.
- Add collision groups only as necessary and document their matrix.
- Separate map visual meshes from collision volumes and intentional vision proxy geometry.
- Centralize map scale constants and provide a `MapValidator` utility to report invalid room IDs, overlapping essential spawns, missing routes, out-of-bounds geometry, inaccessible connections, bad stairs, and missing proxy metadata. Automated geometric checks are not a substitute for manually walking the map.
- Add CollectionService tags and Attributes, e.g. `VisionGeometry`, `VisionOccluder`, `HiderSpawn`, `SeekerSpawn`, `LobbySpawn`, `RoomVolume` with `RoomId`, `FloorId`, and `ProxyKind` as appropriate.
- Generate a map once at server start into a stable container or generate a template in ServerStorage and clone it per round only when needed. Do not rebuild hundreds of Parts every tick or unnecessarily rebuild every round.
- Use curated original atmosphere: dark wood, muted slate, aged brass, deep blue fabric, pale candle-like warm lights. Keep the normal Hider world readable; not pitch-black.
- Use a restrained palette, efficient lighting, and original props. Do not recreate Flee the Facility's layout or art assets.
- Default Hider spawns in distinct rooms/wings. The Seeker begins separated from hiders. Validate spawn clearance with spatial queries; avoid spawning in walls, on top of props, or under stairs.

### Acceptance tests for the map
- Five avatars can walk, jump, turn and cross every necessary connection.
- No required room is disconnected; no unintentional outside access or collision gaps.
- At least two distinct circulation loops and two vertical routes exist.
- Multiple physically concealed hiding spots exist in each main wing.
- The Seeker can interpret walls, door gaps, furniture and stairs via outlines, without seeing the normal world.

## 4. Seeker perception: signature black-and-white vision

This system is more important than any polish or extra ability. It is not a grayscale filter. It must look like a black canvas with clean, high-contrast white contours defining the surrounding mansion.

### Visual target

- Entire background black; surfaces black or minimal dark-black fill.
- Thin, crisp white edges around visible walls, doorframes, stairs, important furnishings and visible characters.
- Normal textures, colors, decals, lighting, names, normal avatar clothing and colorful effects are hidden from the Seeker during the hunt.
- No continuous wallhack. Walls block ordinary character perception. Players behind walls, floors, closed doors and opaque furniture are not ordinarily displayed.
- Nearby Hiders are represented as white outlined silhouettes/proxy avatar forms when visible. They must move with the avatar and be occluded by walls.
- Baseline visible range 65 studs, configurable. Beyond that, outline geometry fades/culled, and no Hider silhouettes should appear. No standard minimap or permanent enemy markers.
- The local player's own normal avatar and gun graphics should not leak through the view. Use simple monochrome first-person cue/reticle if needed.
- Scan is the sole intended temporary through-wall location reveal. No baseline AlwaysOnTop Highlights on Hiders.

### Implementation guidance (recommended MVP approach)

Use a local `ScreenGui` with a full-screen, black-background `ViewportFrame` containing a `WorldModel`, a dedicated Camera, and simplified original map proxies. Put the normal role-independent HUD above the vision layer. If using a different technique, first demonstrate that it satisfies the black rendering, occlusion, distance culling, cleanup and mobile performance criteria.

1. Sync the viewport camera CFrame, FieldOfView and relevant viewport framing to the actual player camera at a suitable render priority after normal camera updates. Continue using normal Roblox character controls and actual physical world collisions.
2. Use camera-relative culling and local map proxy descriptors. Curate simple black opaque boxes or other primitive surfaces matching real occluders. Render thin white edge geometry (thin neon/bright strips or purpose-built equivalent) on selected edges; ensure the black surfaces have actual depth/occlusion. Use proxies that represent open door gaps, stairs and furniture faithfully. Do not create outlines for every decorative screw or internal seam.
3. Use white line accents with enough thickness/readability in motion; visual-test thin parts against viewport lighting and near clip plane. Avoid z-fighting by proper geometry offset. Do not assume Highlight behavior works in a ViewportFrame or that post-process effects preserve line visibility; verify. A pure black GUI overlay over ordinary Highlights is not an acceptable solution because it can cover the outlines as well.
4. Represent visible character bodies with lightweight monochrome proxy shapes, refresh transforms at a bounded frequency and interpolate if useful. Gate visibility by alive status, range and physical occlusion. Use depth-correct occluder geometry plus line-of-sight tests against the actual workspace; combine multiple representative sample points for partial visibility. Do not highlight a full character through an intervening wall.
5. Draw only eligible proxies for the currently active Seeker. The local render pipeline should not alter shared Workspace materials, lighting, other players' cameras, or Hider display.
6. Build the view before revealing or releasing the Seeker. Fail closed to an opaque black screen and status message while initializing or if proxy render initialization fails. Report development diagnostics; do not fall back to full color sight during a hunt.
7. Use same map descriptor/identifiers for physical collision and vision representation so open doors, moving props and level edits cannot desynchronize. For initial blockout, static map geometry is preferred.
8. Hide Roblox overhead display names, particles, colorful third-party GUI, other world markers and team UI that disclose Hider locations through the seeker view. No full normal map displayed behind a transparent overlay.
9. Build an optimized proxy registry once per map/round. Region-partition using room/floor bounds or spatial bins, update only candidate geometry, and reuse allocated objects. Cull distant props; avoid an expensive full map traversal every render frame. Sync camera per frame; update candidate sets and noncritical data at controlled intervals.
10. MVP should avoid relying on StreamingEnabled behavior until proxies and occlusion are verified. With streaming disabled, ensure the whole initial map stays performant. If streaming is enabled later, keep required proxy descriptors available and account for unloaded physical geometry.

### Architecture note

Roblox characters and parts are replicated for ordinary gameplay, so local overlay effects are not an absolute anti-wallhack security boundary. A compromised client may remove visuals or inspect replicated data. Do not claim that any LocalScript can guarantee blindness against exploit clients. Enforce critical actions on the server, avoid unnecessary target position remotes, and consider stronger replication/visibility architecture only after demonstrating the base game. Never send a continuous hidden-player location stream intentionally.

### Vision lifecycle

- Lobby and all Hiders: normal Roblox camera and normal rendering, no seeker overlay.
- Seeker role reveal / hide phase: black view initialized; staging area may display contours, but no movement out, no shooting/scanning.
- Hunt: first-person locked with normal camera controls, 65-stud outline view. Restore normal camera on role removal/end.
- Eliminated Hider: restricted spectator view or results only that cannot reveal the active Seeker or surviving Hiders to friends via in-game UI. Avoid unrestricted spectator mode in MVP.
- Round cleanup: detach render bindings, remove viewport world/proxies, clear scan markers, restore original mouse and camera mode, remove all role-only UI and input bindings.

## 5. Seeker weapon: tag gun

Implement an original, stylized, sci-fi tag blaster or light-pulse gun. A successful hit eliminates one Hider from the round. Keep it clearly fictional/non-graphic: no blood, gore, realistic wounds, or realistic weapon replica requirements.

### Player-facing behavior

- The Seeker automatically equips the tag gun at HuntPhase start.
- First-person view shows a small distinct crosshair. Click/tap/trigger to emit a pulse.
- Shot cooldown 1.25 seconds. No ammunition purchase, reload or extra firing modes in the base game.
- A hit shows a simple confirmation effect and updated remaining-Hiders count; a miss or blocked shot has subtle feedback.
- Gun has a local shot animation and subtle original SFX if available, but no sound asset dependency is required. Use licensed/original audio only; silent placeholders allowed.
- Gun not usable by Hiders, in lobby, during hide phase, after elimination, or after deadline.
- Hits physically stop at walls, closed doors, opaque furniture and other authoritative blocking colliders. Detection pulse reveals position but never grants ability to shoot through walls.

### Server-side implementation

Client sends an intent, not a target, hit claim, damage amount or timestamp used as authority. Example schema:

```luau
RequestFire:FireServer(roundId, aimUnitVector)
```

Server validates:
- sender belongs to current round, is the active Seeker, HuntPhase is active, and current authoritative time precedes the deadline;
- argument types and length are valid; vector components finite, magnitude within tolerance, normalized on server; reject NaN/Inf and malformed requests;
- rate limiter and authoritative elapsed shot cooldown;
- actual server-observed character is present and can use the gun; gun origin derived from the server-observed character/head/equipped muzzle, never an arbitrary client-provided Vector3 origin;
- aim sanity against server-observable orientation/camera constraints as appropriate, with enough tolerance for legitimate look input; do not make the game dependent on exact replication timing of camera orientation;
- server raycast using Workspace:Raycast and RaycastParams filtering out seeker character/weapon and nonblocking cosmetics; maximum distance configured;
- only the first valid collidable/queryable target can be hit, and only if it belongs to an active Hider for the same round;
- tags are idempotent, applied through the Round/PlayerState service, not by a client killing a Humanoid.

Weapon service should report `Hit`, `Miss`, `Blocked`, or generic `Rejected` only as appropriate. Do not leak hidden target metadata on rejected shots. Rate-limit excessive requests before raycasts; if a real request is accepted and misses, it still consumes cooldown. Do not implement real firearm specifications, bullet penetration, aim assistance, or realistic damage simulation. Do not fire repeated server raycasts every frame.

## 6. Special ability: detection pulse

The Seeker has **one special ability**: a global location scan. It must detect all remaining Hiders even if they are hiding in any room or on different floors.

### MVP exact behavior

- First activation available immediately when the hunt begins.
- Activation is manual (Q on desktop, gamepad binding, touch button).
- Activation sets `nextAllowedAt = serverNow + 20` seconds.
- For every active Hider, capture server-observed position at activation instant plus floor/room identifier if resolvable.
- Send a single bounded scan result only to the authorized Seeker with round ID, scan sequence ID, server capture time, server expiry time, and per-Hider anonymous identifier or approved marker index, Vector3 position and optional floor label.
- Reveal up to four markers at once, including through walls and across floors, for exactly the configured 3-second duration. Make marker states obvious and distinct from baseline outlines: e.g. bright white concentric ping diamonds with a floor indicator. No full identity or detailed map necessary.
- Markers show the captured positions, not moving live tracking. If a scanned Hider moves afterward, the marker stays at the last scanned location until expiry.
- If a marker is offscreen, provide a limited directional screen-edge indicator with floor label, or clear relative direction, but do not create permanent indicators. Correctly handle positions behind the camera and different floors. A global pulse should not silently fail just because a target is far outside ordinary vision range.
- Immediately remove markers when the 3-second pulse expires, when round ID changes, when HuntPhase ends, or when the corresponding Hider is tagged if using an authorized update. Never continue stale scan updates.
- Hiders optionally receive a generic subtle pulse warning (sound or small HUD message) without any Seeker or teammate position. No information on which Hider was detected by whom.
- Show `SCAN READY` or remaining cooldown on the Seeker HUD. Derive visual countdown from server timestamp and local server-time estimate rather than decrementing a trusted client cooldown.
- If client submits early/repeated scan requests, reject without creating new reveal, without extending active marker duration and without resetting the valid cooldown.
- Never use one RemoteEvent per Hider per frame; pulse is one server snapshot and one result event.
- Ability does not restore full-color vision, increase weapon power, teleport, or grant any other capability.

### Data contracts

```luau
RequestScan:FireServer(roundId)

type ScanMarker = {
    markerId: number,
    position: Vector3,
    floorId: string?,
}

type ScanResult = {
    roundId: string,
    sequence: number,
    capturedAt: number,
    expiresAt: number,
    nextScanAt: number,
    markers: {ScanMarker},
}
```

Seeker scan controller must ignore stale round IDs, expired results, and older sequence IDs and locally clear all markers on role or state change.

## 7. User interface and visual identity

Create a restrained original visual system inspired by gothic architecture and monochrome radar imagery, not a replica of another game's interface. Base UI uses high-contrast charcoal panels, thin ivory outlines, muted brass or desaturated blue accents, accessible text, and consistent sizing. Avoid filler and excessive screen obstruction.

### Lobby
- Game title (working title) and simple objective summary.
- `Waiting for players: 3/5` status, visually clear readiness.
- Intermission countdown when five players are ready.
- Short role instructions can be accessed without filling the screen with tutorial text.
- Physically separated spawn area with normal camera and no active match information.

### Role reveal
- Seeker: `YOU ARE THE SEEKER`, short description of black outline vision, tag gun, and 20-second scan cooldown.
- Hider: `YOU ARE A HIDER`, short instruction to survive, hide behind geometry and move when necessary.
- Grace countdown with clear HuntPhase transition. No role reveal showing hidden locations.

### Hider HUD
- Top-center round timer (mm:ss).
- Remaining Hiders, e.g. `3/4`.
- Role status and subtle generic scan warning when a pulse occurs.
- Compact touch-safe UI, no objective checklist in this version.

### Seeker HUD
- At center: simple small white crosshair.
- Top-center: hunt timer.
- Bottom or corner: remaining Hiders, shot cooldown indicator, detection button with a circular or linear cooldown display showing seconds.
- Scan marker labels should be small and time-bounded; do not reveal permanent names/coordinates.
- Mobile: dedicated fire and scan buttons positioned to avoid overlap with joystick/jump controls. Desktop and gamepad bindings support clear control labels.

### Results / elimination
- `SEEKER WINS`, `HIDERS SURVIVE`, or `ROUND ABORTED`.
- Your role, outcome, number of confirmed tags/forfeits, elapsed time.
- Eliminated Hiders see their status and current public timer/remaining count but no live tracking.
- Automatic return to lobby after results timer. No monetization prompts.

UI should be built in native Roblox ScreenGui/Frames/TextLabels/TextButtons/UIStroke/UIListLayout/UIScale or through maintainable Luau construction functions. Respect safe area/insets, display size and input mode. UI controllers receive state, not authority. Avoid setting large text sizes that clip on small screens; test phone and desktop layouts.

## 8. Engineering architecture

### Suggested Rojo file tree

Use a normal Roblox DataModel mapping. Adjust only when needed for existing source, and document actual paths.

```
MansionBlackout/
├── default.project.json
├── CLAUDE.md
├── README.md
├── docs/
│   ├── GAME_DESIGN.md
│   ├── ARCHITECTURE.md
│   ├── MAP_LAYOUT.md
│   ├── NETWORK_CONTRACTS.md
│   ├── TEST_PLAN.md
│   └── IMPLEMENTATION_STATUS.md
├── src/
│   ├── shared/                     # ReplicatedStorage/Shared
│   │   ├── Config.luau
│   │   ├── Types.luau
│   │   ├── NetNames.luau
│   │   ├── RoundRules.luau
│   │   ├── TimeFormat.luau
│   │   ├── CleanupBin.luau
│   │   └── MapLayout.luau           # safe static geometry descriptors
│   ├── server/                     # ServerScriptService
│   │   ├── Main.server.luau
│   │   ├── Services/
│   │   │   ├── NetworkService.luau
│   │   │   ├── RoundService.luau
│   │   │   ├── PlayerStateService.luau
│   │   │   ├── RoleService.luau
│   │   │   ├── SpawnService.luau
│   │   │   ├── MapService.luau
│   │   │   ├── WeaponService.luau
│   │   │   ├── DetectionService.luau
│   │   │   └── RateLimiter.luau
│   │   ├── Map/
│   │   │   ├── MansionBuilder.luau
│   │   │   ├── LobbyBuilder.luau
│   │   │   └── MapValidator.luau
│   │   └── Tests/
│   │       ├── RoundRules.spec.luau
│   │       ├── WeaponRules.spec.luau
│   │       └── DetectionRules.spec.luau
│   └── client/                     # StarterPlayer/StarterPlayerScripts
│       ├── Main.client.luau
│       ├── Controllers/
│       │   ├── RoundController.luau
│       │   ├── InputController.luau
│       │   ├── CameraController.luau
│       │   ├── VisionController.luau
│       │   ├── VisionProxyRegistry.luau
│       │   ├── WeaponController.luau
│       │   ├── ScanController.luau
│       │   ├── HUDController.luau
│       │   └── ResultsController.luau
│       └── UI/
│           ├── Theme.luau
│           ├── HUD.luau
│           ├── Lobby.luau
│           ├── RoleReveal.luau
│           └── Results.luau
└── .gitignore
```

Do not put trusted server-only scripts inside ReplicatedStorage. ServerStorage can hold nonreplicated template instances. Remotes created by NetworkService under ReplicatedStorage/Remotes must exist before controller init, with validated dependencies.

### Service responsibilities and boundaries

| Module | Responsibility |
|---|---|
| Config | Central defaults, editable balancing and feature flags |
| RoundRules | Pure transition predicates, winner/tie logic, roster eligibility |
| RoundService | Sole owner of state machine, roster lock, deadlines, phase changes, outcome |
| PlayerStateService | Participant records, idempotent elimination/forfeits, lifecycle |
| RoleService | Random role selection, permissions, role reset and role-specific messaging |
| NetworkService | Central remote creation, validated dispatch, snapshots, rate limits coordination |
| MapService | Load/build map once, expose tagged spawns/room volumes/proxy descriptors, validation |
| SpawnService | Safe start positions, character load/readiness, lobby and active teleporting |
| WeaponService | Shot validation, server raycast, cooldowns, request tag via participant state |
| DetectionService | 20-second cooldown, snapshot active Hiders, private pulse result |
| VisionController | Seeker-only rendering and black fail-closed presentation |
| VisionProxyRegistry | Local proxy construction/cache, culling and actual geometry sync |
| CameraController | Role-specific camera mode, clean reset after matches |
| InputController | Desktop/gamepad/touch bindings, phase/role-based activation |
| HUD/Results controllers | Present authoritative public/private round data |

Dependency design: Main.server initializes services in a deterministic order, wires service dependencies explicitly, creates remotes, then starts RoundService. Avoid circular requires. Use signals/callbacks or dependency injection for WeaponService -> tag handling and DetectionService -> roster snapshot. Do not mutate RoundService internals directly from unrelated modules. Client Main mounts UI, subscribes to remotes, requests initial snapshot and starts role controllers only when authorized state is received.

### Shared configuration defaults

```luau
return {
    MatchSize = 5,
    IntermissionSeconds = 15,
    HideSeconds = 20,
    HuntSeconds = 300,
    ResultsSeconds = 8,
    FireCooldownSeconds = 1.25,
    MaxShotDistance = 90,
    VisionDistance = 65,
    ScanCooldownSeconds = 20,
    ScanRevealSeconds = 3,
    HiderWalkSpeed = 16,
    SeekerWalkSpeed = 17,
    DebugEnabled = false,
}
```

All values are proposed first-pass balancing defaults. Do not hard-code repeated numbers elsewhere. Note that the creator's requested scan interval is 20 seconds, not an arbitrary balance change. Use Config for server and matching client presentation, but server always enforces real limits. Role movement speed may be tested and adjusted later.

### Data and events

Use `Workspace:GetServerTimeNow()` where appropriate for synchronized public deadlines; authoritative validation only uses server clock. Do not treat client timers as truth. Keep RoundId attached to all relevant requests/events to prevent late messages affecting a new match.

| Remote | Direction | Payload / purpose |
|---|---|---|
| RequestSnapshot | Client → server | No sensitive args; ask for initial/recovery snapshot, rate-limited |
| RoundSnapshot | Server → client | public phase, deadlines, player count, active Hider count, outcome summary; private your-role/status fields per recipient |
| RequestFire | Client → server | active round ID, aim direction intent |
| ShotFeedback | Server → seeker | round ID, accepted shot sequence, nextShotAt, permitted hit/miss result |
| RequestScan | Client → server | active round ID |
| ScanResult | Server → seeker ONLY | exact bounded pulse snapshot and authoritative expiry/cooldown |
| ScanWarning | Server → active Hiders | generic pulse occurred, no positions |
| EliminationNotice | Server → affected client | round ID, status, outcome context |

Separate public events from private recipient events; never use FireAllClients for ScanResult or hidden location data. Do not transmit arbitrary Instances, client-defined roles, target player IDs, damage amounts or sensitive server structures. Validate arguments with strict count/type/range rules and reject extra/malformed data safely. Use idempotent snapshots with monotonically increasing state revision to handle delayed events and late initialization. No per-frame remotes for timer; clients derive remaining time from deadline.

### Security and failure handling

- Players may fire remotes manually; all client-originated calls are untrusted.
- Limit per-player remote frequency using monotonic server time or token buckets; clean entries on PlayerRemoving.
- Reject action on stale round ID, wrong role, wrong phase, not-active status, missing characters, invalid parameters, cooldown not elapsed, or expired round.
- Avoid trusting Humanoid health, client-generated hit lists, client-set attributes, or local camera to determine winners. Server owns participant status; record actual server-observed death/reset/leave as appropriate.
- Verify plausible movement bounds and spawn transitions; do not false-positive legitimate normal movement or latency. In MVP, note the limits of client-owned Roblox character movement and server raycasting rather than claim robust anti-cheat. No abusive exploit scripts or anti-cheat bypasses.
- No real currency/purchases or permanent storage. Session-only wins and stats if needed.
- Handle exceptions in service boundaries, safe cleanup after failed map validation/round initialization, and fail-closed Seeker view instead of silent information leakage.
- Cleanup connections, tasks, bind-to-render-step hooks, instances, role input bindings, and player records on state transitions, character re-spawn, player disconnect, and server shutdown.
- Test functions using injected fake times and fake player/round states. Keep development-only forced roles or shortened timer configurations out of published production behavior.

## 9. Implementation roadmap and definitions of done

### M0 — Foundation
- Inspect project; install/configure Rojo workflow only using available/approved tools; pin versions as appropriate.
- Create DataModel mapping, shared Config/Types, server/client bootstrap, docs and source layout.
- Add lint/typecheck configuration if tools are installed; otherwise provide commands and mark checks not run.
- Establish a reproducible way to open/sync a place in Roblox Studio. Ensure required Roblox experience settings are documented (max players 5; device support; avatar type choices; content maturity).

**Done:** repository can build/sync; no missing mapped paths; server and client initialize without known bootstrap errors in Studio when tested.

### M1 — Multiplayer round lifecycle
- Implement five-player readiness, random roles, locked roster, server timestamps, phase state machine, initial snapshots, elimination records, timer winner, disconnect/reset behavior.
- Implement placeholder lobby and role HUD.
- Use explicit test-only settings for shortening rounds or forcing seeker in Studio.

**Done:** a 5-player Studio server can cycle rounds; four players cannot start; roles are correct; cancellation and cleanup work.

### M2 — Playable mansion
- Create deterministic original multi-floor blockout, room manifest, props, spawn sets, lobby, seeker holding room, collision/vision tags and validation.
- Walk all rooms and route loops before polishing.

**Done:** at least 26 connected rooms/areas, two vertical routes, actual cover, no known trap spawn, no required disconnected room, clear holding area separation.

### M3 — Outline-only vision
- Build full-screen black client layer and depth-correct monochrome proxies, camera lock, visible character representation, range/occlusion logic and cleanup.
- Run dedicated white-outline tests with walls, furniture, stairs, camera motion and mobile screen.
- Prefer a tiny test room scene demonstrating correct occlusion before scaling to full mansion.

**Done:** Seeker sees outlines only; Hiders retain normal world; blocked Hiders stay unseen; no normal color leakage; no persistent overlay after round.

### M4 — Tag gun
- Implement server-authoritative raycast, cooldown, hit validation, non-graphic effects, elimination transaction, client crosshair, input bindings, shot responses.
- Ensure Seeker can hit a visible Hider but cannot hit through a wall or tag during hide phase.

**Done:** one valid tag removes target exactly once; roles/cooldown/deadline enforced; all four tags cause correct outcome; no client-provided target/damage.

### M5 — 20-second scan
- Implement per-round server cooldown and exact living-Hider position snapshot; private RemoteEvent; projected marker and floor indication, visual countdown, expiry and cleanup.
- Test Hiders spread across all floors, walls and range.

**Done:** all active Hiders revealed at activation for 3 seconds, no tracking afterward, next scan begins only after 20 seconds, only Seeker sees locations, marker state resets.

### M6 — Playability, controls and polish
- Finish HUD, role reveal, results, responsive input, original map decoration and mood.
- Tune first pass without changing hard requirements. Document default balance.
- Add accessibility options that do not increase Seeker information, e.g. line thickness/readability, camera sensitivity, reduced flashes, UI scaling.

**Done:** a complete five-player match works on supported inputs and after multiple rounds.

### M7 — QA and handoff
- Run all available automated checks and Studio tests. Report exact results and any blocked steps. Fix critical issues first.
- Document known limitations (client-side vision not exploit-proof, target-device performance, untested Studio runtime if unavailable).
- Provide reproducible installation, Rojo sync/build instructions, manual test checklist, map editing guide, and expansion points.
- Do not publish the game. Prepare a local editable place file if possible using Rojo build, plus source and docs.

## 10. QA scenarios (must implement or manually verify)

| Test | Expected behavior |
|---|---|
| 1–4 ready players | Waiting state, no active match |
| Fifth ready player | Intermission starts and roster locks only when valid |
| Intermission disconnect | Countdown cancels, no four-person match |
| Round starts | Exactly one Seeker and four Hiders |
| Hide period | Seeker contained, no fire or scan |
| Hunt starts | Seeker has correct perspective, gun, initial scan readiness |
| Normal Hider | Normal color world and standard movement/camera |
| Seeker baseline | Black background and white contours, no full-color leakage |
| Hider behind solid wall/stairs | Not visible normally |
| Hider within line of sight | Valid silhouette, can be tagged with correct aim |
| Out-of-range geometry/Hider | Hidden normally outside configured vision |
| Weapon aimed at wall | No hit beyond first blocker |
| Hider sends fire/scan remote | Rejected |
| Seeker spams fire | Server cooldown and request limiter enforced |
| Malformed aim/round ID/vector | Rejected, no crash/no effect |
| Hit same Hider twice | Only first valid result counts |
| Scan with four Hiders anywhere | Four snapshot markers including cross-floor locations |
| Hider moves after scan | Marker remains at captured location only |
| Second scan at 19.9 seconds | Rejected |
| Scan at 20+ seconds | Accepted if hunt active |
| Scan after elimination | Omit eliminated target |
| Round ends mid-scan | All markers clear immediately on transition |
| Hider reset or departure | Forfeit; no respawn into active play |
| Seeker leaves | Abort, cleanup and return to lobby |
| Disconnected Hider slot replaced midround | New player waits, not added to locked roster |
| All Hiders tagged | Seeker wins once |
| Timer expires with survivors | Surviving Hiders win; late shots rejected |
| Result screen ends | Full role/camera/UI/remote state cleanup |
| Multiple consecutive rounds | No duplicated guns, overlays, listeners, stale markers or timers |
| Mobile portrait/landscape and gamepad | Safe buttons/bindings, readable UI |
| Network delay | Round state/cooldown still coherent; no client authority |
| Map connectivity | Required paths and spawns usable |
| Low-end device | Profile proxy/render cost and tune based on measurements |

Maintain `docs/TEST_PLAN.md` with manual steps, automated where possible, expected outcomes, actual outcome and status. Use Studio Start Server + 5 test clients (configure local server/test appropriately) for integration. Use Studio's device emulator for touch layout, network emulation if available, and performance profiling. Separate automated Luau tests, static validation, solo smoke tests and genuine five-client tests; never claim the latter if not executed.

## 11. Handoff deliverables

At completion, provide:
1. All working Luau scripts, native GUI code and original game assets/descriptors.
2. Reproducible Rojo project mapping and source layout.
3. Editable local Roblox place build if toolchain supports it; otherwise exact documented source-to-Studio workflow.
4. README with installation, build/sync, opening Studio, setting experience player cap, five-client playtest, and troubleshooting.
5. Game design, architecture diagram, map room/route manifest, remote contracts, balancing configuration and testing checklist.
6. List of completed phases, tests run, confirmed results, limitations, and remaining tasks.
7. An MVP that can be played end-to-end before adding additional game mechanics.

**Start now:** inspect current repository, identify the actual toolchain and files, create the milestone checklist, scaffold necessary source files, and implement M0 and M1 first. Proceed to the remaining milestones in dependency order, testing and fixing each one before the next. Do not introduce major new gameplay mechanics without creator approval. Keep all creator-requested core features intact.

---

# PART II — Sequential Claude Code follow-up prompts

Use these in the same repository and conversation if you prefer to direct Claude Code one milestone at a time. Reference Part I as the contract. Each prompt asks for execution, not a new speculative design.

## Prompt 1 — Establish repository and build workflow

```
Read the MANSION: BLACKOUT master specification. Inspect the current repo, existing files, Git state, project tooling, and Roblox Studio/Rojo availability. Implement milestone M0. Create a valid Rojo mapping, organized typed Luau files, Config, Types, NetNames, deterministic server/client bootstraps, README and implementation status. Create docs with the original concept and the architecture. Do not overwrite unrelated work or install unapproved/unrecognized tools. Run the available build/static checks and report exactly what was run. If Studio is not accessible, provide manual sync/build steps and mark runtime tests pending. Commit-ready source only; do not publish.
```

## Prompt 2 — Authoritative five-player match engine

```
Implement M1 in the existing repo. The server must wait for exactly five loaded players, run intermission, select one Seeker uniformly at random, lock the four Hiders, enforce 20 seconds of hiding grace, then run a 300-second hunt, resolve winners, and return everyone to lobby. Add private per-player role/status snapshots, readiness, disconnect/cancel rules, authoritative deadlines, idempotent elimination/forfeits, and deterministic state tests. Add a minimal lobby, role reveal and timer HUD. Make new joins wait during active rounds. Implement cleanup and test multiple rounds and four-player waiting. No weapon or scan shortcuts; create integration interfaces only as needed. Execute available tests and repair failures before moving on.
```

## Prompt 3 — Build the gigantic playable mansion

```
Implement M2. Generate an original gothic mansion blockout using the shared layout manifest: at least 26 distinct connected rooms/areas, two full floors plus basement, multiple vertical routes, circulation loops, staircases, wide corridors, meaningful hiding cover, safe spawn points, and a secure Seeker holding room. Keep the lobby separate. Layout should be a genuinely spatial, explorable, navigable mansion rather than a set of disconnected boxes. Add correct collision, door openings, cover, room/floor identifiers, and curated vision proxy tags/geometry. Use original Parts/materials and no copied maps or asset dependencies. Implement map validation and document the complete room/route manifest. Build and verify each connection in Studio if available; report manual walking tests still needed.
```

## Prompt 4 — Implement the core black-outline perception system

```
Implement M3 as the defining mechanic. First build a small test fixture with wall, doorway, furniture, floor/stairs and moving character proxies; prove depth and black background before scaling. For only the active Seeker, present a full-screen black outline-only view with dedicated viewport camera, black opaque occluder proxies and curated bright white edge geometry, synchronized to the real camera. Implement first-person controls, 65-stud culling, white silhouettes only when living Hiders are actually visible, walls/doors/floors blocking those silhouettes, no normal textures/colors/names or through-wall highlights, and fail-closed initialization. Use efficient registry and bounded updates, mobile-aware performance, and reliable cleanup when leaving the role or match. Preserve normal world appearance for all four Hiders. Verify actual rendering in Studio or provide a precise pending runtime test plan; never call a grayscale filter the finished feature.
```

## Prompt 5 — Implement the Seeker tag gun

```
Implement M4 with a fictional, non-graphic tag blaster. Add a minimal monochrome reticle and keyboard/mouse, gamepad and mobile inputs. Client submits only active round ID and normalized aim intention. Server validates role, active phase, deadline, character, finite aim, rate limits and 1.25-second cooldown, derives trusted muzzle/head origin and performs authoritative raycast within configured reach. Walls/furniture block shots; one valid tag eliminates one active Hider exactly once and updates remaining count. No realistic wounds, blood, or weapon replication details. Show hit/miss feedback and restore weapon/camera/input on cleanup. Create and run unit/integration tests where available, including wrong roles, malformed vectors, spam, blocked shots, duplicate tags and late shots.
```

## Prompt 6 — Implement the 20-second global detection pulse

```
Implement M5: Q/gamepad/touch activated detection ability, immediately ready at hunt start, with an exact server-enforced 20-second activation cooldown. Every valid activation snapshots positions of every remaining active Hider anywhere in the mansion (across walls and floors), sends only one private bounded result to the Seeker, and renders distinctive snapshot markers for exactly 3 seconds, including offscreen direction and floor information. Do not continuously track Hiders; markers represent positions at activation. Do not use FireAllClients to reveal locations. Server validates round, role, state, cooldown and eligibility. Use authoritative expiry/deadline, ignore stale events, remove markers on expiry/tag/round transition, and show a reliable cooldown display. Detection must never grant through-wall shots or normal vision. Test scan at 19.9 and 20+ seconds, cross-floor Hiders, moving targets, eliminated targets, early spam, round changes, and snapshot-only privacy.
```

## Prompt 7 — UI, atmosphere and device polish

```
Implement M6. Make the experience polished, tense, intuitive, and original. Use cohesive mansion material choices, readable normal Hider lighting, stark white-on-black Seeker rendering, restrained native Roblox HUD, clear role reveal, results, countdowns, remaining Hiders, shot readiness and scan cooldown. Make desktop, mobile and gamepad control bindings reliable. Preserve the simple MVP survival loop and existing architecture; do not copy Flee the Facility UI, maps, branding, music or assets. No paid items, store, progression or new mechanics. Profile the visual system, remove excess props/edge noise, tune readibility and document any adjustments to default config. Validate accessibility, screen layouts and cleanup.
```

## Prompt 8 — Full QA and editable handoff

```
Implement M7. Perform an end-to-end audit of the actual source against the master specification and test scenarios. Run static/build checks and automated tests that are installed; if Roblox Studio is available, run a real local server with 5 clients and verify complete matches, 1/4 role assignment, grace, outline depth/occlusion, firing, global scan cooldown, all win/abort paths, disconnects, and multiple rounds. If Studio is unavailable, do not claim live verification; write the precise manual checklist and how to open the place. Fix critical failures before final report. Produce a reproducible Rojo build, editable place file if supported, all source, configuration, network docs, map room/connection manifest, and tested README. Identify actual remaining limitations, runtime tests not run, and future extension points. No publishing or purchases.
```

---

## Creator review questions for the next iteration

These are choices to make *after* the first playable build; the MVP defaults above allow development to begin without blocking:

- Should a Hider simply survive five minutes, or eventually complete an escape objective?
- Should detection be manual on a 20-second cooldown (MVP), or automatically trigger every 20 seconds?
- Should the scan reveal a position snapshot (MVP) or briefly follow moving Hiders?
- Should a successful tag eliminate instantly (MVP) or create a team rescue opportunity?
- How large should the mansion feel after five-person playtesting?
- Should there be more interactive hiding mechanics after the physical-cover prototype is successful?
- What should the final game be called?

**End of master prompt.**
