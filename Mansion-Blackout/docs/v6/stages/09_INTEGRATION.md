# 09 • Role UI, bots and compatibility

## Input and UI by state

| State | Expected behavior |
|---|---|
| Lobby | Keep actual avatars and V5 navigation. Shop cards explain prices, friendly consequences, shared use and durations before purchase |
| Hider with either new role | One reachable action with icon, accessible text and cooldown/use state. Never show both buttons for a single loadout |
| Armed planter | Replace active action with a visible remaining timer and warning. Keep camera available and status text out of movement controls |
| Main Beast on touch | No phone Gun shoot button. Right-side hold available only while Gun equipped. Preserve scan/class controls and contextual weapon feedback |
| Main Beast using other weapons | Existing Scythe dash and sweep, passive Fist and Flame charge remain accessible. Right pan does not fire Gun |
| Flashbang victim | Full visual occlusion except essential input controls. No tooltip, status or overlay pointing to a player |
| Dead player | Remove owner input, live status and personal masks. Return to existing spectator controls |
| Next round or lobby | Destroy obsolete state. Rebuild correct V5 interface for that role, including human appearance and non-Gun inputs |

Use the existing scaling, localization, safe areas and focus order. Aim for 48px or larger interactive actions on typical phone layouts, test at small width and near the system bar. Test actual touch-target overlap with both hands. Avoid hiding the right-hand jump, action or movement zones. Do not add a persistent timer or restore a bloated in-game dock. UI state is derived from server snapshot and local pending state. Clear stale pending actions on rejection or role change and request a fresh snapshot after interrupted replies.

## Bot behavior

- [ ] Same physics and reward rules for player and NPC proxies. Apply bomb slowing through the actual NPC locomotion owner. Ensure path updates cannot write base speed over it. A bot receives exactly one radial result. Keep Hider bot movement and human selection as Beast in Practice.
- [ ] Feed bots permitted device data only. Hider NPCs can flee visible warning fields using reachable points outside the radius and existing pathfinding. Prefer a safe path to an unseen enemy's exact position. Recompute when danger changes, avoid oscillation at the edge, and resume ordinary hiding if no safe route exists.
- [ ] Beast NPC cannot know the planter position from the concealed device record. Before the final warning it can notice reduced movement. On a visible warning let it choose escape or a legitimate shot according to existing reaction tuning. Never teleport or get perfect tracking. Keep ordinary scan permission independent.
- [ ] During mask suspend visual targeting, new vision queries and current-target tracking. Keep bounded last-known movement, previously committed attacks and plausible blind attacks. No steering aim from hidden live transforms. Resume sensing from current grants on expiry, clearing old chase locks. Bot Hiders similarly cannot see hazards through a whiteout.
- [ ] Test isolated King duel in parallel with a nearby bomb and Flashbang. No effects, identities, UI, targeting or receipts cross encounter boundaries. No forced purchase or automatic new bot casting.

## Cleanup paths

Dispose effects on role/generation invalidation, terminal round, map unload and reconnect. Use stable owners for camera, vision grants, root, speed, timer and masks. Clear only owned sources. A properly committed independent flash device remains until burst while its encounter is live. A bomb requires a living planter. Test intermission during each fuse and during overlap. Confirm a clean lobby and next round with no orphan particles, event listeners, stale cooldowns, changed avatar or accidental auto-shot.
