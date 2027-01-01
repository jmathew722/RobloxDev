# V10 release notes

**Live as part of V13** (version 22, 1 January 2027 07:07 UTC).

## New

- **Fists:** the Beast sees two smaller fists again, punching left and right.
- **Scream:** the sprint lasts 4 seconds (was 5). Its speed, how long you are seen, and the cooldown are the same.
- **Punch:** five each round (was 3), and they find a Beast within reach by themselves. Reach, damage and recovery are the same. Not through walls.
- **Angel:** layered feather wings that beat, bank, glide and close. Slow is one tap on, one tap off. An Angel and its camera can no longer leave the house.
- **House:** wood, plaster, stone, cloth and leaves on the walls, floors and furniture of all three houses. Solid parts, routes and lighting are the same.

## Worth knowing

**Two Hiders with Shout & Slap can now knock out the Beast.** It has 10 health; three punches each used to take four Hiders, five each take two. If Beasts lose too often, raise `BeastHealth` or lower `PunchesEach` in `src/shared/Config.luau`.

## Not tested

A real phone, a gamepad and a live server. Three tests for several people are to be repeated ([V10_TEST_RESULTS.md](V10_TEST_RESULTS.md)). See the list at the end of [v10/ACCEPTANCE.md](v10/ACCEPTANCE.md).

## To publish

Open `place/Mansion-Blackout.rbxl` in Studio, then File > Publish to Roblox As, choose Mansion Blackout and overwrite it. Then restart the servers from the Creator Dashboard so that everybody gets it. No product, price or setting has to change.
