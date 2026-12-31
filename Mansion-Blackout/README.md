# Mansion Blackout

Hide-and-seek for 3 to 5 players on Roblox. One player is the **Beast**, who sees only white outlines on black. Everyone else hides.

**Play:** https://www.roblox.com/games/99136580835216/Mansion-Blackout

![Mansion Blackout](docs/images/thumbnail.png)

| Beast's view | Lobby |
|---|---|
| ![Beast view](docs/images/hunter.jpg) | ![Lobby](docs/images/lobby.jpg) |

## Rules

- Hiders get 10 seconds to hide, then must survive **3 minutes**.
- The map grows with the lobby: 3 get a compact house, 4 a medium one, 5 a two-storey mansion.
- The Beast never sees a Hider, except for 3 seconds after a **scan** (every 10 seconds), when every Hider is outlined through walls.
- The **B Circle**, 20 studs around the Beast, speeds the Beast up 1.25x while anyone is inside. An arrow shows for 3 seconds where they came in; it does not follow them.
- Hiders can fight back a little: each may bring one **Taunt Role** (below). Ten punches from the team knock the Beast out and end the round.
- Hiders who survive get a win. The Beast gets one only by tagging everyone. Every win also pays one **trophy**.
- Every third full round spins a free **bonus wheel**: the round's wins count 1x to 5x (60, 25, 9, 5 and 1%).
- Each winner of a full round has a small chance of a **rare skin** instead of trophies: Ice 1%, Electric 0.5%.
- Short of people? **Add bots**, up to five in total. Rounds with bots are practice and save nothing.

## Loadout

One item per slot, chosen in the lobby. It applies when you are the Beast. Lifetime wins are never spent; trophies are.

| Slot | Items |
|---|---|
| Weapon | Blaster (free, one shot a second that takes time to arrive), Scythe (3 wins: dash through Hiders, sweep a room), Fist (10 wins: touch to tag, no button), Flamethrower (35 trophies: hold 2 s to charge, up to 7 s of flame that burns furniture away, let go to charge again), Flash Step (10 trophies: 1.5x speed, walk through inner walls and furniture and see the house more clearly, but no attack) |
| B Circle | Boost (free), Freeze (5 wins: whoever enters is held for 2 seconds), Dead Zone (20 trophies: wears down everyone inside; 7 seconds from full health, 4 with Flash Step) |
| Ability (one a round) | Scan (free: shows every Hider for a moment), Wallbreaker (7 wins: 5 seconds at double speed, smashing everything breakable in the way until the round ends), Downward Smash (15 trophies: drop to the lowest floor and catch whoever is within 12 studs with no wall between; every 30 seconds) |
| Skin | Regular, Fire (10 trophies, once), Ice and Electric (Roblox game pass, or won), Dark Lord (30 trophies). Looks only |
| Gemstone | What is seen when the Beast catches somebody. Fire, Freeze, Plasma Matter and Red Crystal come with their skins; wear any with any |

**Trade:** two people in the lobby can swap skins, gemstones (except the two plain ones) and the Great Samurai. The Samurai needs Roblox to allow paid-item trading for both. Both have to lock and then confirm the same table.

### Taunt Roles, for when you hide

Bought once with trophies, one per round. Dash is free.

