# 00 • Isolate V6 and reproduce the issue

## Read-only inventory

- [ ] Locate the actual project by editable content, project metadata, revision and release history. Check Roblox Creation in Downloads and any path the creator supplied. Distinguish a place, Rojo mapping, source tree, Git clone and instruction ZIP. Identify supported tools and the current source of truth for both code and mansion geometry.
- [ ] Respect original local projects. Read metadata without changing Git indexes, opening a live sync, modifying settings or writing generated files. For Git inspection use read-only forms such as `git --no-optional-locks status --short`. Avoid logging credential-bearing URLs.
- [ ] Inspect for V5 ownership, Angel protection, Mini conversion, HP, death handling, visual grants, practice, weapon cadence and account progression. Write down observed names and exact integration points. A fresh V4-only project needs a compatible Taunt slot, permanent entitlements, one Beast HP pool and an existing-result adapter. Keep any absent unrelated V5 features visible in the gap assessment. Never fabricate the missing place.
- [ ] If mode A, return findings in chat and stop. All subsequent tasks require build or release mode.

## Make a separate working copy

Use an unused destination outside the source and this packet. Prefer a clean independent clone of the verified upstream and matching source revision. Reconcile unpushed revisions and local project content from read-only originals by an explicit manifest including assets, package locks and map edits. Do not use worktrees, hardlinks or symlinks back to the original. If only an editable place exists, duplicate into the V6 workspace and use its supported editing workflow. Never assume an XML rebuild contains the stored map. Confirm Git root, output paths, Studio file, Rojo project paths and sync targets all resolve to V6. Exclude credentials, caches and unrelated files. Verify source manifest before and after. Record publishing automation before any push.

## Find the first failing operation

Reproduce in the independent copy before changing behavior. Start Practice with human Beast, Gun and moving bots. Use the same floor and remove legitimate slows for a controlled trial. Walk straight for five seconds, repeat with sustained shooting, then hold movement while dragging the camera through a turn and firing. Try shoot-first followed by movement. Record input identity, camera orientation, desired MoveDirection, speed modifier sources, root planar velocity, accepted shot times and frame timing. No raw personal data.

| Observed symptom | Inspect first | Prove the repair |
|---|---|---|
| Camera stops while thumb remains down | Overlay capturing touches, a high-priority action returning Sink, scripted camera, modal toggles, duplicate pan controllers | One pan owner receives deltas during hold, sign and sensitivity match control trial |
| Actor slows but camera responds | Each gun shot assigning WalkSpeed, AutoRotate, Humanoid state, root CFrame, reload or aim movement factor | Speed stack stays identical with same real statuses |
| Movement stops when a second touch begins | Last-input global flag, shared touch variable, joystick cancellation or cleanup on any release | Left thumb retains its own movement after right finger lifts |
| Frames stall about three times per second | Per-shot object creation, synchronous waits, camera recoil tweens, repeated character queries | Profiler trace with no recurring shot-bound hitch |
| Firing duplicates after respawn | Old tool activation, legacy shoot button, input service listeners, duplicate render bindings | Exactly one request stream across ten transitions |

Deliver docs/V6_MAPPING.md with source path, relevant function, baseline, changed owner, actual runtime mapping and verification method per row. Capture current V5 regressions separately. Keep observational tooling in test mode.
