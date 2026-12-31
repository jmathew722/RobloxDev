# Architecture

## Actors

A round is played by actors: players (`H:<userId>`) and bots (`B:<n>`). The round machine, weapons, scan, circle and movement take actors, so a bot follows exactly the rules a player does. Only profiles, purchases and network messages need a real player.

## Server (`src/server`)

| Module | Job |
|---|---|
| `Logic/RoundMachine` | The one state machine: outcomes, one-time awards, round counting, the wheel draw |
| `Logic/*Rules`, `RateLimiter` | Pure rules, tested with Lune |
| `Services/RoundService` | Runs the machine against actors: mode, map, spawns, loadout, snapshots |
| `Services/ActorService`, `SpawnService`, `AvatarService` | Who is playing; characters; the blocky figure and the Beast's outfits |
| `Services/MapService` | Builds one map per round, breaks pieces of it, puts it back |
| `Services/MovementService` | The only writer of walk speed and jump |
| `Services/WeaponService`, `ContactService` | Blaster, dash, sweep; the Fist's body contact |
| `Services/FlameService` | The Flamethrower: charge, fire, who is caught, what catches fire |
| `Services/BurnService` | Furniture on fire: untouched, burning, gone. `BurnRules` lists what may burn |
| `Logic/BotSkill` | How good a Bot and a ProBot are, and the ProBot's sets |
| `Services/DestructionService` | The one way a wall or prop is destroyed, for Wallbreaker and fire alike |
| `Services/AbilityService` | The Beast's one ability: which it is, Wallbreaker, and Downward Smash (landing, fall, who is caught) |
| `Services/SamuraiService` | The Great Samurai: armour, Charging Slash, caltrops, Black Slash. `SamuraiRules` holds the rules |
| `Services/ProductService` | Robux receipts for the Great Samurai: saved first, then granted |
| `Services/TauntService` | Taunt Roles: scream, punch, syringes, Mini Beast alert, arming, Angel shield |
| `Services/FieldService` | Self-Destruct and Flashbang: the rings, the slow, who is caught, who is told |
| `Services/DuelService` | The King's Challenge: one person, one robot, a hall of its own |
| `Services/DetectionService` | What the Beast may see: the scan, a scream and an alert, each with its own end time |
| `Services/ProximityService` | The circle, 10 times a second: alert, Boost, Freeze, and where somebody came in |
| `Services/BulletService` | The bullets in the air: moved on the server, stopped by the first thing met |
| `Services/TradeService`, `Logic/TradeSession` | The trading table; the handing over is `shared/Settlement` |
| `Services/AdminRunService` | Developers trying a challenge without it counting |
| `Services/BotService` | Bots: roster and behaviour |
| `Services/SpectatorService` | Who may watch whom |
| `Services/ProfileService`, `PassService` | Wins, trophies, stats, items, loadout (DataStore; memory in Studio); the Ice and Electric game passes |
| `Services/DevService`, `DevAccess` | The developer preview and the only list of who may use it |
| `Services/AdminRoomService` | The Admin Room: code question, one-person permit, barrier, buttons |
| `Services/NetworkService` | Remotes with rate limits |

**Hider speed:** frozen (0) > Scream (38.4) > base (19.2). An Angel is moved by its own flight body on its player's device, inside the rooms of the map: `FlightRules.inside` asks the layout whether all the space round a point lies in open rooms, the client flies and films by it, and the server puts back a body that is outside.

**Roles in a round:** a participant keeps its key and has a role (Seeker, Hider, Mini, Angel), a status and a revision. Every role action names the round, the revision and a rising sequence number; anything stale is dropped. Only Hiders count as living, so an Angel cannot keep a round going. `RoundMachine` alone decides knockout, conversion and the end of the round.

**Swapped bodies:** when the server changes someone's body on purpose (Beast, Mini), `SpawnService` marks the old one as retired first, so losing it does not count as dying.

**Speed priority:** staging or frozen (0) > Wallbreaker (40.8) > Boost (25.5) > base (20.4, Hiders 19.2). The highest one that applies is the speed. The Speed stat raises the Beast's base by up to 12.5%, and the other two scale with it. Slows (bomb ring, caltrops, Black Slash) come after that: only the strongest counts, and each ends by itself.

**Waiting for the house:** a player's own device moves their figure, so it would drop through floors that have not loaded there. `MovementService` holds each player where they start until their device reports the whole house (`MapController`), for 8 seconds at most.

**One big move at a time:** a dash or sweep windup, an active Wallbreaker and a charging or burning flame refuse each other.

**Trophies and rare drops:** the round machine draws once per human winner when a qualifying round ends. `ProfileRules.award` turns that draw into trophies or a skin in the same write as the wins, and the receipt stores the result, so a retry repeats it and never draws again. The results screen shows only what was saved.

**Admin Room:** getting in needs the right code *and* being on the server's developer list; the code alone is worth nothing. The permit is a collision group on that one character and ends on leaving, respawning or the round locking.

**Dead Zone, Flash Step and Dash:** `ZoneService` counts whole seconds inside the ring; `RoundService.due()` settles it, the devices and the clock strictly in order of time. `FlashStepService` lets one character through the inner walls' collision group and puts it back beside a wall if its time ends inside one. `BurstService` asks `DashRules` how far a Dash may go, and `MovementService` carries the body there on the server.

