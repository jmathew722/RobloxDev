# V6 release report

**Not published.** The owner will publish V6, V7 and V8 together. The live game is still V5, version 19.

| | |
|---|---|
| Baseline | V5, commit `705db5e` |
| Repository | branch `V6` of github.com/jmathew722/RobloxDev |
| Target, when published | universe 10796476059, place 99136580835216 |
| Checks | [V6_TEST_RESULTS.md](V6_TEST_RESULTS.md) |

## What is new

- **Phones:** hold the right side of the screen to fire the Gun and drag to aim. A short touch only looks around. No fire button. Walking speed is the same while firing.
- **Self-Destruct**, 15 trophies: plant yourself for 5 s. The Beast is slowed by a fifth inside 18 studs and sees you for the last 3 s. The blast takes half its full health and eliminates everyone unprotected in range. One per round for the whole team.
- **Flashbang**, 10 trophies: goes off after 2 s, 26 studs. The Beast sees nothing for 3.5 s, everyone else white for 3 s. Options has a grey version for sensitive eyes. One per Hider.

## Choices the brief left open

- The Mini Beast is not slowed by the bomb. The Scythe's dash is a fifth shorter in the ring.
- A device cannot lie on breakable furniture or be placed in the air. One placed too late to go off is allowed, with a note.
- A Flashbang still goes off if its thrower leaves. Spectators are never blinded.
- A planter whose blast finishes the Beast wins with the Hiders, although eliminated.
- The Flamethrower keeps the right-side hold and the Scythe its DASH button.

## V4 folder

Every file matches the checksums taken before the work, Git data included. The V5 folder too. The owner moved both working copies into `RobloxCreations/` during the work.

## Going back

Saves stay at schema 5, so version 19 can read them. While it runs, it drops the two new Taunt Roles from a save but keeps the purchase receipts; V6 gives the roles back from those receipts. Checked by rules and by reading the V5 code, not on the live game.
