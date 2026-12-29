# 02 — V4 authoritative architecture and integration contracts

## 1. Actual source audit
V3 design uses ActorService (human and NPC), RoundService, Profile/Progression, Loadout, MovementModifier, Proximity/Circle, Detection, Weapon/Contact, Map/Room/Destruction, Avatar/Skin/Marketplace, Spectator, Bot, DevCommand, Network and client controllers. Actual code may use other names/merge systems. Audit module ownership, map hierarchy/room volumes and tagged destructibles, collision/raycast filters, vision proxy registry, known UI layout, native inputs, Animator/R6-style avatar, existing asset catalog, profile store schema/receipts/pass IDs, bot behavior, actual version and Git/Studio deployment. Write real docs/V4_REPOSITORY_MAPPING.md and status. Do not create parallel systems if reuse possible; one source of authority per concern, no full rewrite or fake modules. Fix legacy bugs that block V4, report changes.

### Logical decomposition (adapt to actual paths)
```text
src/shared/
  Config.luau           # validated static/balance, costs, odds, role slots
  Types.luau
  NetNames.luau
  StatsRules.luau       # pure levels, effective base and bounded modifiers
  RewardRules.luau      # wheel + candidate mapping; eligible immutable award
  WeaponRules.luau      # cooldowns, dash and flame state transition math
  Catalog.luau         # safe public labels/config
  CleanupBin.luau
src/server/
  Services/
    ActorService / RoundService / SpawnService / MapService / RoomService
    ProfileService / TrophyTransactionService / ProgressionService
    LoadoutService / HunterStatsService / RewardService / WheelService
    ShopService / MarketplaceEntitlementService / AvatarService
    MovementModifierService / ProximityService / CircleAbilityService
    DetectionService / WeaponService / HitboxService / ContactWeaponService
    GunActionService / ScytheDashService / FlameActionService
    ActiveAbilityService / DestructionService
    AdminRoomService / DevCommandService / DeveloperPreviewService
    BotService / SpectatorService / NetworkService / RateLimiter
  Bots/ BotBrain / BotNavigation / Perception
  Storage/ ProfileStoreAdapter / MemoryProfileStoreAdapter
  Tests/ StatsRules / Economy / ProfileV4 / RewardRules / Weapons / AdminAccess
src/client/
  Controllers/
    RoundController / HUDController / InputController / CameraController
    VisionController / VisionProxyRegistry / ScanController / ProximityController
    StatsController / ProfileController / ShopController / LoadoutController
    RewardController / WheelController / ResultsController / SpectatorController
    WeaponController / AnimationController / FlameVFXController / AudioController
    AdminRoomController / BotLobbyController
  UI/
    TopDock / CompactHUD / HunterStatsPanel / WeaponSelection / SkinShop
    RewardOverlay / EnergyMeter / AdminCodeDialog / AdminRoomButton
    Theme
assets/ (actual original approved rigs, animations, visual effects, map geometry)
docs/v4/ (this kit)
docs/V4_IMPLEMENTATION_STATUS.md / V4_REPOSITORY_MAPPING.md / V4_TEST_RESULTS.md / V4_RELEASE_REPORT.md
```
This is a responsibility map, not required filenames. Existing trusted server code/allowlist/profile/active map templates stay server-owned, not ReplicatedStorage. Safe catalog labels and client presentation config may replicate; server actual authoritative duplicate verification required. Only actual supported engine APIs, do not invent capabilities or use unsafe third-party models/scripts. Keep official supported Studio workflow.

## 2. Authority graph
```text
Player connection / NPC slot -> ActorService -> RoundService -> sealed roster + locked stats/loadout/mode
                                 |      |
                            Avatar/Spawn Map/Room/Destruction -> stable breakable registry
                                 |      |
                 trusted action facade | -> Weapon/Contact/Gun/Dash/Flame + Scan/Circle
                                 |      |      -> MovementModifier / server spatial checks
                                 |      +----- -> immutable tag ledger, outcome
                                 |                    |
                                 +----> result finalization -> Wheel + RareReward draw
                                                            -> TrophyTransaction/Profile
Lobby Stats / Shop / Loadout -> validate own Profile/Entitlement -> atomic mutate
Admin barrier interaction -> verified server authorization -> DeveloperPreview (Practice only)
per-recipient NetworkService -> UI / camera/vision / animation / flame effects / audio
```
RoundService single owner phase/deadline/mode/roster/tag ledger, map generation, immutable result record. StatsService produces immutable server verified stats at lock from profile or trusted Practice preview. MovementModifierService one writer for effective movement, respects V3 priority/locks, stat base and bounded dash action. HitboxService canonical standardized rig shape and bounded stat forgiveness. WeaponService dispatch gates correct locked exclusive weapon/phase; action implementation can be delegated. All tag commits use one idempotent ledger; do not use independent Humanoid health or hit callbacks to award wins. DestructionService shared by Wallbreaker and flame, map instance token, authored protected groups, synchronized collision/vision/nav. ProfileService atomic update/merge and receipt spool. RewardService computes immutable candidate once; no client call picks reward. AdminRoom and /dev share trusted preview permission state, never profile max mutation. Client presentation no owner of authority; one controller for input, one camera/vision, one meter, one animation track manager with cleanup.

