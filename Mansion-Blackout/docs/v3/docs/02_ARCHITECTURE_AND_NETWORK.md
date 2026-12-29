# 02 — Actual system architecture and authoritative contracts

## 1. Repository audit and integration
The V2 proposal used `src/shared/`, `src/server/Services/`, `src/server/Map/`, `src/client/Controllers/`, `src/client/UI/`; actual source may differ. Inspect existing modules, git status, `default.project.json`/Rojo mapping or other game workflow, existing Roblox place data, scripts, dev tools, assets, remotes, package management, DataStore profile schema, any existing MarketplaceService integration, actual UI/camera/render architecture, and deployment configuration. Avoid replacing stable systems. Write `docs/V3_REPOSITORY_MAPPING.md`: each V3 module responsibility -> actual path; document merged/reused code; list changed constants and migration risks. Read existing repo instructions; don't duplicate bootstraps/control owners. Detect V2 bugs that affect V3 and fix.

### Proposed logical tree (adapt, not blindly scaffold)
```
src/
  shared/
    Config.luau
    Types.luau
    NetNames.luau
    RoundRules.luau
    EntitlementRules.luau
    MovementRules.luau
    WheelRules.luau
    ActorRules.luau
    ShopCatalog.luau                 -- SAFE catalog IDs and labels only
    GeometryRules.luau
    CleanupBin.luau
  server/
    Main.server.luau
    Services/
      RoundService.luau
      ActorService.luau              -- unified real human / NPC records
      PlayerStateService.luau        -- adapt existing; human session lifecycle
      BotService.luau                -- queued slots, spawn, bounded AI
      RoleService.luau
      SpawnService.luau
      AvatarService.luau             -- standard rig factory and outfits
      MapService.luau
      RoomService.luau
      DestructionService.luau        -- tagged breakable groups, current round only
      MovementModifierService.luau
      ProximityService.luau
      CircleAbilityService.luau
      DetectionService.luau          -- V2 scan
      WeaponService.luau
      HitboxService.luau
      ContactWeaponService.luau
      ActiveAbilityService.luau      -- Wallbreaker
      SpectatorService.luau
      LoadoutService.luau
      ProfileService.luau
      ProgressionService.luau
      WheelService.luau
      ShopService.luau
      MarketplaceEntitlementService.luau
      DevCommandService.luau
      NetworkService.luau
      RateLimiter.luau
    Bots/
      BotBrain.luau
      BotNavigation.luau
      Perception.luau
    Map/Layouts/                    -- existing Compact, Medium, LargerMedium
    Storage/
      ProfileStoreAdapter.luau
      MemoryProfileStoreAdapter.luau
    Tests/
      ActorRules.spec.luau
      CircleRules.spec.luau
      MovementRules.spec.luau
      ContactRules.spec.luau
      WallbreakerRules.spec.luau
      ProfileV3.spec.luau
      ShopRules.spec.luau
      WheelRules.spec.luau
      BotRules.spec.luau
      DevPermissions.spec.luau
      NetworkPermissions.spec.luau
  client/
    Main.client.luau
    Controllers/
      RoundController.luau
      HUDController.luau
      InputController.luau
      CameraController.luau
      VisionController.luau
      VisionProxyRegistry.luau
      ScanController.luau
      ProximityController.luau
      WeaponController.luau
      AbilityController.luau
      SpectatorController.luau
      ShopController.luau
      LoadoutController.luau
      ProfileController.luau
      BotLobbyController.luau
      WheelController.luau
      AudioController.luau
    UI/
      TopDock.luau
      CompactHUD.luau
      ShopPanel.luau
      LoadoutPanel.luau
      SpectatorHUD.luau
      WheelOverlay.luau
      Results.luau
      Theme.luau
assets/                              -- actual approved original source assets
docs/
  v3/
  V3_IMPLEMENTATION_STATUS.md
  V3_REPOSITORY_MAPPING.md
  V3_TEST_RESULTS.md
  V3_RELEASE_REPORT.md
```
Place trusted server code, dev allowlists, private profiles and map templates only in trusted server containers, not ReplicatedStorage. Public catalog can contain safe display and item metadata, but server enforces entitlements. Actual source structure should map to real DataModel. Keep one NetworkService creating remotes, no duplicate independent scripts.

