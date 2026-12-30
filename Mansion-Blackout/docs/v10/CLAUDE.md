# Mansion Blackout V10 — Implementation contract

Implement this update in the existing Roblox game after V9. This is an incremental patch specification, not a new game or replacement repository. Finish all stages in the order in START_HERE.md, using actual repository paths and symbols. Read existing repository instructions and the entire V10 package before modifications. Where V10 conflicts with V9, the explicit V10 change takes precedence; all other earlier behavior remains.

## Non-negotiable engineering rules
- Audit current source/assets and any V9 implementation first. Preserve existing player data, inventory, shops, skins, loadouts, role rules, round timing, AI, maps, inputs and UI unless specifically changed.
- Implement production code; no placeholders, fake success, disconnected demos, or plans substituted for completion.
- Use server-authoritative gameplay, validated input intent, shared human/NPC rules, client-local presentation, and deterministic tests where possible.
- Existing animations, assets and architecture should be reused. New assets must be original, authorized, or built-in; no copying other games or retrieving protected music.
- Maintain one authoritative tuning source. Record existing and final values, test commands and outcomes in a repo-local V10_STATUS.md.
- Do not discard user modifications, reset data, force git operations, publish or push unless instructed.
- Complete all implementable stages independently. If a required tool is absent, document exactly which verification is blocked and continue work possible locally. Never claim Studio multiplayer/visual checks unless actually performed.

## Completion
Every acceptance criterion must have an evidence-backed PASS, FAIL, or BLOCKED. Fix introduced regressions, rerun tests, review changes, and summarize real implementation and remaining issues.
