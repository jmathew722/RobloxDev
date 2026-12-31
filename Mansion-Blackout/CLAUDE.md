# Mansion Blackout

Roblox hide-and-seek for 3 to 5 players. V13 is on branch `V13`: see `docs/V13_STATUS.md`. `docs/v13/` is the specification (it builds on `docs/v12/` and earlier); `docs/ARCHITECTURE.md` explains the code.

- `src/` is the source of truth. Never edit scripts in Studio; rebuild `place/Mansion-Blackout.rbxl` with Rojo after changes.
- The server decides everything: roles, tags, cooldowns, wins. Clients send intent only.
- The player-facing name for the seeking role is "BEAST". The code keeps the enum value `Seeker`; "Hunter" in code and older docs means the same role.
- The Beast has one ability a round (`Catalog` slot `ability`).
- What is near is decided by `FloorRules`: a floor parts people, a staircase joins them. What may be passed or broken is decided by `GeometryRules`.
- The Beast must never be drawn a Hider outside a scan reveal. One exception: the figure of somebody just caught (`CatchController`), a copy that never shows anyone still in the round. Never tell the Beast who, how many or where; the proximity alert is a yes/no.
- Players and bots are both actors (`ActorService`), keyed `H:<userId>` or `B:<n>`. Game code takes actors, never assumes a Player.
- `MovementService` is the only code that sets walk speed or jump. Speeds replace each other; they never multiply.
- Practice rounds (any bot, or a developer preview) never save wins, trophies, skins or purchases.
- Lifetime wins only go up. Trophies are the only thing spent. Skins never change speed or hitboxes; the bigger shell in `Outfits` is only drawn.
- The Great Samurai lives in `SamuraiService`, its rules in `SamuraiRules`. Its armour is asked last, after every other shield. A Robux receipt is saved before anything is granted (`ProductService`). Product IDs are real or 0, never made up.
- `DestructionService` is the only way anything breaks. The rare draw happens once, in `RoundMachine`; saving never draws.
- `BurnService` is the only thing that sets furniture alight, and only what `BurnRules` lists; it finishes through `DestructionService`. Fire is never drawn stopping at a person.
- Bots decide only from what a person in their place is shown. How good they are is in `Logic/BotSkill`.
- An Angel and its camera stay in the rooms: `FlightRules` decides, from the map itself. No boxes of numbers per map.
- Surfaces go through `shared/Visuals/Materials`: it never changes `Material`. `Bound.luau` and `assets/visuals/v11/studio` are written by `tools/visuals/realism.py`; never put a picture ID anywhere by hand.
- `Quality` may change decoration only. Costume, weapon and wing effects give no light and are not drawn in the Beast's view.
- The Admin Room code is not a password. Access comes only from `DevAccess`; never log what was typed.
- Balance numbers go in `src/shared/Config.luau`. Map changes go in `src/shared/MapVariants.luau`. Sound IDs go in `src/shared/AudioManifest.luau`.
- `src/server/Logic`, and in `src/shared` `Catalog`, `MapLayout`, `MapValidator` and everything named `*Rules`, stay free of Roblox services so Lune can test them.
- Studio uses an in-memory profile store on purpose. Never point tests at the live DataStore.
- Before finishing: `lune run tests/rules`, `lune run tests/map`, `lune run tests/visuals`, `selene src`, `stylua --check src`, then the live-client tests in `docs/TEST_PLAN.md`.
- Do not add new mechanics, purchases or publishing without asking.
