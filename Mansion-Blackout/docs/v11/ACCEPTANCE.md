# V11 acceptance matrix (record evidence per ID)
PASS requires actual relevant evidence. Studio-dependent aesthetics/visibility/performance cannot pass by code review alone. Use explicit BLOCKED if inaccessible.

**28 pass, 0 fail, 31 blocked** (30 December 2026). Blocked means: made, but not seen or run in Roblox, because Studio waits for a sign-in and the uploaded pictures cannot be linked until then.

| ID | Verification | Required result | State | Evidence |
|---|---|---|---|---|
| A01 | Source selection | Real curated Poly Haven and complementary ambientCG source references, no fabricated IDs | PASS | 12 Poly Haven and 8 ambientCG materials, each with its page, in `manifest.json` |
| A02 | Provenance/license | Each downloaded/created asset has documented rights and lineage | PASS | licence, page, date and hash for each; `realism.py check` 0 problems |
| A03 | Fetch dry-run | Selected-only plan, no unauthorized uploads/downloads | PASS | `realism.py plan` lists only the selection and writes nothing; tested |
| A04 | Fetch/cache | Idempotent verified hashes, bounded retry and clear offline error | PASS | `test_realism.py`: second fetch downloads nothing, retries are limited, offline says so |
| A05 | Malformed archive/URL | Reject traversal, unsafe provider, oversized/malformed content | PASS | `test_realism.py`: path tricks, other hosts, too large and broken files are refused |
| A06 | Map processing | Correct channel, normal convention, scalar/color semantics | PASS | `test_realism.py` and `check`: green-up normals, one-channel roughness and metalness |
| A07 | Texture validation | Matching dimensions, valid files, intentional maps and seams | PASS | `check`: sizes, files and seams for all 71 pictures |
| A08 | Repeat processing | Deterministic outputs/hashes, source untouched | PASS | processed twice, same manifest hash; sources untouched |
| A09 | Upload plan | Real processed file list, owner scope and no credentials | PASS | `upload_plan.json`: 71 real files with hashes, no credentials |
| A10 | Roblox binding | View/import actual approved accessible asset IDs; pending explicit | BLOCKED | all 71 are uploaded (`uploads.json`); the image inside each still has to be read, which needs Studio's sign-in. Nothing is linked yet |
| A11 | Missing asset | Stable valid built-in/authorized fallback, no broken IDs | PASS | with nothing uploaded every part keeps its Roblox material: `tests/visuals` |
| A12 | Terms/credits | Source/third-party notices included where applicable | PASS | [V11_MATERIALS.md](../V11_MATERIALS.md) |
| M01 | Registry | Unique semantic keys, reusable variants, no raw ID sprawl | PASS | 23 names, each once, one table: `tests/visuals` |
| M02 | Part/mesh binding | Appropriate MaterialVariant vs SurfaceAppearance | PASS | only parts exist, so only MaterialVariant is used |
| M03 | Physical material | Existing friction/density/physics behavior unchanged | PASS | the code never writes `Material` or physical properties; each version has the same base (`tests/visuals`) |
| M04 | Mansion walls/floors | Coherent realistic PBR, correct scale and seams | BLOCKED | the pictures are uploaded but not linked yet; Studio needs its sign-in |
| M05 | Doors/stairs/roof | Polished, geometry/boundaries unchanged | BLOCKED | shapes and borders are unchanged (checksum in `tests/map`); the look waits: the pictures are uploaded but not linked yet; Studio needs its sign-in |
| M06 | All layout sizes | Consistent semantic mappings and no visual template duplication | PASS | the same table decides every surface of all three houses, none undecided: `tests/visuals` |
| M07 | Furniture and books | Richer detail without new obstructive collision | PASS | new pieces are all `trim`; checksum of everything solid equals V10: `tests/map` |
| M08 | Plants/ambient animation | Subtle legal cosmetic movement, bounded updates | BLOCKED | more plants and curtains move on High, still limited; Studio needs its sign-in |
| M09 | Burnable decor | Gradual burn/remove/restore full model including detail | BLOCKED | new pieces belong to the same furniture and burnt wood blackens; the burn itself was not run again: Studio needs its sign-in |
| M10 | Protected structure | No accidental burn tag or changed perimeter | PASS | groups that can break and the outer shell are unchanged: `tests/map` |
| M11 | Brightness | Existing V10 settings and visibility preserved | PASS | no `Lighting` value changed (project file and `tests/rules`); picture colours are evened to the palette. The look with pictures is under M04 |
| S01 | Default Beast | Original upgraded recognizable Roblox-style appearance | BLOCKED | Default is built and passes `tests/visuals` (size, pieces, no collision, same ID) and was looked at in a simple offline drawing; not yet seen in Roblox: Studio needs its sign-in |
| S02 | Fire existing skin | Premium ember/obsidian theme applied to same existing ID | BLOCKED | Fire is built and passes `tests/visuals` (size, pieces, no collision, same ID) and was looked at in a simple offline drawing; not yet seen in Roblox: Studio needs its sign-in |
| S03 | Ice existing skin | Premium frost theme applied to same existing ID | BLOCKED | Ice is built and passes `tests/visuals` (size, pieces, no collision, same ID) and was looked at in a simple offline drawing; not yet seen in Roblox: Studio needs its sign-in |
| S04 | Electric existing skin | Premium electric theme applied to same existing ID | BLOCKED | Electric is built and passes `tests/visuals` (size, pieces, no collision, same ID) and was looked at in a simple offline drawing; not yet seen in Roblox: Studio needs its sign-in |
| S05 | All existing other skins/Hiders | Improved compatible presentation and original proportion | BLOCKED | Dark Lord rebuilt, blocky Hiders dressed, same tests; Studio needs its sign-in |
| S06 | Skin ownership/economy | IDs, grants, prices, thresholds, odds and stats unchanged | PASS | Catalog, Config, ProfileRules, RewardRules and WheelRules do not differ from V10 |
| S07 | Rig/attachments | Poses and existing animation tracks function; cosmetics noncolliding | BLOCKED | every piece is massless and touches nothing (`tests/visuals`); poses in motion: Studio needs its sign-in |
| S08 | Shop/preview | Existing inventory/preview/equip works and no unauthorized unlock | BLOCKED | the shop uses the same builders; Studio needs its sign-in |
| S09 | Respawn/swap/reset | No duplicate rig/visuals, fallback works | BLOCKED | dressing twice leaves one costume (`tests/visuals`); respawn and reset: Studio needs its sign-in |
| W01 | Flamethrower model | Detailed own weapon and permitted stream visible | BLOCKED | rebuilt, mouth in the same place (`tests/visuals`); Studio needs its sign-in |
| W02 | Scythe | Theme-matched model/swing, unchanged mechanic | BLOCKED | rebuilt; streak on swings; Studio needs its sign-in |
| W03 | Fists | Two small skin-matched arms, alternating V10 attack retained | BLOCKED | V10 motion file unchanged, new gauntlets per skin; Studio needs its sign-in |
| W04 | All weapon/skin combos | Approved cosmetic or valid themed fallback, no missing meshes | PASS | 3 weapons by 5 skins and an unknown skin all build whole: `tests/visuals` |
| W05 | Weapon cadence/hit | Unchanged damage, range, cooldown/hitbox and aim | PASS | weapon rules, WeaponService and Config do not differ from V10; `tests/rules` |
| W06 | Seeker blackout | Own color weapon visible, hidden targets not revealed | BLOCKED | VisionController does not differ from V10; Studio needs its sign-in |
| X01 | Angel wings | Polished original wing material, animation and attachment | BLOCKED | feather detail added on the same bones; Studio needs its sign-in |
| X02 | Angel controls/bounds | Speed/brightness and tap Slow unchanged, no void/exterior camera | BLOCKED | FlightRules and the flight code do not differ from V10, `tests/rules` passes; the tour was not run again: Studio needs its sign-in |
| X03 | Fire FX | Themed cosmetic effect, no new damage/visibility | BLOCKED | client only, no light, no message to the server; Studio needs its sign-in |
| X04 | Ice FX | Themed cosmetic effect, no new freeze/visibility | BLOCKED | as X03 |
| X05 | Electric FX | Themed cosmetic effect, no new chain hit/visibility | BLOCKED | as X03 |
| X06 | Effects lifecycle | Stop promptly, no leaks during swaps/death/map reset | BLOCKED | cleaned up on removal by code; Studio needs its sign-in |
| Q01 | Graphics settings | Functional Low/Medium/High; Auto only if reliable | BLOCKED | Low, Medium, High and Auto in Options; pressing it: Studio needs its sign-in |
| Q02 | Quality parity | Required cues/role secrecy equivalent across tiers | BLOCKED | the level is read only by decoration code; seen on screen: Studio needs its sign-in |
| Q03 | Texture/instance budget | Reuse, bounded allocations; actual metrics where available | BLOCKED | shared pictures, at most 115 pieces a costume, limits on moving things; real memory needs the upload and Studio |
| Q04 | Performance | Comparable baseline/final frame/memory evidence or explicit pending | BLOCKED | V10 baseline is recorded in [V11_STATUS.md](../V11_STATUS.md); the V11 measurement: Studio needs its sign-in |
| Q05 | Mobile controls | No obstruction, no UI or camera regression | BLOCKED | needs Studio's phone view and a real phone |
| Q06 | Repeated rounds | Memory/task/instance cleanup and stable fallback | BLOCKED | Studio needs its sign-in |
| R01 | V9 flame timing/radius | 2s charge, 7s fire; existing range and burn/presentation unchanged | PASS | numbers and rules unchanged from V10: `tests/rules`. No new live run |
| R02 | V9 dash/Sweep | Existing speed/distance; 15s cooldown preserved | PASS | as R01 |
| R03 | V10 Hider abilities | 4s Scream, 5 Punch uses, damage/short range unchanged | PASS | as R01 |
| R04 | Normal/ProBot behavior | Existing fairness/presets/grants unchanged | PASS | bot code does not differ from V10: `tests/rules` |
| R05 | Role privacy | Seeker/Hider/Angel/spectator visibility and network unchanged | BLOCKED | server visibility code does not differ from V10; the new effects do nothing in the Beast's view by code; Studio needs its sign-in |
| R06 | Map & navigation | Same topology, cover, collision and legal routes | PASS | checksum of solid parts, outlines, spawns and lamps equals V10 on all three houses; every room reachable: `tests/map` |
| R07 | Data and shop | No migration, loss, price/odds/reward change | PASS | no saved field, price, chance or reward changed |
| R08 | Tests/build | Real command results, no newly introduced unresolved failures | BLOCKED | all offline checks pass; the live tests: Studio needs its sign-in |
| R09 | Release artifacts | Manifest, licenses, actual changed files, pending steps and evidence | PASS | V11_STATUS, V11_MATERIALS, V11_SKINS, V11_RELEASE_NOTES, V11_TEST_RESULTS |

## Reproducible manual QA if Studio unavailable
Start local server with multiple clients and supported NPCs. Capture same scene/camera/settings before/after across map sizes. Test Hider→Seeker→Angel→spectator, all owned skins, all weapons, V9 flame/burn and V10 fists, Scream/Punch. Switch Low/Medium/High. Attempt Angel exterior and camera clipping at windows and roof. Confirm hidden actors never revealed by skin FX, play multiple rounds, check asset readiness and actual performance. Document platform/hardware and observed results.
