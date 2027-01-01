# V12 status

Branch `V12`, from finished V11 (`b69df6f`). Live as part of V13 (version 22, 1 January 2027 07:07 UTC). Specification: `docs/v12/`.

## Audit (stage 00): what was there and what V12 does with it

| Part of the game | Files | What V12 does |
|---|---|---|
| Flashbang, Self-Destruct | `TauntService`, `FieldService`, `RoleController`, new `FlashToss` | Aim, then a throw of its own; a planter is protected until the blast |
| Tag Blaster | `Config`, `BulletRules` | Two numbers smaller |
| Flash Step, Wallbreaker | `FlashStepService`, `AbilityService`, new `GeometryRules` | Every piece of the map has a role: what may be passed, what may be broken, what holds the house |
| Speeds, slows | `MovementRules`, `MovementService`, `Gait` | Both sides a fifth faster; the strongest slow counts alone |
| Beast's look | `Outfits`, `WeaponModels`, `ViewmodelController`, `FlameStream` | A bigger shell, drawn only; hitbox and rig stay |
| Gemstones, skin signs | `UI/Gems`, `GemController` | Own shape for each; ids unchanged |
| Catches | new `CatchController` | An effect for each skin |
| Circle, Dead Zone | `ProximityRules`, `ZoneRules`, new `FloorRules` | Only on the same floor, or the same staircase |
| Beast's ability | `Catalog`, `AbilityService`, `DetectionService` | One slot: Scan or Wallbreaker |

## Numbers

| Number | V11 | V12 |
|---|---|---|
| Hider, Beast walk | 16, 17 | 19.2, 20.4 |
| `HitboxInflation` | 0.75 | 0.62 |
| `AimAssistLateral` | 2 | 1.7 |
| `WallbreakerMaxBreaks` | 24 | 200 |
| `FlashRange` | at the thrower's feet | 35 |
| Angel's flight | 23 x 16 | unchanged (`AngelWalk` 16) |

## Tracker

Stages 00 to 14 are done. Evidence for each: [v12/ACCEPTANCE.md](v12/ACCEPTANCE.md), [V12_TEST_RESULTS.md](V12_TEST_RESULTS.md).

## Decisions

- The empty ability slot is gone: an old save without an ability gets the Scan.
- A staircase joins the two floors it leads to, for people on it or on its landings. Anywhere else a floor parts them.
- A caught Hider's figure is shown to the Beast for a moment. That is the one exception to "never drawn a Hider": it is a copy, only of somebody already out.
- Two older tests expected the old rules and were changed: a bomb set in the Dead Zone (the planter is now protected) and the entry arrows (they are tried in the sky, which is no floor).
