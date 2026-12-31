# V11 materials

Made by `tools/visuals/realism.py` from `assets/visuals/v11/catalog/selection.json`. Exact files, web addresses, dates and hashes: `assets/visuals/v11/manifests/manifest.json`.

**All 71 are uploaded and linked.** See "Upload" below.

| Name in the game | Used for | Roblox material under it | Studs a tile | Pixels | Pictures | Source | Licence |
|---|---|---|---|---|---|---|---|
| `mansion.floor.parquet` | hall and corridor floors | WoodPlanks | 9 | 1024 | color, normal, roughness | [herringbone_parquet](https://polyhaven.com/a/herringbone_parquet) | CC0-1.0 |
| `mansion.floor.boards` | wood and blue room floors, crates, racks | WoodPlanks | 10 | 1024 | color, normal, roughness | [oak_wood_planks](https://polyhaven.com/a/oak_wood_planks) | CC0-1.0 |
| `mansion.floor.tile` | kitchens, bathrooms, stone rooms | CeramicTiles | 12 | 1024 | color, normal, roughness | [marble_01](https://polyhaven.com/a/marble_01) | CC0-1.0 |
| `mansion.floor.cellar` | cellar floors | Cobblestone | 8 | 512 | color, normal, roughness | [cobblestone_floor_07](https://polyhaven.com/a/cobblestone_floor_07) | CC0-1.0 |
| `mansion.floor.carpet` | carpeted rooms and rugs | Carpet | 5 | 512 | color, normal, roughness | [Carpet016](https://ambientcg.com/view?id=Carpet016) | CC0-1.0 |
| `mansion.wall.plaster` | walls and ceilings | Plaster | 12 | 1024 | color, normal, roughness | [painted_plaster_wall](https://polyhaven.com/a/painted_plaster_wall) | CC0-1.0 |
| `mansion.wall.brick` | cellar walls, planters | Brick | 7 | 1024 | color, normal, roughness | [red_brick](https://polyhaven.com/a/red_brick) | CC0-1.0 |
| `mansion.wood.walnut` | wall panels, doors, stairs, dark furniture | Wood | 6 | 1024 | color, normal, roughness | [walnut_veneer](https://polyhaven.com/a/walnut_veneer) | CC0-1.0 |
| `mansion.wood.oak` | lighter furniture and shelves | Wood | 6 | 1024 | color, normal, roughness | [oak_veneer_01](https://polyhaven.com/a/oak_veneer_01) | CC0-1.0 |
| `mansion.stone.marble` | pillars, statues, worktops, baths | Marble | 8 | 1024 | color, normal, roughness | [Marble012](https://ambientcg.com/view?id=Marble012) | CC0-1.0 |
| `mansion.stone.travertine` | fireplaces and plinths | Limestone | 8 | 512 | color, normal, roughness | [Travertine009](https://ambientcg.com/view?id=Travertine009) | CC0-1.0 |
| `mansion.metal.brass` | lamps, handles, rails, frames | Metal | 4 | 512 | color, normal, roughness, metalness | [Metal048C](https://ambientcg.com/view?id=Metal048C) | CC0-1.0 |
| `mansion.metal.steel` | boiler, fridge, tools, armour and weapons | Metal | 4 | 512 | color, normal, roughness, metalness | [Metal009](https://ambientcg.com/view?id=Metal009) | CC0-1.0 |
| `prop.cloth.damask` | curtains and table runners | Carpet | 3 | 512 | color, normal, roughness | [quatrefoil_jacquard_fabric](https://polyhaven.com/a/quatrefoil_jacquard_fabric) | CC0-1.0 |
| `prop.cloth.linen` | sofas, bedding, screens | Carpet | 3 | 512 | color, normal, roughness | [rough_linen](https://polyhaven.com/a/rough_linen) | CC0-1.0 |
| `prop.leather` | armchairs and books | Leather | 4 | 512 | color, normal, roughness | [brown_leather](https://polyhaven.com/a/brown_leather) | CC0-1.0 |
| `skin.cloth.wool` | hoods, mantles and straps of every Beast | Carpet | 2 | 512 | color, normal, roughness | [poly_wool_herringbone](https://polyhaven.com/a/poly_wool_herringbone) | CC0-1.0 |
| `skin.leather.charcoal` | jackets, grips and gloves | Leather | 2 | 512 | color, normal, roughness | [Leather026](https://ambientcg.com/view?id=Leather026) | CC0-1.0 |
| `skin.lava` | Fire skin plates | Basalt | 3 | 512 | color, normal, roughness | [Lava002](https://ambientcg.com/view?id=Lava002) | CC0-1.0 |
| `skin.ice` | Ice skin armour | Ice | 3 | 512 | color, normal, roughness | [Ice004](https://ambientcg.com/view?id=Ice004) | CC0-1.0 |
| `prop.foliage` | plants and hedges | Grass | 3 | 512 | color, normal, roughness | made here | original work for Mansion Blackout |
| `prop.charred` | burning furniture | Wood | 4 | 512 | color, normal, roughness | made here | original work for Mansion Blackout |
| `skin.feather` | Angel wings | SmoothPlastic | 2 | 512 | color, normal, roughness | made here | original work for Mansion Blackout |

All loaded at once at full size they would take about 48 MB (an estimate: one byte a pixel plus smaller copies). Roblox loads smaller copies on smaller devices.

## Coverage

Counted by `lune run tests/visuals`.

| House | Parts | With a picture of their own | Left as Roblox draws them, on purpose |
|---|---|---|---|
| Compact | 1994 | 1911 | 83 |
| Medium | 2881 | 2668 | 213 |
| LargerMedium | 6289 | 5856 | 433 |

No surface is undecided.

## How it works

`Materials.apply(part, key, color)` sets only `MaterialVariant` and a corrected `Color`. It never changes `Material`, so sound, friction and weight stay. A name with no uploaded picture is skipped and the part keeps the plain material and colour.

Lights, glass, paintings, china, slate and clay have no picture on purpose.

The game has no meshes of its own, only parts, so `MaterialVariant` is used everywhere and `SurfaceAppearance` (which works only on meshes) nowhere.

## Upload

All 71 pictures were uploaded to the owner's account on 30 December 2026, through the Creator Dashboard. The numbers are in `assets/visuals/v11/manifests/uploads.json`. **Do not upload them again.**

The dashboard makes decals, and a decal's number does not work as a texture. The image inside each was read in Studio (`InsertService:LoadAsset`, the Decal's `Texture`) and is listed under `images` in the same file. They were linked with `realism.py bind`.

The pictures are private to the owner's account. Roblox shows them only in the owner's own games, so an unpublished copy of the place shows plain materials and logs "Request must have a PlaceId set". That is not a fault.

## Licences

Poly Haven and ambientCG give their textures under CC0: no credit is required. Thanks to both. The leaves, the charred wood and the feathers were made for this game by the tool.
