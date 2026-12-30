# V9 — Combat feel, viewmodels & ProBots

## Integration sequence

| Stage | Purpose | Dependency |
|---|---|---|
| 00 | Audit V8, build migration plan | none |
| 01 | Shared combat config/state authority | 00 |
| 02 | Flamethrower charge, sustained fire and range | 01 |
| 03 | Fire visuals, environmental burn/destruction | 02 |
| 04 | Unified weapon viewmodels and fists | 01 |
| 05 | Faster longer scythe and dash, 15s Sweep | 01 |
| 06 | Standard bot Seeker accuracy nerf | 01 |
| 07 | ProBot archetypes, loadouts and decision systems | 06 |
| 08 | UI, control, network and lifecycle integration | 02–07 |
| 09 | Tests, real playtest, fixes and release | all |

Copy this entire folder into the existing game repository (e.g., docs/v9/). Give Claude Code the accompanying master prompt. If only a plain text transfer works, the full combined specification is also provided separately. Do not run the specification as code.

## User requirements
- Flamethrower must look and feel powerful: visible fire to Seeker and Hiders, increased range, destructible non-structural decor, two-second hold to charge, seven seconds active per charge. Touch right attack region holds trigger. Single bottom-centered bar for charge and remaining use.
- Weapons are visibly rendered, not white outline silhouettes, in the Seeker's blackout view. Fists show a small skin-matched hand at screen right.
- Scythe dash and general dash much faster and longer. Sweep cooldown exactly 15 seconds.
- Normal bot Seeker is nerfed: no immediately precise snap aim when a Hider enters proximity; stochastic plausible shots.
- ProBots are stronger, approximately 7.5–8/10 intended difficulty, but imperfect and non-omniscient. ProBot Hiders receive one valid ability and avoid a visible or nearby Seeker. ProBot Seekers select one of three predefined compatible loadouts and use smarter but randomized combat.

The user said “sites” in voice transcription; V9 interprets this as the scythe weapon. Verify the actual existing item identifier and report if it does not exist. Never silently create a duplicate.
