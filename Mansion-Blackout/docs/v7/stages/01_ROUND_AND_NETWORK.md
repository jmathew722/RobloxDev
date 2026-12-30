# 01 • One round authority and actor lifecycle

## Extend current records

| Owner | Required fields or equivalent | Reset |
|---|---|---|
| Persistent player | Canonical V7 ownership, selected weapon, selected circle, selected Hider role, purchase receipts | Durable |
| Active actor | Encounter ID, roster key, character generation, role revision, locked selections, permitted actions, accepted position and floor | Generation or encounter per existing policy |
| Main Beast | Effective weapon, movement sources, vision profile, circle center and active configuration | Role change or end |
| Living Hider | Logical maximum health and remaining units, exposure start, next due time, prior eligibility, Dash readiness, active movement token | Exposure on exit. HP on new life or round only |
| Client | Viewer role, current camera generation, revision, active grants, UI bindings and action acknowledgement | Rebind on state change |

Use the existing stable participant key for players and NPCs. Actor remains one participant through Mini or Angel conversion. Round ID must distinguish independent encounters and repeated plays on the same map. No conflation of user ID, character instance and life generation. Do not persist temporary movement or damage state. Store one scalar or exact integer HP representation for V7. Do not build parallel authoritative health pools.

## Message contract

Use the project's current transport. The following are semantic intents, not a requirement to create new remotes.

| Intent | Accept from sender | Derive and validate on server | Result |
|---|---|---|---|
| Buy or equip | Known catalog ID and bounded operation ID | Profile lock, price, lobby permission, balance, category and ownership | Current authoritative state and receipt |
| Dash | Current round token, generation, serial and optional finite planar facing hint if required by existing controller | Actual actor, current heading, origin, geometry, permissions and cooldown | Accepted ID, travel times, authoritative path or rejection and readiness |
| Update view | Client acknowledges revision or requests bounded resync | Current role, mask, source-specific grants, own HP and legal rings | Private current snapshot only |
| Dead Zone or Flash Step | No client damage, activation toggle, speed or wall permissions | Locked roster, eligible phase, server poses, time and tags | Automatic movement or server damage decisions |

Reject malformed or stale actions without starting a query or spending use. Bound request frequency per actor and limit prior action receipts to a current context window. Replaying a valid serial returns its prior result. Serialize state mutation through the existing round owner. Validate before expensive queries and recheck the generation when applying a completed async result. Never yield in a purchase or combat commit.

## Time and order

Use an authoritative monotonic simulation clock and synchronized display times. Step through due events in chronological order. At an equal time first honor a terminal result or Hunt deadline, then apply previously scheduled V6 device resolutions in creation order, then scheduled Dead Zone batches, then newly received intents by server serial. A movement or shield transition committed before a due instant affects its eligibility. Sample the authoritative pose, floor, shield interval and role at that instant before applying damage. A shield includes its start and excludes its end. At a tie with expiry, immunity has just ended, so start fresh exposure and wait a full second. Do not backdate new network commands. A hit due strictly before timeout is processed before timeout even if a frame crosses both. Latch outcome once.

## Transitions

On death, conversion, removal, phase end or cancellation invalidate delayed movement, destroy visual handles by owner, remove current exposure, close input requests and restore only properties owned by V7. Existing shields, masks and effects keep their own cleanup logic. Rebuild lawful current state after generation change. Never reset a cooldown or partial health by re-equipping, streaming or menu toggling. Guard exits against old callbacks replacing a newer character's collision state.
