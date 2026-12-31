# V13 authoritative architecture and persistence contract

Adapt to current datastore schema, session locking, inventory and economy. Example semantic state, not prescribed actual structure:
```text
Persistent player profile:
  existing trophies, ownership and loadouts (unchanged stable IDs)
  ownedSeekerAbilities includes DownwardSmash ID
  legendaryRoles / item instances: GreatSamurai ownership, provenance/payment class
  quests.blackSword: progress 0..5, unlocked bool, per-account
  processedReceipts keyed purchase ID, durable/idempotent
  trade journal/transaction IDs + recoverable locks
Round actor state (not persistent):
  roundId, actorId, role, canonical Seeker ability slot / Hider role
  Samurai: armorAvailable, chargeAvailable, caltropsAvailable,
           blackSlashUsed, activation IDs; derived blackReady
  active status modifier tokens, trap IDs and map generation
```
Initialize only on legal round grant; no refill on respawn, re-equip, UI recreation, role swap exploit. Round state cleanup scoped by round/actor. Preserve old data, migrate additively with version and default safe values, never reset trophies/ownership. Test load older profiles, replay and partial saves; use existing robust session ownership.

## Economy
- Server authoritative trophy spend under existing atomic profile transaction: check balance and existing ownership, deduct exactly cost once, grant once, journal transaction ID and return authoritative result. No client price or duplicate deduction. Downward Smash 15 and Great Samurai 150 proposed. No negative/NaN balance. If already owned reject/return current state.
- Robux Great Samurai 1000: use platform-appropriate official purchase mechanism selected after audit. For a tradable entitlement, do not assume a nontransferable permanent Game Pass can represent transferable items. A developer product with durable receipt grant may fit existing architecture if policy allows; verify official Roblox docs/current rules. Do not set real product price/create product unless authorized. Use configured real product ID and verified price. Never grant via PromptProductPurchaseFinished or client claims. Server ProcessReceipt must be idempotent; persist receipt and grant atomically with existing data transaction, return granted only after durable success, retry not processed when unavailable. Repeated purchase behavior: avoid buying when owning; if genuine receipt arrives while owned, never silently lose paid value; use documented compatible duplicate item/receipt handling or leave release BLOCKED until fair defined handling. No live currency tests.
- Quest progress is account-bound (recommended), not item ownership. Trade role ownership transfers entitlement only; black access requires own quest and ownership. Losing role removes equip eligibility; no transfer mid-round (trade lobby only); completed progress retained even after transferring, no reward cloning/trading. Record provenance for policy and item uniqueness.
- Trading atomicity across two profiles may need existing trusted journal with persistent prepare/commit/recovery. Roblox datastore multi-key writes not intrinsically atomic; do not pretend sequential updates are atomic. Use existing safe transactional service or durable transaction state, ordered locks/session fencing, idempotent per-side mutations, recovery on crash/rejoin, no double ownership/duplication. Don't ship paid trade if no proven durable recovery/policy.
- Respect Roblox policy flags/restrictions, including trading paid items for all relevant users, item acquisition provenance and applicable rules. Query official services/docs; fail closed if uncertain/unavailable. Don't circumvent policy by converting paid item to another class. Existing skins/gems also obey applicable policy.
- No ordinary Taunt Role or Seeker ability becomes tradable, no outside cash/Robux peer-to-peer or speculative investment framing.
