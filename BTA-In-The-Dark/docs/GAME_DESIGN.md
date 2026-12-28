# Game design

**Idea:** the Seeker is powerful but nearly blind. Hiders see normally but cannot fight back.

**Round:** wait for 3 players, 15 s intermission (up to 5 can join before it ends), 20 s hiding (Seeker sealed in a separate vestibule), 300 s hunt, 8 s results, back to the lobby.

**Numbers** are the spec's defaults and live in `Config.luau`. One was changed at the owner's request: a round takes 3 to 5 players instead of exactly 5.

## Rules worth knowing

- The Seeker is picked uniformly at random. The same player can be picked twice in a row.
- A shot at or after the deadline does not count.
- Dying or leaving during the hunt is a forfeit, counted separately from tags.
- If the Seeker leaves or dies, or anyone leaves during the hiding phase, the round is aborted.
- Tagged players go to the lobby. They see the timer and the Hider count, never positions.
- Late joiners wait in the lobby.

## Choices the spec left open

- Names above heads are off for everyone, and chat bubbles are off for the Seeker. Both would give Hiders away.
- The Seeker's outlines are full white for the nearer half of the 65-stud range, then fade.
- Display options in the lobby: thicker outlines, no pulsing effects, larger text, sound off. They last for the session.
- Sounds are licensed Creator Store audio, listed in [AUDIO.md](AUDIO.md). Hiders can hear roughly where a shot came from.

## Not included on purpose

Shops, purchases, levels, extra abilities, revives and doors that open.
