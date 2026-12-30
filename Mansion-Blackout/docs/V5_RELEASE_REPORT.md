# V5 release report

| | |
|---|---|
| Baseline | V4, commit `32471e3`, live place version 16 |
| Source of truth | `src/`, built with Rojo |
| Build | `place/Mansion-Blackout.rbxl`, SHA-256 `99b6ada5cd53f573e24d85790536e62af15ed3c042d5dd7dca201c933820b996` |
| Repository | `main` of github.com/jmathew722/RobloxDev, merged from branch `V5` |
| V5 commit | `ffface5dc484294ee234747fdbd0bed662667a0e`, confirmed on the remote |
| Published to | universe 10796476059, place 99136580835216 |
| Live version | **18**, published 30 December 2026 03:30 UTC, marked Published in Creator Hub |
| Checks | [V5_TEST_RESULTS.md](V5_TEST_RESULTS.md) |

Version 17 is an unpublished save made five minutes after V4 went out. There is no automatic build or release on GitHub.

## Live check

Joined version 18 on a Mac, on a server that started for the visit:

- The lobby, the player's own avatar and the saved profile load. Taunt Roles, Challenges and Bots open.
- Two bots were added and "Play as Seeker" gave the Beast. Walking, held fire and the scan worked in the hunt.
- The client log has no script errors.

Not checked live: a finished round, buying anything, a round with several people, a phone, a gamepad. Hold to shoot was tested with emulated touch in Studio only.

## Update: version 19

Published 30 December 2026 03:40 UTC, marked Published in Creator Hub. The only change is developer access for bluberry_oreo (4910449105) in `DevAccess`.

- Commit `f2705318b9e893cedd0fd3c5370a4d1bdd495585`; place file SHA-256 `107b91a72cd3b769d113da202e8f532dfae5841219bfb5a3d90fe596f0f5f753`.
- Rules 88, map 0 problems, V4 shop and Admin Room test 15 in Studio; no failures.
- Joined live on a new server: the lobby and Shop work. The new developer has not tried `/dev` yet.

## V4 folder

Checked against checksums taken before the work: source, place file and Git data are unchanged. One generated file that Git ignores, `build/Mansion-Blackout.rbxlx`, was saved again by Studio on 29 December at 12:55; by whom is not known. The owner added `V5/` and `.vscode/`.

## Lighting

Studio converts the lighting when it opens the Rojo file (brightness 1.98, Soft). The project's lighting settings are the same as in V4, and V5 was tested with the converted lighting.

## Owner steps

1. Play a round on a phone and try walking and shooting with two thumbs.
2. Decide on the scream: `assets/audio/scream.wav` is ready, but uploading is permanent.
3. Servers still running V4 keep it until they empty or are restarted from Creator Hub. They refuse profiles saved by V5, without damaging them.

## If something goes wrong

Prefer fixing forward. Version 16 can be restored from the version history, but it will not read profiles V5 has upgraded: those players would see "wins can't be loaded" until V5 returns. Nothing would be lost.
