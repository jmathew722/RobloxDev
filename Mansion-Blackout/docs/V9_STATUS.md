# V9 status

Specification: [v9/](v9/). Built on V8 (`e760598`). Pushed on branch `V9`; **not published**. The owner publishes by hand.

| Stage | Work | State |
|---|---|---|
| 00 | Audit | Done |
| 01, 02 | Flamethrower: 2 s charge, 7 s of fire, let go to charge again, 20 studs, one bar | Done |
| 03 | Coloured fire for both sides; furniture burns away in 2.5 s | Done |
| 04 | Real weapon and hand in the Beast's view | Done |
| 05 | Longer, faster dashes; Room Sweep every 15 s | Done |
| 06 | Fairer ordinary bots | Done |
| 07 | ProBots | Done; the Flamethrower one is the weakest of the three |
| 08 | Integration and earlier modes | Done |
| 09 | Tests and release | Done as far as Studio allows; never on a real phone or a live server |

## What changed, in numbers

| | V8 | V9 |
|---|---|---|
| Flame charge / fire / recharge | 3 s / 3 s / 5 s | 2 s / 7 s / none: let go, then hold again |
| Flame reach | 12 studs | 20 studs |
| Flame burns | inner walls and furniture | listed furniture only, 2.5 s each, 12 a burst |
| Scythe dash | 11 studs in 0.3 s | 22 studs in 0.375 s (1.6 times as fast) |
| Hider Dash | 20 studs in 0.2 s | 36 studs in 0.24 s (1.5 times as fast) |
| Room Sweep | 40 s | 15 s |

## Decisions

- **The flame no longer burns walls.** The specification protects them. Wallbreaker still goes through inner walls.
- **What burns** is a list (`BurnRules.PREFABS`): anything not on it never does. Pillars, statues, fireplaces, boilers, kitchens and bathrooms are left out.
- **The Beast's fire is drawn with soft balls.** Its view is a flat picture that cannot show particles. Fire stops only at the building and never at a person: a gap in it would give a Hider away.
- **ProBot Beasts** get one of three sets for a round: Pressure (Flamethrower, Boost), Pursuit (Scythe, Freeze, with Room Sweep), Balanced (Gun, Boost, Wallbreaker). Room Sweep belongs to the Scythe, so it cannot go with the Flamethrower.
- **ProBot Hiders** get Dash, Shout and Slap, or a Flashbang. Extractor, Self-Destruct and Angel are left out: they change sides, hurt the team or need a pilot.
- Bots know only what a person in their place sees: scan outlines, entry arrows, "someone is near", and plain sight for a Hider.

## Open

1. A real iPhone: two thumbs, and the frame rate with fire on screen.
2. A live server after publishing.
3. The ProBot with the Flamethrower catches fewer people than the other two: in one-minute tests against three bots it caught none or one, the others usually one to three.

## Publishing

Open `place/Mansion-Blackout.rbxl` from **this** folder, then File, Publish to Roblox As, Mansion Blackout, the existing place (`99136580835216`, experience `10796476059`), Overwrite. Afterwards restart the old servers.