## 2. Dependency ownership
RoundService sole owner of phase, locked Roster, map ID, roundId, session mode, deadlines, immutable result. ActorService owns all participant runtime identity and current model generation. PlayerStateService only human connection/readiness; BotService produces NPC actors. Spawn/AvatarService create validated human/bot character using supported rigs. Map/Room/DestructionService define active geometry and membership. MovementModifierService is **only** writer of effective speed/freeze/jump policy for active actors, via named modifiers; don't let separate powers overwrite Humanoid speed directly. WeaponService/ContactWeaponService, CircleAbilityService, ActiveAbilityService and DetectionService check shared trusted actor/round context. All tags commit through one RoundService ledger transaction. ProfileService owns durable data via update/merge. ProgressionService consumes immutable final award command; WheelService supplies one selected multiplier atomically in finalization. ShopService handles atomic Fire spend; MarketplaceEntitlementService handles platform Ice verification; LoadoutService validates choice, not UI. DevCommandService only trusted access policy. Client controllers render server-granted state; one CameraController and one VisionController preserve restricted perception. AudioController consumes proximity/round cues (not secret AI or Hider coordinates).

### Relationship
```text
Humans + queued NPCs -> ActorService -> RoundService -> frozen roster/map/mode
                                  |         |
Avatar/Spawn <- map/roles -------+         +--> immutable result -> Wheel -> Progression -> Profile
                                   |
                           trusted actor action facade
                       /           |               \
                  Weapon/Contact  Circle/Scan     ActiveAbility/Destruction
                       |             |                 |
                       +----> ledger |         movement modifiers
                                     |
                            Proximity/Movement service
                                      |
                             per-recipient NetworkService
                                      |
   Round/Avatar/Camera/Vision/HUD/Shop/Spectate/Audio controllers
```
Do not yield inside authoritative state mutation (phase check, cooldown, tag batch, outcome, wheel draw/award list). DataStore/purchase ownership checks, path computation, map build and asset loading can yield; complete outside critical mutation with round/actor/profile generation checks.

## 3. Actor abstraction
Actual code may represent participants by numeric userId. Refactor to typed discriminated key, not fake Roblox UserIds, while preserving real human persistence keys.
```luau
type ActorKind = "Human" | "Bot"
type ActorKey = string -- "H:<UserId>" or "B:<serverGeneration>:<botIndex>"
type Role = "None" | "Beast" | "Hider" -- preserve internal existing Hunter enum if needed
type Status = "Lobby" | "Ready" | "Active" | "Eliminated" | "Forfeited" | "Spectator" | "Failed"
type Weapon = "Gun" | "Scythe" | "Fist"
type Circle = "Boost" | "Freeze"
type Ability = "None" | "Wallbreaker"
type Skin = "Default" | "Fire" | "Ice"
type Loadout = {weapon: Weapon, circle: Circle, ability: Ability, skin: Skin}
type Actor = {
    actorKey: ActorKey, kind: ActorKind,
    userId: number?, player: Player?, -- human only, authoritative reference
    character: Model?, characterGeneration: number,
    role: Role, status: Status, roundId: string?,
    loadout: Loadout?, -- only equipped for Beast
    joinedAt: number,
}
type MatchMode = "Qualifying" | "Practice"
type RoundContext = {
    id: string, phase: string, revision: number,
    mapVariant: string, activeMap: Model?,
    mode: MatchMode, lockedActorKeys: {ActorKey},
    beastActorKey: ActorKey, deadline: number?,
    hiders: {[ActorKey]: boolean},
    tags: {[ActorKey]: {byActorKey: ActorKey, method: string, at: number}},
    finalized: boolean, outcome: string?,
}
```
- Bot actorKey distinct from human; no invented Player instance, no game pass checks, profile or DataStore access for NPC. Map role count includes both. Public display uses safe name (e.g. Bot 1) + bot badge, never impersonating a real account.
- All runtime operations resolve actorKey and check current round, role/status/model generation. Human remotes resolve actor from sender Player, never from client supplied actor ID. Bot brain calls a trusted internal action facade with its own actorKey; applies identical gameplay gates and cooldowns, no fake remotes.
- Human character lifecycle robust with overridden avatar factory and Roblox CharacterAdded; ensure ActorService maps Model/Root to current actor. Spectator target list includes bots where appropriate. V2 APIs accepting Player for gameplay must be adapted to actor facade, not cast NPC as Player. Maintain per-human Player mapping only for UI/remotes and persistence.
- Add bot actor only before lock; no duplicate actorKey, no active roster size >5, at least one human; map variant selection uses total locked count. End round cleans and resets actor entries while retaining queued bot slots logically, destroying NPC models/path tasks. Human joining after lock stays lobby/spectator.
- Use immutable finalized round record containing locked human IDs, tag ledger, human winner IDs, mode, sequence/counter, multiplier, award amounts, roundId and completion timestamp. Receipt IDs globally collision-resistant stable across retries.

