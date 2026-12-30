# 10 • Verification in code and real engine fixtures

## Reproduce the portable checks

From reference/ run `texlua V6Rules.spec.luau` or a compatible Lua 5.3+ runtime. These plain Lua files use a Luau-compatible rules subset, with a separate filesystem loader in the test harness. When porting to Roblox replace dofile with a local ModuleScript require. Never make the portable reference the production remote handler. Read its comments and compare to the actual project's time units, chronology and HP scale. Run the resulting tests through the existing project runner.

## Build fixtures

1. Inject an authoritative test clock into the server resolver. Use explicit steps of 0, 1.999, 2, 4.999, 5 and 5.5 seconds, not real sleeps. Model a frame that jumps across multiple due events. Compare two clients with delayed receipts and an observer joining mid-warning. Record event kind, due time, ordinal, eligible actor set, before/after HP, removal cause and finalization count.
2. Construct an isolated test map with a marked origin, edge lines at 18 and 26 studs, just-outside marks, an interior wall, a doorway and an upper floor at the same X/Z. Include a bot character with an oversized accessory. Use actual server root poses and test the same rules in each existing map.
3. Run a standard test with one Beast and four Hiders. Equip two bomb users to force ordering contention, one Flashbang and one Angel or legacy Taunt. Test early planter kill and re-run with shielded bystander, two masked viewers and support conversion. Use new rounds for incompatible locked roles. Use mock currency, no live receipts.
4. Send duplicate legal intents and known-invalid fixture cases from the project test runner. Ensure a client cannot specify cost, winner, damage, time, position or audience. Force save retry, replay, load failure and role changes. Observe closed failures without mutating production records.
5. Build a deterministic camera input replay for the custom hold classifier. Use left-first, right-first and third-finger action. Confirm trigger generation invalidation, device switching, no passive mobile button and no firing for brief camera gestures. Verify actual control behavior separately on real hardware.
6. Run Standard, Practice, King duel and spectators, including 10 repeated round transitions with overlapping temporary effects. Compare active connections, device count, physics controllers, masks, timers and trigger callbacks against a warmed-up baseline. Expect no per-round accumulation. Disable fixtures in release builds.

## Failure handling

Record exact command and exit status. For behavioral checks capture observed values, test account type, device and build. Keep the first failing reproduction with the patch and rerun. Re-run sibling regressions. A planned test or successful pure helper test does not establish actual game runtime behavior. A release with a known duplicated payout, nonresponsive camera, stuck root, cross-round effect or broken visibility must be fixed before deployment.
