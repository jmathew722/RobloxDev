# V9 execution tracker

Claude Code must update a working copy in the target repo. Do not check a box merely because an implementation prompt was read.

| Stage | State | Files changed | Verification evidence / blockers |
|---|---|---|---|
| 00 Audit | PASS | docs/V9_STATUS.md | V8 read, numbers recorded |
| 01 Core | PASS | ChargeRules, BurnRules, BurnService, Config | rules |
| 02 Flamethrower | PASS | FlameRules, FlameService, WeaponController, FlameBar | `v9` fire, `v4` flame |
| 03 Fire + props | PASS | BurnService, FlameStream, BurnController, EffectsController, MansionBuilder | `v9` fire; seen |
| 04 Viewmodels | PASS | ViewmodelController, VisionController, Outfits, PoseController | `v9` fire; seen |
| 05 Mobility | PASS | Config | `v4` dash, `zones` dash, rules |
| 06 Normal bots | PASS | BotSkill, BotRules, BotService | `v9` beast (normal), `bots`, `trouble` |
| 07 ProBots | PASS | BotSkill, BotService, ActorService, RoundService, TauntService, HUD | `v9` beast, hiders, rounds. The Flamethrower set is the weakest |
| 08 Integration | PASS | all of the above | every earlier mode |
| 09 QA + release | PASS, two gaps | tests, docs, place file | No real phone, no live server; `keep` needs an unlocked screen. Not published: the owner does that |

For every stage record actual commands and exit status, relevant test names, manual evidence if performed, tuning decisions, and unresolved defects. Final status can be PASS, FAIL, or BLOCKED (with exact reason). Track discrepancies between V8 behavior and proposed defaults. Preserve an issue list until resolved.
