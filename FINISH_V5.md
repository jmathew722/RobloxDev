# Finish Mansion Blackout V5

Instructions for Claude Code. Read this whole file, then work through "Pick up here" in order until V5 is finished, published and checked live.

Game folder: `Mansion-Blackout/` (commands below run from there). Branch: `V5`. Specification: [docs/v5](Mansion-Blackout/docs/v5/START_HERE.md). History and test counts: [V5_PROGRESS.md](Mansion-Blackout/docs/V5_PROGRESS.md). The brief says to make a separate working copy of V4; that is done, and this branch is it.

## Where V5 is now

**The gameplay is built. V5 is not finished and not published. The live game is version 16 (V4).**

| Stage | Work | State |
|---|---|---|
| 00 | Inventory and V4 baseline | Done; not yet written up |
| 01 | Round authority | Built; rules and Studio tests pass |
| 02 | Taunt Roles shop | Built; Studio test passes |
| 03 | Shout & Slap | Built; passes alone and with five people |
| 04 | Beast Cell Extractor, Mini Beast | Built; passes alone. Two people racing for the seat not tested |
| 05 | Angel | Built; passes alone and with two Angels |
| 06 | King's Challenge | Built; passes alone. Beside a live round needs a rerun |
| 07 | Call of the Wild, Skull | Built; rules pass. In Studio only one counted win and one failed attempt were seen |
| 08 | Rewards | Built; rules pass, and one five-person payout was right in Studio |
| 09 | Avatars and interface | Built; screens mostly not looked at. No original scream sound |
| 10 | Bots and choosing the Beast | Built; bots move, flee and recover. One open bug (step 1) |
| 11 | Full verification | Part done; the 126 cases are not recorded |
| 12 | Release | Not started |

Last results, all with no failures unless noted:

- Offline: rules 88, map 0 problems, selene and stylua clean.
- One person in Studio: solo 54, V4 shop 15, dash 12, Taunt shop 14, Shout & Slap 24, Extractor 26, Angel 27, King's Challenge 19, four bots 10, bots in trouble 10, ten rounds 10, walk 6 and 2. Flame 18 of 19 (test since corrected).
- Several people in Studio: matches of 3, 4 and 5 people 96, full-length match 16, knockout 27, two Angels 25. `beside` 14 of 15, `wishes` 6 of 7.
- Taunt shop, Angel and King's Challenge last ran before the final fix to `SpawnService`; run them again before release.

## Pick up here

1. **Fix the open bug.** In a bot round, when two people both ask to be the Beast, the second is not shown who holds the seat. The right person does get it. Test: `wishes`. `src/server/Services/RoundService.luau` (`seat`, `seatHolder`, `RequestRole`) looks right on reading, so find out what the second client actually receives; the test prints it.
2. **Finish the Studio tests.** `crew` with round = `mini` (its clients never all opened), `beside`, `v4` part = `flame`; `bots` with count 2 and 3; then again `taunts` shop, angel and duel.
3. **Look at every screen** on a small phone, a tablet and a desktop: menu bar, Taunt Roles, Challenges, action buttons, duel panel, results. Look at the Beast outfit, wings and poses too. Try a gamepad. Only the phone menu bar has been seen so far. Fix what is wrong.
4. **Sound.** Make an original scream. The Taunt Role cues in `src/shared/AudioManifest.luau` are existing sounds at other speeds. Creator Store screams found so far were ripped from other games: do not use them. Uploads are permanent, so ask the owner first. If it cannot be uploaded, keep the current sound and say so.
5. **Write the records** in `docs/`: `V5_STATUS.md` (from `v5/STATUS.md`), `V5_TEST_RESULTS.md` (all 126 cases of `v5/qa/ACCEPTANCE.md`, each marked honestly as rules only, Studio, live, not run or blocked), `V5_REPOSITORY_MAPPING.md` and `V5_RELEASE_REPORT.md`. Update ARCHITECTURE, NETWORK_CONTRACTS, GAME_DESIGN, the audio manifest and the README, which still describe V4.
6. **Release.** Run every check again, rebuild, commit, push and compare the remote commit. Publish as described below, check the live game, and record the version number.
7. **Final report** to the owner: what was built, what was tested and how, commit, published version, live check, anything not done and why.

Update this file and `docs/V5_PROGRESS.md` after each step, then commit and push.

## The owner's rules

- Commit only on `V5`; check the branch before every commit. Never commit to or merge into `main`, never delete a branch, unless asked.
- No force push, `git reset --hard` or `git clean`.
- Leave the original V4 folder on the owner's Mac alone.
- Edit game code only in `src/`, never in Studio.
- The owner has asked for the finished, verified V5 to be published to the existing game. Do not spend Robux or change prices, passes or the audience without asking.
- Say something was tested, pushed or published only after checking it. If there are changes you did not make, stop and say so.
- This repository is public: no secrets or personal information.

## Setting up

Tools are pinned: run `rokit install`, then:

```bash
lune run tests/rules
lune run tests/map
selene src
stylua --check src tests
mkdir -p build
rojo build test.project.json -o build/test.rbxlx                  # for Studio tests
rojo build default.project.json -o place/Mansion-Blackout.rbxl    # after any change in src
```

`build/`, `sourcemap.json` and `globalTypes.d.luau` are ignored by git. Rojo makes the first two; the last is luau-lsp's Roblox type definitions, needed only for type checking.

Without Roblox Studio (a cloud session, for example) only code, offline checks and documents are possible. Steps 1 to 3 and 6 need a computer with Studio signed in.

## Studio tests

Every mode and its command is in [TEST_PLAN.md](Mansion-Blackout/docs/TEST_PLAN.md).

- Studio must be signed in. Signed out, test clients never open, and sounds and avatars fail with "Authentication required".
- Keep the computer awake.
- Open a fresh Studio window for each test with several clients, and run only one five-client test at a time.
- Allow more than five minutes for five-client tests if the tool has a time limit.

## Publishing

Open Cloud publishing is not permitted for this setup. Open a clean release build in Studio as the only window, then File > Publish As > Mansion Blackout > the existing place (99136580835216) > Overwrite. Check the new version in Creator Hub's version history, then join the live game and click a menu.

To go back, restore version 16. V4 servers refuse profiles saved by V5 without damaging them, so restart old servers after publishing.
