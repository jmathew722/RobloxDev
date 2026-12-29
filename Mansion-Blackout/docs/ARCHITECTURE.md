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
| `Services/WeaponService`, `ContactService` | Blaster, slash, sweep; the Fist's body contact |
| `Services/AbilityService` | Wallbreaker: speed, cooldown, what gets hit |
| `Services/DetectionService` | The scan |
| `Services/ProximityService` | The circle, 10 times a second: alert, Boost, Freeze |
| `Services/BotService` | Bots: roster and behaviour |
| `Services/SpectatorService` | Who may watch whom |
| `Services/ProfileService`, `PassService` | Wins, credits, Fire, loadout (DataStore; memory in Studio); the Ice game pass |
| `Services/DevService`, `DevAccess` | `/dev` preview for the listed creator |
| `Services/NetworkService` | Remotes with rate limits |

**Speed priority:** staging or frozen (0) > Wallbreaker (34) > Boost (21.25) > base (17, Hiders 16). The highest one that applies is the speed.

**Bots** know what a person in their place could: a Hider bot what it sees and its own heartbeat; a Beast bot a scan's result, "someone is near", and the last place it saw someone. They walk with `PathfindingService` at player speeds.

## Client (`src/client`)

`ClientState` holds the snapshot, profile and spectator choice. Controllers only display and send intent.

- `VisionController` draws the Beast's view: black solids and white edges from `MapLayout`, in a ViewportFrame over the screen. It contains no characters. Broken pieces are removed from it by the same group ids the server used.
- `ScanController` owns a second, see-through ViewportFrame with only the revealed Hiders, so they show through walls and vanish on time.
- `CameraController` is the only code that moves the camera.
- `HUDController.layout()` decides which panels show. One `menu` variable means one drop-down open at a time.

## Shared (`src/shared`)

`MapVariants` (rooms, doors, stairs) → `MapLayout` (walls, floors, furniture, outline edges, breakable groups) → the server builds Parts and the client builds outlines from the same data, so they cannot drift apart. Walls between two rooms are cut into panels `W<n>`, furniture is `P<n>`. The outer shell, floors, stairs, walls beside stairs, pillars and the Beast's room have no group, so nothing can break them.

`Catalog` lists every item, its slot and its price in wins, credits or a pass.

## Saved data

Store `MansionBlackout_PlayerProfiles_v2`, key `Player_<userId>` (the same records as V2, upgraded in place):

`{schemaVersion = 3, lifetimeWins, winCredits, ownedSkins, preferences, awardReceipts, purchaseReceipts, migratedFromVersion}`

- A V2 record becomes V3 the first time it is saved: `wins` is copied to both lifetime wins and credits, once.
- Wins are written with `UpdateAsync` and the round's ID as a receipt, so retries cannot count twice. Buying Fire checks and spends in the same write.
- A failed or unreadable load is never treated as a new player. Rounds that player joins are practice until it loads.
- Receipts are kept 7 days; retries stop after 1 hour. If a server crashes while DataStores are down, a pending win is lost.
- **Rolling back:** V2 code refuses V3 records and leaves them alone, so nobody loses wins, but players who already moved to V3 would see "wins can't be loaded". Prefer fixing forward.

## Security limits

Roblox replicates characters to every client, so a modified client can find Hiders. The game only hides them from the normal view. The server never trusts a client for tags, timing, rooms or wins.
