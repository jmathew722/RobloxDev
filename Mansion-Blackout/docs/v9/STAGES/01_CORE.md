# 01 — Authoritative combat, configuration and state

## Design
Add or extend a shared typed tuning module using existing naming conventions. Split presentation from gameplay. An attack is owned by the server round, actor and activation token, not by an untrusted client timer. A single weapon controller handles both human and bot actions through validated interfaces.

## Required implementation
- Use server monotonic time for charge, expiry, cooldowns and attack cadence. Avoid accumulated frame drift. Replicate state transitions and authoritative start/end timestamps to the relevant client; visual interpolation can use synchronized time.
- Use an explicit state machine: idle → charging → firing → release-required → idle. Cancels (release, death, round end, weapon swap, despawn) clear active effects, damage loops and stale timers; use activation IDs or generation counters to ignore late callbacks. Bots invoke the same state machine through server APIs.
- Validate role, actor alive, round active, equipped weapon, cooldown, request rate, payload types and finite aim vectors. Derive origins from trusted character/weapon transforms. Validate aim against legal game rules, geometry and range. Never accept client-declared damage, hits, duration or loadouts.
- Network commands should send input intent (start/end, permitted aim update), not per-frame damage. Where existing networking permits, use a bounded aim-update cadence and replication only for needed effects. Reject duplicate/reordered starts and spam without creating concurrent attacks.
- Make attack/dash/cooldown calls NPC-compatible and impossible outside active gameplay. Clear round-scoped state on map/round transition. Preserve progression and inventory schema; no new persistent fields unless existing systems require it.
- Introduce seeded RNG injection for deterministic bot tests, while using normal independent random sources in live gameplay. Centralize proposed tuning and log exact final values.
- Add unit/logic tests for state transitions, illegal commands, cancellation races, cooldown boundaries and simultaneous actors.
