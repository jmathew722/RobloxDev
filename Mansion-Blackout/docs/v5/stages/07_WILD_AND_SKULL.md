# 07 | Call of the Wild and Skull

## Persistent challenge

The player explicitly clicks Activate in Challenges before their next qualifying roster lock. Show three check spaces, current state and reward description. No fee. On first accepted activation store Active, streak 0. Once active the next three qualifying matches decide the attempt. Repeated presses during Active cannot restart or erase a loss. Block activation from an already locked round or interim results. On success show the checkmark permanently. Provide a clear Restart action after failure. Rejoin preserves an active 1/3 or 2/3 without granting an extra win.

| Current | Event | Next |
|---|---|---|
| Idle / Failed | Activate accepted | Active · 0/3 |
| Active · 0 or 1 | Personal qualifying win | Active · 1 or 2 |
| Active · 2 | Personal qualifying win | Complete · 3/3, Skull permanent |
| Active | Personal qualifying loss or confirmed participant quit | Failed · 0/3 |
| Active | Lobby, watching another round, Practice, duel, server-aborted round or no contest | Unchanged |
| Complete | Any outcome or duplicate completion | Complete · 3/3 |

Count one personal victory per resolved match. A 5× wheel is exactly one streak victory. A rare unlock replacing trophies still counts as a victory. A Hider eliminated before teammates survive loses personally, even if King's Foot awards a trophy. An Angel shares the Hider result and Mini shares the Beast result. A main Beast defeated by punches loses. A qualifying player who deliberately quits or resets before resolution should not be able to protect a streak. Commit one failure for that actor with an encounter-specific departure event, even when the departure aborts the round for others. Do not treat server-wide shutdown, map load failure or unrelated participant abort as personal quits.

Persist the activation generation or attempt ID. Carry it in the locked profile view and result command so a late failure from a prior attempt cannot reset a fresh attempt. Serialize relevant updates in match order per profile. Avoid storing only lastAppliedRoundId as the sole replay guard. Use durable per-round receipts and existing session concurrency protection. Announce completion only after committed data, retain the same attempt ID on retry and never expose a client “set streak” or “grant Skull” action.

## Width only

Derive an immutable multiplier of 1.10 at lock for completed players, otherwise 1.00. Apply it once after the V4 Hitbox stat and relevant weapon-specific margins. Use the current configured lateral width measured perpendicular to actual travel or facing. Keep forward reach, vertical tolerance, speed, time, cadence, energy, damage, HP, maximum travel and wall destruction rules unchanged. If the existing code represents width as a half-width multiply that value once. A four-stud-wide query becomes 4.4 studs, which adds 0.2 on either side. A 10% wider circle has 21% more area. The chosen interpretation follows the explicit request for width. No second 10% radius adjustment.

| Action | Application | Boundary |
|---|---|---|
| Gun | Grow lateral assistance around trusted shot line | Keep aim against a real visible body sample. A nearby wall still wins |
| Scythe dash | Grow swept strip half-width | Actual traveled segment up to first blocker only. No extra lunge length |
| Fist | Widen canonical gameplay contact envelope laterally | Require a verified contact with the adjusted hull. No contact from animation, ring or blocked world |
| Flamethrower | Multiply cone half-width at each depth by 1.10 | For half-angle a use atan(1.10 × tan(a)). Burner exposure and authored destruction range stay fixed |
| Injector | Lateral projectile collision sweep against main Beast | Keep gravity and range. Obstacle ordering must use the actual projectile path |
| Punch | Widen lateral palm contact region | Preserve 5-stud proposed reach, recovery, damage and charges. Duel fixed kit excludes Skull |
| Room Sweep | Entire validated room already covered | No spill across room boundaries. No effect on Scan, Alert, Protect or Freeze radius |

Compute effective width from immutable base every time. Restore on rejoin, weapon switching and next-round configuration without compounding. Server hit evaluation and any preview use the same effective values. Equipment or skins cannot add another Skull instance. Validate geometry with near-edge fixture, a target just inside the wider region, a second just outside and a third behind a thin wall. Test all stat levels, maximum movement, current destroyed walls and no special bonus in King's Challenge.
