# V2 to V3 mapping

| V3 spec module | Here |
|---|---|
| Actor abstraction | `shared/ActorRules`, `server/Services/ActorService`, `client/Actors` |
| Round, match mode, wheel | `server/Logic/RoundMachine`, `server/Services/RoundService`, `shared/WheelRules`, `client/UI/Wheel` |
| Circle, Freeze, movement | `server/Logic/CircleRules`, `MovementRules`; `server/Services/ProximityService`, `MovementService` |
| Fist | `server/Logic/ContactRules`, `server/Services/ContactService` |
| Wallbreaker, destruction | `server/Services/AbilityService`, `MapService`; groups from `shared/MapLayout`; `client/Controllers/AbilityController`, `VisionProxyRegistry` |
| Avatars and skins | `server/Services/AvatarService`, `shared/Outfits`, `shared/WeaponModels` |
| Shop, loadout, pass | `shared/Catalog`, `server/Services/ProfileService`, `PassService`, `client/UI/Store`, `client/UI/Preview` |
| Bots | `server/Logic/BotRules`, `server/Services/BotService` |
| Developer preview | `server/Services/DevService`, `DevAccess` |
| Top dock, menus, Hide UI | `client/UI/HUD`, `client/Controllers/HUDController` |

**Moved:** `server/Logic/ProfileRules` is now `shared/ProfileRules`. **Replaced:** `RequestWeapon` by `RequestLoadout`; `ScytheUnlockWins` by `Catalog`. **Kept:** the DataStore name, the `Seeker` enum value, all three maps.
