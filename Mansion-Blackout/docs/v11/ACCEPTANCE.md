# V11 acceptance matrix (record evidence per ID)
PASS requires actual relevant evidence. Studio-dependent aesthetics/visibility/performance cannot pass by code review alone. Use explicit BLOCKED if inaccessible.

**57 pass, 0 fail, 2 blocked** (30 December 2026). The blocked ones need a person to look or a real device.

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
| A10 | Roblox binding | View/import actual approved accessible asset IDs; pending explicit | PASS | all 71 image numbers read from the uploads and linked; all 71 opened when asked for as the real game (30 December, Studio) |
| A11 | Missing asset | Stable valid built-in/authorized fallback, no broken IDs | PASS | a name with no picture keeps its Roblox material, by code; seen when pictures could not load: plain material, nothing broken |
| A12 | Terms/credits | Source/third-party notices included where applicable | PASS | [V11_MATERIALS.md](../V11_MATERIALS.md) |
| M01 | Registry | Unique semantic keys, reusable variants, no raw ID sprawl | PASS | 23 names, each once, one table: `tests/visuals` |
| M02 | Part/mesh binding | Appropriate MaterialVariant vs SurfaceAppearance | PASS | only parts exist, so only MaterialVariant is used |
| M03 | Physical material | Existing friction/density/physics behavior unchanged | PASS | the code never writes `Material` or physical properties; each version has the same base (`tests/visuals`) |
| M04 | Mansion walls/floors | Coherent realistic PBR, correct scale and seams | PASS | seen in Studio with the pictures on: foyer, library, kitchen, bedroom; plaster, oak, tile, marble |
| M05 | Doors/stairs/roof | Polished, geometry/boundaries unchanged | PASS | seen in Studio: doors, frames and stairs; shapes unchanged (checksum in `tests/map`) |
| M06 | All layout sizes | Consistent semantic mappings and no visual template duplication | PASS | the same table decides every surface of all three houses, none undecided: `tests/visuals` |
| M07 | Furniture and books | Richer detail without new obstructive collision | PASS | new pieces are all `trim`; checksum of everything solid equals V10: `tests/map` |
| M08 | Plants/ambient animation | Subtle legal cosmetic movement, bounded updates | BLOCKED | more plants and curtains move on High, still limited, by code; nobody has watched it yet |
| M09 | Burnable decor | Gradual burn/remove/restore full model including detail | PASS | `v9` fire 37/37 and `solo` 54/54 on V11; the blackened picture itself was not photographed |
| M10 | Protected structure | No accidental burn tag or changed perimeter | PASS | groups that can break and the outer shell are unchanged: `tests/map` |
| M11 | Brightness | Existing V10 settings and visibility preserved | PASS | no `Lighting` value changed (project file and `tests/rules`); picture colours are evened to the palette. The look with pictures is under M04 |
| S01 | Default Beast | Original upgraded recognizable Roblox-style appearance | PASS | seen in Studio front and back; `v11` skins 45/45 |
| S02 | Fire existing skin | Premium ember/obsidian theme applied to same existing ID | PASS | as S01 |
| S03 | Ice existing skin | Premium frost theme applied to same existing ID | PASS | as S01. Its ice came out white and cream; now it keeps its blue (`Materials.tint`) |
| S04 | Electric existing skin | Premium electric theme applied to same existing ID | PASS | as S01 |
| S05 | All existing other skins/Hiders | Improved compatible presentation and original proportion | PASS | Dark Lord as S01; dressed Hiders seen in Studio |
| S06 | Skin ownership/economy | IDs, grants, prices, thresholds, odds and stats unchanged | PASS | Catalog, Config, ProfileRules, RewardRules and WheelRules do not differ from V10 |
| S07 | Rig/attachments | Poses and existing animation tracks function; cosmetics noncolliding | PASS | `v11` skins 45/45, `v10` fists 14/14, `v9` beast 9/9: poses, welds and movement in play |
| S08 | Shop/preview | Existing inventory/preview/equip works and no unauthorized unlock | PASS | `v4`, `taunts` and `solo` shop parts pass on V11 |
| S09 | Respawn/swap/reset | No duplicate rig/visuals, fallback works | PASS | `fields` reset 8/8, `soak` 10/10, dressing and undressing in `v11` skins |
| W01 | Flamethrower model | Detailed own weapon and permitted stream visible | PASS | `v11` hands 55/55, `v4` flame 19/19, `v9` fire 37/37; seen in Studio |
| W02 | Scythe | Theme-matched model/swing, unchanged mechanic | PASS | `v11` hands, `v4` dash 12/12; one streak, not lit |
| W03 | Fists | Two small skin-matched arms, alternating V10 attack retained | PASS | `v11` hands, `v10` fists 14/14 |
| W04 | All weapon/skin combos | Approved cosmetic or valid themed fallback, no missing meshes | PASS | 3 weapons by 5 skins and an unknown skin all build whole: `tests/visuals` |
| W05 | Weapon cadence/hit | Unchanged damage, range, cooldown/hitbox and aim | PASS | weapon rules, WeaponService and Config do not differ from V10; `tests/rules` |
| W06 | Seeker blackout | Own color weapon visible, hidden targets not revealed | PASS | `v11` hands (nothing added in its own view); its view seen in Studio: outlines and its own weapon, no people |
| X01 | Angel wings | Polished original wing material, animation and attachment | PASS | seen in Studio; `taunts` angel 30/30 |
| X02 | Angel controls/bounds | Speed/brightness and tap Slow unchanged, no void/exterior camera | PASS | `v10` house 25/25, `taunts` angel 30/30 |
| X03 | Fire FX | Themed cosmetic effect, no new damage/visibility | PASS | `v11` skins: none on Low, no light, never in the Beast's view |
| X04 | Ice FX | Themed cosmetic effect, no new freeze/visibility | PASS | as X03 |
| X05 | Electric FX | Themed cosmetic effect, no new chain hit/visibility | PASS | as X03 |
| X06 | Effects lifecycle | Stop promptly, no leaks during swaps/death/map reset | PASS | `soak` 10/10, `v9` rounds 20/20, `v11` skins (undressed: nothing kept) |
| Q01 | Graphics settings | Functional Low/Medium/High; Auto only if reliable | PASS | `v11` menu 7/7: goes round Auto, Low, Medium, High and says so |
| Q02 | Quality parity | Required cues/role secrecy equivalent across tiers | PASS | `v11` skins: the same costume on every level; only streaks, motes and cloth movement go |
| Q03 | Texture/instance budget | Reuse, bounded allocations; actual metrics where available | PASS | about 43 MB of texture memory in LargerMedium on this Mac; 44 draw calls |
| Q04 | Performance | Comparable baseline/final frame/memory evidence or explicit pending | PASS | 16.67 to 16.69 ms a frame against V10's 16.65 (limit 18.3), pictures on |
| Q05 | Mobile controls | No obstruction, no UI or camera regression | BLOCKED | the Options menu fits simulated iPhone 7, iPhone 17 Pro, Galaxy A06 and iPad; a real phone and a gamepad are still to be tried |
| Q06 | Repeated rounds | Memory/task/instance cleanup and stable fallback | PASS | `soak` 10/10, `v9` rounds 20/20, rounds of 3, 4 and 5 96/96 |
| R01 | V9 flame timing/radius | 2s charge, 7s fire; existing range and burn/presentation unchanged | PASS | numbers and rules unchanged from V10: `tests/rules`. No new live run |
| R02 | V9 dash/Sweep | Existing speed/distance; 15s cooldown preserved | PASS | as R01 |
| R03 | V10 Hider abilities | 4s Scream, 5 Punch uses, damage/short range unchanged | PASS | as R01 |
| R04 | Normal/ProBot behavior | Existing fairness/presets/grants unchanged | PASS | bot code does not differ from V10: `tests/rules` |
| R05 | Role privacy | Seeker/Hider/Angel/spectator visibility and network unchanged | PASS | Beast's view seen; `solo`, `zones`, `taunts`, `crew` and `beside` pass on V11 |
| R06 | Map & navigation | Same topology, cover, collision and legal routes | PASS | checksum of solid parts, outlines, spawns and lamps equals V10 on all three houses; every room reachable: `tests/map` |
| R07 | Data and shop | No migration, loss, price/odds/reward change | PASS | no saved field, price, chance or reward changed |
| R08 | Tests/build | Real command results, no newly introduced unresolved failures | PASS | all offline checks and 51 different live tests pass: [V11_TEST_RESULTS.md](../V11_TEST_RESULTS.md) |
| R09 | Release artifacts | Manifest, licenses, actual changed files, pending steps and evidence | PASS | V11_STATUS, V11_MATERIALS, V11_SKINS, V11_RELEASE_NOTES, V11_TEST_RESULTS |

## Reproducible manual QA if Studio unavailable
Start local server with multiple clients and supported NPCs. Capture same scene/camera/settings before/after across map sizes. Test Hider→Seeker→Angel→spectator, all owned skins, all weapons, V9 flame/burn and V10 fists, Scream/Punch. Switch Low/Medium/High. Attempt Angel exterior and camera clipping at windows and roof. Confirm hidden actors never revealed by skin FX, play multiple rounds, check asset readiness and actual performance. Document platform/hardware and observed results.
