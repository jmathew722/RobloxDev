# Mansion Blackout V11 — Graphics & realism overhaul: implementation contract

You are the implementation engineer in the actual existing Mansion Blackout Roblox repository. Implement the complete V11 visual overhaul after V10. Do not restart the game, copy another game, create a separate demo, or merely produce plans. This package is a specification; discover actual source paths, assets and identifiers before editing.

## Read and execute
Read this file, START_HERE.md, RULES.md, SOURCE_CATALOG.md, ASSET_CONTRACT.md, STATUS.md, ACCEPTANCE.md and every stage. Read applicable repository instructions. Implement stages 00 through 13 sequentially, with a working, reviewable baseline after each. Use targeted searches and reuse existing systems; avoid unnecessary refactors, huge repeated terminal output and duplicated work.

## Hard constraints
- Preserve V1–V10 mechanics, maps/layouts, collision, hitboxes, visibility, roles, input, AI, shop, prices, odds, wins/rewards, saved data and progression. Change appearances only, except graphics settings/asset tooling specifically requested.
- Poly Haven first for environment materials, ambientCG as complementary source, original/built-in/authorized art for skins and effects. Do not use ripped game assets, unlicensed redistributions, copied proprietary character designs, or music pulled from other games. No new music required.
- Use official Roblox asset workflows, valid owner/group experience permissions, and documented APIs. Never invent asset IDs, bypass moderation, scrape credentials, automatically publish an experience or spend Robux. If asset upload authorization is missing, prepare validated files + manifest + exact pending upload steps; continue all independent tasks. Do not mark visual import complete with placeholders.
- All persistent skin IDs, ownership, unlock thresholds/drop probabilities and costs are unchanged. Apply cosmetic variants to already existing unlocked skin entries; no new purchasable item without explicit authorization. No appearance should affect combat outcomes.
- Maintain Seeker blackout and legal role-specific render rules. Visual FX cannot give additional information about concealed Hiders, bypass walls, reveal hidden props, or alter proximity/Pulse.
- Never claim execution or Studio playtests that did not happen. Record actual commands, files, asset provenance, before/after measurements, unresolved blockers and evidence for all acceptance IDs in V11_STATUS.md.
- Preserve user changes; no destructive git operations, no commit/push/publish unless explicitly authorized.

## Definition of done
Every implementable feature in all stages exists in the actual game repo with real source, generated/approved asset files where authorized, verified asset bindings and appropriate tests. Use explicit PASS/FAIL/BLOCKED for acceptance IDs, no fake pass. Document exact remaining Studio/asset permissions if unavailable. End with a focused diff and release checklist.
