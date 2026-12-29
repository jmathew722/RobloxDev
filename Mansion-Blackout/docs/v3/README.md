# MANSION: BLACKOUT — V3 Claude Code development and release package

**Date:** December 29, 2026 | **Engine:** Roblox Studio / Luau | **Target:** the existing MANSION: BLACKOUT V2 experience and its actual source repository.

This is the V3 upgrade contract, not a replacement game. It extends the previously delivered V2 design (three-minute Hunt, 3–5 participants, adaptive mansion maps, outline-only Beast perception, timed scan, Gun/Scythe, lifetime wins, spectators and audio). Keep all working V2 functionality unless V3 explicitly supersedes it. The actual V2 game code was not available when this package was prepared; the original V2 master design was reviewed.

## How to use
1. Extract the package. Copy this folder into the actual game repository as `docs/v3/`, or provide its absolute path to Claude Code.
2. Launch Claude Code at the repository root containing the existing Roblox project. Preserve the existing repo instructions and uncommitted work.
3. Paste the prompt in `MASTER_EXECUTION_PROMPT.md`. Claude Code reads this entire directory, audits real files, implements each milestone, tests and fixes it, then builds, commits, pushes and publishes the **verified existing experience** if the actual access, approvals and release gates are satisfied.
4. Use `prompts/SEQUENTIAL_EXECUTION_PROMPTS.md` to resume any milestone after context reset. Do not ask Claude Code to rewrite V2 from scratch or run all prompts as unrelated projects.
5. The separately provided consolidated Markdown has the same contract in one file; use either the ZIP or the consolidated file.

## Package contents
| File | Contract |
|---|---|
| MASTER_EXECUTION_PROMPT.md | All requested changes and implementation/release mandate |
| docs/01_V3_RULES_AND_BALANCE.md | Exact rules, probabilities, progression, decisions, match modes |
| docs/02_ARCHITECTURE_AND_NETWORK.md | Systems, contracts, lifecycle and security |
| docs/03_BEAST_POWERS_AND_FIST.md | B Circle, Freeze Circle, Fist, Wallbreaker |
| docs/04_AVATARS_AND_HUD.md | Blocky noobs, Beast outfits, responsive top HUD, permanent Spectate action |
| docs/05_PROGRESSION_SHOP_AND_WHEEL.md | V3 profile, Fire wins purchase, Ice game pass, wheel |
| docs/06_BOTS_AND_DEV_MODE.md | Add Bot button, real NPC participants, safe /dev |
| docs/07_QA_TEST_MATRIX.md | Acceptance and regression scenarios |
| docs/08_RELEASE_GIT_AND_PUBLISH.md | Safe build, commit/push, authenticated publish, rollout/rollback |
| docs/V3_STATUS_TEMPLATE.md | Execution progress and release evidence |
| prompts/SEQUENTIAL_EXECUTION_PROMPTS.md | Paste-ready execution, repair, resume and publish prompts |

## Intentional design decisions (review these)
- Beast and Hunter are the same role. Keep the existing technical enum if it is stable; display **BEAST** or existing title consistently.
- All ordinary Hiders are a blocky classic-style rig using built-in Roblox character construction and custom body colors (yellow exposed head/arms, blue torso, green legs). No copied art from other games.
- One weapon (Gun, Scythe, Fist), one B Circle class (default Boost Circle or unlocked Freeze Circle), one optional extra active ability (Wallbreaker), one Beast cosmetic skin. Existing 20-second scan remains always available; Wallbreaker does not replace it.
- Default B Circle grants 1.25× base movement speed while at least one active Hider is inside; Freeze Circle at 5 lifetime wins gives generic near notification and freezes each entering Hider for exactly 2 seconds instead of the speed perk. Hysteresis, per-target re-entry/immunity and clean reset prevent freeze abuse.
- Fist is a passive true-contact weapon (no attack button), free at 10 lifetime wins. Wallbreaker free at 7 lifetime wins; temporarily 2× base speed and destroys/permits passage through **authored destructible interior walls and objects** only. Outer bounds, floor slabs, structural safety and staging/lobby remain protected.
- Personal lifetime wins remain non-decreasing. Fire Beast costs 10 spendable win credits earned one-for-one with wins; spending does not relock progression thresholds or reduce lifetime wins. Ice Beast uses a one-time Roblox game pass priced at 10 Robux, cosmetic only. Verify platform actual price and ownership, never fake a purchase, never purchase on behalf of users.
- Wheel odds: 1× 60%, 2× 25%, 3× 9%, 4× 5%, 5× 1%. Every third completed qualifying round gets one shared server result; only otherwise eligible winners receive its win award. Other rounds = 1 win. No paid spins or rerolls.
- Bots fill up to five total slots; humans take priority. Bot-containing matches and developer override rounds are clearly labeled Practice and do not grant persistent wins/shop credits; wheel runs on a separate practice cadence for fun/tests. This prevents trivial bot farming and dev-issued paid skin unlocks. If the creator explicitly chooses rewards in bot rounds later, implement a separate audited anti-farming policy; do not silently turn practice into ranked.
- Slash dev is a privileged server-verified creator/developer command, not an exploit command available to every public player. It grants temporary testing access to all loadout items/skin previews (including Ice preview) in Practice, never persistent ownership or paid entitlement.
- Creator has requested commit, push and publication of this iteration. Use verified repo/branch/remote and Roblox universe/place, existing authorized workflow; no secrets, force push or unverified live overwrites. This package has not itself modified, committed, pushed or published the real code.