## 4. Access and permissions
| Action | Sender/context | Rules |
|---|---|---|
| Add/Remove bot | ready human lobby/intermission | one slot each, cap 5 total, humans priority, no active roster mutation |
| Select preference | profile-ready human lobby/intermission | item enums, server entitlement, dev preview only if trusted and Practice |
| Buy Fire | own human profile, shop/lobby | atomically spend >=10 credits, owned check; no cost from client |
| Prompt Ice | eligible explicit shop user action | configured verified pass ID, owns? disabled if unavailable, no automatic purchase |
| Refresh Ice | own profile | server rate limit and official ownership check; callback not arbitrary grant |
| Dev toggle | trusted allowlisted creator | exact /dev command, lobby only; practice override; session-scoped |
| Spectate | nonparticipant | authorized live target only incl. bot; never active actor |
| Attack/Scan/Wallbreaker | active Beast in Hunt | proper weapon/circle/ability grant, cooldown, deadline, active map/model |
| Contact tag | internal server service | Fist only, physical contact, roster, deadline and blockers |
| Freeze/boost | internal proximity events | selected class, live occupancy/entry, correct actor generation |
| Wheel draw | internal finalization | one draw per third completed qualifying or practice counter, no remote roll |
| Win award | immutable server outcome | human winners in Qualifying only, exactly once by receipt |
| Destruction | internal active Wallbreaker path | current map, tagged group, movement contact, protected rules and cap |

## 5. Network events (adapt to actual V2 remotes)
Public safe snapshots include phase, deadline, human/bot counts, map size, mode and remaining active Hiders. Private data only to human recipient. Round/actor generation/revision attached to volatile events to ignore stale. Never broadcast exact hidden Hider positions or names/ids for alerts. Bot actions don't need Player events.
| Suggested remote | Direction | Payload/behavior |
|---|---|---|
| RequestSnapshot / RoundSnapshot | C→S / S→C | safe personalized V2 snapshot + current/queued bot counts, mode, allowedActions, selected loadout, private status/cooldowns |
| RequestBotChange | C→S | action Add or Remove; server uses sender, no client count or actor assignment |
| LobbyRosterSnapshot | S→C | humanReady, queuedBots, totalReady, max 5, next mode, revision; sanitized |
| RequestLoadoutPreference | C→S | slot enum, item enum; check threshold/ownership + current phase |
| ProfileSnapshot | S→C | own lifetimeWins, winCredits, unlocks, ownedSkins, selections, Ice check status, save state, trusted preview flag |
| RequestBuyFire | C→S | fixed item ID Fire (or no args), client operation correlation only; price server constant, stable transaction receipt |
| ShopFeedback | S→C | owned/purchase status, trusted updated credits, error; no secrets |
| RequestIceOwnershipRefresh | C→S | no ownership claim; own player platform lookup (rate limited) |
| RequestAttack | C→S | roundId, valid Gun/Scythe attack ID, finite gun aim intent; no Fist attack remote |
| RequestScan | C→S | roundId, V2 manual scan rules |
| RequestAbility | C→S | roundId, abilityId Wallbreaker; server checks equipped ability; never send wall list, speed, duration |
| AbilityState | S→C | roundId, ability state/expiry/nextReadyAt, own modifier display |
| ProximityState | S→C | Beast generic boolean; Hider private own nearby state; no coordinates |
| FreezeState | S→C | affected Hider only, roundId, freeze expiry, stateSeq; generic Beast confirmed freeze cue without target position |
| DestructionVisualDelta | S→C (or replication) | current mapId, authored breakable group id, state/revision; no actor positions; map proxy removal synchronized |
| RequestSpectate / SpectatorTargets | C→S / S→C | target actorKey from safe authorized list; server resolves model/current generation; bot/human display names/roles; no active participant authorization |
| WheelResult | S→C | roundId, mode, sequence, showWheel, multiplier 1..5, exact odds version, animEndAt; public result with no personal wins |
| RoundResult | S→C | outcome, private awardedAmount, save status, lifetime/credits if confirmed, mode; no client award ack as trigger |
| ScanStart/Frame/End | S→C | V2 private timed reveal for Beast and eligible restricted Beast POV only; actor tokens support bots; bounded frames |
| DevStatus | S→C | authorized user only: preview toggle and next Practice label; no public allowlist or admin info |

