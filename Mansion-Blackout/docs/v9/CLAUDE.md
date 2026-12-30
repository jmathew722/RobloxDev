# Mansion Blackout — V9 implementation contract

You are the implementation engineer working in the existing Mansion Blackout Roblox repository. This package is a specification, not replacement source code. Deliver the complete V9 update in the actual project, integrated with V1–V8. Do not create an independent demo or restart the game. Existing repository instructions and compatible systems remain in force; this package supersedes conflicting mechanics only where V9 explicitly changes them.

## Execution
1. Read this file, START_HERE.md, RULES.md, STATUS.md, ACCEPTANCE.md, and every STAGES file before editing.
2. Execute stages 00–09 in order. At each stage, inspect actual paths and symbols, implement production code, add tests, run available checks, and record evidence in STATUS.md or a repo-local V9_STATUS.md. Do not mark a stage complete without evidence. Read existing scripts and configuration rather than inventing paths or APIs.
3. Preserve existing player data, loadouts, shop ownership, upgrades, maps, round rules, cosmetics, controls, balance outside V9, and all V7/V8 behavior unless explicitly changed. Never reset data or overwrite unrelated modifications. Use coherent, incremental edits.
4. Use the existing Roblox architecture (Luau, services, RemoteEvents, Rojo if already used, Studio tooling if available). Keep shared tuning in the existing configuration system or introduce one typed V9 config. Use server-authoritative gameplay and client-side audiovisual presentation.
5. Do not stop after a plan, scaffold, or mock; implement every requested feature, run checks, and repair regressions. Do not claim Studio multiplayer testing if Studio is unavailable. Record actual limitations and give a precise manual validation checklist.
6. No new external assets, monetization, dependencies, or unrelated balance changes without necessity. Reuse existing assets and create original low-cost Roblox effects as needed. Do not fetch copyrighted music or copy other games' assets.

## Definition of done
All acceptance IDs pass automated tests or have verified Studio evidence where required; any truly unavailable test is explicitly pending, never silently passed. Keep the final diff reviewable. Report changed files, final tuning constants, test evidence, and remaining blockers.
