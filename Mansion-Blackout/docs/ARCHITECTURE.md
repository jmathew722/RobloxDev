# Architecture

## Server (`src/server`)

| Module | Job |
|---|---|
| `Logic/RoundMachine` | The one state machine; outcomes and one-time awards |
| `Logic/WeaponRules`, `ProximityRules`, `ProfileRules`, `SpectatorRules`, `ScanRules`, `RateLimiter` | Pure rules, tested with Lune |
| `Services/RoundService` | Runs the machine against players: map choice, spawns, loadout, snapshots |
| `Services/MapService` | Builds exactly one map variant per round |
| `Services/WeaponService` | Blaster, slash, room sweep |
| `Services/DetectionService` | The scan |
| `Services/ProximityService` | The circle, 10 times a second |
| `Services/SpectatorService` | Who may watch whom |
| `Services/ProfileService` | Wins and weapon choice (DataStore; memory in Studio) |
| `Services/SpawnService`, `NetworkService` | Characters; remotes with rate limits |

## Client (`src/client`)

`ClientState` holds the snapshot, profile and spectator choice. Controllers only display and send intent.

- `VisionController` draws the Hunter's view: black solids and white edges from `MapLayout`, in a ViewportFrame over the screen. It contains no characters.
- `ScanController` owns a second, see-through ViewportFrame with only the revealed Hiders, so they show through walls and vanish on time.
- `CameraController` is the only code that moves the camera.

## Shared (`src/shared`)

`MapVariants` (rooms, doors, stairs) → `MapLayout` (walls, floors, furniture, outline edges) → the server builds Parts and the client builds outlines from the same data, so they cannot drift apart.

## Saved data

Store `MansionBlackout_PlayerProfiles_v2`, key `Player_<userId>`: `{schemaVersion, wins, preferredWeapon, receipts}`. A win is written with `UpdateAsync` and the round's ID as a receipt, so retries cannot count twice. A failed or unreadable load is never treated as a new player. Receipts are kept 7 days; retries stop after 1 hour. If a server crashes while DataStores are down, a pending win is lost.

## Security limits

Roblox replicates characters to every client, so a modified client can find Hiders. The game only hides them from the normal view. The server never trusts a client for tags, timing, rooms or wins.
