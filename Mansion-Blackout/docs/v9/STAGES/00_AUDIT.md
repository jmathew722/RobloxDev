# 00 — Repository audit and safe integration plan

- Inspect repository root, current branch, dirty state, existing instructions, project mapping, places/models, assets, and available tooling. Do not discard outstanding changes or run destructive git operations.
- Locate round lifecycle, role assignment, player/NPC abstraction, map generation and reset, weapon registry, hitbox and damage helpers, ability registry and cooldown UI, proximity signals, vision/highlight system, NPC logic, input bindings, camera, viewmodel handling, inventory/skins and persistence.
- Identify exact IDs/classes for flamethrower, scythe, fists, sweep, dash, normal bot, existing hider abilities and all available Seeker loadout slots. Verify whether “scythe” and general dash are distinct or share code.
- Record actual V8 tuning: flame range, attack damage/cadence, dash distance/speed/duration, sweep timer convention, movement collision behavior, normal bot aim/reaction, player count and NPC fill policy.
- Find existing server/client remotes and validate ownership/rate limiting. Review what data Seeker receives during blackout and whether outlines reveal concealed players. Ensure bots obey equivalent perception restrictions.
- Identify destructible map decoration candidates and whether current maps use templates, runtime clones, tags or procedural generation. Inspect whether cover props are structural or interact with navigation.
- Identify tests available locally and Studio-only validation. Run baseline checks, log existing failures, and isolate regressions.
- Produce concise repo-local audit table mapping feature → actual modules → integration change → tests. Do not stop at audit; continue directly to stage 01. If an assumed item is truly missing, adapt to the actual registry without creating duplicate weapons or deleting existing systems.
