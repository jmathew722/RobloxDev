# V4 release report

| | |
|---|---|
| Baseline | commit `7903401`, live place version 15 |
| Source of truth | `src/`, built with Rojo 7.8.1 |
| Build | `place/Mansion-Blackout.rbxl`, SHA-256 `d09586a251db6e41d07c676b671bf1926fd09684c872ff0baac92b30e6172244` |
| Repository | `main` of github.com/jmathew722/RobloxDev |
| V4 commit | `d742d73591dbcd5aa10e466a46aa65134c5361de`, confirmed on the remote |
| Published to | universe 10796476059, place 99136580835216 |
| Live version | **16**, published 29 December 2026 08:04 UTC, marked Published in Creator Hub |
| Checks | [V4_TEST_RESULTS.md](V4_TEST_RESULTS.md) |
| Requirements | [V4_IMPLEMENTATION_STATUS.md](V4_IMPLEMENTATION_STATUS.md) |

## Live check

Joined version 16 with a real client: the lobby loads, Shop and Stats open on a click, the saved profile loads (0 wins, 0 trophies), Ice and Electric are recognised as owned by the creator, and the client log has no script errors. A round was not played live.

## Game passes

| Pass | ID | Price | State |
|---|---|---|---|
| Ice Beast | 2134757201 | 10 Robux | unchanged |
| Electric Beast | 2134944651 | 100 Robux | created 29 December 2026 with the owner's approval of the permission; on sale, no regional pricing, still has Roblox's placeholder icon |

No purchase was made.

## Owner steps

1. Electric icon: Creator Hub, Mansion Blackout, Monetization, Passes, Electric Beast, then upload `docs/images/electric-beast.png`.
2. Optional: buy each skin once from a second account to confirm it unlocks.
3. Optional: play one round on a phone and with a controller.
4. Optional: the text on the Roblox page still describes version 2 ("the Hunter", only the Scythe to unlock).
5. Servers already running keep V3 until they empty or are restarted from Creator Hub.

## If something goes wrong

Prefer fixing forward. V3 can be republished from the version history, but it will not read records V4 has upgraded: those players would see "wins can't be loaded" until V4 returns. Nothing would be lost.
