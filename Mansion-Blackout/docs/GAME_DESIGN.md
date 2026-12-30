# Game design

**Idea:** the Beast is powerful but nearly blind. Hiders see normally, and a Taunt Role lets each do one risky thing back.

**Round:** wait for 3 (players plus bots, at most 5), 15 s intermission (more can join), 10 s head start (Beast sealed away), 180 s hunt, 8 s results, lobby. The roster and map are fixed when the intermission ends. All numbers are in `Config.luau`.

## Outcomes

| What happens | Result | Wins awarded |
|---|---|---|
| Every Hider tagged | Beast wins | Beast |
| Time runs out with Hiders left | Hiders survive | each surviving Hider, and Angels |
| Ten punches land on the Beast, or a Self-Destruct (worth five) finishes it | Hiders survive, at once | the same |
| The last Hider is tagged or becomes the Mini Beast | Beast wins | Beast and Mini Beast |
| No Hider left but some died or left | No contest | none |
| Beast dies or leaves; anyone is lost before the hunt; setup fails | Aborted | none |

A Hider who dies or leaves during the hunt is a forfeit, never a tag. A tag at or after the deadline does not count.

## Choices the spec left open

- The circle music and heartbeat play for Hiders; the Beast gets a ping and "Someone is near".
- Players pass through each other, so bumping into an unseen Hider gives nothing away.
- Spectating the Beast is a follow view from the Beast's head along the body's facing (the Beast's exact aim is not replicated).
- Names above heads are off for everyone; text chat bubbles are off in the Beast's view.
- Sounds are licensed Creator Store audio, not original compositions.

- In a round with bots anyone may ask to be the Beast; the first to ask gets it and the others are told who. Without bots it is always random.
- A knockout needs two Hiders with Shout & Slap: five punches each, ten to win. (Up to V9 it took four: three each.)
- An Angel flies at 23 times walking speed, as the brief says, with a slow key for steering: one tap turns it on, the next turns it off. Body and camera stay inside the rooms of the mansion.
- A freeze needs a new entry: standing inside after thawing does nothing, and there are 6 seconds of immunity.
- The Beast is told nothing about who froze or where.
- With the Boost circle the Beast sees for 3 seconds which way somebody came in. The arrow points at that place, never at the person.
- A bot Beast knows only the same place and needs 0.3 to 0.8 seconds before it shoots.
- Circles do not reach through floors, and the Fist does not reach through walls.

## Weapons

| Weapon | How it tags | What holds it back |
|---|---|---|
| Light Blaster | a shot, up to 90 studs | one shot a second at 120 studs a second, stopped by the first wall, a miss tells Hiders where the Beast is |
| Scythe | a dash of about 11 studs through people | every 2 s; stops at walls and edges; the room sweep needs 40 s and warns the room |
| Fist | touching | no reach at all |
| Flamethrower | 0.35 s inside the flame, 12 studs | 3 s to charge, 3 s of flame, 5 s to recharge even after a short burst; at most 6 pieces burnt per tank |
| Flash Step | not at all by itself; pair it with the Dead Zone | no attack; the lobby says so |

The Dead Zone needs 7 full seconds near a Hider, 4 with Flash Step. Leaving throws away the running second, but nothing heals.

## Trophies and rare drops

Every win pays one trophy as well (times the wheel). Trophies buy Beast stats (5 each, 75 for everything), the Flamethrower (35) and the Fire (10) and Dark Lord (30) skins, each with its gemstone. Stats are small on purpose: at 5/5 the Beast walks 12.5% faster, sees outlines 25 studs farther and has slightly more forgiving hits. Hiders stay invisible at every level.

Each winner of a qualifying round also gets one free draw: 1% Ice, 0.5% Electric. A new skin replaces that round's trophies, never the wins. Someone who already owns it gets the trophies. The odds are on the shop cards, nobody can buy a draw, and losers are not shown one.

## Challenges

King's Foot pays one trophy for each finished full round started as a Hider and stayed in, win or lose; the wheel never multiplies it and a rare skin never replaces it. Skull widens hit areas sideways by 10%, not their reach. The duel ignores both.

## Skins, gemstones and trading

A gemstone decides what is seen when the Beast catches somebody; a skin decides how the Beast looks. Neither changes anything else. Each skin brings its gemstone the first time. Every copy has an id for ever, so a trade moves it and can never double it.

Two people in the lobby can trade skins and gemstones, except the two plain ones. Both see the same table, any change clears both locks, and a yes counts only after both have locked and three seconds have passed. Trophies, weapons, roles and passes cannot be traded.

## Qualifying and practice

A round is qualifying with 3 to 5 people, no bots and no developer preview. Anything else is practice, says so before it starts, at the role reveal and in the results, and saves nothing. The wheel counts the two kinds separately.

## Not included on purpose

Paid advantages, paid wheel spins, levels, revives and doors that open.
