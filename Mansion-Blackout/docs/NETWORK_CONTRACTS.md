# Network contracts

All remotes are in `ReplicatedStorage.Remotes`. Names: `src/shared/NetNames.luau`; payload types: `src/shared/Types.luau`. Calls with the wrong number of arguments, or too many per second, are dropped.

| Client to server | Arguments | Accepted when |
|---|---|---|
| RequestSnapshot | none | always (marks the client ready) |
| RequestAttack | roundId, "Fire" \| "Melee" \| "RoomSweep", aim | active Beast, hunt running, matching weapon, cooldown over |
| RequestScan | roundId | active Beast, cooldown over |
| RequestAbility | roundId, "Wallbreaker" | active Beast with it equipped, hunt running, cooldown over |
| RequestLoadout | slot, item id | not in a running round, item owned according to the server |
| RequestBuyFire | none | not in a running round, profile loaded, 10 credits, not owned |
| RequestIce | "Buy" \| "Refresh" | the pass is set up; opens Roblox's own prompt or checks ownership again |
| RequestBots | 1 \| -1 | between rounds, at most 5 in total |
| RequestRole | "Auto" \| "Beast" \| "Hider" | between rounds; only used by one person alone with bots |
| RequestSpectate | roundId, -1 \| 0 \| 1 \| 2 | not actively playing, hide or hunt phase |

| Server to client | Sent to | Carries |
|---|---|---|
| RoundSnapshot | each player | phase, deadline, own role, status, weapon, map, Beast's key, counts, mode, loadout, broken groups, results |
| ProfileSnapshot | owner | load state, lifetime wins, credits, owned, loadout, saving, Ice status and price |
| AttackFeedback | Beast | result, number tagged, next cooldown times |
| CombatCue | living Hiders, spectators, or the room being swept | shot line, slash, sweep warning |
| ScanStart / ScanRemove | Beast and spectators of the Beast | Hider keys, floor, expiry |
| ScanWarning | living Hiders | |
| ProximityState | each Hider about itself; Beast yes/no | tier |
| SpectatorState | the spectator | target, role, name |
| AbilityState | Beast | active until, next use, pieces broken |
| FreezeState | the frozen Hider | frozen until, immune until |
| DestructionDelta | everyone | ids of the pieces just broken |
| ShopFeedback, DevStatus | the player | purchase result; `/dev` result |
| EliminationNotice | the player | Eliminated or Forfeited |

`/dev` is a chat command handled on the server, not a remote.
