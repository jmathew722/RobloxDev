# Sequential Claude Code prompts — execute actual changes

Paste one prompt at a time only when needed (or use the master prompt and let Claude Code progress automatically). The full V2 kit remains the source of truth; these prompts refer to its exact specifications, not alternate designs. Open Claude Code at the root of the existing V1 project and provide access to the kit. For a fresh context, first paste the resume prompt.

## 0 — Bootstrap, audit and checkpoint

```text
Read the full MANSION: BLACKOUT V2 kit (or consolidated master), existing repo AGENTS.md/CLAUDE.md, project mapping, source, assets, Git status and existing tests. Upgrade the real V1 project in place, preserve all unrelated changes. Do not start a new generic game. Audit current round timing/roster assumptions, map geometry, successful Hunter renderer, avatar leaks, hitboxes, input, audio, profile/save and camera lifecycle. Identify real module paths and supported tools. Create docs/V2_REPOSITORY_MAPPING.md, V2_IMPLEMENTATION_STATUS.md and initial test evidence from actual project. Run current build/static tests if available, capture baseline errors. Do not publish or spend Robux. Then implement V2-1 unless blocked by actual source/tool availability. Never stop after a speculative plan.
```

## 1 — Round engine and authoritative rules

```text
Implement V2-1 in actual source. Replace exactly-five/300s assumptions with ready 3..5, 180-second Hunt plus separate existing 20-second hide grace, countdown, immutable locked roster/map variant, one uniformly selected Hunter and 2/3/4 Hiders, no mid-round map/role replacement, late join spectator eligibility, cleanup. Count real confirmed Hunter tags separately from forfeits. Hunter wins only if every locked Hider was validly tagged; living Hiders at timer expiry each earn one; abort/no-contest no wins. Freeze atomic outcome/award interface with unique round ID and exact deadline tie rule. Preserve V1 lobby, role and working features. Implement tests for min/max ready counts, timer/deadline, joins/leaves/reset, multiple rounds and award eligibility. Run available checks, fix failures, update status/evidence. Proceed to V2-2.
```

## 2 — Adaptive mansion layouts and room volumes

```text
Implement V2-2 using actual V1 mansion pieces/style. Build real navigable Compact for locked 3, Medium for locked 4, LargerMedium for locked 5, materially smaller than current V1. Use proposed dimensions/room counts as starting values, tune actual footprint, escape loops, cover, spawn separation, safe doors/stairs. Preserve original approved assets; no copied levels. Keep only selected map active. Add authoritative room/floor/connector volumes with deterministic boundary membership, tags/occlusion metadata, server map validator, enough safe unique spawn candidates. RoomService must support Scythe exact room membership and same-floor proximity. Verify build and actual walking test when Studio available, report measured map sizes/routes not fake timings. Fix issues and update status; proceed V2-3.
```

## 3 — Hunter invisibility, scan power and radius

```text
Implement V2-3. Preserve successful V1 black-and-white architectural outline Hunter view. Remove every normal Hider avatar visual even in direct LOS, including silhouettes, names, clothes/accessories/tools/shadows/particles/reflections and stale proxies. Fail closed if view unavailable; restore local transparency/camera correctly. Manual global scan exact server cooldown 20s and proposed 3s live reveal: all active Hiders' moving outlined shapes plus position/floor/direction context, through walls and floors only during authorized window. No normal-color view, no wall-shot privilege, no continuous locations outside reveal. Private scan channel, expiry cleanup, target removal, stale frame rejection. Add server proximity sampler and shared visible circle at configurable 20 studs, same floor/elevation, hysteresis, generic Hunter nearby notification, Hider individual alert/tier, no identity/direction/count leak to Hunter. Nonqueryable circle follows Hunter, normally occluded for Hider. Test direct LOS outside scan, rig/accessories, moving scan/cooldown, multiple Hiders crossing ring, stairs, role transitions; run available checks and record actual evidence. Proceed V2-4.
```

## 4 — Rapid gun, forgiving hitboxes and Scythe

