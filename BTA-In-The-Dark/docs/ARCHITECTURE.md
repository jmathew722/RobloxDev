# Architecture

```
server/Main
  NetworkService    creates remotes, rate limits, checks argument counts
  MapService        builds the mansion and lobby from MapLayout
  RoundService      runs RoundMachine, sends each player their own snapshot
    SpawnService    character loading, lobby readiness, teleports
  WeaponService     validates shots, raycasts, asks RoundService to tag
  DetectionService  scan cooldown and the one-off position snapshot
  Logic/            pure rules, tested offline

client/Main
  ClientState       latest snapshot; everything reacts to it
  VisionController  Seeker's black view
    VisionProxyRegistry  room and wall outlines
    CharacterProxies     Hider figures
  WeaponController, ScanController, InputController, CameraController, HUDController,
  SoundController

shared/  Config, Types, NetNames, RoundRules, MapLayout, Furniture, BoxShape, MapValidator
```

## Round state

`Logic/RoundMachine` is the only code that changes the phase, roles or results. It takes the clock, the random pick and the side effects as inputs, so the offline tests drive it without Roblox. A round can end only once, and every round gets a new id that clients must quote back.

## One map, two uses

`MapLayout` is a table of boxes and edges. The server turns the boxes into Parts. The Seeker's client turns the same boxes into black solids and the edges into white lines. Collision and outlines cannot disagree, because neither is drawn by hand.

`Furniture` lists every piece as parts with a mode: `outlined` (solid, and the Seeker sees it), `solid`, or `detail` (decoration the Seeker never sees and shots pass through). `MapValidator.checkFurniture` rejects decoration that looks like cover but is not solid, parts that leave the footprint, and faces that would flicker. Surfaces are Roblox's built-in realistic materials, tinted by `Palette`, so there are no texture files to load.

## Seeker view

A full-screen `ViewportFrame` with flat lighting, so black stays black and white stays white.

- **Occlusion:** the black solids have real depth, so near objects hide far ones.
- **Which rooms to draw:** starting from the Seeker's room, the client looks through doorways and keeps only rooms with a line of sight. This runs ten times a second; the camera follows every frame.
- **Hiders:** drawn only if alive, within 65 studs, and at least one of five body points has a clear line to the Seeker's eye.
- **Failure:** the black curtain goes up before anything else. If the view breaks, the Seeker sees black, never the normal world.

## Limits

- Roblox sends every character to every client. A cheater with a modified client can remove the black view. The game never sends extra position data, but it cannot stop that.
- Players control their own character's movement, as in most Roblox games, so speed hacks are possible. Roblox's Server Authority mode would address this and is a sensible later step.
- The server does not compare shot direction with the way the avatar faces. The first version did, and it rejected honest quick turns.
- StreamingEnabled is off so that collision always matches the outlines.

## Changes from the spec's file list

- `RoleService` and `PlayerStateService` are part of `RoundMachine`: roles and status change only there.
- `ResultsController`, `Lobby`, `RoleReveal` and `Results` are part of `HUD` and `HUDController`.
- `CleanupBin` was not needed.
