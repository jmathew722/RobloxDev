# 01 • Server ownership and timing

## Assign responsibilities

Use the existing encounter, combat, loadout and visual systems. Add small functions inside them or narrowly scoped adapters. Never create a parallel round loop. Keep explicit fields for the following data.

| Lifetime | Required data |
|---|---|
| Persistent profile | Two new permanent role IDs, selected Taunt, existing currency and transaction receipt. No fuse, mask or usage state |
| Encounter | Unique occurrence ID, mode, map instance, phase, deadline, terminal result, roster, sequence counter, bombSpent, optional bomb record, collection of flash records |
| Actor | Stable roster key, side, live role, initial role, character generation, role revision, locked Taunt, status sources, HP where relevant, flashSpent, active mask end |
| Device | Server ID, kind, round, stable caster key and generation, accepted time, end, fixed center, floor, radius, warning start, phase, processed flag |
| Viewer | Last revision and round, visible device records, allowed grants, mask type and absolute expiry, own action availability |
| Gun | Equipped generation, owner touch locally, server cadence deadline by actor, accepted action serial, active local input context |

## Validate requests

1. Use the existing remotes and distinguish cast intent, shot intent, private effect delta and resync. Enforce cheap type and size checks, allowed action names, finite values and a bounded server rate keyed by real sender. Server gets the player from the event callback. Bots use a server entry point with the same rules.
2. A cast sends current encounter token, actor generation, action sequence and the equipped action ID. Server derives balance, role, cost, cast eligibility, position, radius, victims and timings. Reject lobby, loading, duel, pre-Hunt, spectators, wrong map, dead or transformed roles, forfeits, active hard freeze, wrong loadout and stale requests. Blindness alone never rejects a legal action.
3. Serialize in one encounter owner. Deduplicate by actor, encounter generation and request sequence with bounded storage. A repeated receipt replays the original result. Distinct contenders receive a clear denial. Do not yield between eligibility, use reservation, timer registration and state commit. Defer animations, remote sends and saves until after state commit.
4. On acceptance acknowledge server time, absolute end, own use state and private effect version. Send only permitted views via the appropriate existing per-recipient route. Keep hidden actor IDs and source coordinates out of public attributes, shared device folders and broad broadcasts. Use synchronized server timestamps such as Workspace:GetServerTimeNow() for display. Never advance server state from a client clock.
5. On stale or missing revision request a rate-limited current snapshot. Return only remaining effects for that observer. Ignore late revisions and events that ended. Use a new scope on respawn. Only server-confirmed, still-eligible participants resume effects. No reset exploit for shared use.

## Ordering

Use one serial queue for accepted inputs and due effects. Process events in authoritative time order. Before a new event, resolve earlier due fuses. If a server step crosses the deadline, drain valid due times strictly before it, then evaluate deadline before any cast or detonation at the deadline. Sample server positions consistently at the authoritative simulation step. For a late step use the closest stored valid pose at or before the due time, never a later teleport. Maintain a short bounded history for the handful of actors only if needed by current stepping. For exact same timestamp, prior committed result dominates. Then deadline, then existing scheduled fuses by creation serial, then incoming commands by receipt serial. Terminal outcome suppresses all further actions. Never evaluate victory from halfway through a blast.

Exit with controlled clock tests for reversed receipts, two simultaneous bomb intents, stale actor IDs, old countdowns after server stalls, two encounters in parallel and one immutable result.
