# 08 — Integrated multiplayer, NPCs, performance and lifecycle

- Verify V10 attacks use existing combat validation, cooldowns and role/round rules. Seeker dual-arm visuals never expose damage authority or change strike cadence. Hider Punch targeting does not bypass hit validation and Scream expiry is isolated from other buffs.
- ProBot/normal bots retain V9 profile behavior. For granted Hider Punch or Scream, use the same five-use limit, four-second boost duration and legal cooldown/target query. Do not globally change AI perception, loadouts, RNG or difficulty.
- Review existing ability HUD, role UI, mobile attack area and Angel button. Ensure five-use counter is correct on late join and UI rebuild; handle hide/show and touch cancel. No Seeker sees Hider-only charges; no non-Angel can toggle slow.
- Test client/server ownership, simultaneous requests, lag/reorder, duplicate activation, round end mid-animation, Hider death during boost, character respawn, spectator/Angel switches, map resize, V9 burning props and weapon switch. Clear old session state and cosmetic instances.
- Inspect server/client tasks, connections, animation tracks and map instances after multiple rounds. Bound animation update frequency, camera constraints and dynamic props. Use existing networking and state replication; avoid per-frame remotes or expensive global spatial scans.
- Confirm V9 flamethrower range/charge/7-second fire and HUD, burnable decor, non-burnable structural limits, colored weapon viewmodels, dash/Sweep and ProBot presets still work. Keep data schema, inventory, shops, skins, map selection and awards intact.
- Run integrated tests, build, and actual Studio multiplayer where available; record actual limitations. Fix new defects before stage 09.
