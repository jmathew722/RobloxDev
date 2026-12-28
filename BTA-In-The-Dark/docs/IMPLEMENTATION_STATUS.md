# Status

| Milestone | State |
|---|---|
| M0 Foundation | done |
| M1 Rounds for 3 to 5 players | done, tested with three, four and five clients |
| M2 Mansion | done: 51 areas, 3 floors, 4 staircases |
| M3 Outline vision | done, tested and checked by eye |
| M4 Tag gun | done, tested with five clients |
| M5 Scan | done, tested with five clients |
| M6 HUD, controls, polish | done, except a gamepad check |
| M7 Testing and handoff | done, except the by-hand list in [TEST_PLAN.md](TEST_PLAN.md) |

## Where to extend

- **New ability:** follow `DetectionService` and `ScanController`.
- **New objective:** add the win rule to `RoundRules.outcome`.
- **New room or furniture:** add a row to `ROOMS` and `DOORS`, or a `define` block in `src/shared/Furniture.luau`.
- **Sound:** add a row to `CUES` in `SoundController`, then play it from the event that needs it.
