# V11 status

Branch `V11`, from finished V10 (`29a7aec`). Not published. Specification: `docs/v11/`.

## Audit (stage 00): what is there and how V11 uses it

| Part of the game | Files | What V11 does with it | Evidence |
|---|---|---|---|
| House, furniture, lamps | `Map/MansionBuilder`, `MapLayout`, `Furniture`, `Palette` | One hook after each part's material: `Materials.apply`. Non-solid detail only | `tests/map` (checksum of everything solid equals V10's) |
| Lobby, duel rooms | `LobbyBuilder`, `DuelBuilder` | Same hook in their one part function | build, types |
| Costumes | `shared/Outfits` | Same five skins and IDs, more pieces; the cloak hangs on a `Weld` | `tests/visuals` |
| Weapons | `shared/WeaponModels`, `ViewmodelController` | Same weapons, rebuilt; colours from the skin worn | `tests/visuals` |
| Beast's own view | `VisionController` | Untouched. The hands picture stays separate from the outlines | Studio |
| Angel wings | `client/Wings` | Same bones and motion; quills and down on High | Studio |
| Fire, burning | `EffectsController`, `FlameStream`, `BurnController` | Flame untouched. Burnt wood changes its picture, only on that screen | Studio |
| Levels | `client/Quality`, Options menu | Low, Medium, High, Auto. For this visit only | Studio |
| Pictures | `tools/visuals/realism.py`, `assets/visuals/v11/` | New | its own tests |

Baseline (V10, LargerMedium, 14 rooms, 350 frames in Edit): 16.65 ms a frame, 11.8 ms GPU, 148,059 triangles, 36 draw calls.

## Tracker

| Stage | State |
|---|---|
| 00 Audit | done |
| 01 Art direction | done: `docs/v11/ART_DIRECTION.md`, `catalog/selection.json` |
| 02 Fetching | done |
| 03 Processing | done |
| 04 Import plan | done; the upload itself waits for the owner's yes |
| 05 Registry | done |
| 06 House surfaces | in place; pictures show once uploaded |
| 07 Furniture, burning, ambient | done offline |
| 08 Skins | done offline |
| 09 Weapons and hands | done offline |
| 10 Wings and skin effects | done offline |
| 11 Levels | done offline |
| 12 Integration in Studio | offline part done; live part waits for Studio's sign-in |
| 13 Release checks | offline part done; live part waits for Studio's sign-in |

Parts in the house (all three lists include V10's): Compact 1944 to 1994, Medium 2818 to 2881, LargerMedium 6097 to 6289. Solid parts: 133, 248 and 568, unchanged.

## Left to do

1. Sign in to Studio, then run the live tests in [TEST_PLAN.md](TEST_PLAN.md), V11 first, and V10's three repeats (`crew` mini, `crew` knockout, `beside`).
2. The owner's yes to upload 71 pictures; then the steps in [V11_MATERIALS.md](V11_MATERIALS.md).
3. Measure the V11 frame time the same way as the baseline, with the pictures on. Above 18.3 ms (10% more), lower the detail.
4. A real phone and a gamepad.