| Role | Trophies | What it does |
|---|---|---|
| Dash | free | 36 studs forward in a blink, through one inner wall or piece of furniture. Every 8 seconds |
| Shout & Slap | 5 | SCREAM: double speed for 4 seconds, but the Beast sees you for 3. PUNCH: five each a round; within 5 studs they find the Beast by themselves, whichever way you look |
| Angel | 10 | ARM near the Beast; if it tags you within 15 seconds you return as a flying Angel who can shield a Hider for 5 seconds. It flies through inner walls and furniture but never leaves the mansion |
| Beast Cell Extractor | 40 | Throw syringes. The first to land three becomes the Mini Beast, changes sides and can point out the nearest Hider |
| Self-Destruct | 15 | Nothing can catch you for 5 seconds, then you blow up: half the Beast's health, and everyone unprotected within 18 studs, you too. The Beast is slowed nearby and sees you for the last 3 seconds. One per round for the team |
| Flashbang | 10 | AIM, then THROW, up to 35 studs. Goes off after 2 seconds: the Beast within 26 studs sees nothing for 3.5 seconds, everyone else white for 3 |
| **The Great Samurai** (Legendary) | 150, or 1000 Robux once that is set up | Armour that stops one hit. Once a round each: a CHARGING SLASH (14 studs, 30% of the Beast's health) and three CALTROPS (2% each, and the Beast a tenth slower for 3 seconds). With the Black Sword Quest done, a BLACK SLASH once all three are used: the Beast half as fast for 10 seconds |

### Challenges

- **King's Challenge:** a solo duel, punches only, against a robot Beast. Winning gives King's Foot: +1 trophy for every finished round you start as a Hider.
- **Call of the Wild:** start it, then win three full rounds in a row. Winning gives Skull: every hit area is 10% wider.

- **Black Sword Quest** (for the Great Samurai): in five rounds that count, hit the Beast with the Charging Slash while you and another player are both in its circle. The black katana stays with your account.

**Stats:** Speed, Visibility and Hitbox, five steps each at 5 trophies a step. Small boosts for the Beast only.

## Controls

| Action | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Fire or flame (hold) | Left click | RT | Hold the right side of the screen; drag to aim. A short touch only looks |
| Dash | Left click, one press each | RT | DASH |
| Scan | Q | LB | SCAN |
| Room sweep (Scythe) | E | RB | SWEEP |
| Wallbreaker, Downward Smash | R | Y | BREAK, SMASH |
| Samurai: caltrops, slash, black slash | Q, E, R | LB, RB, Y | CALTROPS, SLASH, BLACK SLASH |
| Scream | Q | LB | SCREAM |
| Punch, throw (syringe or flash), arm, protect, alert, plant | E or left click | RB or RT | the lower button |
| Cancel a throw | X | B | CANCEL |
| Angel: up, down, slow (tap on, tap off) | Space, C, Shift | A, B, LT | UP, DOWN, SLOW |
| Spectate: previous, next, leave | Left, Right, Backspace | D-pad, B | buttons |

The eye in the top right corner hides and shows the lobby interface. The lobby has eight drop-down menus (Loadout, Shop, Taunt Roles, Challenges, Stats, Bots, Spectate, Options); one opens at a time. During a round only your action buttons are on screen.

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

[status](docs/V7_STATUS.md), [test results](docs/V7_TEST_RESULTS.md), [test plan](docs/TEST_PLAN.md), [architecture](docs/ARCHITECTURE.md), [design](docs/GAME_DESIGN.md), [maps](docs/MAP_LAYOUT.md), [network](docs/NETWORK_CONTRACTS.md), [V6 to V7 mapping](docs/V7_MAPPING.md), [V7 spec](docs/v7/START_HERE.md).

Older versions: [V6 status](docs/V6_STATUS.md), [V6 results](docs/V6_TEST_RESULTS.md), [V6 release](docs/V6_RELEASE_REPORT.md), [V5 to V6 mapping](docs/V6_MAPPING.md), [V6 spec](docs/v6/START_HERE.md), [V5 status](docs/V5_STATUS.md), [V5 results](docs/V5_TEST_RESULTS.md), [V5 release](docs/V5_RELEASE_REPORT.md), [V5 log](docs/V5_PROGRESS.md), [V4 to V5 mapping](docs/V5_REPOSITORY_MAPPING.md), [V5 spec](docs/v5/START_HERE.md), [V4 status](docs/V4_IMPLEMENTATION_STATUS.md), [V4 results](docs/V4_TEST_RESULTS.md), [V4 release](docs/V4_RELEASE_REPORT.md), [V3 to V4 mapping](docs/V4_REPOSITORY_MAPPING.md), [V4 spec](docs/v4/README.md), [V3 status](docs/V3_IMPLEMENTATION_STATUS.md), [V3 results](docs/V3_TEST_RESULTS.md), [V3 release](docs/V3_RELEASE_REPORT.md), [V2 to V3 mapping](docs/V3_REPOSITORY_MAPPING.md), [V3 spec](docs/v3/README.md), [V2 status](docs/V2_IMPLEMENTATION_STATUS.md), [V2 results](docs/V2_TEST_RESULTS.md), [audio](docs/V2_AUDIO_MANIFEST.md), [V1 to V2 mapping](docs/V2_REPOSITORY_MAPPING.md), [V2 spec](docs/v2/README.md). V1 is kept at the git tag `v1`.
