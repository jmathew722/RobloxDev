# V13 acceptance matrix
Record real evidence/status PASS/FAIL/BLOCKED. All critical mechanics/economy/policy and live acceptance must pass before public release.
| ID | Test | Expected |
|---|---|---|
| A01 | Old profile migration | Existing data unchanged, safe additive fields |
| A02 | Server state and role eligibility | No client grant/invalid activation or stale timers |
| A03 | Damage guards | Invulnerability → armor → damage, forced self death explicit |
| A04 | Exclusive Seeker slot | Smash vs Scan/Breaker mutually exclusive |
| D01 | Trophy purchase Smash | Exactly 15 charged once; insufficient/duplicate safe |
| D02 | Ground floor activation | Stomp on valid support without descent |
| D03 | Top floor activation | Controlled descent to bottom legal floor, then stomp |
| D04 | Invalid destination | Reject/recover no void/map damage |
| D05 | Eligible inside area | One ordinary lethal hit each, no multi-part hit |
| D06 | Outside/other floor/obstacle | No inappropriate damage |
| D07 | Fusing Hider | Protected until own mandatory elimination |
| D08 | Samurai intact armor | Smash first hit blocks/cracks, no death |
| D09 | Cooldown/reset/FX | Valid cooldown, cleanup, role-safe animation |
| E01 | Legendary role shop | Great Samurai, Legendary label, both alternatives |
| E02 | Trophy route | Exactly configured 150 proposed; one deduction |
| E03 | Robux setup | Real product ID and verified 1000 price, no invented ID |
| E04 | Mock receipts | Durable once-only grants, retries/rejoin safe |
| E05 | Existing ownership/duplicate receipt | No silent lost paid value or duplicated data |
| E06 | Equip/grant | Role-only kit, no other Hider gains abilities |
| P01 | First valid damage | Fully blocked, armor cracked and flag spent |
| P02 | Second valid damage | Normal damage |
| P03 | Multiple simultaneous hits | One blocked only, no double-spend |
| P04 | Miss/invulnerability/zero | Armor not incorrectly consumed |
| P05 | New round/respawn | One reset per round, no refill exploit |
| C01 | Charging Slash tap | Original draw/dash/swing, safe path |
| C02 | Valid hit | 30% Beast max HP once |
| C03 | Miss/wall/duplicate | No illegal damage; one accepted use |
| C04 | Second use | Blocked until new round |
| T01 | Caltrops cast | Exactly three simultaneous objects once |
| T02 | Trap visible | Beast/Hiders can see and avoid, no owner leak |
| T03 | Each trap hit | Exactly 2% Beast max HP once (6% all three) |
| T04 | Slow | 10% for exactly 3s, refresh without unintended stacking |
| T05 | Hider/Angel trigger | No effect |
| T06 | Placement/cleanup | Valid floor, no void, traps removed on reset |
| Q01 | First ownership | Black Sword Quest 0/5 or preserved prior |
| Q02 | Qualified witness and slash | One point on actual valid damage |
| Q03 | Only Samurai/no witness | No point |
| Q04 | Other floor/invalid witness | No point, same stair rules used |
| Q05 | Multiple witnesses/replay | Maximum one point per activation |
| Q06 | Five valid points | Permanent black katana unlock once |
| Q07 | Reconnect/trade/reacquire | Account progress durable, not transferable |
| B01 | Gate without quest | Black Slash not usable |
| B02 | Missing any per-round condition | Not ready for all truth table cases |
| B03 | All three spent + quest | Black Slash ready, order independent |
| B04 | Black draw/slash/projectile | Original animation, medium range, no wall hit |
| B05 | Valid Beast hit | 50% slow exactly 10s, no new damage |
| B06 | Slow overlap/expiry | No permanent modifier, strongest policy retained |
| B07 | Second use/reset | Once per round proposed, clean reset |
| V01 | Red armor/sheath | Original premium design, physical hitbox unchanged |
| V02 | Crack/black sword | Accurate visual state change |
| V03 | All animations/mobile | Clear compact HUD and controls, quality fallback |
| R01 | Tradable Samurai | Eligible legendary role only, policy authorized |
| R02 | Existing skins/gems | Still tradable under policy |
| R03 | Ordinary roles/abilities/quest | Not tradable |
| R04 | Both participants policy | Paid restrictions fail closed |
| R05 | Offer ownership/revision | Invalid/changed offer cannot commit |
| R06 | Cancel/disconnect | No item loss or partial trade |
| R07 | Crash/replay/concurrent trade | Durable recovery, conservation, no duplication |
| R08 | Transfer role and quest | Ownership updates, quest not transferred, equip removed |
| I01 | V12 regression | Entire matrix passes critical checks |
| I02 | V9–V11 regression | All prior locked mechanics and data retained |
| I03 | Bots/round lifecycle | No unrequested grants or hidden data, cleanup |
| I04 | Security/fuzz | Unauthorized/invalid remotes rejected |
| I05 | Performance | Real before/after evidence, no severe regression |
| L01 | Automated tests/build | Actual commands/results, critical pass |
| L02 | Studio multiplayer | Actual multi-client tests across sizes and mobile |
| L03 | Private live test | Actual authorized staging join/smoke, no real purchases |
| L04 | Git commit/push | Real scoped SHAs, branch and push receipt |
| L05 | Publish | Verified exact V13 build to intended place after gates |
| L06 | Post-publish smoke | Actual live version and verification or rollback |