Use V2 RateLimiter and cheap malformed-input rejection. Token bucket example Add/Remove bot at most 2/s and short shared lobby mutation lock, selection 4/s, shop 1/s (with in-flight guard and idempotent state), ownership refresh rare, scan/ability limited per cooldown, spectate 4/s; do not change legitimate Gun rapid rate. Validate length, exact types, finite vectors, slot/item enum, roundId, role, phase, own profile status. Client cannot ask to freeze, apply speed, grant wins/passes, set bot role in standard, choose scan targets, destroy Instance, load asset or roll multiplier. Avoid arbitrary RemoteFunction long yields. Preserve real player safety chat APIs, no custom unfiltered public chat.

## 6. Movement and effect ownership
All speed/jump/freeze changes flow from MovementModifierService. Store base stats per supported rig/role, named modifier entries and authoritative expiration; recalc on any change, never restore stale saved WalkSpeed. Freeze dominates (effective movement 0), Wallbreaker boost overrides circle boost, boost overrides base; no stacking. Integrate spawn, CharacterAdded, NPC path pause, teleport and cleanup. Use server-authoritative validations/collision ownership where supported, account for Roblox client-owned character replication limitations and latency. No claim exploitable-client-proof movement.

DestructionService indexes authored breakable tag groups once per active map; room/floor/outer safety static metadata. Server removes eligible collision/visibility proxies and notifies path/vision registry. Map destruction state round-scoped not saved. Always regenerate/restore from template. See powers for contact and safe geometry.

## 7. Scheduling, privacy and cleanup
- Round FSM one scheduler, proximity 10 Hz, Fist contact 15–20 Hz only when Fist active, Wallbreaker bounded movement checks only during activation, bot brain low-frequency with capped path requests, active scan bounded updates; no whole-map Workspace scans per frame.
- State generation ids for delayed freeze thaw, Wallbreaker expiration, room cast, bot path result, avatar creation, ownership response, UI animation, spectator camera target and scan. At each completion verify effect belongs to current round/actor generation. Never affect next round.
- Cleanup disconnects Touched hints, cancels NPC brain/path tasks, clears frozen movement, destroys models/rigs/effects and temporary map, resets dev preview at session leave or off, restores camera/local transparency/controls, stops audio loops, clears wheel presentation. Persistent queues survive round cleanup only as intended (profile saves). Cancel stale purchase callbacks from disconnected players; platform entitlement verified next join.
- Standardized avatar/skin visuals never expose ordinary Hiders to Beast. Bot AI must not receive hidden Hider positions from server outside intended perception; server services use actual positions for validation not decision advantage. Normal Roblox replicated character positions are not exploit-proof; no extra always-on exact-location feed.
- Test one human + bots, 3/4/5 human matches, role/character swaps, status/identity/type errors, overlapping effects, round abort, repeated maps and stale packets. Use actual Studio tests for physics and camera; mock only pure logic.
