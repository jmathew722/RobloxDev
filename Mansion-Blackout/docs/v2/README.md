# MANSION: BLACKOUT — V2 upgrade kit for Claude Code

**Project:** original Roblox multiplayer mansion hide-and-seek game (Luau / Roblox Studio; Rojo if already used).  
**Revision:** V2 implementation contract, December 28, 2026.  
**Prerequisite:** an existing V1 project or its latest source repository. This kit is a specification and an execution workflow, not a replacement game or completed Roblox build.

## Quick start

1. Extract this ZIP. Copy the entire extracted folder into the existing game repository as `docs/v2/` (or provide Claude Code its absolute path). Do not overwrite the current source tree with this folder.
2. Open Claude Code **from the root of the real game repository** (the folder with the current Luau code, project file, or Studio export).
3. Open `MASTER_EXECUTION_PROMPT.md`, copy everything under "Prompt to paste into Claude Code", and submit it. Ask Claude Code to execute, not merely generate a plan.
4. Claude Code must read the full kit, audit the current V1 implementation, record its actual paths, implement each milestone, run available tests, and fix issues. It must not stop at producing Markdown.
5. If context is reset or one milestone blocks, use `prompts/SEQUENTIAL_EXECUTION_PROMPTS.md` to resume at the unfinished milestone.
6. After the actual code is built, open the resulting place/project in Roblox Studio, run the 3-, 4-, and 5-client acceptance tests, and supply the evidence back to Claude Code for any remaining fixes.

The standalone `Mansion_Blackout_V2_Master_Prompt.md` (provided separately) combines this kit into one self-contained Markdown file. Either use that file or use the multi-file kit. No need to paste both.

## Read order

| File | Purpose |
|---|---|
| MASTER_EXECUTION_PROMPT.md | Main instructions, hard rules, milestone execution contract |
| docs/01_GAMEPLAY_SPEC.md | User-requested rules, state transitions, exact defaults |
| docs/02_SERVER_ARCHITECTURE.md | Module ownership, networking, data contracts, cleanup |
| docs/03_MAP_AND_VISION.md | Three appropriately sized maps, room membership, hunter invisibility, scan, proximity |
| docs/04_COMBAT_AND_LOADOUTS.md | Gun, forgiving hitbox, melee, room-wide ability, input |
| docs/05_WINS_AND_PROGRESSION.md | Wins, free scythe at 3 wins, selection and reliable saves |
| docs/06_UI_SPECTATING_AND_AUDIO.md | HUD, cleaner hider dark view, spectating, dramatic adaptive audio |
| docs/07_QA_AND_RELEASE.md | Requirements traceability, test cases, failure cases and handoff |
| prompts/SEQUENTIAL_EXECUTION_PROMPTS.md | Paste-ready milestone prompts, repair prompts, final audit |
| docs/V2_STATUS_TEMPLATE.md | Copy into actual project docs and update during implementation |

## Important interpretation choices

* Hunter and Seeker refer to the same role; use **Hunter** in V2 player-facing UI unless the existing branding strongly prefers Seeker. Hiders are the other 2–4 players.
* The three-minute gameplay countdown is the **active hunt** (180 s), not the lobby, 20 s hiding grace or results screen. The creator can change this later in one config.
* A valid scan reveals moving outlines and locations temporarily, not only the old V1 fixed-point markers. It never grants wall-penetrating gun shots.
* The circle creates proximity tension; it is not a target marker. Hunters get a generic nearby alert; Hiders see the ring where normally visible and hear their own danger cue. It does not reveal positional arrows or avatar identities outside a scan.
* The map sizes and combat cooldowns below are proposed initial tuning values, not immutable user requests. The map must actually be smaller than the current V1 mansion even if that mansion differs from the old design document. Playtest and record tuning.
* The scythe is free, earns unlock at 3 lifetime wins, and is an exclusive alternative to the gun. No Robux, paid unlock, or purchase flow.
* Audio tracks are specified with original production briefs and integration requirements; this kit does not contain generated audio, uploaded Roblox asset IDs, or game source files. Claude Code must use actual authorized assets and report any missing imports rather than faking them.
* Existing V1 source was not available in this preparation workspace. The original V1 design document was reviewed; all module paths here are proposed interfaces to be reconciled with the real repository.
