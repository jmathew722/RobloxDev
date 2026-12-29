# Game design

**Idea:** the Beast is powerful but nearly blind. Hiders see normally but cannot fight back.

**Round:** wait for 3 (players plus bots, at most 5), 15 s intermission (more can join), 20 s hiding (Beast sealed away), 180 s hunt, 8 s results, lobby. The roster and map are fixed when the intermission ends. All numbers are in `Config.luau`.

## Outcomes

| What happens | Result | Wins awarded |
|---|---|---|
| Every Hider tagged | Beast wins | Beast |
| Time runs out with Hiders left | Hiders survive | each surviving Hider |
| No Hider left but some died or left | No contest | none |
| Beast dies or leaves; anyone is lost before the hunt; setup fails | Aborted | none |

A Hider who dies or leaves during the hunt is a forfeit, never a tag. A tag at or after the deadline does not count.

## Choices the spec left open

- The circle music and heartbeat play for Hiders; the Beast gets a ping and "Someone is near".
- Players pass through each other, so bumping into an unseen Hider gives nothing away.
- Spectating the Beast is a follow view from the Beast's head along the body's facing (the Beast's exact aim is not replicated).
- Names above heads are off for everyone; text chat bubbles are off in the Beast's view.
- Sounds are licensed Creator Store audio, not original compositions.

- Someone alone with bots can choose to be the Beast, a Hider, or random. With two or more people it is always random.
- A freeze needs a new entry: standing inside after thawing does nothing, and there are 6 seconds of immunity.
- The Beast is told nothing about who froze or where.
- Circles do not reach through floors, and the Fist does not reach through walls.

## Weapons

| Weapon | How it tags | What holds it back |
|---|---|---|
| Light Blaster | a shot, up to 90 studs | three shots a second, needs a clear line, a miss tells Hiders where the Beast is |
| Scythe | a dash of about 11 studs through people | every 2 s; stops at walls and edges; the room sweep needs 40 s and warns the room |
| Fist | touching | no reach at all |
| Flamethrower | 0.35 s inside the flame, 12 studs | 3 s to charge, 3 s of flame, 5 s to recharge even after a short burst; at most 6 pieces burnt per tank |

## Trophies and rare drops

Every win pays one trophy as well (times the wheel). Trophies buy Beast stats (5 each, 75 for everything), the Flamethrower (35) and the Fire skin (10). Stats are small on purpose: at 5/5 the Beast walks 12.5% faster, sees outlines 25 studs farther and has slightly more forgiving hits. Hiders stay invisible at every level.

Each winner of a qualifying round also gets one free draw: 1% Ice, 0.5% Electric. A new skin replaces that round's trophies, never the wins. Someone who already owns it gets the trophies. The odds are on the shop cards, nobody can buy a draw, and losers are not shown one.

## Qualifying and practice

A round is qualifying with 3 to 5 people, no bots and no developer preview. Anything else is practice, says so before it starts, at the role reveal and in the results, and saves nothing. The wheel counts the two kinds separately.

## Not included on purpose

Paid advantages, paid wheel spins, levels, revives and doors that open.
