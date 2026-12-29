# V5 handoff: read this first

For whoever continues V5 from a fresh clone. The brief is in [v5/](v5/START_HERE.md); its "separate copy" step is already done, this branch is that copy. Progress and test counts are in [V5_PROGRESS.md](V5_PROGRESS.md).

## Where it stands

The gameplay is built. V5 is not finished and not published: the live game is version 16 (V4).

Left to do, in order:

1. **Open bug.** When two people both ask to be the Beast in a bot round, the second is not shown who holds the seat. The right person does get the seat. Test mode `wishes`, 6 of 7. `RoundService.luau` (`seat`, `seatHolder`, `RequestRole`) looks right on reading, so check what the second client actually receives; the test now prints that.
2. Run `crew` with round = `mini` (never got all its clients), `beside` (test corrected, not rerun) and `v4` part = `flame` (test corrected, not rerun).
3. Look at every screen on a small phone, a tablet and a desktop: menu bar, Taunt Roles, Challenges, action buttons, duel panel. Also the Beast outfit, wings and poses. Only the phone menu bar has been looked at.
4. An original scream sound. Taunt Role cues in `AudioManifest.luau` are existing assets at other speeds. Creator Store screams found so far were ripped from other games: do not use them. Uploads are permanent and need the owner's approval.
5. Documents: `V5_STATUS.md` (from `v5/STATUS.md`), `V5_TEST_RESULTS.md` (all 126 cases of `v5/qa/ACCEPTANCE.md`, saying honestly which were rules only, Studio or not run), `V5_REPOSITORY_MAPPING.md`, `V5_RELEASE_REPORT.md`; then update ARCHITECTURE, NETWORK_CONTRACTS, GAME_DESIGN, the audio manifest and the README, which still describe V4.
6. Rebuild, commit, push, publish to the existing place, check the live game, final report.

## The owner's rules

- Work and commit only on `V5`; check the branch before every commit. Never commit to or merge into `main`, never delete a branch, unless asked.
- No force push, `git reset --hard` or `git clean`.
- Leave the original V4 folder on the owner's Mac alone.
- Edit game code only in `src/`, never in Studio.
- The owner has asked for the finished, verified V5 to be published to the existing game. Do not spend Robux or change prices, passes or the audience without asking.
- Say something was tested, pushed or published only after checking it. If there are changes you did not make, stop and say so.
- This repository is public: no secrets or personal information.

## Setting up

The tools are pinned in `rokit.toml`: run `rokit install` in this folder. From here:

```bash
lune run tests/rules
lune run tests/map
selene src
stylua --check src tests
rojo build test.project.json -o build/test.rbxlx                  # for Studio tests
rojo build default.project.json -o place/Mansion-Blackout.rbxl    # after any change in src
```

`build/`, `sourcemap.json` and `globalTypes.d.luau` are ignored by git. Rojo makes the first two. The last is luau-lsp's Roblox type definitions file, needed only for type checking.

A session without Roblox Studio (in the cloud, for example) can do the offline checks, code and documents. The Studio tests, screen checks and publishing need a computer with Studio signed in.

## Studio tests

Modes and commands are in [TEST_PLAN.md](TEST_PLAN.md). Learned the hard way:

- Studio must be signed in. Signed out, test clients never open and sounds and avatars fail with "Authentication required".
- Keep the computer awake.
- Use a freshly opened Studio window for each test with several clients, and run only one five-client test at a time.
- Allow more than five minutes for five-client tests if the tool has a time limit.

## Publishing

Open Cloud publishing is not permitted for this setup. Open a clean release build in Studio as the only window, then File > Publish As > Mansion Blackout > the existing place (99136580835216) > Overwrite. Check the new version in Creator Hub's version history, then join the live game and click a menu. To go back, restore version 16. V4 servers refuse profiles saved by V5 without damaging them, so restart old servers after publishing.
