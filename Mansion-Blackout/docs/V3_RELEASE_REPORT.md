# V3 release report

| | |
|---|---|
| Baseline | commit `9fbb8c2`, live place version 10 |
| Source of truth | `src/`, built with Rojo 7.8.1 |
| Build | `place/Mansion-Blackout.rbxl`, SHA-256 `7998d1932377bf3b02e8adebec0e0a60d97cca436b67d66eb4c0cdb8cbaabbf5` |
| Repository | `main` of github.com/jmathew722/RobloxDev |
| Published to | universe 10796476059, place 99136580835216, by its creator's account |
| Live version | see below once published |
| Checks | [V3_TEST_RESULTS.md](V3_TEST_RESULTS.md) |
| Requirements | [V3_IMPLEMENTATION_STATUS.md](V3_IMPLEMENTATION_STATUS.md) |

## Ice Beast pass

Not created, so no pass ID and no price to verify. No purchase was made. The shop shows "Unavailable". Steps for the owner are at the end of the status page.

## Known limits

- Frame rate on real phones, gamepads, the Ice purchase and the first upgrade of a real V2 save have not been tested.
- Servers already running keep V2 until they empty or are restarted from Creator Hub.

## If something goes wrong

Prefer fixing forward. The V2 build can be republished from the version history, but it will not read records V3 has already upgraded: those players would see "wins can't be loaded" until V3 returns. Nothing would be lost.
