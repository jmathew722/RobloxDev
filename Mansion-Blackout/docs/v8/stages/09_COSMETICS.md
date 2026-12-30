# 09 • Independent skin and gemstone inventory

## One catalog and permanent defaults

| Skin | Companion gem | Effect ID | Acquisition |
|---|---|---|---|
| Regular | Regular / None | None | Both permanently available, bound to account, never transferable |
| Fire | Fire | Fire | Existing Fire grant path |
| Ice | Freeze | Freeze | Existing Ice drop or approved purchase |
| Electric | Plasma Matter | PlasmaMatter | Existing Electric drop or approved purchase |
| Dark Lord | Red Crystal | RedCrystal | Suggested first bundle at 30 trophies, configurable |

Canonicalize legacy IDs at a versioned migration boundary. Keep display labels separate from IDs. Never infer the equipped gem from the skin at kill time. Every combination of five looks and five gem choices must work, including any look plus None and Regular plus a colored effect.

## Data and migration

Extend the actual profile owner. Conceptual fields include schemaVersion, inventory copies keyed by unique ID, skinSlot, gemSlot, grant history, consumed acquisition IDs, trade reservations, pending operations and revision. An item records copy ID, category, catalog key, current owner, acquisition origin, restriction flags, mint receipt and location in the transfer lifecycle. Preserve stable item identities through trades. Use server-generated IDs once per operation outside retryable datastore transforms. Keep permanent account rights, historical grants and current inventory separate.

1. Build synthetic fixtures for new accounts, legacy single flags, all four old skins, first-time drop, receipt retry, mixed paid and earned origins, unknown old fields, absent selections and partially migrated records. Never write a failed load as a blank account.
2. Ensure default skin and empty gem are always available outside tradeable stacks. Preserve previous equipped skin. If no legacy effect choice exists choose its matching gem once if valid or default None. Do not overwrite any valid new choice on subsequent loads.
3. For each distinct qualifying skin already owned before V8, grant a skin copy and matching gemstone once using a stable migration key per account and canonical pair. If already represented, add only missing entries. Converge paid and earned legacy flags for one existing skin into one pair unless real separate copies are proven. Preserve the most restrictive known origin if provenance is uncertain. Test rejoin and interrupted saves.
4. New direct first grants from the existing shop, legitimate drops or a verified platform receipt award the pair in one serialized mutation. Do not take a second price for the gemstone. Handle the Dark Lord first purchase with one 30-trophy debit and both copies atomically. Check prior receipt, account lock, funds, category and purchase history before committing. Retain the existing Ice and Electric probabilities and existing policy on duplicates.
5. Keep grant history even after a trade. Trade receipt of a skin gives only the listed skin. A gifted or traded gem never unlocks a skin. Re-checking a permanent pass cannot duplicate a previously moved collectible. Platform passes themselves never transfer. If old perpetual access requires an equipped entitlement, preserve that account-bound right separately and mark the nontransferable license clearly. Never mint free market copies on each login. Disable transfers of items whose safe policy or provenance remains unresolved.
6. Use the existing session-locked writer. No external calls, effect emission or fresh random draws inside a retryable update. Reject stale save overwrites. Add migration verification, bounded completed receipt compaction with durable replay protection and older-server compatibility before enabling trade.

## Equip and presentation

Add two independent tabs or columns named Beast Skins and Gemstones. Each compact square tile shows a supplied original icon, item name, selection check, count where relevant and a distinct bound or reserved mark. Never hide a trade restriction behind color. Provide focus and readable mobile labels. Equipped preview combines the selected Beast and a separate effect demonstration. Equip Fire, then Plasma Matter, then switch skin to Ice. Plasma Matter remains equipped. Setting gem to None immediately clears only the preview effect. Apply authoritative wardrobe for the next locked round. No mid-Hunt swaps.

Trade the equipped last copy and the affected slot falls back to Regular or None before next use. If another copy remains, preserve a valid selection by deterministic copy order. Do not let a stale equip callback reclaim a moved item. Preview in private UI only. No profile mutation until user confirms a real choice. Keep only one preview rig active and clean up on panel close.
