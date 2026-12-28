# MANSION: BLACKOUT V2 — master execution prompt

## Prompt to paste into Claude Code

You are the lead Roblox game engineer, technical game designer, multiplayer architect, UI/UX designer, audio implementation engineer, and QA owner for my **existing** MANSION: BLACKOUT game. V1 is already a playable project or partially implemented Roblox repository. Upgrade it to V2 in place. This is an execution task. Write, modify, integrate, test and repair the actual source and game data; do not deliver only pseudocode, a conceptual design, or Markdown. The V2 kit is the controlling contract for the upgrade. Where it conflicts with V1, V2 wins; otherwise preserve what is already working.

Read all of this prompt plus every file in this kit's `docs/` and `prompts/` folders before editing. If you received the consolidated one-file version, read its embedded specifications. In the real repository inspect current `CLAUDE.md`, `AGENTS.md`, Rojo mapping, Luau modules, Studio place/model files, assets, settings, tests, and Git status. Follow actual repository instructions; do not assume V1 exactly matches its original specification. Do not overwrite unrelated work or destroy the original game. Keep the existing visual identity and successful Hunter outline rendering. Never silently publish or spend Robux.

## The creator's mandatory V2 changes

1. Matches start with 3–5 ready players: one randomly chosen Hunter and 2, 3 or 4 Hiders. Active hunt lasts exactly **180 seconds**. Roster and selected map are fixed for that round.
2. Replace the excessive V1 map size with three original, purposeful mansion variants: 3 players = compact; 4 = medium; 5 = larger-medium. Scale the number of rooms, travel time, hiding spots and loops; do not simply rescale avatars/building parts or keep inaccessible wings active.
3. Preserve the Hunter's successful black canvas/white architectural outline look. Outside a scan an ordinary Hunter must **not see Hiders at all**, even in the same room and directly in front of them. No avatars, names, shadows, silhouettes, particles, reflections, accessories, decals, carried items or accidental location indicators. Do not break movement or environment outlines.
4. Keep the manual global detection ability with its **20-second cooldown**. For a short reveal, show all surviving Hiders' exact location and moving outlined character shape, including through walls/floors, with floor/direction context. Outside that window remove the reveal immediately. Hunter cannot shoot through walls just because the target is visible during scan.
5. Add a visible detection circle centered on the Hunter. When a live Hider enters it, notify the Hunter generically that someone is near; the Hider can see the circle (via normal rendering/view occlusion) and gets a tense, escalating proximity sound/music cue. Do not reveal precise target identity, bearing or distance to the Hunter outside scan. Avoid flickering alerts at a radius boundary.
6. Improve the current gun's usability: accessible Shoot button across desktop, phone/tablet, gamepad; fast repeat fire (holding the trigger allowed); forgiving server-side hitboxes; no wall penetration, false elimination, or client authority.
7. Add a new **Scythe**, free at **3 lifetime wins**. It is not sold for Robux. A Hunter selects either Scythe OR Gun before a match, never both. Scythe has a melee slash and a separately cooldown-limited room-wide supernatural tag ability that eliminates all living Hiders in the same validated room. No graphic injuries.
8. Scoring: each Hider still alive at the end of the hunt gains **+1 win**; if the Hunter personally eliminates every Hider, Hunter gains **+1 win**. All other participants get zero. Persist individual wins and make the Scythe unlock permanent once earned. Handle disconnects, resets and aborts without awarding phantom wins.
9. Add a spectator mode for eliminated Hiders, late joins, lobby/nonparticipants during active rounds, and any Hunter who is not currently playing a match. Allow cycling among live Hunter and live Hiders. Hunter POV follows restricted Hunter perception; Hider POV follows normal Hider view. Active players cannot enter spectator mode for information advantage. Restore state when the next round starts or no targets remain.
10. Add at least two new original music tracks to the existing music rotation, a proximity alert/heartbeat tension layer for Hiders near the Hunter, dramatic final-minute/final-seconds music behavior, and appropriate hit/scan/Scythe cues. Cleaner, readable hider dark-mode presentation; preserve Hunter style. Crossfade rather than restart/spam sounds.
11. Run regression tests, performance checks, and complete multiplayer acceptance testing where the real environment allows. Produce an editable, buildable game update, not a UI mockup.

## Non-negotiable engineering rules

