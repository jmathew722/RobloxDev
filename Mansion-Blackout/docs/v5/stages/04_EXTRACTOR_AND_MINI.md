# 04 | Beast Cell Extractor and the Mini Beast

## Two-step action

Grant only Extractor-equipped living Hiders in Hunt one action. First press draws a stylized luminous game syringe and enters Aim. A second deliberate press launches. The initial press and its release cannot also fire. Holding the first press merely maintains aim. On gamepad require return below trigger threshold before the next press. Show a subtle trajectory preview, current aim bar, hit count out of three and contextual Cancel. Return to Stowed on cancel, elimination, freeze, focus loss or role change. A throw has a proposed 0.9s recovery and unlimited total uses. After recovery the next press aims again. No trophy cost per use.

| State | Transition | Server rule |
|---|---|---|
| Stowed | Ready intent → Aiming | Owner valid and seat free. Issue an aim session with generation and expiration |
| Aiming | Fire intent → Recovering | Verify this session exactly once. Derive origin from current trusted rig |
| Aiming | Cancel → Stowed | Close session and ignore a replay |
| Recovering | Delay ends → Stowed | Show action ready even after repeated misses |
| Any | Another actor claims Mini → Closed | Cancel all remaining aim sessions and flights, show brief “Mini Beast claimed” |
| Any | Own valid third impact → Mini Beast | Atomically commit conversion before async model change |

Use the same one-button interaction on phone, mouse and controller. Small aim meter reflects arc setup, remaining distance estimate or a stable strength indication. No extra release-to-launch requirement. An optional strength change is purely visual unless both client preview and server simulate the same curve.

## Gravity flight

Model a fictional, short game projectile that arcs downward and can be avoided. Use a fixed local config for the visual preview and trusted values for simulation. Starting proposal uses speed 54 studs/s, effective downward acceleration 64 studs/s², up to 0.85 seconds lifetime and 36 studs of horizontal displacement. Cap travel at the first limit. For each step evaluate position as origin + initialVelocity × t + 0.5 × acceleration × t². Horizontal fire drops roughly four studs by 0.35s. Place the muzzle at the current character and cap pitch to a playable camera range. The client submits only a finite aim direction and current aim session. No homing or player snapping.

Sample a short preview arc on the shooter client only. Clip it at the first ordinary blocker. On the server advance bounded ballistic substeps and sweep between positions to prevent tunneling. Expire exactly at horizontal range, lifetime or deadline. Clamp the terminal segment to the limit rather than testing beyond it. Reject a forged origin or nonsensical aim. Use the same trusted collision filters as the real world and the canonical main Beast body. Resolve the earliest solid world or Beast contact. A closed door, wall, floor or cover stops the projectile. Other Hiders, Angel wings, cosmetic trails, circle visuals and props marked visual-only are never scored. No direct HP damage, no burning or destruction and no credit for hitting Mini. One projectile has one terminal impact. Discard impacts after owner removal, change of generation or end of match.

Restrict the original trajectory and launch visuals to legitimate viewers. A fully drawn trail can expose a hidden shooter to the main Beast. In Beast view, show a short generic impact reaction with no shooter direction or identity unless authorized by a reveal. Do not expose the whole flight path on the monochrome overlay.

## Single-winner conversion

Store hits independently by original actor key. Never pool teammates' progress. Hits 1 and 2 update the shooter's action pip and briefly animate an extraction effect. On hit 3, inside the same non-yielding operation, verify the unique claim is empty, the target is the real main Beast, the owner is an eligible active Hider and the encounter still lives. Store the actor as miniClaimedBy, set removalCause to Conversion, side to Beast and role to Mini. Save initialRole as Hider. Do not add a scoreable Beast tag or mutate the main Beast's HP.

Use the first server-confirmed valid third contact. If two projectiles reach on the same simulation tick, sort by resolved contact time and then server-issued launch sequence. The same deterministic ordering must drive the tests. Consume the seat before starting appearance loading or emitting events. The runner-up remains a Hider, keeps permanent ownership and cannot replace the winner even if the winner leaves. Clear old injector, ability callbacks, shields, freeze, Hider collision tags, occupancy, target registry and Hider-side information. Send a brief team-change notice to the new Mini and a generic ally notice to the Beast.

If the last living Hider converts, settle the outcome immediately according to stage 01. If someone else forfeited earlier, keep the no-contest rule. Never spawn a duplicate NPC, drop another player from the roster or count a converted actor twice. If the scaled art fails to load, use a simple reserved small fallback Beast visual with identical permissions and record the asset fault.

## Mini Beast model and Alert

- Use an original smaller variant of the chosen Beast, about 0.70× visual scale with readable shoulder silhouette, two bright short trails and a distinct pulse ring. Scale animations and camera offset correctly. Keep traversable boundaries and step clearance. Ignore all decorative parts in contact queries.
- The Mini moves faster than the main Beast. Start at 1.15× the main Beast's current normal upgraded walk speed, following any sustained walk modifier where practical. Never copy a dash, teleport, freeze or staging lock. Keep speed comparisons against the live actor in tests. Mini cannot break walls, attack, cast Scan, use a Beast weapon, trigger a second Freeze Circle, use the prior Hider kit, block a doorway or be tagged by its Beast.
- Use normal navigable view to identify teammates and Hiders visible in the scene, plus a distinct radius of 18 studs as initial balance. Active Mini is a scout. There is no always-on global list of Hider positions. Render its circle on the floor with occlusion, distinguish visually from the main Beast's. Check the same floor and vertical tolerance as V4. Hiders can see the scouting danger ring when normally visible.
- One primary action **Alert**. On click, rebuild the eligible set from living Hiders of this encounter within the radius. Pick nearest by horizontal distance with stable roster order for ties. Exclude main Beast, Angels, Mini, spectators, forfeits and separate duel actors. If none, briefly indicate “No Hider nearby” without consuming cooldown. A successful cast starts the exact 5s cooldown and a 3s moving reveal of that target for the true Beast and Mini. Alert cast at t=20 reveals through t<23 and is ready at t=25. Leaving the ring after acquisition does not cancel an existing reveal. Changing team, losing target eligibility or ending the match does.
- Never widen Alert with Skull, send a whole roster of positions to the main Beast or allow Alert to deal damage. A second valid target in the ring is unaffected. A protected Hider can be revealed but stays immune. A bot Beast may use only the resulting authorized location window. The Mini action displays the cooldown and any active tracking time without a separate panel.

## Settlement

The Mini wins if the main Beast wins, loses on a Hider timer win or knockout, and receives no ordinary rewards on abort/no contest. A present Mini winning a qualifying match receives the same wheel multiplier eligibility and one independent V4 reward candidate. King's Foot uses original role at lock. Call of the Wild uses the actual personal result. A departed Mini cannot win or collect bonuses. In Practice all such rewards are simulated only. Cleanup restores the human avatar and loadout next lobby.
