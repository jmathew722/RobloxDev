# V3 release report

| | |
|---|---|
| Baseline | commit `9fbb8c2`, live place version 10 |
| Source of truth | `src/`, built with Rojo 7.8.1 |
| Build | `place/Mansion-Blackout.rbxl`, SHA-256 `ea25aee5996195524018dc5813ce86dcc5d982b6a90d9590416ec82a7c34fba8` |
| Repository | `main` of github.com/jmathew722/RobloxDev |
| Published to | universe 10796476059, place 99136580835216, by its creator's account |
| Live version | **14**, published 29 December 2026 06:44 UTC, marked Published in Creator Hub |
| Checks | [V3_TEST_RESULTS.md](V3_TEST_RESULTS.md) |
| Requirements | [V3_IMPLEMENTATION_STATUS.md](V3_IMPLEMENTATION_STATUS.md) |

## Live check

Joined version 14 with a real client: the lobby loads, the profile loads (0 wins, 0 credits), the chat window is clear of the menus and Loadout opens on a click. A bot round was not played live. Version 13 was live for 12 minutes with the chat window blocking Loadout and Shop on computers.

The 3, 4 and 5-player tests and the real-timer match ran on the build before that last fix. The fix only moves the chat window and shortens one label; the solo test was run again after it.

## Ice Beast pass

Not created, so no pass ID and no price to verify. No purchase was made. The shop shows "Unavailable". Steps for the owner are at the end of the status page.

## Known limits

- Frame rate on real phones, gamepads, the Ice purchase and the first upgrade of a real V2 save have not been tested.
- Servers already running keep V2 until they empty or are restarted from Creator Hub.

## If something goes wrong

Prefer fixing forward. The V2 build can be republished from the version history, but it will not read records V3 has already upgraded: those players would see "wins can't be loaded" until V3 returns. Nothing would be lost.
