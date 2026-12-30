# V8 • Gameplay and product decisions

## Governing deltas

| System | New rule |
|---|---|
| Regular B Circle | Existing nearby notification and conditional 1.25× speed remain. On entry add a tiny Beast-only directional arrow for 3 seconds to the original entry point. No continuing location feed |
| Scan / Pulse | The ordinary manual Beast locator has a 10-second cooldown from accepted activation. Retain the existing authorized reveal duration and user-triggered behavior |
| Head start | Exactly 10 seconds of hiding, followed by the normal 180-second Hunt. The head start used to last 20 seconds |
| Regular Gun | 1 shot/s everywhere this weapon is used. Slightly slower visible ballistic travel, no penetration of solid walls. Supersedes V7's 3/s in code, UI, QA and challenge robot |
| Beast touch | Hold the free right side for the equipped primary and drag that finger to look. Retain movement, jump and ability buttons. No separate phone Shoot button |
| Extractor | Explicit Aim control and accurate curved preview. Fire the syringe from the accepted launch origin with gravity and keep three valid hits for Mini |
| Lobby | Small accessible Hide UI toggle at top right stays available for restoration |
| Cosmetics | Default skin + regular empty gem, Fire + Fire, Ice + Freeze, Electric + Plasma Matter, Dark Lord + Red Crystal. Independent slots, icons and ownership. No effect for regular gem |
| Trading | Trade non-default skin and gem copies separately in game, subject to player and item eligibility. Protect both default items from any transfer |
| Challenges | Authorized admins can run challenges in any supported mode. Ordinary players, progression and saved results remain isolated |

## Chosen defaults for unanswered design details

| Decision | Starting value and reason |
|---|---|
| Arrow | One fixed map point per true entry. Multiple entrants may have separate arrows. Same entrant replaces their prior arrow on genuine re-entry. Exiting alone does not erase it. Remove on death or role/encounter invalidation. Use existing radius and stable exit margin, otherwise 20 and 21 studs |
| Scan | First charge ready when Hunt begins. Use established reveal duration, fallback 3 seconds if no duration exists. Cooldown starts at acceptance, including a valid empty scan |
| Gun | 85% of measured finite V7 speed. If hitscan or no meaningful prior speed, begin at 120 studs/s. Straight projectile, preserve approved range. Three seconds maximum only if compatible with established range. No bonus penetration from upgrades |
| Mobile | 140 ms contact threshold inherited from V7, camera starts immediately. Preserve per-weapon recovery and passive behavior |
| Aim | One Aim toggle, second Throw action in aim state, same clear cancel path. Suggested flat-target launch speed 80 studs/s, effective gravity 100 studs/s² down, maximum path time 1.4s and horizontal cap 48 studs only if project lacks tuning |
| Dark Lord | Suggested 30 spendable trophies for the first Dark Lord + Red Crystal bundle. No Robux price or new pass. Keep one configuration switch for creator adjustment. Existing owners of other eligible skins receive their matching effect once |
| Duplicate policy | Keep uniquely identified item copies. An acquisition via trade never spawns the partner item. Existing paid license is retained, an individual transferable collectible may move only when allowed. Prevent permanent-license regrant after trading |
| Trading | Two humans in the same server lobby. One open negotiation each, 1–4 items per side, 30s invitation, 90s edit timeout, 3s final review after both lock. No currencies, giveaways or external transfers |
| Admin runs | All host modes, isolated unranked challenge overlays or a reserved same-server session using the chosen host rules. No progress, items or receipt minting from admin runs |
| Movement | Responsive directional acceleration, deceleration, turning, jump and landing feel, no new paid mobility, no universal free wall Dash. Preserve exact prior speed modifiers |

## Prior behavior retained

Keep the actual 3–5 participant maps, fixed actor identity, one main Beast, team roles and end rules. Preserve one Hider Taunt selection, Beast weapon, chosen circle and existing regular ability. Freeze circle has its own behavior. Dead Zone keeps 4/28 max HP per eligible second or 7/28 with Flash Step. No regular B Circle arrow or speed bonus on those alternate circles. Flash Step still has no primary, moves at 1.5× and phases only through allowed partitions. Dash retains one-obstacle cap and legal floor support. Fist stays passive. Scythe dash keeps 2s recovery. Flame keeps its charge, fuel and recharge.

Preserve V6 bomb, Flashbang masks, V5 Angel protection, Mini conversion, allowed reveal windows, original avatars, automatic HUD hiding in Hunt, spectating, functional bot Hiders, human Seeker Practice, wheel, skins, Wild, King's Foot and progression except changes above. The established 10-second opener is distinct from both the Scan cooldown and reveal time. No asset, visual update or admin mode may silently loosen authoritative gameplay.
