# V10 status

Branch `V10`, from V9 `914e0c9`. The specification is in `docs/v10/`. Nothing here has been published.

V9 is live as version 21. V10 is ready to publish by hand: [V10_RELEASE_NOTES.md](V10_RELEASE_NOTES.md).

| Stage | State |
|---|---|
| 00 Audit | done |
| 01–06 Fist, Scream, Punch, Angel wings, Slow, indoors | done |
| 07 House | done: [V10_MATERIALS.md](V10_MATERIALS.md) |
| 08 Integration | done; a real phone, a gamepad and a live server not tried; three tests for several people to repeat once Studio is signed in |
| 09 Tests and release | done: [V10_TEST_RESULTS.md](V10_TEST_RESULTS.md), [v10/ACCEPTANCE.md](v10/ACCEPTANCE.md) |

## Before and after

| | V9 | V10 |
|---|---|---|
| Fist on the Beast's screen | one hand | two, 72–75% of the size of the old pair, V8's motion (0.7 s for a left and a right) |
| Scream boost | 5 s | 4 s |
| Scream speed, reveal, cooldown | 2×, 3 s, 20 s | the same |
| Punches each, per round | 3 | 5 |
| Punch aim | 5 studs, within 45° | 5 studs, any direction |
| Punch damage, recovery, contact | 1, 0.65 s, 0.12 s | the same |
| Slow | hold | tap on, tap off |
| Angel speed, slow speed | 368, 29.44 studs/s | the same |
| Angel limits | one box round the house | the rooms themselves |
| Parts: Compact, Medium, LargerMedium | 1593, 2271, 4993 | 1944, 2818, 6097 |

## Decisions

- **A miss costs nothing.** The brief says to keep an existing rule; since V5 only punches that land are counted.
- **The King's Challenge still needs aim.** It shares the punch code, but V10 does not mention it.
- **The Fist has no attack button.** It hits by touch all through the hunt, so "holding attack" is having it equipped.
- **What an Angel looks through is clear as a whole.** Roblox fades only the solid part of a plant or sofa; the leaves and cushions now follow. The outer walls never fade.
- **Two Hiders can now knock out the Beast**, where it took four. It follows from five punches each; the Beast's health was not asked for and stays 10.
