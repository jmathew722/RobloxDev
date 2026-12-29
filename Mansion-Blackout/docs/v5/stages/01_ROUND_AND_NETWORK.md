# 01 | Round state, authorization and victory

## Actor and encounter identities

Keep the real V4 ActorService, or equivalent. Use a stable per-human key and separate per-NPC key. Distinguish matchId, mapInstanceId, characterGeneration, roleRevision, actionSequence and castId. A human's current Player is resolved from the authenticated sender. NPCs use the same internal validation functions without pretending to own a Player. Never key progression by rig instance, display name or transient bot key.

A participant needs the following information. Adapt field names to existing code.

| Immutable at lock | Mutable within encounter |
|---|---|
| actorKey, userId if human, initialRole, Hider loadout, Beast loadout, stat levels, earned perk flags, mode, roster order | role, side, active status, character generation, role revision, removal cause, eligibility, successful punches, injector hits, armed deadline, shield deadline, action ready times |

Store encounter-wide HP as integer tenths, initially 10. The main Beast may display 100 health and lose 10 per valid punch. Use this integer counter as gameplay truth. Separate it from engine health to avoid a knockout triggering an ordinary disconnect/death abort. One service commits both HP change and the outcome before optional visual death. Mini Beast has no Beast HP pool. Store miniClaimedBy once, even if the actor later quits. A map supports multiple concurrent isolated duels only if every timing, effect and targeting service takes the encounter context.

### Transitions

| From | Trigger | To | Living Hider delta |
|---|---|---|---:|
| Hider | Eligible third injector impact wins seat | Mini Beast, Beast side | −1 |
| Hider | Permitted lethal Beast tag inside Angel window | Angel, Hider side | −1 |
| Hider | Other confirmed lethal Beast tag | Eliminated spectator | −1 |
| Hider | Protected against tag | Same active Hider | 0 |
| Hider | Leaves/resets | Forfeit | −1 |
| Mini Beast or Angel | Leaves | Inactive, retain original conversion/tag cause | 0 |
| Beast | 10th confirmed punch | Defeated, Hider win | 0 |

An Angel or Mini Beast cannot re-enter the ordinary Hider path or become a spectator while still an active support actor. On conversion cancel old weapon inputs, cloak any outgoing Hider model for restricted viewers, remove freeze and circle occupancy, stop projectiles, clear old reveals and effects, increment roleRevision and mount new permissions. Keep roster ID, contribution and cause history. Re-evaluate last-Hider outcome in the same commit before starting optional cosmetics. Async failures to load the new appearance cannot reopen the claim.

## Ordered operations

Centralize all gameplay mutations in the existing round owner. Queue client and bot intents with server arrival order. Validate shape and sender cheaply before expensive geometry. Use server receipt/resolution time for contacts. A missile launched before the deadline must also impact before it. The old client timestamp has no authority. Use a single ordered command stream per encounter and a server serial to break equal times. Run deadline evaluation first when now ≥ deadline. A confirmed terminal action freezes the ledger. Later events cannot change the winner. Under ordinary simultaneous contact and protection, earlier server commit wins. No retroactive shield.

Process a multi-target Beast attack as a batch. Check each distinct target's generation, current role, side, shield and eligibility. Apply all valid changes, then evaluate termination once. A protected target consumes no removal, never fires Angel conversion, and remains for future hits. Do not invoke an independent death callback to decide winner after tag. No yields during roster mutation, claim, winner selection, reward-plan creation or count increment. Run persistence, pathfinding, asset loading and cosmetic transitions after commit.

### Resolution order

1. Return prior frozen result if already final. Reject stale encounter or character. Independent setup invalidation or main Beast loss without a valid knockout aborts under existing rules.
2. If time is up, resolve existing state. Living Hiders at expiry win. If all removed earlier, use recorded removal causes.
3. Before expiry apply one valid action or atomic batch. Beast HP zero means Hider knockout victory. Otherwise count living Hiders only.
4. Zero living Hiders with all original Hider slots accounted for by confirmed tags or the single conversion means Beast victory. A Hider forfeit preventing the sweep gives NoContest. Keep cause when an already converted actor leaves. No counting conversion as a tag statistic.
5. Standard personal winners are the main Beast and present Mini on Beast victory, or living Hiders and active Angels on Hider victory. Mini loses on either Hider victory. Ordinary eliminated Hiders receive no personal win. Hider start bonuses and streak updates are handled separately in stage 08.
6. Record the terminal reason, immutable winner set, original roles, personal results, V4 multiplier, rare candidates and exact bonus amounts once. Close all actions. Results then cleanup return everyone to normal lobby avatars and menus. King uses its separate terminal rules.

## Network additions

Reuse existing names where possible. Each volatile request includes encounter ID, expected role revision and bounded unique sequence. Emit warnings to the appropriate recipient only. Never accept a replacement sender, position, target list, count, price, hit, final HP, permission flag or perk grant.

| Intent | Arguments beyond envelope | Authority and response |
|---|---|---|
| PurchaseTaunt | catalog key, operation ID | Ready owner, lobby, price and durable update. Owner-only inventory snapshot |
| EquipTaunt | owned key or None | Check persisted ownership and lobby phase. Confirm selected role |
| Scream, Punch, Alert, ArmAngel | action enum | Validate exact current role, use count, geometry, cooldown and time |
| InjectorReady, CancelAim | action enum | Open/close one generation-bound aim session |
| InjectorFire | aim session ID, finite normalized direction | Verify held state and recent aim, derive muzzle, speed, gravity, obstruction and flight |
| Protect | optional selected ally key within approved set | Server resolves target and checks distance and eligibility again. Default nearest ally |
| SetPracticeRole | Auto, Beast or Hider | Only upcoming bot round. Re-evaluate at lock |
| StartKing, ReturnFromKing | request ID | Validate own lobby or own duel. Never accept a place/arena supplied by client |
| ActivateWild | request ID | Persist opt-in before lock. No activation after outcome is known |

Server snapshots include permissions and only the viewer's necessary data. Separate reveal streams, energy/charges, challenge state and inventory from public phase messages. Each client applies the latest revision and drops stale packets. For a snapshot requested mid-effect, send only remaining time. Never renew or resend completed effects. Avoid unbounded history, remote listeners per respawn or per-frame position broadcasts. Enforce per-action rate budgets above legitimate input cadence, including prompt/cancel paths.

## Cleanup

Use one cleanup owner per encounter plus actor-scoped cleanup. On role transition invalidate previous action generation before rig replacement. On finalization cancel all projectiles, grants, timers, movement writers, audio and protection loops. Destroy only the current map's transient parts. Preserve pending profile receipts outside round cleanup. Ignore late engine callbacks involving an earlier rig. Record exactly-once tests for race and rejoin scenarios in qa/ACCEPTANCE.md.