```text
Implement V2-4. Make Shoot easy to reach on touch, mouse and gamepad, support press/hold rapid fire (proposed 0.30s server cooldown), stop on release/cancel/phase/role switch, no duplicate bindings. Repair hitboxes using bounded server-derived logical avatar volumes with modest inflation and valid actual body line-of-sight, wall/door/furniture/floor blockers and nearest valid one target. No client-selected hit/damage, no through-wall tags even during scan. Add Scythe, melee slash (range/forward arc/LOS/cooldown) and RoomSweep (same exact authoritative room, 0.75s windup, separate cooldown, all current eligible Hiders in same room at contact, no adjacent room/floor/props; cancel on deadline or Hunter leaves room). Batch tags atomically via common round ledger. No Robux. Only currently equipped weapon action accepted, temporary test entitlement adapter Studio-only until persistence integrated. Add accessible role-specific controls and generic feedback. Test legitimate edge shots, blockers, spam, malformed requests, Scythe room boundaries/windup/deadline, wrong weapon and cleanup; execute actual tests when available, fix, update status. Proceed V2-5.
```

## 5 — Persistence, free unlock and exclusive loadout

```text
Implement V2-5. Persist personal lifetime wins from either role using existing valid profile system or versioned DataStore adapter (UpdateAsync, no blind reset/overwrite, safe migration). Only surviving active Hiders at timer can earn +1 each; Hunter +1 ONLY if all locked Hiders confirmed tagged, no credit on abort/no-contest/forfeits. Immutable award receipts keyed by globally unique roundId and per-user atomic dedup, bounded retry retention, handle uncertain commit and player leaving, report crash/outage limitations. Server-derived Scythe unlock at >=3 wins, permanent/free; Gun default; choose one weapon in lobby/intermission, lock on roster, only one equipped; no paid or midround swap. Add loadout/wins/save status/unlock UI, validated preference and progression snapshots, no fake client unlock. Replace any temporary entitlement adapters with production path. Test duplicate award, persistence/rejoin, load/save failure, thresholds 0/2/3/4, wrong weapon or malicious remote, no real data harmed. Run checks, record actual evidence and proceed V2-6.
```

## 6 — Spectator, dark mode and responsive UI

```text
Implement V2-6. Eligible eliminated Hiders, late joins and other nonparticipants can spectate living Hunter or Hiders, next/prev, target name/role, exit. Server validates spectator eligibility and targets; active players denied. Hunter follow POV uses existing restricted black/white vision and same valid scan window only; Hider POV is normal readable dark-mode view. Use one camera/vision owner; robust target departure, character generation, round-end/role changes, restore local controls/visibility/camera. No participant attacks or proximity from spectators. Finish role-specific HUD, dynamic living count, scan/attack cooldown, circle alert, accessible Shoot/Scythe buttons, mobile safe areas, gamepad and touch cancellation. Improve Hider dark mode readability (door/stair/cover, clean contrast) without changing successful Hunter visual style. Test target cycling and cleanup and real multi-device input when available. Run checks, fix and update status; V2-7 next.
```

## 7 — Original music and dramatic proximity audio

```text
Implement V2-7. Audit and keep existing original/authorized game sounds. Add at least two distinct new original/authorized instrumental loops following the briefs Portraits in the Dark and The Closing Hall, plus original heartbeat/tension layer, near stingers and attack/scan/result cues. Use Sound plugin for original generation if available; no reconstruction of protected soundtracks or invented asset IDs, no unauthorized uploads/spending. Build actual SoundCatalog/asset manifest with source/license, real approved Roblox IDs and playback status; if creator import is needed report exact steps and mark that part BLOCKED, never pretend placeholder IDs play. Implement on-device adaptive AudioController with one controlled base bed, independent per-Hider confirmed proximity tier/entry cue, Hunter generic alert, 60s/15s final tension, crossfade, cue priority, mute/settings, no repeated loop stacking or hidden location leak. Verify role-specific playback, near enter/exit, multiple Hiders, end/role switch and repeated rounds with actual assets when available. Fix bugs and update status; proceed V2-8.
```

