# Mansion Blackout

Hide-and-seek for 3 to 5 players on Roblox. One random player is the Hunter, who sees only white outlines on black. Everyone else hides.

**Play:** https://www.roblox.com/games/99136580835216/Mansion-Blackout

![Mansion Blackout](docs/images/thumbnail.png)

| Hunter's view | Lobby |
|---|---|
| ![Hunter view](docs/images/hunter.jpg) | ![Lobby](docs/images/lobby.jpg) |

## Rules

- Hiders get 20 seconds to hide, then must survive **3 minutes**.
- The map grows with the lobby: 3 players get a compact house, 4 a medium one, 5 a two-storey mansion.
- The Hunter never sees a Hider, except for 3 seconds after a **scan** (every 20 seconds), when every Hider is outlined through walls.
- A **circle** of 20 studs surrounds the Hunter. A Hider inside it hears the music turn; the Hunter only learns that someone is near.
- Hiders who survive get a win. The Hunter gets a win only by tagging every Hider.
- **3 wins** unlock the Scythe, free. It slashes, and can sweep a whole room every 40 seconds. Choose it or the blaster before the round.
- Anyone not playing the running round can spectate.

## Controls

| Action | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Fire or slash (hold to repeat) | Left click | RT | FIRE / SLASH |
| Scan | Q | LB | SCAN |
| Room sweep (Scythe) | E | RB | SWEEP |
| Spectate: previous, next, leave | Left, Right, Backspace | D-pad, B | buttons |

## Work on it

The code in `src/` is the source of truth; the place file is built from it.

```bash
rokit install                                  # tools, once
rojo build -o place/Mansion-Blackout.rbxl      # rebuild the place
rojo serve                                     # or sync live into Studio (port 34880)
lune run tests/rules                           # rules
lune run tests/map                             # all three maps
```

A round needs three players: in Studio's **Test** tab start a local server with 3 to 5. To try numbers quickly, add attributes to **Workspace** such as `Test_HuntSeconds` = 30, or `Test_ForceSeeker` = a username. Studio only.

Studio keeps wins in memory, so testing never touches real players' saves.

## Docs

[status](docs/V2_IMPLEMENTATION_STATUS.md), [test results](docs/V2_TEST_RESULTS.md), [test plan](docs/TEST_PLAN.md), [architecture](docs/ARCHITECTURE.md), [design](docs/GAME_DESIGN.md), [maps](docs/MAP_LAYOUT.md), [network](docs/NETWORK_CONTRACTS.md), [audio](docs/V2_AUDIO_MANIFEST.md), [V1 to V2 mapping](docs/V2_REPOSITORY_MAPPING.md), [V2 spec](docs/v2/README.md).

V1 is kept at the git tag `v1`.
