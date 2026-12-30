# V10 — Combat refinement, Angel controls & visual quality

## User requirements
1. Seeker fist weapon: restore the previous two-arm attack animation that felt good; retain both hands/arms, smaller on screen than before, and continuously alternate punches while attacking. Do not confuse this equipped Seeker weapon with the Hider Punch ability.
2. Hider Scream/Shout: speed-boost duration is exactly 4 seconds. Keep the existing boost multiplier and other effect rules unless an actual defect requires correction.
3. Hider Punch: short-radius, automatic targeting of the Beast when legally within reach, five uses, unchanged damage per successful hit. One input yields one punch, not repeated strikes or automatic targeting at distance.
4. Angel: cooler animated wings, keep existing normal movement speed and brightness, change Slow from hold to tap toggle so Angel can alternate slow/normal modes.
5. Angel cannot leave the building or see the void/exterior. Enforce safe interior boundaries including the camera, not just ordinary walls.
6. Improve overall mansion textures, materials, presentation and appropriate animations while retaining the existing game's identity and performance.

## Staged execution

| Stage | Topic | Depends on |
|---|---|---|
| 00 | Audit, baseline capture, exact IDs | — |
| 01 | Shared mechanics and state | 00 |
| 02 | Two-arm Seeker fist presentation | 01 |
| 03 | Scream duration and Hider Punch | 01 |
| 04 | Angel wing design and animation | 00 |
| 05 | Angel speed toggle and input | 01 |
| 06 | Angel interior boundaries and camera | 05 |
| 07 | Texture/material and animation polish | 00, 02, 04 |
| 08 | Cross-system integration, optimization | all implementation stages |
| 09 | Regression tests, playtest, release | 08 |

The user dictated “two worms”; interpret as two arms/hands. “Screams speed to 4 seconds” is interpreted as four-second speed-boost duration, not a change to movement multiplier. Five Punch uses are proposed per round, not a persistent unlock/consumable. If the actual V9 product uses a different reset convention, maintain round-scoped five-use semantics and document migration. Do not change regular Angel speed or existing brightness because the user explicitly revised that request.
