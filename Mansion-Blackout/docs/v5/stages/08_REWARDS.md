# 08 | Integrate outcomes with V4 saves

## One settlement per participant

Extend the existing reward service to process all original human participants, including losers. The previous winners-only approach misses the King's Foot payment and Wild loss. Capture one stable receipt per round and user. Keep original winning roles, final roles, status, qualifying mode, outcome reason, personal result, bonus eligibility, challenge attempt ID, wheel value, rare candidate and completion time. If the match is a duel use a separate receipt kind and ID. Bots never write human data.

1. Freeze the encounter result once. Resolve winning side and personal eligibility under stage 01. A Mini counts as a team member, not a second role credit. An Angel cannot also earn an ordinary survival payout.
2. For a valid qualifying completion advance V4's server round counter once. Every third such match uses the shared 1/2/3/4/5 multiplier with probabilities 60/25/9/5/1 percent. Other qualifying matches use 1. Earlier aborted rounds cannot consume the next wheel. Practice keeps its own preview cadence.
3. For each eligible human winner draw one immutable V4 rare candidate. On an integer from 1 to 200, values 1–2 nominate Ice, 3 Electric, the rest trophies. Losers receive no draw. Use no paid spins, no rerolls and no extra draws with a multiplier. Keep pending draws stable across reconnect and retry.
4. Use the existing verified pass entitlement snapshot plus durable earned skin flags. A new candidate grants the corresponding earned skin and replaces the winner's ordinary trophy amount. Already owned returns normal trophies. The lifetime win amount always remains the shared multiplier for a personal winner. Preserve V4 ownership refresh policy. Do not request an external pass lookup inside the data transform.
5. Add exactly one independent trophy if the frozen King's Foot eligibility holds. Determine Wild progress from personal win/loss, including loss when this bonus is positive. No challenge progress in ordinary bot Practice or dev previews.
6. Commit all related changes in one serialized atomic update against the latest valid record. First check the durable operation receipt. A replay returns the recorded result before any ownership or streak changes. Write the updated trophy balance, lifetime wins, earned skin, challenge state, King bonus and exact applied result together. Do not rerun the draw or invoke other services in the transform. Preserve unrelated stat, shop and old receipt fields.
7. Emit a private committed profile revision and results breakdown to each connected player. Use “Saving” until confirmed. Retry uncertain commits with the same receipt. Respect write budgets, generation checks and existing safe receipt retention horizon. Document the actual crash recovery guarantee. If the current library uses session locks, follow its actual update path rather than writing independently to the same key.

## Worked result ledger

Assume the King perk is present unless the row says otherwise. “Wild” assumes the attempt is active and the match has a personal decision.

| Start / end | Personal result | Wheel | New skin | Lifetime | Trophies | Wild |
|---|---|---:|---|---:|---:|---|
| Hider / living | Win | 1 | — | +1 | +2 | +1 |
| Hider / living | Win | 5 | Ice | +5 | +1 | +1 |
| Hider / eliminated, stays | Loss | 3 | — | 0 | +1 | Reset |
| Hider / Mini | Beast win | 2 | — | +2 | +3 | +1 |
| Hider / Mini | Hiders win | 4 | — | 0 | +1 | Reset |
| Hider / Angel | Hiders win | 3 | Electric | +3 | +1 | +1 |
| Hider / Angel | Beast win | 1 | — | 0 | +1 | Reset |
| Beast / Beast | Win | 4 | — | +4 | +4 | +1 |
| Hider without perk | Win | 5 | Electric | +5 | 0 | +1 |
| Duel / Hider | Defeats robot | — | — | 0 | 0 | Unchanged |
| Practice or abort | Any | — | — | 0 | 0 | Unchanged |

Treat a voluntary quit by the actor as the explicit failure rule in stage 07. Do not pay King's Foot to that quitter. A challenge completion obtained on this settlement applies next lock. A late loading skin or animation cannot alter rewards. Ensure an uncertain payout followed by a shop purchase serializes correctly and no prior credits are minted twice.

## Migration and operational checks

Use copied fixtures for V3-through-V4 migrations, a V4 player with spent trophies and all premium cosmetics, V5 unwon/active/completed variants, recovery after mid-transaction disconnect and an unknown newer schema. Test a server that still runs an earlier place version. It must preserve new fields or be retired through the project's normal rollout before enabling new writes. A rollback cannot erase V5 unlocks. Never test by resetting the creator's actual profile.
