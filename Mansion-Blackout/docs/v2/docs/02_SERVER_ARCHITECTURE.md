# 02 — Server, client and network architecture

## 1. Approach: upgrade rather than rewrite
Read the existing project source tree and V1 notes. V1 proposed Rojo `src/shared`, `src/server/Services`, `src/server/Map`, and `src/client/Controllers`; actual structure may differ. Reuse V1's existing working RoundService, role handling, VisionController, map builder, input and audio if present. Add or split modules only where ownership is not already clear. Write `docs/V2_REPOSITORY_MAPPING.md` with actual source paths and legacy-to-V2 mapping. Do not have two bootstraps, two timer loops, two weapon validators, two map generators, or two competing camera controllers.

### Proposed tree (logical, reconcile with repo)
```
default.project.json
src/
  shared/                        -> ReplicatedStorage/Shared
    Config.luau                   # presentation-safe shared constants
    Types.luau                    # typed contracts
    NetNames.luau
    RoundRules.luau               # pure functions: roster, outcomes, deadlines
    GeometryRules.luau            # distance, floor and bounds helpers
    WeaponRules.luau              # pure cooldown, arc, finite checks
    MapDefinitions.luau           # static room IDs/layout descriptors as safe
    CleanupBin.luau
  server/                         -> ServerScriptService
    Main.server.luau
    Services/
      NetworkService.luau
      RateLimiter.luau
      RoundService.luau
      PlayerStateService.luau
      RoleService.luau
      SpawnService.luau
      MapService.luau
      RoomService.luau            # room / floor membership
      DetectionService.luau       # active scan sessions
      ProximityService.luau       # nearby set, enter/exit hysteresis
      WeaponService.luau          # authoritative dispatch & cooldown
      HitboxService.luau          # target volumes and occlusion
      LoadoutService.luau         # equipped weapon, lobby preference
      ProgressionService.luau     # immutable round award commands
      ProfileService.luau         # persistence, idempotent credits
      SpectatorService.luau       # entitlement and public target roster
      (existing equivalent services)
    Map/
      MansionBuilder.luau
      MapValidator.luau
      Layouts/Compact.luau
      Layouts/Medium.luau
      Layouts/LargerMedium.luau
    Storage/
      ProfileStoreAdapter.luau
      MemoryProfileStoreAdapter.luau
    Tests/
      RoundRules.spec.luau
      MapDefinitions.spec.luau
      RoomRules.spec.luau
      ProximityRules.spec.luau
      WeaponRules.spec.luau
      ProgressionRules.spec.luau
      ProfileStore.spec.luau
      NetworkPermissions.spec.luau
  client/                         -> StarterPlayer/StarterPlayerScripts
    Main.client.luau
    Controllers/
      RoundController.luau
      CameraController.luau
      InputController.luau
      VisionController.luau
      VisionProxyRegistry.luau
      HiderVisibilityController.luau
      ScanController.luau
      ProximityController.luau
      WeaponController.luau
      SpectatorController.luau
      ProfileController.luau
      HUDController.luau
      AudioController.luau
      ResultsController.luau
    UI/
      Theme.luau
      HUD.luau
      Lobby.luau
      LoadoutPanel.luau
      SpectatorHUD.luau
      Results.luau
    Audio/
      SoundCatalog.luau
      MixRules.luau
  assets/                         # authorized source assets, if project supports
    audio/                        # source + attribution manifest
    map/                          # original modular geometry
docs/
  v2/                             # supplied V2 specifications
  V2_IMPLEMENTATION_STATUS.md
  V2_REPOSITORY_MAPPING.md
  V2_TEST_RESULTS.md
  V2_AUDIO_MANIFEST.md
```
Do not place trusted service code in ReplicatedStorage. Templates belong in ServerStorage or appropriate current project storage. Only active map instance and necessary assets in Workspace. All client scripts use one owner per effect. Avoid requiring server services from client scripts.

