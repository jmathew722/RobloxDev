# MANSION: BLACKOUT — V4 implementation and release package

**Iteration:** V4, following V3 | **Date:** December 29, 2026 | **Engine:** Roblox Studio / Luau

This package is a binding development specification for the existing MANSION: BLACKOUT Roblox project. It is not a new demo, a completed game binary, or evidence of a live publish. The earlier V3 design was reviewed; actual game source and authenticated release environment were not provided while preparing this specification. Claude Code must inspect the real project, implement the actual source/content, test, fix, commit, push, and publish the verified existing Roblox experience.

## Quick start
1. Extract the ZIP and place the folder in the actual repository (e.g. `docs/v4/`).
2. Open Claude Code at the existing game repository root.
3. Paste the prompt in `MASTER_EXECUTION_PROMPT.md`. Ask it to execute all milestones, not just generate a plan.
4. Keep V3 design/actual implementation available. V4 overrides only explicitly changed behavior; no rewrite.
5. Use the sequential/resume prompts for context resets or bug repair. Claude Code should update actual status and evidence files continuously.
6. The separate consolidated Markdown embeds the same specifications; use either it or this ZIP.

## Contents
| File | Purpose |
|---|---|
| MASTER_EXECUTION_PROMPT.md | Mandatory V4 requirements, execution and release mandate |
| docs/01_RULES_BALANCE_AND_COMPATIBILITY.md | Canonical V4 numbers, decisions and V3 carry-forward |
| docs/02_ARCHITECTURE_AND_NETWORK.md | Services, contracts, authoritative state, security, cleanup |
| docs/03_TROPHIES_STATS_AND_UNLOCKS.md | 0–5 upgrade system, 5-trophy spends, data migration, 35-trophy Flamethrower |
| docs/04_SKINS_AND_REWARDS.md | Free rare reward odds, wheel integration, Electric pass and Ice ownership |
| docs/05_WEAPONS_AND_ANIMATIONS.md | Gun 3/s, Scythe dash, Fist loop, Flamethrower, destruction and balance |
| docs/06_ADMIN_ROOM_AND_UI.md | Physical lobby room/auth challenge, preview max button, clean UI and UX |
| docs/07_QA_ACCEPTANCE_MATRIX.md | Deterministic, Studio, multiplayer, economy and regression tests |
| docs/08_RELEASE_GIT_AND_PUBLISH.md | Actual build, Git and Roblox release gates with verification |
| docs/V4_STATUS_TEMPLATE.md | Copy into real project and update with evidence |
| prompts/SEQUENTIAL_EXECUTION_PROMPTS.md | Paste-ready milestones, rapid repair, resume and publish prompts |

## Decisions to review
- Trophy is the new UI name of V3 spendable win credits. Preserve lifetime wins separately (unlock Scythe at 3, Freeze Circle at 5, Wallbreaker at 7, Fist at 10); spending does not revoke those unlocks. Migrate existing credits once, never refill spent balance.
- Speed, Visibility and Hitbox levels independently 0–5, costing exactly 5 trophies per increment, all 15 increments total 75 trophies. Visibility improves Beast environmental outlines/range only, never ordinary Hider visibility outside authorized scan. Stats are capped and locked at round start. Proposed mild per-level scaling is specified.
- Eligible qualifying human winner gets one free independent skin-candidate draw per winning round: Ice 1%, Electric 0.5%, normal trophies 98.5%. A newly earned rare skin replaces that round's trophy award, but lifetime wins (including wheel multiplier) still credit. Already-owned duplicate candidate falls back to normal trophies, no reroll. No paid chance, no bot/dev farming. Existing Ice 10 Robux and Fire 10 trophies remain.
- Electric Beast is an original cosmetic pass at configured 100 Robux and independently earnable from the free drop. Earned ownership is persisted; game-pass ownership independently verified. No paid stat advantages.
- Admin room uses the requested in-game code `admin` as a challenge **in addition to** verified server-side creator/developer authorization. The central Max Everything button grants all item previews and 5/5 stats for that session's Practice tests, not permanent wins/trophies/paid ownership or public competitive advantages. This intentionally avoids a publicly known password becoming an admin backdoor.
- Scythe primary slash becomes forward dash with exactly 2s server cooldown; retain its V3 room sweep as distinct secondary action subject to existing validated constraints. Fist continuously plays original looping punches, but only actual physical contact tags. Gun exactly 3 shots/s, hold-to-fire.
- Flamethrower is fictional non-graphic gameplay: 35 trophies once, 3s hold charge, proposed 3s full firing meter, 5s recharge, short-range flame visual and bounded contact exposure. Only authored breakable interior walls/props are destroyed; structural boundaries and lobby protected. Proposed tuning is configurable and must be playtested, not treated as creator-fixed.
- Real publish/commit/push only to verified existing creator-owned target after release-critical tests pass. No guessing IDs, force push, unrelated data destruction, purchase or fake release claims. Report exact blockers if credentials/Studio/assets unavailable.
