# Asset pipeline & architecture contracts

Use actual repository conventions. These names illustrate responsibilities rather than mandatory fake paths. Keep development tools out of client runtime and secrets out of git.

```text
assets/visuals/v11/
  catalog/            selected source manifest, provenance, license notices
  source/             authorized downloaded source files (cache if large)
  processed/          validated color/normal/roughness/metalness maps
  originals/          own Blender / procedural graphs / animation sources
  manifests/          upload plan, verified Roblox ID mapping, lock/checksums
tools/visuals/        fetch / process / validate / import preparation scripts
shared/visuals/       typed material and skin definitions (actual project layout)
client/visuals/       role-gated skin, viewmodel, VFX, quality controllers
server/visuals/       validated equip replication & map template material hooks only if needed
tests/visuals/        fixtures, manifest checks and gameplay regressions
```

## Manifest schema (example, no assigned real asset IDs)
```json
{
 "schemaVersion": 1,
 "materialKey": "mansion.walnut.dark",
 "source": {"provider": "polyhaven", "assetId": null, "pageUrl": null, "license": "CC0-1.0", "licenseUrl": "https://polyhaven.com/license", "retrievedAt": null},
 "classification": "environment",
 "allowedRoles": ["existing-map-visibility-rules"],
 "baseMaterial": "Wood",
 "tileStuds": 8,
 "maps": {
   "color": {"file": null, "sha256": null, "robloxAssetId": null},
   "normal": {"file": null, "sha256": null, "robloxAssetId": null},
   "roughness": {"file": null, "sha256": null, "robloxAssetId": null},
   "metalness": {"file": null, "sha256": null, "robloxAssetId": null}
 },
 "resolution": 1024,
 "status": "pending-selection",
 "fallback": "existing-built-in-material"
}
```
Null/pending are explicit planning states and cannot be shipped as resolved custom materials. Runtime must use valid existing fallback if not imported. Track processed hashes, normal convention, color-space metadata, texture license, asset ownership/approval and map-specific review. Derive stable variant names from semantic keys. Version schema and reject incompatible manifests.

## Contracts
- Fetcher: accepts allowlisted semantic selections, dry run by default, outputs source files + provenance + checksums. Idempotent, bounded retries/cache, no unapproved provider.
- Processor: reads verified source, deterministic resized exported maps, validates dimensions/channels/seam/normal orientation, writes derived checksums, fails clearly without producing false success.
- Upload bridge: manifest of processed files, official authorized Studio/upload route, idempotent state and validated asset IDs. Stages pending/authorized/submitted/approved/bound/failed; never invent IDs or assume moderation success.
- MaterialRegistry: resolve semantic key → prepared MaterialVariant with valid maps or known native fallback, same variant reused; verify base material and physics continuity.
- SkinVisualRegistry: existing skin ID + role + quality + equipped weapon → approved templates, color/material bindings and cosmetic animation/VFX profile. Immutable ID mapping; no economy fields changed. Server determines current equipped entitlement; clients render only permitted.
- VFX/AnimationController: activation event + role visibility policy + quality tier → bounded presentation instance. Idempotent token cleanup; no combat authority. All gameplay events continue to come from actual existing state machine.
- QualityController: safe local graphics preference with reversible preset, no gameplay information changes. Asset fallback must be readable and visually consistent.
- A release manifest should contain real files/hashes, asset IDs or explicitly pending entries, actual providers, and license notices. Never include credentials or inaccessible IDs.