## 2. Authority and dependencies
```
                        +-------------------+
                        | RoundService      | authoritative FSM/clock
                        +--------+----------+
                                 | round context, lifecycle
       +-------------------------+--------------------------+
       |                         |                          |
   PlayerState/Role          Map/Room                    Profile/Loadout
   Spawn/Spectator               |                          |
       |                         |                         awards
       +---> WeaponService <-- HitboxService                 ^
       |        | valid tags      | geometry                 |
       |        +---------------> RoundService -------------+
       +---> DetectionService  (private scan)
       +---> ProximityService  (private recipient states)
       | 
   NetworkService + validation/rate limit
       | per-recipient snapshots/events
       v
   RoundController -> Camera/Vision/Spectator/Weapon/HUD/Audio
```

**RoundService** owns mutable phase/round context. Dependencies call public methods/facades, not mutate its internal tables. Use a non-yielding single critical operation for checking action eligibility, computing valid hits, committing tags and resolving outcome; expensive asset generation/persistence runs outside. Round state events emitted after commit. Elimination changes a participant from Active to Eliminated once; an effect cannot count a removed target twice.

**PlayerStateService** authoritative participant records and live character identity. Observe CharacterAdded/removing, Humanoid death and player leaving. Track CharacterGeneration or actual current model reference to reject stale action/target after respawn.
**MapService / RoomService** select layout once, clone/build map, validate, own map ID and current instance, canonical collision/room metadata and safe spawns. Provide room lookup without repeated Workspace scans.
**WeaponService** validates exclusive weapon and attack, cooldowns, origin/aim; delegates spatial tests; commits via RoundService. No direct writes to profile or health-based truth as winner logic.
**DetectionService** manages scan expiry, recipient, bounded outline/location updates; no action outside live hunt. **ProximityService** samples live positions once per tick; calculates per-Hider near state; Hunter receives aggregated boolean only. **SpectatorService** computes eligibility/targets; no private scan data to active Hiders or arbitrary requests.
**ProfileService** stores validated lifetime wins and preference; update operations only from trusted progression/loadout pathways. **ProgressionService** computes immutable award list from result ledger and sends idempotent write operations. Do not award from client UI.
**NetworkService** creates remotes once, dispatches typed verified payloads, handles permissions and reject logging. No repeated connection installs per round. Avoid sending full player profile or internal state tables.
**Client RoundController** applies latest snapshot, signals phase/role/status; other controllers subscribe to it. One **CameraController** owns CurrentCamera, CameraSubject, camera mode, and restore state. One **VisionController** owns Hunter overlay, proxies, visibility suppression and mode. SpectatorController requests a camera/vision mode rather than writes conflicting camera state. AudioController subscribes to state and transitions; no independent player-location tracking.
All destructible systems implement mount/start, update, stop/unmount, idempotent cleanup. Store connections and task cancellation tokens. Destroy viewport/world clones and restore LocalTransparencyModifier/camera/UI changes on every role transition. Handle map spawn failures with round abort and cleanup.

## 3. Server types and invariants (illustrative Luau)
```luau
type Role = "None" | "Hunter" | "Hider" -- adapt actual Seeker enum
type ParticipantStatus = "Lobby" | "Active" | "Eliminated" | "Forfeited" | "Spectator"
type Phase = "Waiting" | "Intermission" | "Prepare" | "Hide" | "Hunt" | "RoundEnd" | "Results" | "Cleanup"
type WeaponId = "Gun" | "Scythe"
type AttackId = "Fire" | "Melee" | "RoomSweep"
type Outcome = "HunterWins" | "HidersSurvive" | "NoContest" | "Aborted"
type Participant = {
    userId: number,
    role: Role,
    status: ParticipantStatus,
    characterGeneration: number,
    joinedRoundId: string,
    equippedWeapon: WeaponId?, -- populated ONLY for Hunter
    removedAt: number?,
    removalReason: string?,
    eliminatedByUserId: number?,
}
type RoundContext = {
    roundId: string,
    revision: number,
    phase: Phase,
    lockedSize: number,
    mapVariantId: string,
    hunterId: number,
    participants: {[number]: Participant},
    deadline: number?,
    startedAt: number?,
    scan: {nextScanAt: number, expiresAt: number?, sequence: number},
    cooldowns: {[AttackId]: number},
    outcome: Outcome?,
}
type WinAward = {
    roundId: string,
    userId: number,
    amount: number, -- must equal 1
    reason: "HunterAllTags" | "HiderSurvived",
    completedAt: number,
}
```
- Unique globally collision-resistant round ID (e.g. server/job identity + GUID); do not reuse IDs across restarts or Studio servers.
- Exactly one active Hunter after Hunt start and no more than lockedSize-1 Hiders. Participant status moves monotonically to inactive, never back to active in same round.
- No attacks or scans in lobby/hide/results, no attack by non-Hunter, no target from another round, no credit outside completed outcome. Server rejects late input before processing.
- Weapon selection stable through the hunt. One exclusive weapon attribute on trusted participant record; tool presence is presentation and not authority.
- Never yield inside outcome mutation/awards list calculation. Mark finalized flag and frozen result; only then schedule persistence.
- Loadout entitlement is server-computed from loaded profile, not client inventory. DataStore writes are asynchronous; handle errors and retries.
- Keep `activeMap` identity on context to prevent an old cloned instance from affecting new round.