## 8 — Full end-to-end QA, repair, release handoff

```text
Execute V2-8 against docs/07_QA_AND_RELEASE.md and the full master contract. Audit every requirement R01–R13 against ACTUAL files and behavior; run available static/build/unit/integration tests, try real Roblox Studio local 3-, 4-, and 5-client matches (including a real 180-second Hunt), invisibility and scan, proximity/ring/audio, rapid gun/hitboxes, Scythe room sweeps, wins/persistence and spectating. Use an isolated/fake profile store for tests as appropriate; don't touch production data. Fix and rerun all reproducible P0/P1 issues, test repeated cleanup/input/camera/roles. If Studio or approved audio ID import unavailable, explicitly mark individual tests BLOCKED/NOT RUN and provide precise manual steps; no fabricated runtime evidence. Produce editable build/place if actual toolchain supports, README and V2 implementation report with commands, results, actual map metrics, asset manifest, changed files, limitations, and creator-only remaining steps. Do not publish.
```

## Resume after context reset

```text
Read docs/V2_IMPLEMENTATION_STATUS.md, V2_REPOSITORY_MAPPING.md, the actual current Git diff/source and full V2 kit. Determine last genuinely completed milestone with evidence, not checked boxes alone. Preserve existing successful work. Identify highest-priority unfinished/failed requirement; implement actual missing code, run available tests, fix and update status. Continue in dependency order to V2-8. Do not remake V1 or re-plan from scratch.
```

## Focused bug repair — Hunter visual leak

```text
Treat any visible Hider outside scan as P0. Reproduce with two independent Studio clients if available, Hunter and Hider in same room and clear LOS, then with accessories/tools/shadows/particles and role changes. Inspect actual rendering path, geometry and character registry, overlays and fallback, descendant listeners and scan expiry. Preserve black architectural outlines and completely suppress Hider render outside scan, fail closed, restore correct normal view for Hider/lobby. Add regression test/fixture, fix source, execute actual verification and report evidence. Never use grayscale/full-color fallback or simply claim existing behavior works.
```

## Focused bug repair — gun not registering / through-wall tag

```text
Reproduce actual hit failures in a minimal wall/door/target fixture. Trace server origin, aim, collision filters, finite checks, current character generation, inflated hit volume, first blocker and actual uninflated body LOS. Improve modest forgiveness without accepting expanded volumes through walls or giant cosmetic hitboxes. Confirm centered/edge/blocked/open doorway/two targets/moving/rapid shots on actual Roblox raycast and server ledger. Test malformed and spam requests, deadline and duplicate tags. Update real code and test evidence, do not just enlarge all parts.
```

## Focused bug repair — Scythe room mismatch / wins

```text
Treat wrong room sweep or duplicate/missing win as P0. Reproduce oriented room boundary, connector, stacked floors and movement during windup. Verify captured room, authoritative current membership, deadline, equipped weapon, atomic batch tag ledger. For wins freeze outcome, exclude forfeits and spectators, validate +1 logic, deduplicate same round receipt via atomic store update and retry uncertainty. Correct code, add tests, rerun and report actual observed results. No Robux or new paid shortcut. No fake persistence test pass.
```

## Final pre-release challenge prompt

```text
Act as a strict QA reviewer of the real V2 implementation. Try to falsify every hard requirement using the provided QA matrix. Identify TODOs/stubs, legacy 300s/five-player constants, unguarded old avatar outlines, public scan locations, hitbox through-wall false positives, duplicate input loops/weapon tools, wrong room boundaries, award replay, unauthorized Scythe, spectator active-player access, music placeholder IDs and cleanup leaks. Repair actual issues in dependency order, rerun all possible checks, prepare an honest final status (PASS/FAIL/BLOCKED/NOT RUN with evidence) and editable handoff. Do not publish. If critical tests cannot run, give exact manual steps, not a false green result.
```
