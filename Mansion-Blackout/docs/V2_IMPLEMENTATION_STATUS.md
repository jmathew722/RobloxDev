# V2 implementation status

PASS means a test ran and passed (see `V2_TEST_RESULTS.md`). Physical devices and human judgement are listed separately.

## Milestones

| Milestone | State |
|---|---|
| V2-0 audit and mapping | done |
| V2-1 core match | done |
| V2-2 three maps | done |
| V2-3 vision, scan, circle | done |
| V2-4 combat | done |
| V2-5 wins, saving, loadout | done; the live DataStore is not yet exercised |
| V2-6 spectating, UI, dark mode | done |
| V2-7 audio | done; not judged by ear |
| V2-8 QA and handoff | done except the manual list below |

## Requirements

| ID | Requirement | Status | Evidence or gap |
|---|---|---|---|
| R01 | 180 s hunt | PASS | real-length match: 179.9 s |
| R02 | 3 to 5 players, three locked maps | PASS | 3, 4, 5-client rounds; map validator; pathfinder |
| R03 | Hunter never sees Hiders, outline style kept | PASS | no Hider figure drawn in the open or close up |
| R04 | 20 s scan with moving outlines | PASS | reveal, privacy, expiry, cooldown. Movement follows the avatar by construction; not separately asserted |
| R05 | Circle, alerts, music | PASS | near, close, clear, floor above, both sides |
| R06 | Accessible rapid fire | PASS | hold action repeats and stops. Real mouse, gamepad and touch presses NOT RUN |
| R07 | Forgiving hitbox, no wall hits | PASS | near miss tags, wide miss and wall do not |
| R08 | Free Scythe at 3 wins | PASS | locked, unlocked, slash, sweep, hall refusal, cooldown |
| R09 | Wins saved | BLOCKED (live) | rules and in-memory saving PASS; DataStore writes happen only on live servers |
| R10 | Spectating | PASS | Hunter and Hider views, switch, leave, refused to active players |
| R11 | Cleaner Hider dark mode | PASS | looked at in Studio; taste is yours |
| R12 | New music and cues | PASS with a caveat | licensed, not original; loads verified, not listened to |
| R13 | V1 features kept, clean repeat rounds, editable build | PASS | several rounds in one server |

## Release

Published 28 December 2026 as **Mansion Blackout** (place version 7). The phone and tablet HUD fix was published 29 December 2026 (place version 10). Name and description are live. The new icon and thumbnail are on the game page. The old thumbnail was deleted.

## Manual checks still needed

- [x] Remove the old thumbnail
- [ ] A real round with friends on the live game
- [ ] After that round: rejoin and confirm your wins are still there (live DataStore)
- [ ] Phone: touch buttons, layout, frame rate (layout and button presses checked in Studio's device emulator on iPhone 7, iPhone 17 Pro and iPad; real phone and frame rate NOT RUN)
- [ ] Gamepad buttons
- [ ] Listen to the music and cues
- [ ] With voice chat on, check whether a speaking Hider's voice indicator shows in the Hunter's view. If it does, turn voice chat off
- [ ] A slow connection
