# 06 • Self-Destruct implementation

## Acceptance and lock

1. Handle one activation from the permanently owned, equipped, living Hider in an active standard or Practice Hunt. Check the shared slot on this encounter, not across a server or per account. Validate current generation, phase, placement, no shield or hard freeze, no prior activation and ordinary role permissions. Reject before consuming if any required condition fails.
2. Compare and set bombSpent and active device together inside the round's serialized mutation. Capture immutable site and timestamps. Send accepted state to owner and clear all other Self-Destruct actions with a reason. Preserve existing spectators and other Taunt buttons. Duplicate delivery never advances times. A failed client animation cannot refund a committed cast.
3. Immobilize only the owner at the captured site. Use the established server root effect, disable translation, jumping, climbing, dash and knockback displacement. Preserve camera pan. Validate displacement against the locked root, correct drift and prevent carrying by moving geometry. Avoid global input disabling or freezing the whole character controller permanently. If a physics constraint is needed, own it per character and remove it by token. Never anchor an unrelated new character.
4. While active reject Protect on the planter and reject planting under Protect. Apply the main Beast's slow according to actual membership every update. Re-entering restores the single source immediately. Leaving, cancellation, death, end or detonation removes it even when another speed buff changed while inside. No blind check bypasses slow. Keep time monotonic.
5. On a valid Beast elimination before detonation cancel and clear the field, leave the shared slot spent and settle that elimination normally. Reset, forfeit, invalid character or aborted match also cancels without a late blast. If a freeze arrives after planting it does not pause the fuse. A tag that is rejected leaves the device alone.

## Detonation transaction

At the scheduled time first ensure this device still belongs to the live encounter and its caster generation is valid. Mark it resolving once. Copy immutable actor snapshots including current role, HP, shield end, position and area. Compute the entire hit batch before invoking any physical death. Do not use an auto-damaging Roblox Explosion or joint destruction. Ignore accessory overlap. Do not call a separate weapon function once per body part.

| Recipient | Mutation |
|---|---|
| Planter | One SelfSacrifice removal at detonation even when the main Beast escaped. No Angel conversion, false tag or duplicate death |
| Main Beast inside | Subtract 50% of maximum HP once, clamped at zero. Keep previous punch damage. Never scale to current HP |
| Main Beast outside | No damage. Clear this slow regardless |
| Other unprotected Hider inside | One BlastCollateral removal. Count it for alive totals. No Beast kill credit or Angel trigger |
| Protected Hider inside | No damage, no removal, no queued hit after immunity |
| Active Mini inside | Remove active support powers and visuals. Seat remains spent. Keep a single Beast-side result record |
| Angel, lobby, spectator, other match or outside | No blast damage |

Apply all logical mutations under the transaction guard. Resolve terminal state exactly once in stage 08. Defer physical elimination and cosmetic notifications until ownership has committed. Guard Humanoid.Died callbacks by recorded cause and generation. Clear device, timer, special outline, root and slow before leaving the resolver. Emit one cosmetic at the captured site to eligible clients, even if the round result is sent in the same update. No pending callback may repeat settlement.

## Presentation

Create an original short wind-up animation with torso bracing, tightening arm pose, rising non-strobing ring and final radial burst. Use a short outward particle wave, brief expanding shell, dust, fading fragments and a low impact cue from approved assets. Keep fragments purely decorative, bounded and pooled. A brief impact mark is enough. Avoid full-screen flashing, gore, physical knockback, terrain effects and cross-map camera shake. A blind player must not see the burst through the mask. An interrupted plant fizzles without the full blast.

## Proof

At t=0 one of four Hiders plants. At t=1 the main Beast enters, goes from 20 to 16 with B Circle and leaves at t=1.8, returning to 20. At t=2 confirm exact reveal and timer. At t=4.9 the Beast re-enters. At t=5 a Beast at 7/10 goes to 2/10. Nearby unprotected teammate dies and a shielded teammate remains. Verify result continues, no slow, no root leakage and no further plants. Repeat at 5/10 HP, with an early Gun tag and with a second simultaneous cast request.
