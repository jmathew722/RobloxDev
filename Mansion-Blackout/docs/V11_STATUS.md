# V11 status

Branch `V11`, from finished V10 (`29a7aec`). Live as part of V13 (version 22, 1 January 2027 07:07 UTC). Specification: `docs/v11/`.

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
| 04 Import plan | done: 71 pictures uploaded and linked |
| 05 Registry | done |
| 06 House surfaces | done |
| 07 Furniture, burning, ambient | done |
| 08 Skins | done |
| 09 Weapons and hands | done |
| 10 Wings and skin effects | done |
| 11 Levels | done |
| 12 Integration in Studio | done |
| 13 Release checks | done |

Parts in the house (all three lists include V10's): Compact 1944 to 1994, Medium 2818 to 2881, LargerMedium 6097 to 6289. Solid parts: 133, 248 and 568, unchanged.

V11, pictures on, the same 14 rooms and 350 frames: 16.67 to 16.69 ms a frame.

## Found in the live run and corrected

- A Beast's cloak stayed stiff on some screens: its pieces can arrive after the costume. They are now picked up as they come.
- The Options menu, one row taller, ran off the bottom of phones. It now has two columns.
- The ice looked white and cream: brightening a colour under a dark picture now keeps its hue.
- The Graphics button now follows the level however it was changed.

## Left to do

1. The owner publishes, then a look at the live game.
2. A real phone and a gamepad.
3. Someone to watch plants and curtains on High, and a piece of furniture blacken as it burns.
