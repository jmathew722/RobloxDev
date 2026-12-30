# 11 • Code tests and deterministic fixtures

## Portable suite

From the kit's reference directory run `texlua V7Rules.spec.luau` or `lua V7Rules.spec.luau` in a compatible Lua 5.3+ environment. The test entry uses dofile only for this terminal harness. For Roblox tests require the module through the existing project runner. These functions illustrate validated, time-ordered rules with already expanded obstacle intervals. They do not discover obstacles, change real collision groups, grant equipment or provide an online damage handler.

## Prove the production implementation

1. Bind a deterministic clock to the actual authoritative resolver. Inject exact entry and exit times and verify per-actor due times. Use 0.999, 1.000, 3.999, 4.000, 6.999 and 7.000 second boundaries. Include delayed updates with a prior path crossing and a gap. Compare at 15, 30, 60 and 120 simulated FPS. Verify all produce the same ledger.
2. Test one Hider at the ring edge, another at radius plus 0.001 and a third directly above. Repeat while both sides move together, at a stair midpoint and during a Dash through the field. Simulate an unknown floor transition and verify a legal ordinary jump never resets the exposure timer.
3. Set immunity just before lethal, a shield ending at the old due instant and one active Angel window ending exactly at lethal. Test the actual V6 bomb/zone tie and normal timeout. Force the death signal twice. Inspect stable actor identity, receipts and immutable result.
4. Exercise the actual player action owner with mock input, invalid and stale requests, missing profile, duplicate operation IDs, failed save and delayed acknowledgements. Equip changes at roster lock must not influence an active match. Verify free access and legacy paid purchases survive rejoin.
5. Build three path fixtures per map variant. Use a known gap for a single object, touching double obstacles, oblique corridors and the boundary. Compare planned, sampled and final authoritative avatar centers. Vary frame interval, player scale, authorized generic body size, open doors, obstacle changes and direct versus grazing approach. Assert no second traversal and no overlap at exit.
6. Verify cleanup after leave, reset, freeze, transformation, late character parts, blackout, spectator and match changes. Re-run the V6 mobile fire, Self-Destruct and Flashbang regression fixtures in the same build. Check there is no hidden fallback Tool, leaked raw highlight or extra kill handler.
7. Run the project's real configured build, type checking, lint and tests. Only install supported dependencies in the isolated copy where authorized. Preserve test output in a sanitized report. Keep automation fixtures, debug flags and privileged tools out of the packaged place.

For a failure include the smallest reproducing trace, exact build, expected and observed values, severity, fix, affected paths and rerun evidence. Never replace a failed result with a planned fix. Continue to qa/ACCEPTANCE.md and physical tests.
