# Network contracts

All are RemoteEvents in `ReplicatedStorage.Remotes`. Calls with the wrong number of arguments, or over the rate limit, are dropped silently.

| Remote | Direction | Payload |
|---|---|---|
| RequestSnapshot | client to server | none. Also marks the client as ready to play |
| RequestFire | client to server | round id, unit aim vector |
| RequestScan | client to server | round id |
| RoundSnapshot | server to one client | phase, deadline, counts, and that player's own role and status |
| ShotFeedback | server to Seeker | round id, sequence, next shot time, Hit / Miss / Blocked, marker to clear |
| ShotEffect | server to active Hiders | start and end of the light beam |
| ScanResult | server to Seeker only | round id, sequence, times, up to four `{markerId, position, floorId}` |
| ScanWarning | server to active Hiders | round id only |
| EliminationNotice | server to the player concerned | round id, Eliminated or Forfeited |

**A shot counts only if** the sender is the active Seeker, the round id is current, the hunt is running and before its deadline, the aim is finite and of length 1 (within 5%), and the cooldown has passed. The server fires from the head it sees, and the first solid thing hit decides the result.

Times are `Workspace:GetServerTimeNow()` values. Clients count down to them; the server never trusts a client's clock.
