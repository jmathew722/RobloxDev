# V5 progress

Newest first. Every entry says what changed, what was tested, what was not, and what is next.

## Version 19

- bluberry_oreo may use `/dev`. Published and checked on the live game.

## Published

- Live version 18, checked on the live game. See `V5_RELEASE_REPORT.md`.
- Open: the scream upload, and a try on a real phone.

## Hold to shoot, last fixes, records

- Changed: on touch screens the Gun has no button; holding the right half of the screen fires and dragging aims (`HoldFireController`). The Flamethrower works the same way and its ring only shows the charge. The Scythe keeps DASH. Role card explains it. Softer Angel feathers.
- Tested: see `V5_TEST_RESULTS.md`; no failures after the last change.
- Not tested: two real thumbs, a real phone, a real gamepad.
- Next: publish and check live.

## Studio tests complete

- Changed: tests only (two waits were shorter than the lobby they waited for; one check read the state before it arrived). Editor settings for the Luau companion plugin.
- Tested in Studio, no failures: `crew` mini 22, `beside` 15, `wishes` 7 (twice), flame 19, bots 2 (6) and 3 (8), Taunt shop 14, Angel 27, King's Challenge 19.
- The "who holds the seat" failure did not come back with Studio signed in. The only game change made for it is the username fallback; its earlier cause was not proven.
- Next: look at every screen.

## Several players, bots in trouble, ten rounds (paused here)

- Changed: the message naming who asked to be the Beast falls back to the username. New Studio test modes: `crew` (round = knockout, angels or mini), `beside`, `wishes`, `trouble`, `soak`.
- Tested in Studio, no failures: solo 54, V4 shop 15, dash 12, walk LargerMedium 6 and Medium 2, matches of 3, 4 and 5 people 96, full-length match 16, four-player knockout 27, two Angels 25, bots fleeing, blocked and frozen 10, ten-round leak check 10. Flame 18 of 19: the one failure was a bot standing in the Boost circle; the test is corrected but flame has not been run again.
- Open bug: when two people both ask to be the Beast, the second is not shown who holds the seat (`wishes`, 6 of 7). The username fallback did not fix it.
- Not finished: `crew` round = mini never got all its clients. `beside` 14 of 15: the duel was lost before the round began; the test now retries, not run again.
- Not started: phone, tablet and desktop screen checks, original sounds, the remaining V5 documents and the 126-case record, publishing. The live game is still version 16.
- Next: sign in to Studio (it signed itself out), fix the open bug, then the list above.

## Client, action buttons, Angel flight, Mini Beast body

- Changed: Taunt Roles and Challenges menus, round action buttons with cooldown rings, no lasting on-screen information during a round, Angel flight and private markers, syringe aiming, Mini Beast body, the duel, reworked Beast outfit, poses for R6 and R15, bots that keep moving. A body the server swaps on purpose no longer counts as a lost player.
- Tested: rules 88 of 88. In Studio: shop 14, Shout & Slap 24, Extractor 26, Angel 27, King's Challenge 19, four bots 10; no failures.
- Not tested yet: V4 modes, several clients, phone and tablet layouts, live game.
- Next: V4 regression, several clients, layouts.

## Server and rules

- Changed: roles, Beast health, Mini, Angel, King's Challenge, Call of the Wild, trophies and profile fields.
- Tested: rules 88 of 88.
