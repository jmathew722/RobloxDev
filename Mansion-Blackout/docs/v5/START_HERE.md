# MANSION BLACKOUT V5 | Start here

Use the ZIP or the single master Markdown. They carry the same gameplay and release instructions. The ZIP also separates the reference source and tests for easy integration.

**Protect the original folder.** The creator's Roblox Creation folder in Downloads contains V4 and must remain unchanged. Keep this package outside that folder, for example in a separate V5 planning directory. Start Claude Code from that separate location, provide read access to V4 and use the first prompt below for inspection. Do not place this CLAUDE.md over a project instruction file. Follow the local instructions of the actual repository. If the folder name differs, substitute the actual name.

## A. Read-only inspection

```text
Read the V5 package and inspect only the Roblox Creation game folder inside my Downloads. Locate the actual V4 project, assets and source of truth. Treat all V4 files, Studio places and Git state as strictly read-only. Do not run the project, install tools there, edit, reformat, create files, save, commit, push or publish. Report the project root, real module paths, build and deployment method, likely causes of stationary Hider bots, dependencies for V5, and anything missing. Output the inspection in chat. Stop after inspection.
```

## B. Execute V5 in a fresh project copy

```text
Execute this V5 package fully in a new, separate V5 workspace. Locate the actual V4 Roblox Creation folder in Downloads as read-only input. Keep that folder, its Git state and original place untouched. Make a complete independent V5 working copy following stage 12, verify its paths and include local project content. Work only there. Read CLAUDE.md and DECISIONS.md, implement stages 00–12 and use PROMPTS.md and qa/ACCEPTANCE.md. Write working Roblox Luau, real interactions, original models, character effects and tests. Run available checks, repair failures, update the tracker and continue through all stages. Commit and push the reviewed V5 changes using the verified repository workflow. Publish the verified V5 build to the intended existing Roblox experience and verify its actual version. Report source paths, test evidence, commit, push, publication and any access blockers separately. Do not modify the original V4 folder.
```

Prompt B authorizes changes only to the separate copy and the specified V5 release. Live publication changes what players receive. If you only want a review, use A. To build locally without a release, use B with the final commit, push and publication instructions replaced by “Stop after local validation.”

## Contents and use

- CLAUDE.md is the project-wide implementation contract. DECISIONS.md distinguishes creator requirements from suggested game design choices.
- stages/ contains 13 ordered detailed work instructions. Each has a corresponding continuation prompt in PROMPTS.md.
- STATUS.md provides a tracker. Write the working copy of the tracker in the separate implementation project only.
- qa/ACCEPTANCE.md defines the manual and integration checks. Its cases have no assumed pass status.
- reference/V5Rules.luau and reference/V5Rules.spec.luau are portable logic examples. In a terminal with Lua 5.3+ run `lua V5Rules.spec.luau` from reference/. The pair was also run with `texlua V5Rules.spec.luau` during package preparation. It passed 1,343 assertions including a large reward combination sweep. The examples omit engine APIs, network identity, geometry, server state ownership, UI and storage. Port the cases to the actual project's test framework.

The available source for this brief was the V4 master specification. No user Downloads mount, editable game tree, live credentials or Studio runtime was available in the preparation workspace. No changes were made to V4, Git or Roblox during preparation.
