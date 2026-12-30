# V5 to V6 mapping

Baseline: commit `705db5e`, live version 19. V6 is the branch `V6`, in a separate clone.

| V5 | V6 |
|---|---|
| A tap or hold on the right half fires | Only a hold of 0.14 s fires; `HoldRules` decides, `HoldFireController` watches the finger. The Gun has no button on touch |
| The Gun lost time to network jitter (28 shots in ten seconds) | Shots up to 0.05 s late keep the rhythm (30) |
| Three Taunt Roles | Five: Self-Destruct and Flashbang in `Catalog`, `TauntService` and the shop |
| `RoundMachine`: knockout by punches | also by blast, with its causes and results; one bomb a round |
| `MovementService`: the highest speed applies | a bomb field then takes a fifth off, once |
| `DetectionService`: reveals by source | also the planter, for the last 3 s |
| `BotService` | leaves a ring it can see; steps clear of furniture no path leaves |
| Profile schema 5 | still 5; ids it does not know are kept |

New files: `FieldRules`, `HoldRules` (shared); `FieldService`; `Rings`, `FieldController`, `MaskController`.

Unchanged: maps, other prices, stats, wheel, rare drops, game passes, Admin Room.