## 4. Remote contract
Use existing RemoteEvents/RemoteFunctions if semantically compatible. All request payload fields validated for exact type/range/count; lengths capped; no dynamic arbitrary instance resolution. For state/messages include round ID + revision or monotonically increasing sequence. Server sends authoritative timestamps. Client cannot send a hit list, target, damage amount, claimed position, room ID, win amount, cooldown completion, role or user ID for progression.

| Remote (suggested name) | Channel | Payload (illustrative) | Enforcement / recipient |
|---|---|---|---|
| RequestSnapshot | C→S | none | per-user rate limit; respond with personalized safe state |
| RoundSnapshot | S→C | revision, roundId?, phase, phaseEndsAt?, readyCount, lockedSize?, mapId?, yourRole, yourStatus, livingHiderCount, outcome?, allowedActions, equippedWeapon? | individualized; public counts only |
| RequestWeaponPreference | C→S | weaponId | lobby/intermission only; ready profile; unlocked, valid enum |
| ProfileSnapshot | S→C | wins?, profileState, unlockedWeapons, preferredWeapon, pendingWinCount?, revision | own data only; authoritative |
| RequestAttack | C→S | roundId, attackId, aimDirection? | active Hunter; correct weapon; finite unit vector for Gun only; melee uses server facing; room ability no client room parameter |
| AttackFeedback | S→C | roundId, actionSeq, attackId, accepted, nextReadyAt, resultCode, tagsCount? | Hunter only; no victim identity/location outside scan |
| CombatCue | S→C | roundId, cueKind, authorized recipient/context | own/local legitimate presentation; no baseline private coordinates |
| RequestScan | C→S | roundId | active Hunter; ready cooldown |
| ScanStart | S→C | roundId, scanSeq, expiresAt, nextScanAt | Hunter ONLY; possibly permitted Hunter-view spectator with same restrictions |
| ScanFrame | S→C | roundId, scanSeq, frameSeq, serverSampleAt, bounded list of {opaqueRoundTargetId, position, floorId, orientation / proxyDescriptor} | only while scan active, Hunter ONLY or explicitly authorized Hunter-POV spectator; max 4 |
| ScanEnd | S→C | roundId, scanSeq, reason | private to relevant viewer; local expiry also enforced |
| HiderScanWarning | S→C | roundId, scanSeq, expiresAt | active Hiders: generic warning only |
| ProximityState | S→C | roundId, stateSeq, isNear, tier? | Hunter: boolean only; Hider: own tier; no other Hider data |
| RequestSpectate | C→S | roundId, targetUserId or direction(enum) | nonparticipant only; target must currently be active from round roster |
| SpectatorTargets | S→C | roundId, viewerEligible, target list {userId, role, displayName}, currentTarget? | authorized spectator only, bounded 5 |
| SpectatorState | S→C | roundId, approvedTarget?, approvedMode, revision | only authorized spectator; no active player requests |
| EliminationNotice | S→C | roundId, yourStatus, reason | affected participant |
| RoundResult | S→C | roundId, outcome, confirmedTagCount, forfeitsCount, yourAward, persistenceStatus | private result incl. personal credit |

