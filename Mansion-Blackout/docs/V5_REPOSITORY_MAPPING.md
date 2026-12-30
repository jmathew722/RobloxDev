# V4 to V5 mapping

Baseline: commit `32471e3`, live place version 16. V5 is the branch `V5`, worked on in a separate clone. V5 extends the V4 modules; nothing was replaced wholesale.

| V4 | V5 |
|---|---|
| `ProfileRules` schema 4 | schema 5: adds Taunt Roles owned and the two challenges. Older records upgrade in place |
| `RoundMachine`: Beast and Hiders | also Mini and Angel, Beast health, knockout, and the extra trophy and streak in the same award |
| `DetectionService`: one scan | reveals by source, each with its own end, so a scream and a scan can overlap |
| `MovementService` | adds Scream, the Mini following the Beast's speed, and hands Angels to their own flight |
| `SpawnService`, `AvatarService` forced a plain figure on everyone | people keep their own avatar; only the Beast and the Mini are dressed |
| `BotService` hid and stayed | moves between hiding places, flees, recovers when blocked |
| `RequestRole` for one person alone | a reservation that works for several people, `SeatRules` |
| `HUD` with an info panel, timer and meters | nothing lasting during a round; `ActionButton` carries its own cooldown, pips and charge |
| `Theme` and six menus | eight menus: Taunt Roles and Challenges added |

New files: `TauntRules`, `ChallengeRules`, `FlightRules` (shared); `DuelRules`, `SeatRules` (server rules); `TauntService`, `DuelService`; `DuelBuilder`; `ActionsController`, `AngelController`, `CostumeController`, `RoleController`, `RoleEffects`; `Rig`; `UI/ActionButton`, `UI/Challenges`.

Unchanged: the three maps, prices, stats, wheel and rare-drop odds, weapons' timing, Freeze, Wallbreaker, game passes, Admin Room.

Not in git, on purpose: `build/`, `sourcemap.json` (made by Rojo) and `globalTypes.d.luau` (Roblox type definitions for luau-lsp, only for type checking).
