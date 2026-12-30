# 14 • Verification, playtest and release candidate

## Run independent checks

From reference/ use `texlua V8Rules.spec.luau` or compatible Lua 5.3+ for the portable examples. The terminal harness uses dofile, which must be replaced with a local ModuleScript require in Studio tests. These examples check time and decision logic with supplied inputs. No engine, DataStore, authorization or live physics occurs in them. Port assertions to the real integrated controllers and verify the actual mapped modules. Execute configured project builds, lint, type checks and tests. No waiting in unit tests. Inject clocks, fixed fixtures and deterministic receipt sequences.

## Session matrix

| Fixture | Procedure | Required evidence |
|---|---|---|
| Physical phone | Three flat five-second walks with and without trigger. Turn, jump and aim. Switch weapons and background the app | Matched median displacement within 5%, direction tracking, interruption safety. Document FPS and input |
| Geometry lab | Thin wall, glass, window opening, close corner, moving door, lower floor, landing, moving avatar and a bot | First-hit distances, no penetration, Injector preview accuracy, Shot IDs and times |
| Two independent clients | Enter east, move north, then reveal with Scan. Repeat under blackout and after another entry | No tracking through stale arrow. Exact expiry at 3s and cooldown at 10s. Independent viewer captures |
| Three to five players | Real head start and full Hunt, concurrent entrants and trades around roster lock | Exact clock and single outcome, no trade inside a round |
| Art gallery | Five rigs, original avatars, 25 look/effect combinations, old and new surface captures | Original assets approved and mapped. Reduced FX, no body-proxy changes |
| Trade lab | Isolated accounts and storage, paid and earned provenance, each journal failure and separate reconnect orders | Manifest, states, item totals, no duplication and repeat idempotence. Never use live player items |
| Admin lab | Cross-product of registered challenges and modes. Launch during normal play and quit midway | Scope isolation and unchanged durable balances. Ordinary challenge still rewards |
| Endurance | At least ten consecutive rounds plus one full real-time 10+180s cycle when survivors remain | Connection, instance, animation and pool counts, server timing and release of statuses |

For each qa/ACCEPTANCE.md ID, record expected and observed values, exact build, device, map, rig and result. Keep earlier failures. Include one minimal reproducible trace and rerun for every bug. A simulation is not physical phone evidence. Compare mobile frame cost, camera, device heat when feasible, server impact work and replication traffic against baseline. Measure all three maps. Exercise V7 phasing, Dash, Dead Zone, prior masks, challenge bonus and Fire, Ice and Electric ownership after trade.

## Release gate

Block production for unresolved profile loss, missing entitlement, duplicate or disappearing items, false success, unauthorized admin controls, hidden player location leak, active camera lock, shots crossing solid walls, missing release assets or missing critical device and multiplayer coverage. If trading is unsafe keep the production entry disabled and report V8 incomplete. Avoid a partial public release presented as the requested full update. In local-only mode stop after the tested editable candidate and report. Continue every independent repair and verification within scope.
