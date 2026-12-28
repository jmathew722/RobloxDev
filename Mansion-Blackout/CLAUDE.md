# Mansion Blackout

Roblox hide-and-seek for 3 to 5 players. `docs/v2/` is the specification; `docs/ARCHITECTURE.md` explains the code.

- `src/` is the source of truth. Never edit scripts in Studio; rebuild `place/Mansion-Blackout.rbxl` with Rojo after changes.
- The server decides everything: roles, tags, cooldowns, wins. Clients send intent only.
- The player-facing name for the seeking role is "Hunter". The code keeps the enum value `Seeker`.
- The Hunter must never be drawn a Hider outside a scan reveal. Never tell the Hunter who, how many or where; the proximity alert is a yes/no.
- Balance numbers go in `src/shared/Config.luau`. Map changes go in `src/shared/MapVariants.luau`. Sound IDs go in `src/shared/AudioManifest.luau`.
- `src/server/Logic`, `MapLayout`, `MapValidator`, `RoundRules` and `RoomRules` stay free of Roblox services so Lune can test them.
- Studio uses an in-memory profile store on purpose. Never point tests at the live DataStore.
- Before finishing: `lune run tests/rules`, `lune run tests/map`, `selene src`, `stylua --check src`, then the live-client tests in `docs/TEST_PLAN.md`.
- Do not add new mechanics, purchases or publishing without asking.