A minimal ScanFrame can be omitted when existing normally replicated avatars allow an authorized client to render correct real-time silhouette by local proxy while server grants a timed reveal, but **do not** turn normal replication into a new permanent explicit location feed. At reveal end, default-deny presentation, remove cached scan targets and ignore late frames. Do not send exact target data through public attributes/events or to lobby. Private player data must use `FireClient`; do not use `FireAllClients` for scan, profile, proximity or spectator-target authorization.

### Permissions
| Role/status | Attack | Scan | Preference | Spectator |
|---|---|---|---|---|
| Lobby/nonparticipant | No | No | Yes if not locked and profile ready | Yes if active round |
| Active Hider (Hide/Hunt) | No | No | No | No |
| Active Hunter (Hide) | No | No | No | No |
| Active Hunter (Hunt) | Equipped weapon only | Yes | No | No |
| Eliminated/forfeited connected | No | No | Next-round preference only if permitted outside active lock; default lobby-only | Yes during Hunt |
| Results/Cleanup | No | No | Lobby-only after cleanup | No |

### Validation/rate limiting
- Reject invalid roundId, stale phase/status, expired clock, wrong loadout or role, invalid action enum, absent character or Humanoid, nonfinite vectors (`NaN`, infinity, wrong type), tiny or giant magnitude, extra fields, inappropriate aim arguments.
- Normalize finite aim only after bounds checks. Rate limit remote calls separately from gameplay cooldowns; e.g. requests token bucket capacity 8/refill 6 per second for gun (comfortably above 3.3 accepted/s), tighter for scan/loadout/spectate/snapshot. Tune to observed legitimate input; reject malformed traffic cheaply; log sampled counts, do not flood logs. Server clock enforces cooldown no matter client timing.
- Validate client intent against plausible current character/aim direction as appropriate for camera design. Client camera not authoritative; derive shot origin on server. Never trust client raycast or target ID. Do not use damage/healing callbacks as proof of win.
- Handle Roblox character client ownership and replication latency honestly; sanity check position within active map and recent legitimate movement, with tolerance for ordinary lag. No claiming perfect anti-cheat. Keep anti-cheat changes limited to game validation, not invasive monitoring.
- Prevent duplicate UI/controllers by keeping one source of input binding, one snapshot dispatcher, and one clock render loop. Clear per-player limiter state after leave.

## 5. Scheduling and cleanup
- One round FSM scheduler; one proximity sampling task at configured Hz; one scan refresh task while reveal valid; map built once per round/variant if templates cached; no per-frame server mesh scans.
- Thin client rendering updates on appropriate RenderStepped/render hook only for active camera/proxy/ring visuals. Cache geometry registry from tagged/dynamic map; incremental updates for doors/changes and aged-out proxies. Client interpolation smooths temporary scan positions; expired scans never extrapolate.
- Use generation tokens (round ID + phase token + character generation) for async tasks, room-sweep windup, effects, music fades, spectator changes, persistence callbacks. Persistence callbacks may outlive the round but cannot mutate later round rewards/state.
- At cleanup: cancel sample loops and pending actions, clear cooldown state, ring markers, target cache and attack bindings; remove equipped tools and collision/proxy objects; destroy temporary map; restore camera and visibility; stop/fade role audio; reset public/private UI; load lobby character; leave trusted profiles intact.
- On failed setup/map validation, never fall back to an unsafe arena or visible Hider layout without explicit validation. Abort before Hunter release and log actionable issue. On client vision failure, block Hunter ordinary world visually (black fail-closed) and provide safe retry/status; never reveal avatars as fallback.

## 6. Roblox integration references (verify current APIs)
Official creator documentation: https://create.roblox.com/docs — client/server model, remotes, raycasts, spatial queries, collision filtering, Camera/ViewportFrame, ContextActionService or input system, Sound/SoundGroup, DataStoreService, Studio multiplayer testing. Use current supported API and existing project's patterns. Rojo: https://rojo.space/docs/. Verify actual local tools with commands such as `rojo --version`, existing lint/test runner commands and actual mapping; do not assume tools exist. Roblox Studio may require manual operation for interactive tests, audio import/permissions and experience cap. Record exact manual steps and blocked tests.
