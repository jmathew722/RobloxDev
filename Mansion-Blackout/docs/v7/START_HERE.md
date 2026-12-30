# Mansion Blackout V7 • Flash Step, Dead Zone and Dash

## Start on the computer with your game

1. Extract V7.zip next to your existing projects. Open the folder that contains this document in Claude Code. If using the command line, open a terminal in that folder and run `claude`. Keep this brief outside the original game. Never replace the game's own instruction file with the copy in this kit.
2. If only using the master Markdown, open the folder containing that file and tell Claude Code to use it as the complete V7 brief. Each section marked File is an embedded file. Use references to those sections directly. For runnable examples, copy the two embedded reference code blocks into a separate reference directory with the indicated names.
3. Supply the actual latest game path if it differs from Roblox Creation under Downloads. Prefer editable project source plus the complete place. Do not paste any credentials. The release prompt uses local authorized Git and Roblox connections.
4. Pick one prompt below. B includes the audit and the full release. C is for playtesting locally. A is optional. The other prompts in PROMPTS.md are for individual stages, recovery or focused repairs.

## A • Inspect only

```text
Read the Mansion Blackout V7 brief, rules and stage 00. Inspect the latest actual game under Roblox Creation in Downloads strictly read-only. Report real paths, current revision, V6 compatibility, collision and floor semantics, server movement and damage owners, the specific sources of Gun movement stiffness or camera capture, a render visibility assessment and release readiness. Do not run the project, create files, change Git state, sync or publish. Stop after reporting in chat.
```

## B • Implement and release

```text
Execute the full Mansion Blackout V7 brief. Use the extracted kit or its single master Markdown with embedded sections. Read CLAUDE.md, RULES.md, all stages 00–13, qa/ACCEPTANCE.md and both reference scripts. Locate my latest actual game under Roblox Creation in Downloads. Keep all original local projects and their Git metadata read-only. Build an independent V7 working copy and check its entire place and source mapping. Treat mobile Gun stiffness as the first implementation bug even if V6 claimed it was fixed. Reproduce and repair it in the independent V7 copy. Remove the separate mobile Gun Shoot button and its invisible input capture. With Gun equipped, hold the right side to fire continuously at 3 shots per second and drag that same finger to aim while the left thumb keeps walking at normal allowed speed. Do not cancel the joystick, lock the camera or slow the Beast when shooting. Stop on firing-finger release. Keep Flash Step attack-free. Run M01–M30 from qa/ACCEPTANCE.md, record before/after movement and camera evidence and distinguish real-phone testing from simulation. Implement Flash Step, Dead Zone and Dash in real Roblox Luau, including shop, controls, visuals, bots, networking, geometry, persistence and tests. Follow the stage instructions, fix failures, update the tracker and complete all available tasks. Test the integrated game. Review and commit the relevant V7 changes, push through the verified workflow, publish the complete tested build once to the correct existing Roblox experience and verify the official version and fresh server. Respect the release gates in stage 13. Finish independent work if any connection is missing. Report actual paths, changes, checks, unresolved risks and each Git and Roblox result separately. Do not claim unobserved results.
```

## C • Implement and test locally

```text
Execute the V7 full implementation prompt B with a strict local-only override throughout the run. Start with the mandatory stage 00 mobile shooting repair. Complete stages 00–12 and prepare a release candidate in a separate V7 working copy. Do not commit, push, deploy, publish, spend Robux or modify production data. Leave the original source untouched and report local verification and release readiness.
```

## What this kit provides

A staged development brief, independent examples for portable rules, QA cases, recovery prompts and release instructions. The editable game, private credentials, gameplay assets and Studio are not included. The design uses the recorded V6 specification. Its local implementation still needs inspection. Passing the portable checks cannot establish working Roblox movement, rendering, networking or deployment.
