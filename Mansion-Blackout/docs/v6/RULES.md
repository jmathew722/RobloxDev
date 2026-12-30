# V6 gameplay contract and tuning decisions

## Non-negotiable behavior

| Area | Required behavior |
|---|---|
| Mobile Gun | Main Beast retains full movement and camera. Hold on available right-side play space to fire continuously while dragging to aim. Remove separate phone Gun shoot control. Preserve desktop and controller play. |
| Self-Destruct | Permanent 15 trophy Hider Taunt. One accepted use shared by every Hider in the round. A stationary user, medium danger circle, countdown, explosion and immediate owner elimination on detonation. Reveal owner and warning in final 3 s. Main Beast moves at 80% of otherwise allowed speed inside the active field and loses half of maximum health if caught at blast time. Other caught players die subject to existing protection. |
| Flashbang | Permanent 10 trophy Hider Taunt. Visible warning with medium-large circle immediately. Detonates after 2 s. Main Beast in range loses all world vision including white outlines for 3.5 s. Other caught players see white for 3 s. Everyone affected can still move, turn, attack and use legal abilities. |
| Both | Server-authorized cast, correct radius at detonation, round cleanup, one equipped role, no progression change outside declared purchases and ordinary match results. |

## Chosen defaults where the brief is open

Put these in one reviewed shared balance definition with a server-owned copy. Name durations in seconds, distances in studs. Present choices in the release report. Do not flatten unknown V5 profile fields.

| Setting | Initial value | Consequence |
|---|---|---|
| Bomb fuse | 5.0 s | Interpret dictated “52nd” as five seconds. One configurable value. Warning starts at fuse minus 3. No death before detonation unless another legal hit eliminates the user. |
| Bomb radius | 18 studs | Medium. Stationary at server placement. Includes exact edge. The field slows for the entire fuse, even during the first two concealed seconds. |
| Flash radius | 26 studs | Medium-large. A stationary pulse at the caster's accepted position. Caster can move and escape. |
| Flash limit | One successful cast per equipped Hider per round | No team lock for Flashbang. Can carry out separate casts by different players. |
| Geometry | Same playable floor, horizontal center distance, no interior cover check | Rings match actual effects. A wall on the same floor does not protect. Never hit another floor or encounter. Use the actual room/floor resolver. Ring clips at playable bounds. |
| Touch hold | 0.14 s after an eligible right-side contact begins | Short camera swipes can end before firing. Dragging does not disarm a held contact. Tune only after physical touch testing. |
| Half damage | Five of ten main Beast HP units | One punch is one unit. A Beast with 5 or fewer units can be defeated. Apply exactly half of max at other scales. |
| Blast versus Protect | Existing ally immunity wins | Reject planting while protected. Reject giving Protect to an armed planter. All other protected Hiders survive. Explosions do not count as a Beast tag for Angel. |
| Early planter loss | Cancel the field immediately on prior death, reset, leave or invalid generation | Shared use stays consumed. Gives the main Beast counterplay. No floating field, delayed damage or refund. Flash remains after the caster's ordinary elimination while their match continues. |
| Other players | Includes friendly Hiders, humans, bots and active Mini Beast | Eliminate vulnerable Mini on blast, leave its seat spent and retain Beast-side result eligibility. Mini and living Hiders get the white Flashbang. Ghost Angels have no physical elimination target, receive white vision if inside. Spectators and lobby players are excluded. |
| Friendly blast | Explicit warning before use, one shared cast, no kill credit or farming | Affects teammates including the owner. No walls, props, dropped inventory or terrain damaged. Record Self and Collateral separately from Beast eliminations. |
| Ties | A lethal blow to the main Beast wins for the Hider side even if no Hider survives the same blast | Living Hiders and active Angels qualify under V5. Also credit an otherwise eligible planter whose blast delivers the knockout. A nonlethal sacrifice counts as a loss for that planter. Other fallen Hiders keep V5 rules. |
| Empty Hider side | If the main Beast survives and all Hiders have been removed by legal match mechanics, Beast wins | Treat voluntary sacrifice and collateral as resolved removals. A forfeit still prevents a clean sweep. No fake weapon kills. |
| Overlap | Same viewer uses the latest end time, no duration summing | Keep the first mask stable during continuous exposure. After expiry restore the current authorized view. No rapid pulses. |

## Exact timelines

Assume server accepts at 100.000. Each interval includes its start and excludes its end. No new casts at or after the round deadline. A stage ending before a pending timer wins cancels it. Allow casts near timeout with a short local warning if they cannot finish.

| Time | Self-Destruct | Flashbang in a separate trial |
|---|---|---|
| 100.000 | Claim shared slot, lock planter and show nearby Hider warning. Slow applies by membership. | Show device marker and ring to affected match participants including main Beast. Caster free to move. |
| 101.999 | No extra Beast outline from bomb. | No blindness yet. |
| 102.000 | Beast sees planter outline, source position, ring and 3 s remaining. | Snapshot targets once. Start black or white mask. Clear device warning. |
| 105.000 | One blast. Release lock, warning and slow. Process all targets together. | White ends. Black remains. |
| 105.500 | No further effects. | Black ends. Existing valid vision only. |

## Interaction table

| Subject | May cast? | Self-Destruct | Flashbang |
|---|---|---|---|
| Main Beast | No | Slow until exit or detonation. Half max HP on hit | Black, no environment or target information |
| Mini | No | Vulnerable support. No second main health pool | White, Alert still usable under normal checks |
| Planter | Once when eligible | Locked to site. Own death on blast | White if another caster catches them. Existing lock persists |
| Other living Hider | Only locked equipped Taunt | Dies unless shield active | White including caster. Shield does not prevent sensory effect |
| Angel | No | No damage, no extra transformation | White including all tracking overlays |
| Bot | No new auto-cast behavior by default | Same membership, HP, shield and speed | Suppress visual sensing for the matching duration |
| Spectator or unrelated arena | No | No physical effect | No mask on inactive player. Follow existing spectator information policy |

## Constraints preserved from V5

Practice mirrors game mechanics without persistent winnings. King's Challenge keeps its isolated punch-only human and normal Gun robot. Skull changes weapon width only. Never scale either circle, warning radius, duration or damage with Skull, visibility or hitbox upgrades. Apply King's Foot once to eligible starting Hiders, keep Wild tied to a single personal outcome and preserve wheel, skin and receipt behavior. Respect the existing locked 3–5 actor roster. Hider bots can be targets in Practice and the human Seeker option stays available.
