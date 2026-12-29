# 03 | Shout & Slap, shared Beast HP and reveal permissions

## Active controls

Grant a living Hider with ShoutSlap exactly Scream and Punch during Hunt. If the role changes, remove both even during an animation. Use the existing native action input system and label the keys dynamically. Proposed desktop Q and E, with equivalent touch and controller buttons. Release control when a text field or platform menu has focus. Avoid showing unusable actions during Hide.

## Scream

The Hider makes a short original scream sound and a fast head-and-shoulders shout animation, then runs at twice their current normal Hider base speed for exactly five seconds. Use an approved original sound or record a project-owned cue. Keep ordinary movement responsive. Start timing on server acceptance. Playback delay never shifts gameplay windows. Show an active ring on the Scream button. An inner indicator can show the three-second exposed window and an outer ring the five-second sprint. Use a 20s cooldown from acceptance as the starting tuning value. No duration stacking or cancel refunds.

| Server elapsed | Speed at V4 base 16 | Main Beast sees |
|---|---:|---|
| Before acceptance | 16 | No Scream grant |
| [0,3) seconds | 32 | One moving location outline for this Hider |
| [3,5) seconds | 32 | Scream grant removed |
| [5,20) seconds | 16 | No Scream grant, ability recharging |
| At 20 seconds | 16 | Ready, waiting for new input |

Send a source-bound reveal to the main Beast. Show the current location through intervening geometry with floor context using a minimal silhouette or pin from the V4 outline renderer. Never reveal the rest of the team or extend the global scan. The movement effect is a named modifier. A pre-existing Freeze blocks activation. A later Freeze wins movement priority and the Scream clock continues. On thaw, apply any remaining sprint duration, then ordinary Hider base. Clear both effects if the Hider is tagged, forfeits or changes role. A Hider's personal cosmetic effects must not keep exposing their position when the grant expires.

### One reveal registry

Key each grant by match, viewer, target, source token, expiry and generation. Sources include V4 Scan, Scream, Mini Alert and Angel support. Render the union of unexpired authorized grants. Expiring one source removes only that source. Discard visual data once no grant survives or the target becomes invalid. Use server time and local expiry even when a stop event is lost. On spectator switching, revoke old grant access before mounting the new view. A Beast spectator mirrors only remaining Beast-authorized grants. A bot Beast receives the same limited current view. No exact Hider updates to unrelated clients. Keep a small last-known point for a bot only as its legitimate memory.

Example. Scream starts at time 10, global scan starts at 12 and ends at 15. At 13 the Scream ends while scan continues. At 15 both movement and remaining vision expire. Do not erase another player's active scan when this target is tagged. Test overlap with an Alert on the same target too.

## Punch and shared HP

Use a main Beast health pool of ten integer units. Display as ten pips in brief ability feedback, or show 100 points internally with 10 removed per confirmed hit. At 0 resolve Hider victory within the same server transaction. The Beast never regenerates this health during the round. A new round starts fresh. A Mini, Angel, other Hider or lobby participant cannot receive punch damage.

1. Validate active living Hider, current ShoutSlap or King's duel permission, active encounter, not frozen, before deadline. Check three-landed-hit cap in Standard and ordinary Practice. King skips the cap. Proposed recovery 0.65s start-to-start for both. A miss consumes recovery, never a landed punch.
2. Animate a concise original step and palm strike on the current rig. Use a server contact instant around 0.12s after start. Recheck Hider state, Beast state, same encounter, actor generations, range, facing, obstacle and deadline at contact. Keep real Hider movement and rig animation separate from the damage query.
3. Start with 5-stud effective reach and 90° total forward arc. Use a bounded short swept volume toward the main Beast's canonical body. Check actual body sample line of sight, reject behind, closed door, adjacent floor and blocked corner. Skull can widen the lateral margin only. Maintain enough clearance to land a punch just outside a Fist body contact. No aim through walls.
4. De-duplicate action ID. One accepted hit increments that Hider's landed count and removes exactly one Beast unit. Feedback on the Punch action shows remaining contacts, for example 2/3, and a transient ten-pip Beast HP indication. When out show zero and disable for that round. No persistent HUD panel.
5. During a simultaneous Fist contact, validate actual strike and contact in authoritative order. A finalized lethal event wins. Earlier protected contact fails normally. If the tenth punch is valid before a subsequent lethal Beast action, resolve HidersWin and suppress that later action. Deduplicate a second tenth-hit result even if several commands are queued.
6. Preserve the rule that a Beast independently disconnecting aborts a match. A gameplay knockout has a distinct terminal cause before any death animation runs. Cancel pending Gun, Dash, Flame, Sweep and AI actions. Award the existing eligible winners exactly once.

## Balance test

With N punch users, maximum damage is min(10,3N) health units. Three users can reach only nine. Maintain the exact requested numbers. Use an unobtrusive lobby explanation when short on punch capacity. In a five-actor team with four punch users, test a 3+3+3+1 win and a 3+3+3+0 timeout. Do not silently add a fourth punch or scale HP with map size. Ensure the King's Challenge never requires four Hiders. Its unlimited attempts still respect reach, recovery and ten-hit victory.