**Bots** know what a person in their place could: a Hider bot what it sees and its own heartbeat; a Beast bot a scan's result, "someone is near", and the last place it saw someone. They walk with `PathfindingService` at player speeds.

**A trade** is written down first (`MansionBlackout_Trades_v1`), then the copies are put on hold in both saves, then one write decides, then each save is changed. Whatever breaks in between, the next person to load finishes it from the journal. Before the decision it is undone, after it it is completed; it is never half done.

## Client (`src/client`)

`ClientState` holds the snapshot, profile and spectator choice. Controllers only display and send intent.

- `VisionController` draws the Beast's view: black solids and white edges from `MapLayout`, in a ViewportFrame over the screen. It contains no characters. Broken pieces are removed from it by the same group ids the server used.
- `ScanController` owns a second, see-through ViewportFrame with only the revealed Hiders, so they show through walls and vanish on time.
- `ActionsController` shows the action buttons, the only thing of the game's own on screen during a round. `RoleController` holds the player's role state, `RoleEffects` draws what everyone sees of it (wings, rings, syringes), `AngelController` flies. `Wings` builds and moves the feathers. `PunchMotion` is the rhythm of the two fists, shared by `ViewmodelController` (the Beast's own view) and `PoseController` (everyone else's). `AmbientController` lets nearby leaves and curtains sway, never for the Beast; `Quality` says whether this device gets the extra detail.
- `FieldController` draws the rings and warnings, `MaskController` the black or white sheet of a Flashbang, under the buttons and over the world.
- `LocomotionController` walks every body with `shared/Gait`: worked out on each device, looks only.
- `BulletController`, `EntryController`, `GemController` and `TradeController` draw bullets, entry arrows, catch effects and the trading table. `EyeButton` hides the lobby bar.
- `ZoneController` draws the Dead Zone's ring for everyone and the Hider's own gauge.
- `ViewmodelController` draws the Beast's own weapon and hand in a second picture over the outlines; `FlameStream` draws fire for the Beast, `EffectsController` for everyone else, and `BurnController` the burning furniture.
- `SamuraiController` draws the armour, swords and slashes, never in the Beast's view. `HazardController` draws caltrops and the stomp in both worlds.
- `PoseController` poses the Beast's joints on every client (punches, dash, flame) from attributes the server sets on the character. Looks only.
- `HoldFireController` is the trigger on touch screens: it watches a thumb on the right half of the screen (`HoldRules`: held 0.14 s, one finger, not on a button) without taking the touch, so the camera and thumbstick keep working.
- `CameraController` is the only code that moves the camera.
- `HUDController.layout()` decides which panels show. One `menu` variable means one drop-down open at a time.

## Shared (`src/shared`)

`MapVariants` (rooms, doors, stairs) → `MapLayout` (walls, floors, furniture, outline edges, breakable groups) → the server builds Parts and the client builds outlines from the same data, so they cannot drift apart. Walls between two rooms are cut into panels `W<n>`, furniture is `P<n>`. The outer shell, floors, stairs, walls beside stairs, pillars and the Beast's room have no group, so nothing can break them.

`Catalog` lists every item, its slot and its price in wins, trophies or a pass. `StatsRules` says what each upgrade level is worth and `RewardRules` holds the rare-drop odds.

## Saved data

Store `MansionBlackout_PlayerProfiles_v2`, key `Player_<userId>` (the same records since V2, upgraded in place):

`{schemaVersion = 6, lifetimeWins, trophies, hunterStats, ownedWeapons, ownedEarnedSkins, copies, grants, ownedTaunts, ownedAbilities, blackSword, challenges, preferences, awardReceipts, purchaseReceipts, migratedFromVersion}`

- A V5 record becomes V6 the first time it is saved: each skin it owns becomes one copy with its gemstone, once.
- A V4 record is upgraded the first time it is saved, with everything kept and nothing granted.
- A V3 record is upgraded the same way: the credits that were left become trophies, nothing is granted. A V2 record's `wins` become both lifetime wins and trophies, once.
- Game passes are never saved here; Roblox is asked each time.
- Wins are written with `UpdateAsync` and the round's ID as a receipt, so retries cannot count twice. Buying and upgrading check and spend in the same write; an upgrade also names the level the player saw, so a double click buys one point.
- A failed or unreadable load is never treated as a new player. Rounds that player joins are practice until it loads.
- Receipts are kept 7 days; retries stop after 1 hour. If a server crashes while DataStores are down, a pending win is lost.
- **Rolling back:** older code refuses V6 records and leaves them alone, so nobody loses wins, but players who already moved to V6 would see "wins can't be loaded". Prefer fixing forward.

## Security limits

Roblox replicates characters to every client, so a modified client can find Hiders. The game only hides them from the normal view. The server never trusts a client for tags, timing, rooms or wins.

## Looks (V11)

| Module | Job |
|---|---|
| `shared/Visuals/Materials` | Which picture a surface gets, by its material and palette colour; plain Roblox material when there is none |
| `shared/Visuals/Bound` | The uploaded pictures. Written by the tool, never by hand |
| `tools/visuals/realism.py` | Fetches, processes, checks and binds pictures. Never part of the game |
| `client/Quality` | Low, Medium, High or Auto for this visit. Decoration only |
| `client/SkinFx`, `Controllers/CosmeticsController` | The Beast's cloak, streaks and small bits in the air, on screens that see it in the open |
