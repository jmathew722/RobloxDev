# Game design

**Idea:** the Hunter is powerful but nearly blind. Hiders see normally but cannot fight back.

**Round:** wait for 3 players, 15 s intermission (up to 5 can join), 20 s hiding (Hunter sealed away), 180 s hunt, 8 s results, lobby. The roster and map are fixed when the intermission ends. All numbers are in `Config.luau`.

## Outcomes

| What happens | Result | Wins awarded |
|---|---|---|
| Every Hider tagged | Hunter wins | Hunter |
| Time runs out with Hiders left | Hiders survive | each surviving Hider |
| No Hider left but some died or left | No contest | none |
| Hunter dies or leaves; anyone is lost before the hunt; setup fails | Aborted | none |

A Hider who dies or leaves during the hunt is a forfeit, never a tag. A tag at or after the deadline does not count.

## Choices the spec left open

- The circle music and heartbeat play for Hiders; the Hunter gets a ping and "Someone is near".
- Players pass through each other, so bumping into an unseen Hider gives nothing away.
- Spectating the Hunter is a follow view from the Hunter's head along the body's facing (the Hunter's exact aim is not replicated).
- Names above heads are off for everyone; text chat bubbles are off in the Hunter's view.
- Sounds are licensed Creator Store audio, not original compositions.

## Not included on purpose

Shops, purchases, levels, extra abilities, revives and doors that open.
