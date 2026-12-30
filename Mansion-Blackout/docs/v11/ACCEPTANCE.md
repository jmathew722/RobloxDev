# V11 acceptance matrix (record evidence per ID)
PASS requires actual relevant evidence. Studio-dependent aesthetics/visibility/performance cannot pass by code review alone. Use explicit BLOCKED if inaccessible.

| ID | Verification | Required result |
|---|---|---|
| A01 | Source selection | Real curated Poly Haven and complementary ambientCG source references, no fabricated IDs |
| A02 | Provenance/license | Each downloaded/created asset has documented rights and lineage |
| A03 | Fetch dry-run | Selected-only plan, no unauthorized uploads/downloads |
| A04 | Fetch/cache | Idempotent verified hashes, bounded retry and clear offline error |
| A05 | Malformed archive/URL | Reject traversal, unsafe provider, oversized/malformed content |
| A06 | Map processing | Correct channel, normal convention, scalar/color semantics |
| A07 | Texture validation | Matching dimensions, valid files, intentional maps and seams |
| A08 | Repeat processing | Deterministic outputs/hashes, source untouched |
| A09 | Upload plan | Real processed file list, owner scope and no credentials |
| A10 | Roblox binding | View/import actual approved accessible asset IDs; pending explicit |
| A11 | Missing asset | Stable valid built-in/authorized fallback, no broken IDs |
| A12 | Terms/credits | Source/third-party notices included where applicable |
| M01 | Registry | Unique semantic keys, reusable variants, no raw ID sprawl |
| M02 | Part/mesh binding | Appropriate MaterialVariant vs SurfaceAppearance |
| M03 | Physical material | Existing friction/density/physics behavior unchanged |
| M04 | Mansion walls/floors | Coherent realistic PBR, correct scale and seams |
| M05 | Doors/stairs/roof | Polished, geometry/boundaries unchanged |
| M06 | All layout sizes | Consistent semantic mappings and no visual template duplication |
| M07 | Furniture and books | Richer detail without new obstructive collision |
| M08 | Plants/ambient animation | Subtle legal cosmetic movement, bounded updates |
| M09 | Burnable decor | Gradual burn/remove/restore full model including detail |
| M10 | Protected structure | No accidental burn tag or changed perimeter |
| M11 | Brightness | Existing V10 settings and visibility preserved |
| S01 | Default Beast | Original upgraded recognizable Roblox-style appearance |
| S02 | Fire existing skin | Premium ember/obsidian theme applied to same existing ID |
| S03 | Ice existing skin | Premium frost theme applied to same existing ID |
| S04 | Electric existing skin | Premium electric theme applied to same existing ID |
| S05 | All existing other skins/Hiders | Improved compatible presentation and original proportion |
| S06 | Skin ownership/economy | IDs, grants, prices, thresholds, odds and stats unchanged |
| S07 | Rig/attachments | Poses and existing animation tracks function; cosmetics noncolliding |
| S08 | Shop/preview | Existing inventory/preview/equip works and no unauthorized unlock |
| S09 | Respawn/swap/reset | No duplicate rig/visuals, fallback works |
| W01 | Flamethrower model | Detailed own weapon and permitted stream visible |
| W02 | Scythe | Theme-matched model/swing, unchanged mechanic |
| W03 | Fists | Two small skin-matched arms, alternating V10 attack retained |
| W04 | All weapon/skin combos | Approved cosmetic or valid themed fallback, no missing meshes |
| W05 | Weapon cadence/hit | Unchanged damage, range, cooldown/hitbox and aim |
| W06 | Seeker blackout | Own color weapon visible, hidden targets not revealed |
| X01 | Angel wings | Polished original wing material, animation and attachment |
| X02 | Angel controls/bounds | Speed/brightness and tap Slow unchanged, no void/exterior camera |
| X03 | Fire FX | Themed cosmetic effect, no new damage/visibility |
| X04 | Ice FX | Themed cosmetic effect, no new freeze/visibility |
| X05 | Electric FX | Themed cosmetic effect, no new chain hit/visibility |
| X06 | Effects lifecycle | Stop promptly, no leaks during swaps/death/map reset |
| Q01 | Graphics settings | Functional Low/Medium/High; Auto only if reliable |
| Q02 | Quality parity | Required cues/role secrecy equivalent across tiers |
| Q03 | Texture/instance budget | Reuse, bounded allocations; actual metrics where available |
| Q04 | Performance | Comparable baseline/final frame/memory evidence or explicit pending |
| Q05 | Mobile controls | No obstruction, no UI or camera regression |
| Q06 | Repeated rounds | Memory/task/instance cleanup and stable fallback |
| R01 | V9 flame timing/radius | 2s charge, 7s fire; existing range and burn/presentation unchanged |
| R02 | V9 dash/Sweep | Existing speed/distance; 15s cooldown preserved |
| R03 | V10 Hider abilities | 4s Scream, 5 Punch uses, damage/short range unchanged |
| R04 | Normal/ProBot behavior | Existing fairness/presets/grants unchanged |
| R05 | Role privacy | Seeker/Hider/Angel/spectator visibility and network unchanged |
| R06 | Map & navigation | Same topology, cover, collision and legal routes |
| R07 | Data and shop | No migration, loss, price/odds/reward change |
| R08 | Tests/build | Real command results, no newly introduced unresolved failures |
| R09 | Release artifacts | Manifest, licenses, actual changed files, pending steps and evidence |

## Reproducible manual QA if Studio unavailable
Start local server with multiple clients and supported NPCs. Capture same scene/camera/settings before/after across map sizes. Test Hider→Seeker→Angel→spectator, all owned skins, all weapons, V9 flame/burn and V10 fists, Scream/Punch. Switch Low/Medium/High. Attempt Angel exterior and camera clipping at windows and roof. Confirm hidden actors never revealed by skin FX, play multiple rounds, check asset readiness and actual performance. Document platform/hardware and observed results.
