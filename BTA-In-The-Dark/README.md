# BTA In The Dark

A Roblox hide-and-seek game for 3 to 5 players in a three-floor mansion. One random player is the Seeker, who sees only white outlines on black. Everyone else hides.

| Seeker | Hider |
|---|---|
| ![Seeker view](docs/images/seeker.jpg) | ![Hider view](docs/images/hider.jpg) |

- Hiders get 20 seconds to hide, then must survive 5 minutes.
- The Seeker tags Hiders with a light blaster (one hit, 1.25 s between shots, 90 studs).
- Every 20 seconds the Seeker can scan. It marks where each Hider was at that moment for 3 seconds, through walls and floors.
- The Seeker wins by clearing out all the Hiders. Any Hider left when time runs out wins.

| Action | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Fire | Left click | RT | FIRE |
| Scan | Q | LB | SCAN |

## Play it

Open `place/BTA-In-The-Dark.rbxl` in Roblox Studio. A round needs at least three players: in the **Test** tab, choose a local server with **3 to 5 players** and start it.

To try a round with fewer people, select **Workspace** and add number attributes such as `Test_MinPlayers` = 2 or `Test_HuntSeconds` = 60. Any number in `src/shared/Config.luau` can be overridden this way. A text attribute `Test_ForceSeeker` set to a username picks the Seeker. These work only in Studio.

## Before you publish

In the experience settings on Roblox, set **maximum players to 5**, allow the devices you want (computer, phone, tablet, console), and fill in the content questionnaire. Scripts cannot set these.

## Work on it

The code in `src/` is the source of truth. The place file is built from it.

```bash
rokit install                                            # tools, once
rojo build -o place/BTA-In-The-Dark.rbxl                 # rebuild the place
rojo serve                                               # or sync live into Studio
lune run tests/rules                                     # round, weapon and scan rules
lune run tests/map                                       # map connectivity and cover
```

Balance numbers are in `src/shared/Config.luau`. The map is data in `src/shared/MapLayout.luau`, and furniture in `src/shared/Furniture.luau`.

## Problems

- **Stuck on "Waiting for players":** at least three players must be loaded and alive in the lobby.
- **Rojo won't connect:** its Studio plugin and the `rojo` command must be the same major version. This project uses port 34880.
- **Seeker sees only black with a message:** the outline view failed to build. Look for `[Vision]` in the Output window. It stays black on purpose.

More: [design](docs/GAME_DESIGN.md), [architecture](docs/ARCHITECTURE.md), [map](docs/MAP_LAYOUT.md), [network](docs/NETWORK_CONTRACTS.md), [audio](docs/AUDIO.md), [tests](docs/TEST_PLAN.md), [status](docs/IMPLEMENTATION_STATUS.md), [original spec](docs/MASTER_SPEC.md).
