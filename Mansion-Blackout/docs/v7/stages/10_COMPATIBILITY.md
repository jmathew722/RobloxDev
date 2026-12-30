# 10 • Resolve interactions without duplicate outcomes

## Cross-feature matrix

| Existing feature | Required interaction |
|---|---|
| Gun | Prior mobile right-side hold and drag, supported desktop and controller inputs, 3/s cadence remain. Selecting Flash Step clears the trigger and denies old shots |
| Fist | Contact kill applies only with actual Fist equipped. Flash Step contact alone does nothing. Dash is vulnerable along its trajectory |
| Scythe | Damage, dash and room attack remain weapon-only. Hider Dash never grants sweep, attack reach or Scythe animation |
| Flamethrower | Existing fuel, charge and wall damage remain in their weapon state. Map revision changes invalidate paths through changed geometry |
| Scan and timed reveals | Existing permitted outlines only, exact expiry. Improved geometry does not make a silhouette permanent. A hidden Dash remains hidden |
| B Circle and Freeze | Exclusive with Dead Zone. Preserve their own actual mechanics when selected. A real hard freeze blocks starting a Dash |
| Wallbreaker | Preserve explicit timed destruction of approved surfaces only. Wall phasing alone never removes a wall. Shell remains protected |
| Shout and Slap | Three contacts per ordinary Hider and ten-unit Beast pool unchanged. A Hider cannot equip Scream alongside Dash |
| Extractor | Mini conversion immediately cancels exposure. One seat only. Mini does not inherit the main Beast weapon, health field or damage rate |
| Angel | Hider can arm using the existing proximity rules. Nonlethal exposure never transforms. Lethal tick before the end of arming is Beast-caused and converts once. An active Angel receives no damage |
| Protect | Suppress exposure during immunity. Clear progress on entry to immunity and restart from zero time when it ends. Never restore lost units |
| Self-Destruct | Apply ordinary main Beast slow even through partitions. An early lethal tick on the planter cancels the plant with shared use spent. A prior scheduled burst resolves first at an exact tie |
| Flashbang | Full V6 masking covers enhanced world and ring for the existing effect. Movement, zone damage and legal inputs continue. Rebuild only current visibility |
| Skull | No change to circle radius, tick amount, Dash travel or clearance. Retain actual existing weapon effects |
| King's Foot, Wild, wheel and skins | Only normal final personal results drive payouts. No reward per tick, crossing, escape or purchase. Practice remains nonpaying |

## Outcome order

A shielded target cannot be eliminated by a zone tick. For an unshielded target, apply fixed loss, clamp and open the existing elimination path only on reaching zero. Use one typed source such as DeadZone with main Beast actor ID and event identity. A lethal zone can trigger Angel like a valid main Beast hit, not like collateral. Once a Hider becomes a support role they never count as a living Hider. If the last living Hider converts, evaluate the V6 sweep rules now.

Use the authoritative chronological event ordering from stage 01. For multiple Hiders at zero together, mark all before deciding a winner. A previously committed V6 lethal sacrifice still gives Hiders the win. If a surviving prior blast removes the planter, invalidate its future exposure. Later delayed deaths cannot change an outcome, apply a second streak entry or trigger a duplicate reward. Retain V6 no-contest, forfeiture and deadline semantics.

## Bots, spectators and new rounds

- [ ] Preserve the selectable human Seeker in Practice with 2–4 bot Hiders. Test both normal and paired circles there. An NPC Hider uses the same HP logic and can react to the visible field using a reachable safe point and path recovery. Do not silently purchase a Taunt for a bot.
- [ ] If a configured practice bot may equip Dash, use the same planner and real cooldown. No teleport shortcut. With a Flash Step bot use explicitly phaseable navigation links only. It still cannot know hidden Hider coordinates, even while damaging one. Drop target tracking under V6 blackout and stop live aim steering to an unseen player.
- [ ] On spectate switch rebuild allowed view, clear previous personal health and bindings, preserve ability invisibility for active players. Test a mid-round join and return to lobby. Keep original avatar, no leftover status and no passive attack.
- [ ] King duel never gets an enhanced Beast or extra Hider Taunt. No damage crosses into another Standard or Practice match. Run tests with overlapping world coordinates but distinct encounters.
- [ ] Remove per-generation connections and constraints, timers, collision exceptions, input owners, health replication, ring pools and lamp changes on every exit. Trigger a staged interrupted map reload and confirm clean re-entry.
