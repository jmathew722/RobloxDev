# 11 • Device testing, balance and release candidate

## Physical touch session

Use the latest independent build in a test environment. Prefer an actual phone for primary evidence and a second platform or tablet when available. Record OS, device class, approximate FPS, camera mode, selected input and game version. Mark simulator-only results explicitly. Clear overlays containing identifying details before sharing evidence.

| Session | Instructions | Expected proof |
|---|---|---|
| A • Movement | Five seconds straight with and without Gun fire on the same flat route, three pairs, no buff | Median displacement within 5%, no shooting-only slowdown or abrupt pause |
| B • Turning | Hold joystick, hold fire and drag through 90–180 degrees, reverse, release, repeat with swapped hand order | Continuous camera motion and correct shot direction. No stuck thumb or turn doubling |
| C • Interruption | Start hold, use jump, switch loadout between rounds, open menu, background app, rotate and return | No stale repeat or surprise shot. New hold works |
| D • Blind play | Start a held attack, have another user trigger Flashbang. Start a second hold during blackout | No world detail, continuous movement and valid shots, normalized view at current expiry |
| E • Bomb | Time exit, re-entry, final warning, prior tag, lethal damage and simultaneous ally loss | One accepted plant, correct speed, exact HP and single winner |
| F • Mixed roles | Practice against moving Hider bots, multiplayer, parallel duel and spectator during a masked round | Correct viewers, no leakage, baseline actions unaffected |

Compare input response and server timing under low and high frame rate, normal and emulated latency. Network delay affects displayed remaining time, never effect authority. Capture frame samples bracketing impact and expiry. Set error tolerance to one observed render frame after an on-time receipt. Do not lengthen a server duration to compensate for the slowest client.

## Balance review

Track actual escapes, owner interruptions, teammates eliminated, burst hits, mask overlap time, missed mobile gestures, accidental holds, average shot cadence and frames lost during VFX. Compare compact and large maps. First tune radius, warning readability, effect density and initial hold threshold. Retain requested pricing, durations, shared cap, damage and movement penalty. Document all changes to chosen defaults. Prevent pressure to solve mobile problems by enlarging hitboxes or reducing the Beast's speed.

Complete qa/ACCEPTANCE.md. For every failure use the smallest reproducible scenario, correct the implementation and rerun affected cases. Record missing hardware or credentials separately. Prepare a complete V6 candidate with all original rooms, lighting, collision groups, scripts, audio permissions, cosmetics and spawn points, plus the new code. In local-only mode stop before remote actions.
