# V13 locked rules and recommended starting values
LOCKED values come from user; PROPOSED values resolve unspecified/ambiguous design for initial implementation, log final and tune with tests. Do not silently adjust requested numbers.

| Feature | Contract |
|---|---|
| Downward Smash price | LOCKED 15 trophies, permanent unlock, legal Seeker ability slot |
| Smash radius | LOCKED medium-large; proposed 12 studs horizontal, same landing floor, clear eligible area and no cross-floor damage |
| Smash activation | Ground floor stomp; upper floor descend vertically to valid bottom-floor support then stomp; proposed telegraph 0.6s and existing comparable cooldown or 30s starting point |
| Smash damage | LOCKED eliminate eligible Hiders in area, subject to explicit Self-Destruct protection and Samurai first-hit protection; no double hits |
| Samurai class | LOCKED Legendary Taunt Role, Hider-only; red armor, sheathed katana, one role slot |
| Purchase | LOCKED 1000 Robux option; user said 100/150 trophies; PROPOSED choose 150 trophies as initial configurable price, document, no duplicate cost |
| Passive armor | LOCKED first valid damaging hit fully negated per round; cracks visually, no second protection |
| Charging Slash | LOCKED one accepted use per round; damage 30% of Beast max HP; proposed 14 stud dash, 0.35s, collision-safe, one hit |
| Caltrops | LOCKED one cast per round, 3 traps simultaneously, each 2% max HP damage and 10% slow for 3s; proposed 2 stud trigger radius, 20s lifetime or round end, one trigger per trap |
| Caltrops visibility | LOCKED visible to Beast & Hiders; clear small original outlined hazard even in blackout; no owner position leak |
| Slow stacking | PROPOSED refresh 3s on successive caltrop trigger, no stacking below 0.9×; black slash 0.5× stronger takes precedence, no unintended permanent slows |
| Black Sword Quest | LOCKED 5 qualifying hits across rounds; one per actual successful Charging Slash, Samurai + another eligible live Hider inside same-floor qualified Beast circle at confirmed hit; proposed another HUMAN player (bots don't count) and Samurai human, no spectators/self |
| Sword unlock | LOCKED permanent black katana on quest completion, role-gated; proposed account-bound progress/reward, not transferred with role; losing role disables access, reacquiring restores own progress |
| Black Katana Slash | LOCKED quest complete + armor spent + both active abilities used current round; proposed one accepted use per round, no damage unless explicitly requested, medium range ~25 studs, server swept projectile, 50% slow 10s on valid Beast hit |
| Trading | LOCKED existing Beast skins/gems + Legendary Taunt Role category only; ordinary abilities/roles not tradable; apply Roblox policy restrictions per player/item, including paid-item trading; no bypass |
| Release | LOCKED user requests commit and push V12/V13 and publish final V13 with actual live test evidence; gate on checks, permission, policy, no critical bugs |

Use actual existing health model: percentages based on maximum Beast health, clamp, no repeated multi-part damage. Define mandatory self-elimination bypasses armor/protection; ordinary enemy damage or Smash triggers armor once where eligible. All new cooldowns/ranges proposed are centralized. Product IDs must be actual configured IDs; don't guess, don't grant on prompt closed, and no real purchases for tests.
