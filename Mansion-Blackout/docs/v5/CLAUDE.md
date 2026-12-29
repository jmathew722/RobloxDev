# MANSION BLACKOUT | V5 | Taunt Roles and Challenges

## Scope before any action

Read START_HERE.md. Default to inspection only when no execution mode is specified. Never write to the creator's original V4 Downloads folder, place or Git metadata. In review mode, inspect only and return the assessment in chat. No implementation, commits, pushes or publication. In the explicit V5 execution mode, use the existing game as a read-only source and do all implementation in an independent V5 copy. Stage 12 explains isolation before stage 00. The following tasks apply only to that execution mode.

## Execute in the independent V5 copy

This directory is a project brief for Claude Code. Read this file first. Apply it to the independent V5 copy of the actual game. If delivered as a consolidated document, the named files are embedded below. Treat the source as authoritative for actual integration points. Follow the creator's V5 rules here where they change gameplay. Preserve existing repository instructions, user edits, project layout and all unrelated working features. Use the established place workflow. Avoid replacing a live game with a generated baseplate.

The creator requests end-to-end execution. Inspect, implement working Luau and original assets, integrate, exercise the game, fix reproducible issues, commit all relevant changes, push to the verified Git remote and publish the verified existing Roblox place. Continue automatically through every unblocked task. Provide actual results separately for local build, Git commit, push, Roblox publication and smoke test. Keep going on independent tasks if a credential or asset approval is missing.

### Start here

1. Read DECISIONS.md and stages/00 through 12. Review qa/ACCEPTANCE.md. The two reference rule files include engine-independent examples and tests. Integrate applicable functions or port their assertions into the real project's test runner. They cover a subset of the game. They cannot replace real remote handlers, character controllers, UI, models or engine testing.
2. Map the current implementation to each stage. Create docs/V5_STATUS.md from STATUS.md in the independent V5 repository and a separate test report. Identify source of truth for map/animations and whether the place can be built from source alone. Inspect Git state, place and universe identities, actual actor, loadout, commerce, bots, reward, data and release paths. Record baseline issues.
3. Work in numerical order. For every stage edit real source and game content, write tests, run available checks, inspect failures and repair. Record changed paths, tool output, decisions, observed results and outstanding blockers. A stage may have verified code and outstanding Studio checks. Record those separately. Resume using PROMPTS.md if context resets. 
4. Make one vertical slice playable early. Start with a permanent role purchase, lock, scream, authorized reveal, expiry, punch, Beast HP and one completed round. Verify two independent client views. Then add conversion, support, challenges and visual work. Reuse the same outcome logic for all four Beast weapons and every new status. Preserve the previous normal 180-second Hunt, map sizes, V4 earned and paid items, original suspense audio and progression except explicit V5 changes.
5. Finish the test matrix and real deployment in stage 12. Use the user's authorization for relevant changes. Keep unrelated edits, credentials, live player data and previous recoverable place safe. Use the existing supported branch and place publishing process. If a source, permission or destination is missing, state exactly which one and finish independent work. Never report an unobserved release result.

## Required gameplay

- Create the buyable lobby category **Taunt Roles** for Hiders. Purchases are permanent. Let players own all three and equip one per round. Challenge passives use no slot.
- **Shout & Slap** gives two buttons. Scream plays an original shout and animation, doubles Hider speed for five seconds and shows that Hider's location to the Beast for three seconds. Punch removes one tenth of the main Beast's maximum health. Each regular user can land three punches in a round. Ten team hits defeat the Beast and end the match for Hiders. Price is five wins interpreted through the existing spendable trophy balance.
- **Beast Cell Extractor** costs 40 trophies. First press equips and aims the syringe with an aim bar. Second press launches a short-to-medium, gravity-curved fictional projectile. Unlimited attempts. First individual to land three valid Beast hits becomes the round's only Mini Beast. Faster and smaller than the main Beast, with a distinct ring and one Alert action. Alert reveals a nearby living Hider to the Beast for three seconds on a five-second cooldown. Mini Beast shares Beast wins and losses.
- **Angel** costs 10 trophies. Activate near the Beast. A Beast elimination within 15 seconds turns the Hider into a harmless, winged, wall-phasing Angel. Moving wing animation, 23× travel speed, all active match locations and a visible circle. Protect grants a nearby living Hider five seconds of immunity on a 35-second cooldown.
- **King's Challenge** transports one Hider into an isolated duel against a functioning robot Hunter with the regular Gun. Unlimited punches are the sole Hider ability. Defeat the robot to earn a permanent checkmark and **King's Foot**, granting one extra trophy each completed qualifying Hider round.
- **Call of the Wild** requires explicit activation and three consecutive qualifying match wins. Loss resets the attempt. Completion permanently grants **Skull**, widening every weapon's effective hit region by 10%.
- Restore each human's own Roblox avatar in lobby and as Hider. Give the Beast a stronger original silhouette while preserving all owned skin variants. Remove the persistent in-match interface, retaining required controls and contextual aiming/ability feedback. Repair Hider bots so they move, hide, flee and recover. Let a human explicitly choose Seeker in bot rounds.

## Delivery

Return file paths, a requirement-by-requirement implementation table, actual tests and unresolved bugs, balancing decisions, versioned profile migration and recovery notes, device and multiplayer results, artifact and exact commit hash, pushed remote/branch/CI result, universe/place/version and live verification. Use screenshots or traces where available. Do not spend Robux to test. Never overwrite unrelated player data or claim that opening a local file publishes the game.
