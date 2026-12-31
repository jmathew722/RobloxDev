# V13 acceptance matrix
Evidence names are test modes in `docs/TEST_PLAN.md` and tests in `tests/`. All critical mechanics/economy/policy and live acceptance must pass before public release.
| ID | Test | Expected | Result | Evidence |
|---|---|---|---|---|
| A01 | Old profile migration | Existing data unchanged, safe additive fields | PASS | rules: older saves read unchanged, new fields added |
| A02 | Server state and role eligibility | No client grant/invalid activation or stale timers | PASS | `v13 slash`, `v13 caltrops`; a new round starts clean |
| A03 | Damage guards | Invulnerability → armor → damage, forced self death explicit | PASS | `v13 armor`; rules "wound" |
| A04 | Exclusive Seeker slot | Smash vs Scan/Breaker mutually exclusive | PASS | rules: one ability slot; `v13 smash` |
| D01 | Trophy purchase Smash | Exactly 15 charged once; insufficient/duplicate safe | PASS | rules; `v13 smash` |
| D02 | Ground floor activation | Stomp on valid support without descent | PASS | `v13 smash` |
| D03 | Top floor activation | Controlled descent to bottom legal floor, then stomp | PASS | `v13 smash` |
| D04 | Invalid destination | Reject/recover no void/map damage | PASS | `v13 smash`: no floor below is refused and costs nothing |
| D05 | Eligible inside area | One ordinary lethal hit each, no multi-part hit | PASS | `v13 smash` |
| D06 | Outside/other floor/obstacle | No inappropriate damage | PASS | `v13 smash` |
| D07 | Fusing Hider | Protected until own mandatory elimination | PASS | `v13 smash`, `v12 guard` |
| D08 | Samurai intact armor | Smash first hit blocks/cracks, no death | PASS | `v13 smash` |
| D09 | Cooldown/reset/FX | Valid cooldown, cleanup, role-safe animation | PASS | `v13 smash` |
| E01 | Legendary role shop | Great Samurai, Legendary label, both alternatives | PASS | `v13 shop` |
| E02 | Trophy route | Exactly configured 150 proposed; one deduction | PASS | `v13 shop`: refused at 149, three presses buy one for 150 |
| E03 | Robux setup | Real product ID and verified 1000 price, no invented ID | BLOCKED | The product does not exist. The owner has to create it. The card says "not set up yet"; nothing can be charged |
| E04 | Mock receipts | Durable once-only grants, retries/rejoin safe | PASS (made-up receipts) | `v13 shop`; rules "receipt" |
| E05 | Existing ownership/duplicate receipt | No silent lost paid value or duplicated data | PASS | rules; `v13 shop`: a second purchase gives a second one |
| E06 | Equip/grant | Role-only kit, no other Hider gains abilities | PASS | `v13 shop`, `v13 slash` |
| P01 | First valid damage | Fully blocked, armor cracked and flag spent | PASS | `v13 armor` |
| P02 | Second valid damage | Normal damage | PASS | `v13 armor` |
| P03 | Multiple simultaneous hits | One blocked only, no double-spend | PASS | `v13 armor`; rules |
| P04 | Miss/invulnerability/zero | Armor not incorrectly consumed | PASS | `v13 armor`; rules |
| P05 | New round/respawn | One reset per round, no refill exploit | PASS | rules; `v13 armor` |
| C01 | Charging Slash tap | Original draw/dash/swing, safe path | PASS | `v13 slash` |
| C02 | Valid hit | 30% Beast max HP once | PASS | `v13 slash` |
| C03 | Miss/wall/duplicate | No illegal damage; one accepted use | PASS | `v13 slash` |
| C04 | Second use | Blocked until new round | PASS | `v13 slash` |
| T01 | Caltrops cast | Exactly three simultaneous objects once | PASS | `v13 caltrops` |
| T02 | Trap visible | Beast/Hiders can see and avoid, no owner leak | PASS | `v13 caltrops`; seen in Studio as a Hider |
| T03 | Each trap hit | Exactly 2% Beast max HP once (6% all three) | PASS | `v13 caltrops` |
| T04 | Slow | 10% for exactly 3s, refresh without unintended stacking | PASS | `v13 caltrops` |
| T05 | Hider/Angel trigger | No effect | PASS | `v13 caltrops`: two Hiders. An Angel by the code only: a trap asks for the Beast and nobody else |
| T06 | Placement/cleanup | Valid floor, no void, traps removed on reset | PASS | `v13 caltrops` |
| Q01 | First ownership | Black Sword Quest 0/5 or preserved prior | PASS | rules; `v13 shop` |
| Q02 | Qualified witness and slash | One point on actual valid damage | PASS | `quest`, three clients |
| Q03 | Only Samurai/no witness | No point | PASS | rules "counts"; `quest` |
| Q04 | Other floor/invalid witness | No point, same stair rules used | PASS | rules: the same `ProximityService` circle, see `v12 floors` |
| Q05 | Multiple witnesses/replay | Maximum one point per activation | PASS | rules: one a round |
| Q06 | Five valid points | Permanent black katana unlock once | PASS | rules; `quest` |
| Q07 | Reconnect/trade/reacquire | Account progress durable, not transferable | PASS | `trade`: the role goes, the quest stays, also after a reload |
| B01 | Gate without quest | Black Slash not usable | PASS | `v13 black` |
| B02 | Missing any per-round condition | Not ready for all truth table cases | PASS | rules: every combination |
| B03 | All three spent + quest | Black Slash ready, order independent | PASS | `v13 black`; rules |
| B04 | Black draw/slash/projectile | Original animation, medium range, no wall hit | PASS | `v13 black` |
| B05 | Valid Beast hit | 50% slow exactly 10s, no new damage | PASS | `v13 black` |
| B06 | Slow overlap/expiry | No permanent modifier, strongest policy retained | PASS | `v13 black`; rules "slows" |
| B07 | Second use/reset | Once per round proposed, clean reset | PASS | `v13 black` |
| V01 | Red armor/sheath | Original premium design, physical hitbox unchanged | PASS | seen in Studio, front and back; `tests/visuals` |
| V02 | Crack/black sword | Accurate visual state change | PASS | crack seen in Studio; the black sword by `v13 black` |
| V03 | All animations/mobile | Clear compact HUD and controls, quality fallback | PARTLY | buttons seen and measured on a simulated iPhone 7 and iPad. Real phone: not tried |
| R01 | Tradable Samurai | Eligible legendary role only, policy authorized | PASS | `trade`: Samurai offered, settled |
| R02 | Existing skins/gems | Still tradable under policy | PASS | `trade` |
| R03 | Ordinary roles/abilities/quest | Not tradable | PASS | `trade`: other roles, abilities and the quest refused |
| R04 | Both participants policy | Paid restrictions fail closed | PASS | `trade`: refused when one of the two may not |
| R05 | Offer ownership/revision | Invalid/changed offer cannot commit | PASS | `trade` |
| R06 | Cancel/disconnect | No item loss or partial trade | PASS | `trade` |
| R07 | Crash/replay/concurrent trade | Durable recovery, conservation, no duplication | PASS (test store) | `trade`: store lost after the decision; rules: a cut at every write |
| R08 | Transfer role and quest | Ownership updates, quest not transferred, equip removed | PASS | `trade` |
| I01 | V12 regression | Entire matrix passes critical checks | PASS | every V12 mode on the V13 build |
| I02 | V9–V11 regression | All prior locked mechanics and data retained | PASS | every V4 to V11 mode on the V13 build |
| I03 | Bots/round lifecycle | No unrequested grants or hidden data, cleanup | PASS | `v9 rounds`, `bots`, `soak` |
| I04 | Security/fuzz | Unauthorized/invalid remotes rejected | PASS | `solo`, `trouble`, `v12 flash`, `v13 slash`: forged requests do nothing |
| I05 | Performance | Real before/after evidence, no severe regression | PARTLY | `soak`, `bots` on this Mac. Real phone: not tried |
| L01 | Automated tests/build | Actual commands/results, critical pass | PASS | V13_TEST_RESULTS.md |
| L02 | Studio multiplayer | Actual multi-client tests across sizes and mobile | PASS (Studio) | 2, 3, 4 and 5 clients. Real phone: not tried |
| L03 | Private live test | Actual authorized staging join/smoke, no real purchases | NOT RUN | There is no private copy of the experience, and none was created |
| L04 | Git commit/push | Real scoped SHAs, branch and push receipt | PASS | branches `V12` and `V13`, pushed |
| L05 | Publish | Verified exact V13 build to intended place after gates | ON HOLD | The owner asked not to release it yet |
| L06 | Post-publish smoke | Actual live version and verification or rollback | ON HOLD | After publishing |
