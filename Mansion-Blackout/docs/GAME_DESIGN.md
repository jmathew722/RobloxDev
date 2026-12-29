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

## Qualifying and practice

A round is qualifying with 3 to 5 people, no bots and no `/dev`. Anything else is practice, says so before it starts, at the role reveal and in the results, and saves nothing. The wheel counts the two kinds separately.

## Not included on purpose

Paid advantages, paid wheel spins, levels, revives and doors that open.
