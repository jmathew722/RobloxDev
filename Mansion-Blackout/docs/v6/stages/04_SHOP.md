# 04 • Permanent Hider Taunt purchases

## Catalog and save migration

- [ ] Extend existing Taunt Roles with stable IDs SelfDestruct and Flashbang, displayed as Self-Destruct and Flashbang, costing 15 and 10 spendable trophies respectively. Use existing currency, never subtract lifetime wins. No Robux products. Preserve the three previous IDs and equipment. Owning both new roles costs 25. Owning all five at unchanged V5 prices costs 80.
- [ ] Add absent ownership entries as false. Treat malformed or unavailable data as a load failure with a recoverable message. Do not overwrite a returning profile with an empty default on a failed read. Keep old fields and unknown future entries. Migrate additive fields idempotently using the current project profile lock and persistence model.
- [ ] Purchase goes through the one existing economy writer. Accept role ID and operation ID only. Check real sender, loaded profile, lobby shop permission, catalog membership, existing receipt and ownership first. Derive price server-side. Commit deduplication receipt, balance and ownership together. Never yield or send effects within an atomic retry transform. Do not open a separate datastore against a session-locked record.
- [ ] A successful replay returns original ownership and latest valid balance without a second debit. Simultaneous purchases at 15 trophies cannot produce negative balance. On uncertain response reconcile against the committed receipt before enabling a retry. Buying a role while another player plants does not affect the current round.
- [ ] Persist one selected Hider role or None. Preserve challenge passives outside this slot. Server validates actual owner when equipping and again at roster lock. No swapping during play. Show equipped state and next-round availability. Do not grant either ability to Beast, Mini, Angel, spectator or duel participant. No forced changes to Practice persistence rules or preview privileges.

## Player wording

| UI surface | Suggested copy |
|---|---|
| Self-Destruct card | “Stand still for 5s and explode. You die. Deal half the Beast’s max health and eliminate nearby teammates. One use shared by all Hiders.” |
| Self-Destruct detail | “The Beast slows inside the ring and sees you for the last 3s. A tag before detonation stops the blast.” |
| Flashbang card | “Place a flash that bursts in 2s. The Beast sees black for 3.5s. Others inside, including you, see white for 3s. Everyone can keep moving.” |
| Shared lock used | “Self-Destruct already used this round.” |
| Protection conflict | “Wait for protection to end.” |
| Insufficient funds | Display actual trophies owned and amount still required. Leave existing loadout unchanged. |

Drive numbers from configuration, translate through existing localization and fit small screens. Confirm the purchase in lobby. For the live bomb button make danger clear in its label and icon, use one deliberate activation, debounce locally while awaiting receipt and never auto-activate from equip. No extra modal blocking movement during Hunt. Show unavailable state to other equipped users as soon as server accepts a plant. Exercise rejoin across an ordinary match and a failed save.
