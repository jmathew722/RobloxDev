# 01 • Round clocks and server authority

## Phase changes

Maintain the current roster lock and one encounter ID per actual session. Set authoritative headStartAt only once after map, characters and required controls are ready. Compute huntAt = headStartAt + 10 and endsAt = huntAt + 180 in standard play. Replicate the three timestamps, current phase and revision to participants. Clients show remaining time by synchronized server time with ceiling while positive. Do not add a second wait after displaying ten. The normal Hunt stays action-only after the countdown. Preserve challenge-specific win conditions and timers when explicitly different.

| Time from start | Expected behavior |
|---|---|
| 0 | Hiders released to hide. Main Beast restrained by existing start gate. Clear all stale action tokens |
| 9.999 | No damage, targeting, active Scan, B Circle arrow, Dead Zone exposure, charge preloading or Beast AI pursuit |
| 10.000 | Single Hunt transition. Release gate, initialize circle occupancy and Scan. Require fresh attack input |
| 19.999 | If first Scan was at 10, second still rejected |
| 20.000 | Second accepted if otherwise eligible |
| 190.000 | Standard timeout wins over actions exactly on deadline. Release all active contexts |

Retain the original permissible Hider head-start behavior, including ordinary walking. Do not enable new early offense or trade. When Hunt starts with Hiders already inside a circle, initialize one entry per valid occupant using that instant's position. Bot timing follows the same clock. Late clients reconstruct remaining time. Cancellation during loading returns everyone to the existing safe state.

## Single ordered mutation path

Add a server sequence, actor generation, current role revision, movement and action ownership, deadlines for accepted shot and Scan, and versioned cosmetic selections to the actual current round record. Keep inventory, receipts and trade journal persistent. Never persist entry arrows, action bindings, movement interpolation, masks or temporary admin state.

Accept player intent rather than targets or results. Get real player from the server event callback. Validate data type, bounds, finite vectors, allowed action, serial, generation, encounter, phase, locked loadout, life, cooldown and mode. Reject cheap failures before queries. Deduplicate on bounded per-actor sequence scope. Bots call the same internal resolver. Never yield while committing a state transition. Defer content loading and durable writes to their correct owners. Give each observer only their own valid view and a resync path.

Process events in authoritative chronological order. At equal times preserve V7 precedence for timeout, earlier scheduled devices, existing damage ticks and valid new commands. Add projectile contacts as timed scheduled events with a stable server serial. A blocked impact wins a tie against a player hit. A hit after a latched outcome is ignored. Commit damage batches, conversion and result exactly once. Attribute a kill effect only after the outcome owner records a qualifying removal. On exit invalidate generation-bound callbacks, projectiles and grants. Clear admin reward privileges by construction.
