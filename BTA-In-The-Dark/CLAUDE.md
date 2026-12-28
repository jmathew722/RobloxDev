# BTA In The Dark

Roblox hide-and-seek for 3 to 5 players. `docs/MASTER_SPEC.md` is the spec; `docs/ARCHITECTURE.md` explains the code.

- `src/` is the source of truth. Never edit scripts in Studio; rebuild `place/BTA-In-The-Dark.rbxl` with Rojo after changes.
- The server decides everything: roles, tags, cooldowns, results. Clients send intent only.
- Never send Hider positions to a client, except the single `ScanResult` to the Seeker.
- Balance numbers go in `src/shared/Config.luau`. Map changes go in the tables in `src/shared/MapLayout.luau`.
- `src/server/Logic` and `MapLayout`/`MapValidator`/`RoundRules` must stay free of Roblox services so Lune can test them.
- Before finishing: `lune run tests/rules`, `lune run tests/map`, `selene src`, `stylua --check src`, then the live-client tests in `docs/TEST_PLAN.md`.
- Do not add new mechanics, purchases or publishing without asking.
