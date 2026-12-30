# V10 surfaces

Every surface uses one of Roblox's own materials. V10 adds no uploaded texture, no decal and no light, and does not touch `Lighting`. Roblox sets the scale and roughness of its materials in studs, so nothing stretches with a part's size; a finer or coarser look is chosen by the material and by how a surface is divided.

| Surface | V9 | V10 | Scale | Finish | Colour variation | Quality |
|---|---|---|---|---|---|---|
| Walls | Plaster | Plaster, with a moulding where they meet the ceiling | room length by 0.46 | matt | one per floor, unchanged | all |
| Panelling | Wood, flat in wood and red rooms | raised fields about 6 studs wide | 2.2 high | satin | field and frame differ | all |
| Ceilings | Plaster | the same, with Wood beams in wood and blue rooms, never through a lamp or stair | a beam about every 9 studs | matt | dark wood | all |
| Wood and hall floors | WoodPlanks | the same, a shade redder, with an inlaid border | border 0.4 wide | satin | darker border | all |
| Red rooms | Carpet | the same, with a woven border | 0.4 wide | matt | two reds | all |
| Stone rooms | CeramicTiles | the same, every other slab darker | 5 stud slabs | glazed | two greys | all |
| Rugs, wood and blue rooms | none | Carpet: edge, line, field | up to 22 by 22 | matt | green or blue field | all |
| Doors | Wood | the same, with corner blocks | 0.86 | satin | walnut | all |
| Furniture wood | Wood | Wood, richer browns of the same lightness | per part | satin | five woods | all |
| Upholstery, curtains, bedding, screens | Fabric | Carpet | finer weave | matt | blues darkened, as Carpet shows lighter | all |
| Armchairs | Leather | Leather | per part | soft shine | unchanged | all |
| Books | Leather, 5 colours | Leather, 8 colours, a gilt band on every fourth | 0.1 band | Metal band | 8 colours | all |
| Plants | Grass, round | Grass, with long hanging leaves | nine leaves a plant | matt | two greens | sway only on higher settings |
| Hardware, lamps, frames | Metal | unchanged | | polished | | all |
| Fireplaces, statues, pillars | Marble, Sandstone, Limestone | unchanged | | | | all |

`Fabric` was dropped because Roblox draws it as a coarse, nearly black knit at the size of a sofa. `LeafyGrass` was tried for the plants and rejected: it shows dead brown leaves.

## Parts

| | Compact | Medium | LargerMedium |
|---|---|---|---|
| V9 | 1593 | 2271 | 4993 |
| V10 | 1944 | 2818 | 6097 |
| Solid parts (walls, floors, furniture, stairs), V9 and V10 | 133 | 248 | 568 |

Solid parts are the same in number and material group, so routes, cover and collision are V9's. Everything added is `trim`: it does not collide, is not hit by shots, casts nothing the Beast can see, and is not drawn in the Beast's view.

What was added to a room belongs to the house and never burns. What was added to furniture belongs to that piece, and burns, breaks and comes back with it.