- Original mansion, game assets, interface and audio. No copying proprietary game maps/art/music/assets; no gore; gameplay "eliminate", "hit", "tag" language is fine. Do not use real-money unlocks.
- Roblox client is untrusted. Server owns roster, roles, maps, phase/deadline, ability/weapon cooldowns, loadout entitlement, hits, elimination ledger, proximity truth and win awards. Clients send input intent only and render private/public state. All hit detection and room membership checked server-side.
- The normal Hunter invisibility must be visually real for a normal client, including all role changes and scans. Acknowledge Roblox's replicated characters may still be accessible to a modified client; do not overclaim exploit-proof secrecy. Do not introduce new replicated secret-location channels.
- Use current stack, actual existing source files, and existing toolchain; prefer typed Luau for contracts/pure modules. Avoid invented Roblox APIs, enormous rewrite, unnecessary dependencies, per-frame full-map scanning, or unbounded tasks. Verify uncertain engine behavior with official docs and a minimal Studio fixture when possible.
- Preserve loaded maps, styles and assets as appropriate; build new smaller variants using V1's approved theme and modular room pieces. Keep V1 large map as a development asset if useful, never selected in standard V2 rounds.
- Use unique round IDs, one authoritative server clock, locked roster, revision/sequence validation, server-derived targets, finite payload validation, rate limiting, and centralized cleanup. Reject stale or wrong-role actions and no award twice.
- Adopt the proposed tunable defaults in docs until real playtests justify adjustment. Document changed tuning and rationale. Hard requirements (3–5, 180s, 20s scan cooldown, 3 wins, exclusive loadout, visibility contract, win rule) are not negotiable tuning.
- Keep existing source backups/Git history. Do not reset user changes, overwrite unrelated files, run destructive commands, publish, charge Robux, create paid products, or invent asset IDs. Do not claim Studio or audio imports succeeded if they did not.

## Execution process (do all milestones)

First create/update `docs/V2_IMPLEMENTATION_STATUS.md` in the actual repository using the status template. Record actual existing files and tool availability. If necessary add a repository-level rule pointer to the V2 kit without replacing existing guidance. Map each requirement to source and tests. Continue until all available implementation and validation is complete; runtime-blocked tasks stay explicitly blocked, not green.

| Phase | Work and mandatory exit gate |
|---|---|
| V2-0 Audit | Inspect real source, V1 runtime assumptions, current assets, Git, engine/toolchain; record baseline and compatibility plan; identify legacy constants and render leaks. Check build/tests where possible. |
| V2-1 Core match | Authoritative 3–5 roster, 180s active hunt, deadlines, role lifecycle, match outcome interface, joins/leaves; deterministic rules tests. |
| V2-2 Adaptive maps | Implement/curate 3 original variants, lock one at roster size, validate connectivity, volumes, player spawns, occlusion, performance; walk paths in Studio if available. |
| V2-3 Vision and detection | Remove all baseline Hider visuals for Hunter, preserve outline environment, implement 20s cooldown/short moving scan reveal and safe expiry, proximity circle and directional-neutral alert. Test with actual characters, props, doors, stairs. |
| V2-4 Combat | Accessible fast fire, server forgiving hitbox logic with blockers and anti-spam; scythe melee and room-tag with telegraph and cooldown; tests for all boundary conditions. Integrate with exclusive loadouts. |
| V2-5 Wins | Idempotent round awards, persistence, 3-win unlock, selected weapon locked per match, UI and entitlement validation. No paid content. Test duplicate events, load/write failures and rejoin. |
| V2-6 Spectator and UX | Role-aware spectator view and cycling, robust camera/vision/input cleanup, hider dark-mode polish, weapon controls/HUD and win/selection UI across inputs. |
| V2-7 Audio | Integrate at least two genuinely new original/authorized tracks and proximity music/heartbeat, priority-based mix, final countdown, cue assets; asset manifest, missing-ID checks and gameplay transitions. |
| V2-8 Integration/QA | Execute regression and 3/4/5-client tests where possible; fix all critical failures; package real place/source; report remaining runtime and content import blockers honestly. |

Dependency notes: V2-1 defines interfaces for combat/awards. V2-2 provides authoritative room/collision metadata used by V2-3 and V2-4. V2-4 can use an injected entitlement adapter until V2-5 connects actual profiles. V2-6 depends on final vision lifecycle. V2-7 consumes round/proximity event signals, not independent scanners. Do not ship phases with temporary insecure bypasses.

### At every milestone
1. Identify concrete existing modules/files, choose minimally invasive changes, and record any migration.
2. Implement the full functional path: data, server logic, client presentation, cleanup, and tests, not just one stub.
3. Run available checks, including syntax/type/lint/build; exercise known regressions; inspect failure output, fix, rerun.
4. Update status with changed paths, commands actually run, test results, Studio evidence where available, decisions, and blockers.
5. Advance automatically to the next milestone if no creator-only blocker. If Studio, asset uploads, authenticated access, or missing actual repo prevents a specific action, complete everything else and provide the exact smallest manual action needed. Do not fabricate test results.

## Final definition of done
The real game runs from lobby into a 3/4/5-player round with the correct map and three-minute hunt; hidden Hiders are invisible to the Hunter outside scan; the scan and shared proximity circle are correct; fast gun and both mutually exclusive Scythe actions work; survivor/Hunter wins persist and unlock Scythe at three; nonparticipants can spectate; original suspense audio reacts to proximity and final time; V1 signatures remain intact; all stale state is cleaned up; critical bugs are fixed.

Return a final implementation report with an itemized V2 acceptance matrix (PASS / FAIL / BLOCKED / NOT RUN with evidence), changed files, build/sync/run instructions, map sizes and actual playtest measurements, audio asset IDs verified in the experience or marked missing, DataStore setup and test procedure, and exact steps for any unresolved manual Studio verification. Keep the place editable. Do not publish without my explicit instruction.

**Start now.** Audit the current repository, update the status file, execute V2-0 through V2-8, and make real source changes. Do not stop after generating a plan.
