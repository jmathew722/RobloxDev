# V1 to V2 mapping

The game folder was renamed from the V1 name to `Mansion-Blackout`. V1 is at git tag `v1`.

| V2 spec module | Here |
|---|---|
| RoundService, RoundRules, RoundController | `server/Services/RoundService`, `server/Logic/RoundMachine`, `shared/RoundRules`, `client/Controllers/HUDController` |
| MapService, RoomService, MapValidator | `server/Services/MapService`, `shared/RoomRules`, `shared/MapValidator`, `shared/MapVariants`, `shared/MapLayout` |
| VisionController, HiderVisibilityController, VisionProxyRegistry | same names except the baseline Hider figures were removed; `CharacterProxies` now serves only the scan |
| DetectionService, ScanController | same names; `DetectionRules` became `ScanRules` |
| ProximityService, ProximityController | `server/Services/ProximityService`, `client/Controllers/EffectsController` |
| HitboxService, WeaponService, WeaponController | `server/Logic/WeaponRules` + `server/Services/WeaponService`, `client/Controllers/WeaponController` |
| LoadoutService, ProgressionService, ProfileService | `server/Services/ProfileService`, `server/Logic/ProfileRules` |
| SpectatorService, SpectatorController | same names |
| AudioController, SoundCatalog | `client/Controllers/SoundController`, `shared/AudioManifest` |

**Removed:** the V1 240 x 180 three-floor map with a basement (replaced by three smaller variants), the always-visible outlined Hiders, `FireCooldownSeconds` (1.25 s; now 0.30 s).
