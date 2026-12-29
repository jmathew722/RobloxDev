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
| `Services/FlameService` | The Flamethrower: charge, energy, who burns, what burns through |
| `Services/DestructionService` | The one way a wall or prop is destroyed, for Wallbreaker and flame alike |
| `Services/AbilityService` | Wallbreaker: speed, cooldown, what gets hit |
| `Services/DetectionService` | The scan |
| `Services/ProximityService` | The circle, 10 times a second: alert, Boost, Freeze |
| `Services/BotService` | Bots: roster and behaviour |
| `Services/SpectatorService` | Who may watch whom |
| `Services/ProfileService`, `PassService` | Wins, trophies, stats, items, loadout (DataStore; memory in Studio); the Ice and Electric game passes |
| `Services/DevService`, `DevAccess` | The developer preview and the only list of who may use it |
| `Services/AdminRoomService` | The Admin Room: code question, one-person permit, barrier, buttons |
| `Services/NetworkService` | Remotes with rate limits |

**Speed priority:** staging or frozen (0) > Wallbreaker (34) > Boost (21.25) > base (17, Hiders 16). The highest one that applies is the speed. The Speed stat raises the Beast's base by up to 12.5%, and the other two scale with it.

**Waiting for the house:** a player's own device moves their figure, so it would drop through floors that have not loaded there. `MovementService` holds each player where they start until their device reports the whole house (`MapController`), for 8 seconds at most.

**One big move at a time:** a dash or sweep windup, an active Wallbreaker and a charging or burning flame refuse each other.

**Trophies and rare drops:** the round machine draws once per human winner when a qualifying round ends. `ProfileRules.award` turns that draw into trophies or a skin in the same write as the wins, and the receipt stores the result, so a retry repeats it and never draws again. The results screen shows only what was saved.

**Admin Room:** getting in needs the right code *and* being on the server's developer list; the code alone is worth nothing. The permit is a collision group on that one character and ends on leaving, respawning or the round locking.

**Bots** know what a person in their place could: a Hider bot what it sees and its own heartbeat; a Beast bot a scan's result, "someone is near", and the last place it saw someone. They walk with `PathfindingService` at player speeds.

## Client (`src/client`)

`ClientState` holds the snapshot, profile and spectator choice. Controllers only display and send intent.

- `VisionController` draws the Beast's view: black solids and white edges from `MapLayout`, in a ViewportFrame over the screen. It contains no characters. Broken pieces are removed from it by the same group ids the server used.
- `ScanController` owns a second, see-through ViewportFrame with only the revealed Hiders, so they show through walls and vanish on time.
- `PoseController` poses the Beast's joints on every client (punches, dash, flame) from attributes the server sets on the character. Looks only.
- `CameraController` is the only code that moves the camera.
- `HUDController.layout()` decides which panels show. One `menu` variable means one drop-down open at a time.

## Shared (`src/shared`)

`MapVariants` (rooms, doors, stairs) → `MapLayout` (walls, floors, furniture, outline edges, breakable groups) → the server builds Parts and the client builds outlines from the same data, so they cannot drift apart. Walls between two rooms are cut into panels `W<n>`, furniture is `P<n>`. The outer shell, floors, stairs, walls beside stairs, pillars and the Beast's room have no group, so nothing can break them.

`Catalog` lists every item, its slot and its price in wins, trophies or a pass. `StatsRules` says what each upgrade level is worth and `RewardRules` holds the rare-drop odds.

## Saved data

Store `MansionBlackout_PlayerProfiles_v2`, key `Player_<userId>` (the same records as V2 and V3, upgraded in place):

`{schemaVersion = 4, lifetimeWins, trophies, hunterStats, ownedWeapons, ownedEarnedSkins, preferences, awardReceipts, purchaseReceipts, migratedFromVersion}`

- A V3 record becomes V4 the first time it is saved: the credits that were left become trophies, nothing is granted. A V2 record's `wins` become both lifetime wins and trophies, once.
- Game passes are never saved here; Roblox is asked each time.
- Wins are written with `UpdateAsync` and the round's ID as a receipt, so retries cannot count twice. Buying and upgrading check and spend in the same write; an upgrade also names the level the player saw, so a double click buys one point.
- A failed or unreadable load is never treated as a new player. Rounds that player joins are practice until it loads.
- Receipts are kept 7 days; retries stop after 1 hour. If a server crashes while DataStores are down, a pending win is lost.
- **Rolling back:** older code refuses V4 records and leaves them alone, so nobody loses wins, but players who already moved to V4 would see "wins can't be loaded". Prefer fixing forward.

## Security limits

Roblox replicates characters to every client, so a modified client can find Hiders. The game only hides them from the normal view. The server never trusts a client for tags, timing, rooms or wins.
