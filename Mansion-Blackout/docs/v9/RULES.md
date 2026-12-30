# V9 gameplay rules and proposed tuning

Exact requirements are marked LOCKED; all other values are configurable initial playtest recommendations, not user-specified numeric requirements. Audit actual V8 values and name mappings before using proposed multipliers.

| Setting | V9 rule |
|---|---|
| Flamethrower charge | **LOCKED 2.0 s**, uninterrupted hold |
| Active fire | **LOCKED 7.0 s maximum**, one charged activation |
| Recharge | New deliberate hold; no extra cooldown specified; charge starts after release/repress (also allow equivalent deliberate second input on supported devices) |
| Early release | Stop damage and particles immediately, reset activation; new full charge required (proposed) |
| Flamethrower range | Start 1.5× V8 effective range; if none exists, propose 36 studs; tune against map geometry |
| Fire hit cadence | Proposed 0.15 s server interval; reuse existing damage tuning unless inadequate, then tune explicitly |
| Environmental burn | Proposed 2.5 s continuous visual burn before removal; ignition persistent for ignited approved prop |
| Scythe dash distance/speed | Start 2.0× V8 distance and 1.6× V8 speed; tune to reach target under collision |
| General dash distance/speed | Start 1.8× V8 distance and 1.5× V8 speed; avoid duplicate multipliers if same implementation |
| Sweep cooldown | **LOCKED 15.0 s**; preserve existing start/end convention unless broken |
| ProBot difficulty | Intended 7.5–8 / 10; tune via observed play rather than claiming numerical accuracy |
| ProBot Hider abilities | **LOCKED one** chosen valid ability per round, no permanent ownership changes |
| ProBot Seeker presets | **LOCKED three** fixed valid presets, randomly select one at spawn/round start |
| Regular bot timing | Proposed 0.7–1.3 s initial reaction, 0.6–1.4 s between attack decisions, 8–18° aim-error cone |
| ProBot timing | Proposed 0.25–0.65 s reaction, 0.35–0.85 s between decisions, 3–10° error cone |
| ProBot threat avoidance | Proposed threat sensing 1.0–1.25× existing proximity radius (LOS for distant threat); flee toward reachable cover; do not grant hidden position data |

All timings are game seconds, all distances in studs, and angle values in degrees. Keep base human controls unchanged except stated flamethrower behavior. Do not make damage/client-authoritative or award permanent upgrades to temporary NPCs. Any item protected by progression, objective, spawn, map bounds, or structural function is never burnable. 
