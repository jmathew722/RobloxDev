# Mansion Blackout

Hide-and-seek for 3 to 5 players on Roblox. One player is the **Beast**, who sees only white outlines on black. Everyone else hides.

**Play:** https://www.roblox.com/games/99136580835216/Mansion-Blackout

![Mansion Blackout](docs/images/thumbnail.png)

| Beast's view | Lobby |
|---|---|
| ![Beast view](docs/images/hunter.jpg) | ![Lobby](docs/images/lobby.jpg) |

## Rules

- Hiders get 20 seconds to hide, then must survive **3 minutes**.
- The map grows with the lobby: 3 get a compact house, 4 a medium one, 5 a two-storey mansion.
- The Beast never sees a Hider, except for 3 seconds after a **scan** (every 20 seconds), when every Hider is outlined through walls.
- The **B Circle**, 20 studs around the Beast, speeds the Beast up 1.25x while anyone is inside. The Beast learns only that someone is near.
- Hiders who survive get a win. The Beast gets one only by tagging everyone. Every win is also one **credit**.
- Every third full round spins a free **bonus wheel**: the round's wins count 1x to 5x (60, 25, 9, 5 and 1%).
- Short of people? **Add bots**, up to five in total. Rounds with bots are practice and save nothing.

## Loadout

One item per slot, chosen in the lobby. It applies when you are the Beast. Lifetime wins are never spent.

| Slot | Items |
|---|---|
| Weapon | Blaster (free), Scythe (3 wins), Fist (10 wins: touch to tag, no button) |
| B Circle | Boost (free), Freeze (5 wins: whoever enters is held for 2 seconds) |
| Ability | Wallbreaker (7 wins: 5 seconds at double speed, smashing inner walls and furniture until the round ends) |
| Skin | Default, Fire (10 credits, once), Ice (Roblox game pass). Looks only |

## Controls

| Action | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Fire or slash (hold to repeat) | Left click | RT | FIRE / SLASH |
| Scan | Q | LB | SCAN |
| Room sweep (Scythe) | E | RB | SWEEP |
| Wallbreaker | R | Y | BREAK |
| Hide or show the UI | H | D-pad up | Hide UI |
| Spectate: previous, next, leave | Left, Right, Backspace | D-pad, B | buttons |

The lobby has five drop-down menus (Loadout, Shop, Bots, Spectate, Options); one opens at a time. During a round there is only **Info**.

## Work on it

The code in `src/` is the source of truth; the place file is built from it.

```bash
rokit install                                  # tools, once
rojo build -o place/Mansion-Blackout.rbxl      # rebuild the place
rojo serve                                     # or sync live into Studio (port 34880)
lune run tests/rules                           # rules
lune run tests/map                             # all three maps
```

A round needs three: press Play and add two bots, or start a local server with 3 to 5 players in Studio's **Test** tab. To try numbers quickly, add attributes to **Workspace** such as `Test_HuntSeconds` = 30, or `Test_ForceSeeker` = a username. Studio only.

Studio keeps wins in memory, so testing never touches real players' saves.

## Docs

[status](docs/V3_IMPLEMENTATION_STATUS.md), [test results](docs/V3_TEST_RESULTS.md), [release report](docs/V3_RELEASE_REPORT.md), [test plan](docs/TEST_PLAN.md), [architecture](docs/ARCHITECTURE.md), [design](docs/GAME_DESIGN.md), [maps](docs/MAP_LAYOUT.md), [network](docs/NETWORK_CONTRACTS.md), [V2 to V3 mapping](docs/V3_REPOSITORY_MAPPING.md), [V3 spec](docs/v3/README.md).

Older versions: [V2 status](docs/V2_IMPLEMENTATION_STATUS.md), [V2 results](docs/V2_TEST_RESULTS.md), [audio](docs/V2_AUDIO_MANIFEST.md), [V1 to V2 mapping](docs/V2_REPOSITORY_MAPPING.md), [V2 spec](docs/v2/README.md). V1 is kept at the git tag `v1`.
