# 02 | Permanent Taunt Roles shop and loadout

## User experience

Add a top-level lobby category **Taunt Roles** next to the existing Beast loadout and challenges. Lead with available trophies. Show three cards, each with its exact price, a one-sentence tradeoff, permanent ownership status, and Buy or Equip action. Offer None so players may keep a plain Hider loadout. One equipped choice, saved between sessions. Let a future Beast still choose a Hider preference while waiting. The game locks the relevant choice at assignment.

| Catalog key | Label | Cost | Player-facing summary |
|---|---|---:|---|
| ShoutSlap | Shout & Slap | 5 | Double your speed for 5s. The Beast sees you for 3s. Land up to three punches. |
| Angel | Angel | 10 | Arm near the Beast. If caught within 15s, return as a flying protector. |
| Extractor | Beast Cell Extractor | 40 | Land three syringe hits first to switch sides and reveal Hiders for the Beast. |

Show clear warnings that Mini Beast changes teams and only one seat exists. For Punch, explain that a team needs ten total hits. For Angel, distinguish the arm window from shield duration. Selecting the card opens a preview without spending. Require explicit Buy showing the exact cost. After purchase offer Equip without purchasing twice. Pressing an equipped card keeps it selected until an explicit unequip or replacement. Avoid simultaneous mobile tap and controller activation.

## Profile changes

Inspect the actual durable V4 record, versioning, session ownership and update adapter. Add fields to the current namespace. On fresh profile or migration initialize missing data only. Example shape for the domain layer follows.

```lua
local additions = {
    ownedTaunts = {},
    equippedTaunt = "None",
    challenges = {
        king = {completed = false},
        wild = {state = "Idle", streak = 0, lastAppliedRoundId = nil}
    },
    v5Receipts = {}
}
```

Derive King's Foot and Skull from the completion flags unless existing entitlement infrastructure already provides one canonical source. Add a durable once-only migration marker in the same transaction. Preserve lifetimeWins, actual remaining trophies, old win receipts, paid and earned skin information, all Hunter stats, weapon ownership, loadout and settings. Never reconstruct trophies by copying lifetime wins. Do not silently downgrade data from a later version. Protect against stale V4 writers dropping V5 keys during rollout. Use the prior safe error policy on unavailable profiles.

### Atomic purchases

1. Resolve the real player and ready profile. Check lobby phase, no current locked selection mutation, item enum and bounded request token. Temporary admin previews have their own local selection copy.
2. Use the existing serialized profile writer. In a pure atomic update check the operation receipt and existing ownership first. If already owned, confirm without charge. Insufficient funds returns unchanged. A valid operation subtracts exactly the trusted price and sets permanent ownership together.
3. On a timeout replay the same operation ID. Concurrent buys from two views or servers cannot both spend for one item. Purchasing all three from 55 leaves zero. Buying one role alongside a V4 stat upgrade must never consume more trophies than exist.
4. Confirm the committed balance, ownership and revision to that user. Show a pending state during uncertain outcomes. Update selected preference using the same serialized writer and revalidate at roster lock. A late save may affect the next round only. Fallback to None if selection is unverified.
5. Dev/Max Everything previews should include all new roles in Practice only. Keep the genuine paid/earned profile unchanged. The duel uses a fixed Punch loadout without requiring the shop purchase. All cards remain available for another later round even after a loss or conversion.

## Required tests

Exercise below, equal and above each price, duplicate clicks, stale UI, spend after credit, cross-server update retries, rejoin and V4 migration replay. Test role equipped as human Hider, human Beast, NPC Practice, Angel/Mini conversion and next round. An ineligible client calling an action directly must fail even if it renders its own fake button. Use the actual existing shop theme, controller focus, close/back button and handheld safe areas.
