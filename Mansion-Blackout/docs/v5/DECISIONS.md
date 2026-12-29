# V5 design decisions and invariants

## Fixed behavior and editable choices

The creator's explicit times, numbers, progression, effects and names in CLAUDE.md take priority. The following interpretations let implementation proceed without losing edge cases. Label configurable defaults in the real game's balance notes.

| Topic | V5 decision | Reason and practical consequence |
|---|---|---|
| Terminology | Hunter, Seeker and Beast mean the main Beast. Beast Cell Extractor is the role. Injector is its projectile action. | Preserve one main Beast. Mini Beast is a different support role. |
| Prices | Shout & Slap 5 spendable trophies, Extractor 40, Angel 10. | V4 renamed spendable wins to trophies. Lifetime wins never decrease. Owning all three costs 55. |
| Equipment | One selected Hider role or None. Passives always apply once earned. | Hiders can own all three. Lock selection before role assignment. No mid-round changes. |
| Punch budget | Three successful contacts per regular punch user. Misses consume a short recovery only. | At most six hits with two punch users, nine with three, twelve with four. A normal knockout requires four punch-equipped Hiders. No HP scaling. Smaller groups can win by surviving. |
| Personal outcome | Active Hiders and converted Angels on the winning Hider side receive a win. Ordinary eliminated Hiders keep V4's zero-win rule. | Angel remains active support, yet cannot keep a match alive. |
| Mini Beast | First third validated hit wins the seat for the round. The former Hider permanently switches side for that round. The seat remains consumed after departure. | No conversion farming. A final Hider conversion can end the match immediately for Beast. |
| Alert | One nearest active Hider in Mini's circle. Track their position for 3 seconds for Mini and the main Beast. | A single-target action gives a clear result. Never send everyone a location list. |
| Angel speed | Treat spoken “23 times” literally as 23× normal Hider speed. | With base 16 this is 368 studs/s. Add precision steering, camera damping and swept boundary checks. 2–3× is a possible alternate interpretation, keep one named setting. |
| Angel use | One 15s arming window per round, near the Beast. Active at start, expired at the exact end. | Protect may repeat every 35s after transformation. |
| Immunity | Protect prevents every valid lethal tag and gameplay elimination for five seconds. | It expires on time. A deliberate reset or departure is still a forfeit. No automatic revive or queued damage. |
| King | Solo human Hider versus one robot Beast. Separate arena within this experience, isolated logically and physically. | Teleport the avatar to this encounter. No external place dependency. Timer expiry without defeating the robot is a failed attempt. |
| King's Foot | One extra trophy for each completed qualifying match started as a Hider, including losses and later conversions. | No bonus on quit, reset, aborted game, Practice or duel. The separate trophy survives rare skin replacement and is never multiplied. |
| Wild | Requires manual activation. Three personal wins in consecutive completed qualifying rounds. On loss reset to zero and require reactivation. | Practice, duel, watching and aborted rounds do not advance the count. A committed participant quitting a qualifying hunt loses the attempt. |
| Skull | Widen the lateral hit region by a factor of 1.10 once after normal stat bonuses. | Applies to Gun, Scythe primary, Fist and Flamethrower, plus Injector as a projectile and regular Punch as a contact attack. No added reach, damage or fire rate. Room-wide and purely supportive areas keep their boundaries. Duel ignores passives under its punch-only rules. |
| HUD | Hide persistent gameplay panels, timer, counters, currency, dock and menus during the match. | Keep ability and weapon controls, reticle, active aim/charge controls, temporary action feedback and world cues. No optional persistent scoreboard or 0/5 bars during play. |

## Round invariants

The existing 3–5 actor limit holds for Standard and Practice. A King arena is a separate two-actor encounter. One real player plus two to four bots may play Practice. Preserve the actual Compact, Medium and LargerMedium maps chosen at lock. No bot replaces a current locked participant mid-Hunt. One Beast per match. Each converted Hider keeps the original participant ID and a single result. Count only living Hiders toward survival.

A Hider win occurs at the normal deadline with a living Hider or immediately when Beast HP reaches zero from confirmed punches. A Beast win occurs when no living Hiders remain and every original Hider's removal is explained by a legal Beast tag or the one Mini conversion. A Beast tag that creates an Angel counts as a tag. A lost Hider through forfeit prevents a clean sweep. If the Beast leaves or goes missing independently of a confirmed knockout, abort. If no living Hiders remain with a Hider forfeit, resolve no contest. Existing V4 tie rule applies. At or beyond the deadline evaluate the clock before new actions. A legitimate winning action before it locks the result.

The traditional V4 scan remains manual with its 20-second cooldown and short reveal. V5 adds source-specific Scream and Alert reveals and a private Angel view. Outside those grants the main Beast sees only the established black world with white environment outlines. Mini is an ally, never a scan target. Normal Hiders, their account accessories and their effects must stay concealed. Cosmetics never supply power. The main Beast can use its chosen V4 weapon and class. Mini and Angel cannot.

Keep all V4 prices, stats, data migration, earned skin receipts, Ice and Electric pass ownership, challenge-free Practice and developer previews. The isolated King's Challenge grants only its one-time permanent entitlement. Keep the V4 wheel distribution, lifetime wins and skin-replacement rules. Keep existing authorized original assets, voice cues and music. Use original project art, animation and sounds. Do not import another game's characters, scenes, audio or scripts.
