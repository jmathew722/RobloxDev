# Status

| Milestone | State |
|---|---|
| M0 Foundation | done |
| M1 Five-player rounds | done, tested with five clients |
| M2 Mansion | done: 51 areas, 3 floors, 4 staircases |
| M3 Outline vision | done, tested and checked by eye |
| M4 Tag gun | done, tested with five clients |
| M5 Scan | done, tested with five clients |
| M6 HUD, controls, polish | done, except sound and a gamepad check |
| M7 Testing and handoff | done, except the by-hand list in [TEST_PLAN.md](TEST_PLAN.md) |

## Where to extend

- **New ability:** follow `DetectionService` and `ScanController`.
- **New objective:** add the win rule to `RoundRules.outcome`.
- **New room or furniture:** add a row to `ROOMS` and `DOORS`, or a `PREFABS` entry.
- **Sound:** play from `WeaponController`, `ScanController` and `HUDController` on their existing events.
