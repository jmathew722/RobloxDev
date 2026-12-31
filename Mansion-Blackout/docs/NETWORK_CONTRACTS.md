# Network contracts

All remotes are in `ReplicatedStorage.Remotes`. Names: `src/shared/NetNames.luau`; payload types: `src/shared/Types.luau`. Calls with the wrong number of arguments, or too many per second, are dropped.

| Client to server | Arguments | Accepted when |
|---|---|---|
| RequestSnapshot | none | always (marks the client ready) |
| RequestMapReady | roundId | this round; lets the sender (only) move before the 8 s limit |
| RequestAttack | roundId, "Fire" \| "Dash" \| "RoomSweep", aim | active Beast, hunt running, matching weapon, cooldown over |
| RequestScan | roundId | active Beast, cooldown over |
| RequestAbility | roundId, "Wallbreaker" \| "DownwardSmash" | active Beast with it equipped, hunt running, cooldown over |
| RequestLoadout | slot, item id | not in a running round, item owned according to the server |
| RequestTrigger | roundId, press number, held, aim | active Beast with the Flamethrower, hunt running |
| RequestBuy | item id | not in a running round, profile loaded, enough trophies, not owned |
| RequestUpgrade | stat, level the player sees | the same, and the level is still true and below 5 |
| RequestAdmin | "Submit" \| "Cancel", question id, code | a question the server put to this character, still open, still nearby; 3 tries per 30 s |
| RequestPass | "Ice" \| "Electric" \| "GreatSamurai", "Buy" \| "Refresh" | the pass or product is set up; opens Roblox's own prompt or checks ownership again. Nothing is given for it: only for a receipt from Roblox |
| RequestBots | 1 (Bot) \| 2 (ProBot) \| -1 | between rounds, at most 5 in total |
| RequestRole | "Auto" \| "Beast" \| "Hider" | between rounds, with bots; the first person to ask for the Beast holds the place |
| RequestRoleAction | roundId, role revision, sequence, "Scream" \| "Punch" \| "Aim" \| "Cancel" \| "Launch" \| "Arm" \| "Alert" \| "Protect" \| "Plant" \| "Flash" \| "Burst" \| "Fly" \| "Slash" \| "Caltrops" \| "Black" (`{aim}`), data | active, that role and Taunt Role, hunt running, cooldown over, sequence rising |
| RequestChallenge | "Wild" | in the lobby, not already running or done |
| RequestDuel | "Start", "Punch", "Retry" or "Return"; duel id; extra (ignored) | not in a round; one duel at a time |
| RequestTrade | "Roster" \| "Open" \| "Invite" \| "Answer" \| "Offer" \| "Lock" \| "Unlock" \| "Confirm" \| "Cancel"; person or table id; table revision; change | in the lobby; every action is checked against the server's own table and saves |
| RequestAdminRun | "Look" \| "Start" \| "Restart" \| "End" \| "Round"; "King" \| "Wild" or a round's result; "Qualifying" \| "Practice" | a developer, looked up again each time |
| RequestSpectate | roundId, -1 \| 0 \| 1 \| 2 | not actively playing, hide or hunt phase |

| Server to client | Sent to | Carries |
|---|---|---|
| RoundSnapshot | each player | phase, deadline, own role, status, weapon, map, Beast's key, counts, mode, loadout, outline range, broken groups, results |
| ProfileSnapshot | owner | load state, lifetime wins, trophies, stats, owned, loadout, saving, both passes' status and price |
| AttackFeedback | Beast | result, number tagged, next cooldown times |
| CombatCue | living Hiders, spectators, or the room being swept | shot line, dash, sweep warning, where a Downward Smash lands (also to the Beast) |
| ScanStart / ScanRemove | Beast and spectators of the Beast | Hider keys, floor, expiry |
| ScanWarning | living Hiders | |
| ProximityState | each Hider about itself; Beast yes/no | tier |
| SpectatorState | the spectator | target, role, name |
| AbilityState | Beast | active until, next use, pieces broken |
| FreezeState | the frozen Hider | frozen until, immune until |
| DestructionDelta | everyone | ids of the pieces just broken |
| RoundReward | each winner | what was really saved: wins, trophies, and a rare skin if one was won |
| FlameState | Beast | state, its end times and which press it answers |
| AdminState | the player at the barrier | question id and expiry, or the answer |
| ShopFeedback, DevStatus | the player | purchase result; `/dev` result |
| RoleState | owner | role, revision, cooldowns, punches used, flight ("NORMAL" or "SLOW", for an Angel; `Fly` sends the one wanted, never a toggle), syringe state, shield and arming end times; a Samurai's armour, what is used and how many of three the black blade has |
| RoleCue | people who see the normal world; the Beast only for what it may hear or feel | what to show and play |
| FieldState | who may know of a device: living Hiders at once; the Beast's side a bomb only for its last 3 s, a Flashbang at once | place, floor, warning and due times, planter of a bomb |
| HazardState | everybody in the round or watching, the Beast too | a caltrop: number, place, end, "Placed" \| "Sprung" \| "Gone"; never whose |
| ZoneState | the one Hider in the Dead Zone, nobody else | their own strength left, whether they are inside, when the running second began |
| EntryCue | the Beast with the Boost circle | a number, the place somebody came in and until when; never who |
| TradeState | the two at a table, or who is asked | the table as the server sees it |
| AdminRunState | the developer running it | the run and its log line |
| CatchCue | the Beast, Hiders, spectators and the one caught; not the Mini | the skin, the place and the way they faced, once, after they are out |
| GemCue | who may see the catch | the gemstone and the place; the Beast only that it was one |
| SenseState | whoever a Flashbang caught, nobody else | black or white, and until when |
| DuelState | the duellist | countdown, robot health, result |
| Notice | the player | one line of text |
| EliminationNotice | the player | Eliminated or Forfeited |

The typed code is compared on the server and then forgotten: it is never stored or logged. A charging, burning or dashing Beast is marked with character attributes so every client can animate it; they carry nothing about Hiders.

`/dev` is a chat command handled on the server, not a remote.