## 3. Typed record concepts
Adapt real typed Luau rather than fake paths. Actor model V3 remains human vs bot and current model generation.
```luau
type StatKind = "Speed" | "Visibility" | "Hitbox"
type HunterStats = {speed: number, visibility: number, hitbox: number} -- ints 0..5
type WeaponId = "Gun" | "Scythe" | "Fist" | "Flamethrower"
type SkinId = "Default" | "Fire" | "Ice" | "Electric"
type RoundMode = "Qualifying" | "Practice"
type LockedHunter = {
    actorKey: string, actorGeneration: number, roundId: string,
    weaponId: WeaponId, stats: HunterStats,
    circleId: string, abilityId: string, skinId: SkinId,
    preview: boolean,
}
type RareCandidate = "Trophies" | "Ice" | "Electric"
type FinalAward = {
    rewardId: string, roundId: string, userId: number,
    completedAt: number, lifetimeAmount: number, trophyAmount: number,
    rareCandidate: RareCandidate, oddsVersion: number,
    -- finalized candidate fixed. durable transaction determines duplicate fallback
}
type FlameState = "Ready" | "Charging" | "Firing" | "Recharging" | "Unavailable"
type FlameSession = {
    roundId: string, actorGeneration: number, actionId: string,
    inputSequence: number, state: FlameState,
    chargeStartedAt: number?, chargeEndsAt: number?,
    firingStartedAt: number?, fireEndsAt: number?,
    rechargeStartedAt: number?, readyAt: number?,
    breakCount: number,
}
```
Profile V4 separate doc, mutate only server. Server derives unique actorKey/userId from Player sender or trusted NPC internal interface, exact round/map/model generation checks. Bots don't have real profile, default stat0 and authorized Practice preset if needed. Store stats locked copy protected from later edits. No arbitrary userId in client mutation. Each dash/flame/fist tag links current action ID, target valid and not already tagged; dedup event replay.
- Result award candidate fixed in finalization transaction; award actual persisted receipt includes outcome applied (trophy amount or skin earned), not recomputed from subsequent existing ownership on replay. Wheel amount same every eligible winner in qualifying round. No extra draws on reconnect, UI, payout retry.
- DataStore callbacks pure/no yields/increment external state; profile transform reads latest and determines purchase/duplicate outcome atomic. Persist stable operation receipts and preserve migration marker. No profile read/write for bot or admin preview state. 
- Stats effective math deterministic from validated locked levels and V3 multipliers. Visual visibility server publishes safe range stat own Hunter/authorized Hunter spectator, no hidden target coordinate added. Hitbox math server-only, cosmetic geometry ignored. 
- Flame state transitions time-based server authoritative; charge blocked until exact3s, fire meter duration measured timestamps, recharge5s, no free emission before. Client UI interpolation only. Dash transient movement generation token, cooldown accepted start, swept contact and wall blocking. 
- Map destruction registry group state Alive/Destroyed, authorized cause Wallbreaker/Flame, active round/map identity, protected flag, collision/outline/nav updates exactly once; multiple attackers/events idempotent.

## 4. Remote contracts (names illustrative)
Extend actual V3 native RemoteEvents/typed contracts; no duplicate bootstrap. All C→S own sender, typed finite values, exact enum/length/count, rate limiting, phase/status/generation validation. Do not put trusted admin config in client code. No client-submitted victim/target damage, costs, level, ownership, trophy amount, RNG or deletion list.
| Remote | Direction | Authorized payload/behavior |
|---|---|---|
| RequestSnapshot / RoundSnapshot | C→S / S→C | phase, revision, current roundId, map/mode, own status, allowed actions, locked own stats/loadout safe fields |
| ProfileSnapshot | S→C private | lifetimeWins, trophies, own actual stats 0..5, earned/verified ownership, selections, save/revision, preview flag separate |
| RequestStatUpgrade | C→S | stat enum, unique correlation token only; server determines current level and cost5, lobby/intermission and ready profile |
| TransactionFeedback | S→C private | opId, status, actual updated own profile/version or error; no fake success before durable write |
| RequestPurchase | C→S | item enum Fire/Flamethrower only, correlation token; fixed server costs; out-of-phase deny |
| RequestLoadout | C→S | slot enum + item, valid owned/unlocked/authorized preview, lobby before lock |
| RequestPassRefresh | C→S | safe catalog skin enum Ice/Electric, own platform check, rate limit |
| ShopSnapshot | S→C private | actual pass price/availability/owned or earned, explicit choose; no client paid result grant |
| RequestAttack | C→S | roundId, valid Gun shot aim intention finite; ScytheDash start with limited direction intention if design needs, separate sweep existing; server resolves all targets |
| RequestTriggerState | C→S | roundId, inputSeq, Begin/End for equipped held weapon Gun/Flamethrower, optional finite aim intent on bounded rate; End cancels even if rate limit other spam |
| AttackState | S→C | own server accepted timings/feedback for Gun/Dash/Sweep; generic tags, no hidden Hider positions |
| FlameStateSnapshot | S→C private | round/action/state seq, state, chargeEndsAt, fireEndsAt, readyAt, meter parameters; no client control |
| CosmeticActionCue | S→C | approved non-grant animation/VFX state, actorKey and generation as normal world permits; not ordinary Hider location to Beast |
| DestructionDelta | S→C or replication | round/map id, authored group id, state/version, approved cause for VFX; no arbitrary instance from client |
| AdminPrompt | S→C private | near authorized/eligible gate, short token/expiry, safe prompt status; may present challenge to unauthenticated visitor but never admit |
| RequestAdminCode | C→S | bounded exact in-game code string, issued token; actual current sender near lobby gate, allowlist checked, no passwords/accounts |
| AdminAccessState | S→C private | trusted permit version/expiry/status, no public admin list or secret leakage |
| RequestMaxPreview | C→S | lobby session permit + action; server checks location inside admin room and creator authorization, no desired item/wins args |
| DevStatus | S→C private | preview enabled/disabled, effective preview all available and stats5, Practice label, actual ownership unchanged |
| RoundReward | S→C private | roundId, wheel amount, candidate/outcome actually applied, lifetime and trophy amount, skin unlock, save state/version |
| WheelResult / Spectator / Scan / Proximity | existing | preserve V3 private and public permission boundaries; no new target leaks |

