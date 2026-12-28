# Network contracts

All remotes are in `ReplicatedStorage.Remotes`. Names: `src/shared/NetNames.luau`; payload types: `src/shared/Types.luau`. Calls with the wrong number of arguments, or too many per second, are dropped.

| Client to server | Arguments | Accepted when |
|---|---|---|
| RequestSnapshot | none | always (marks the client ready) |
| RequestAttack | roundId, "Fire" \| "Melee" \| "RoomSweep", aim | active Hunter, hunt running, matching weapon, cooldown over |
| RequestScan | roundId | active Hunter, cooldown over |
| RequestWeapon | "Gun" \| "Scythe" | profile loaded, not in a running round, Scythe unlocked |
| RequestSpectate | roundId, -1 \| 0 \| 1 \| 2 | not actively playing, hide or hunt phase |

| Server to client | Sent to | Carries |
|---|---|---|
| RoundSnapshot | each player | phase, deadline, own role, status, weapon, map, Hunter's userId, counts |
| ProfileSnapshot | owner | load state, wins, weapon, unlocked, saving |
| AttackFeedback | Hunter | result, number tagged, next cooldown times |
| CombatCue | living Hiders, spectators, or the room being swept | shot line, slash, sweep warning |
| ScanStart / ScanRemove | Hunter and spectators of the Hunter | Hider userIds, floor, expiry |
| ScanWarning | living Hiders | |
| ProximityState | each Hider about itself; Hunter yes/no | tier |
| SpectatorState | the spectator | target, role, name |
| EliminationNotice | the player | Eliminated or Forfeited |
