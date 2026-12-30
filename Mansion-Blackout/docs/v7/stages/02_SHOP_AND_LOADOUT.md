# 02 • Economy, ownership and readable loadouts

## Extend the catalog

- [ ] Adopt stable internal IDs consistent with existing conventions. Map FlashStep to weapon and DeadZone to circle. Dash belongs to Hider Taunt Roles. Never alias the Scythe primary, a V6 flash effect, a physical Tool name or King's Foot. Use the existing trophy symbol and balance. No new Robux purchase.
- [ ] Add nonnegative integer prices from one configuration. Flash Step alone is 10. Dead Zone alone is 20. Both cost 30. Dash defaults to free. Free ownership must work in brand-new and returning profiles without subtracting anything, issuing a shop receipt repeatedly or overriding an existing equipped Taunt.
- [ ] Read existing profile, migration chain, shop catalog, entitlement checks, session lock and receipt behavior. Add missing fields idempotently. Preserve old selections that remain valid. Do not default a failed profile load to a blank account. Maintain unknown fields and old format compatibility during mixed-version rollout. Apply selection and entitlement validation server-side after migration.
- [ ] Use the existing transaction pathway. Check sender, mode, loaded state, affordable current balance, prior receipt, prior ownership and catalog. Atomically store ownership, updated spendable trophies and operation receipt. Never reduce lifetime wins. On uncertain response reconcile the authoritative record. Do not mutate other services or trigger animations inside a retryable save transform.
- [ ] A replay returns the prior result with current balance. Simultaneous purchases with 20 trophies cannot produce both items. Reject invalid negative prices, client overrides, obsolete role IDs and mid-Hunt swaps. Keep preview and practice temporary rights outside persistent ownership.

## Equip and confirmation

Display separate rows for Weapon, Circle and the game's existing regular Beast ability selection. Show one Hider role slot with None. Selecting Dash replaces the currently equipped Hider role, without deleting its ownership. Selecting another Taunt removes Dash. Allow multiple owned Beast categories to be combined. Show current selection, which item would be replaced and which passives remain. Do not interpret “all” as running every weapon handler together.

At lobby lock, serialize server-confirmed stable IDs into the encounter. Derive a pairing flag only by comparing both effective IDs for the same main Beast. Buying an item is not equipping it. Reconnect restores locked match selections where eligible. The shop cannot change a live interval.

## Suggested card text

| Card | Primary description | Conditional detail |
|---|---|---|
| Flash Step | “Move 50% faster, walk through interior walls and see the mansion more clearly. No attack.” | “Pair with Dead Zone for a four-second takedown.” |
| Dead Zone | “Drain nearby Hiders every second. Seven seconds from full health.” | “Flash Step equipped • Four seconds from full health.” |
| Dash | “Burst forward through one wall or object. Eight-second cooldown.” | “Equipping Dash replaces your current Hider ability.” |

Use localized config-derived times. Distinguish 7 seconds from full health from remaining time for a wounded Hider. While inspecting a paired preview show a concise 7s → 4s comparison. A passive build without any legal elimination source shows “This loadout has no damaging attack. Equip Dead Zone or switch weapons.” Provide direct navigation to owned choices. Never charge from preview, auto-unlock Dead Zone or force a second purchase. Preserve an intentional non-damaging choice. Warn again only when a relevant selection changes.

Exit with screenshots of affordable, insufficient, owned, paired, unpaired and single-Hider-slot states. Prove rejoin, concurrent purchase, duplicate receipt, failed load, old selection and preview isolation.