### Input policy
For Gun, either one immediate request and bounded client repeat or server controlled held session (prefer actual prior reliable approach). Use one consistent source; no duplicate firing via Tool.Activated and native button. Server clock accepts at most one per 1/3s, no backlog bursts. Trigger release/cancel, role/round changes and timeout on lost input stops; rate-limit aim updates independent. For Flame server state machine accepts held begin with monotonically increasing seq, charge3s, renew aim/hold heartbeat at bounded rate, End cancels and starts appropriate recharge. Duplicate begin no reset/faster charge; stale seq ignored. If input heartbeat lost or model invalid, stop safe; ensure legitimate long hold works under ordinary latency, never rely solely on client End.
Scythe dash direction derive trusted current character/facing, optionally clamped intent; no target positions/teleport coordinates. Fist no attack remote. Admin button may be real native ProximityPrompt or ClickDetector with server handler plus explicit UI feedback; even engine events not sufficient authorization, validate distance/phase/permit and actor generation.

## 5. Phase and permission matrix
| Context | Upgrade/buy/select | Gameplay action | Spectate | Admin |
|---|---|---|---|---|
| Qualifying-ready lobby/intermission before lock | own ready actual profile | No | eligible ongoing nonparticipant | authorized code/preview only before lock; preview forces next Practice |
| Hide/Prepare/locked | No | No (existing staging) | nonparticipants only | no grant/toggle active actor |
| Hunt Beast | No | exactly locked weapon + equipped ability + scan | No | No |
| Active Hider | No | none | No | No |
| Spectator / lobby late join | lobby-only eligible policy, no current roster effect | No | validated target | not interfere active round; preview next Practice |
| Results/Cleanup | result display, durable award ongoing; select once lobby | No | exit | no stale state |
| Practice authorized dev | preview choices not real profile writes | same gating/physics as normal | normal nonparticipant | preview session only; no durable reward |
All profile mutation calls reject outdated schema or unconfirmed availability. Real user purchase must explicitly choose, no auto spending or automatic Robux prompt. Admin known code doesn't prove identity. All test force controls isolated Studio authorized/pure tests; not production backdoor.

## 6. Cleanup and performance
- One round scheduler. Separate bounded weapon schedulers only while active: Gun interval, Dash short motion, Fist contact sampler existing, Flame ~12–15Hz exposure checks. At most locked 4 Hiders/candidates, authored registry spatial filters only; no every-frame full Workspace scan. Use bounded VFX pools and safe animation track cache, no unbounded particle/connection allocation. 
- Server motion validation accounts for upgraded speed, B Circle/Wallbreaker and permitted dash; don't reject valid role abilities but don't permit client noclip. V3 actual network ownership limitations: robust server observed path, current geometry and generation checks; not exploit-proof promises.
- On phase end/deadline/tag/role swap/respawn/weapon/round change: cancel held inputs/charge/fire/dash, stop animations/VFX/cues, remove hit proxies and modifiers, invalidate pending delayed damage/destruction, reset bar/cooldowns to defined next-round state, remove admin permits and restore session state as appropriate, destroy old round map after actors safe. Profile queued writes survive round cleanup only, with idempotent immutable commands.
- Spectator sees only eligible appropriate POV; no ordinary Hider effects in Beast/spectator Beast view. Gun/Flame/Dash visual feedback to Beast generic, no Hider marker. Hider own tag feedback and world VFX authorized; no blocked sound hidden-position channel. Update proxy render on destructible changes, never fail-open to normal colored world.
- Tests verify repeated rounds no growing active tasks/sounds/animations/instances/bots, actor generation stale errors, UI recovery, performance frame/time/memory and server step measured under actual Studio where possible.
