# 00 • Baseline, isolation and reproduction

## Read-only inventory

Locate the latest actual game under the supplied path. Distinguish instructions, source, Studio place and old exports. Verify which map models, animations and code ship from which source. Observe package locks, current build tools, branches, deployment automation and Studio mapping. Use non-mutating Git inspection such as `git --no-optional-locks status --short`. Do not print credential-bearing URLs or load a live sync against the original.

| Trace from actual entry point | Capture | Failing symptom to look for |
|---|---|---|
| Touch → camera → held action → server | All input contexts, legacy Tool hooks, callbacks, release and cancellation | Blocked pan, left movement reset, stuck firing, duplicate inputs |
| Gun / Injector → impact | Origin, aim transforms, query filters, time step, range, widening, HP | Wall penetration, inconsistent shot preview, old rate |
| Lobby → head start → Hunt | Actor lock, bots, gates, status, clock and death hooks | Two overlapping clocks, early shot or late release |
| B Circle and Scan | Enter/leave detection, old cooldown, viewer-specific reveal grants | Arrow becoming a tracking channel |
| Cosmetics and progression | Boolean unlocks, game pass ownership, skin replacement rolls, receipts and saves | Missing backfill or repeated item creation after trading |
| UI and assets | Existing appearance rig, hidden state, HUD layers, current approved art | Unrestorable button, avatar leaks or missing permissions |
| Challenge runtime | Supported modes, permissions, admin preview, encounter IDs, reward flags | Cross-match progress or unauthorized grant |

Mode A returns these findings in chat and stops here.

## Independent working copy

Use a new destination outside the original project and packet. Prefer a full separate clone of the actual verified revision, then reconcile local-only modifications and necessary assets from an explicit manifest. Avoid linked worktrees, hardlinks, absolute paths and symlinks back to original. If only a place exists, duplicate the complete editable place and use a supported workflow on that copy. Never generate a new empty project over the production target. Confirm build outputs, Studio auto-save and sync point to the V8 copy. Keep secrets, user data and unrelated edits out. Verify original manifest again after release.

## First controlled reproduction

Use a human Gun Beast against moving Practice Hiders in a flat hallway with a thin wall and a doorway. Record displacement over five seconds with and without firing, attack and accepted shot times, touch identities, camera yaw, movement modifiers and frame cost. Repeat in opposite touch order. Capture one shot aimed at a target behind the wall and a current Injector throw that misses the indicated mark. Record V7 visuals at a matched lobby camera, three mansion landmarks and all skin inventory views. Use isolated profile fixtures for both earned and paid unlocks. Save the actual observed baseline, including missing capabilities.

Create docs/V8_MAPPING.md, docs/V8_STATUS.md and docs/V8_TEST_RESULTS.md. List actual first-party owners and functions. Do not assume V7 tasks ran merely because a specification exists. Preserve unrelated differences. Identify the minimum compatible dependencies for V8 before moving on.
