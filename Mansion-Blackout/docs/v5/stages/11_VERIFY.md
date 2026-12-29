# 11 | Verification, playtesting and balancing

Start a defect log with reproducible symptoms, observed version, expected behavior, severity, changed code, failing case and rerun evidence. Test the actual source against qa/ACCEPTANCE.md. Treat every listed scenario as pending until observed. Build and run available pure rules tests using the real project runner. The supplied portable reference tests are examples of expected outcomes. They do not exercise Roblox networking, physics, visuals, avatars or the actual DataStore.

## Test sessions

1. Start isolated fixtures with a controlled clock and injected result generator. Verify exact boundaries at 3, 5, 15 and 35 seconds, 10 hits, three successful punches, individual Injector counts and 1.10 width. Exercise out-of-order events and duplicate receipts. No test-only role or reward commands in normal play.
2. Use a two-room engine fixture with wall, doorway, upper floor and destructible group. Run projectile arc, ordinary and widened contacts, protection across weapons and Angel boundary checks. Verify injector stops on actual geometry. Test no special vision outside source permits.
3. Run real independent clients. Three total players test a Scream, one Mini conversion and the last-Hider case. Four total players test Angels and a seated Mini. Five total players test a valid 3+3+3+1 knockout, then all three equipped roles together. Do not claim three users can defeat a full-health Beast by Punch alone. Use the actual 180s match at least once for lifecycle evidence.
4. Test a King duel in parallel with an ordinary lobby or standard game. Confirm roster independence, arena visibility isolation, separate bot targeting and no wheel or profile payout contamination. Win, lose, retry, time out, disconnect, then rejoin to confirm checkmark. Use a second client as observer where safe.
5. Test Call of the Wild with a win on Beast, Hider and Mini. Repeat with win-win-loss, a failed Angel team result, a practice interlude, a quit, rejoin and a delayed save. Verify personal streak and the single permanent passive.
6. Test account avatars and return flows on desktop, controller and touch. Capture video or screenshots of the ordinary in-game blank view, action-only HUD, avatar/wing animations and ability permissions. Run bot tests across all three maps with a guaranteed human Seeker. Test bot Beast's lack of live omniscience.
7. Regression test V4 profile upgrade costs and caps, every weapon and animation, pass checks, original audio, stats, rare skin odds and wheel, /dev and Admin Preview, bots and spectate. Use authorized test data. Avoid live charges and destructive production writes.
8. Test ten consecutive rounds or an equivalent accelerated lifecycle fixture and one full runtime cycle. Compare active objects, event connections, inputs, camera state, NPC path count, network updates and memory. Inspect late avatar or animation tasks, missing assets and stale reveal frames.

## Balance decisions

Record map, participants, selected roles, successful contacts versus misses, Beast damage before first elimination, time to convert, Mini Alert accuracy, Angel cast/blocks per round and flight overshoots. Measure if the Beast can see the same person continuously through legitimate grants, how often it happens and whether Scream is still a real tradeoff. Review Skull widths versus V4 level-five Hitbox. Adjust configurable recovery, visual clarity, radius, range, bot telegraph or camera handling if needed. Preserve requested durations, damage, caps, prices and reward amounts.

Record commands and actual results. Split engine-blocked items from unit failures. Do not report a bug fixed because a planned test exists. Repair a failure and rerun both its exact case and related regressions. Document any critical remaining risk before release.
