# 02 • Mobile right-side hold and drag

## Remove the conflict at its source

- [ ] Find all phone Gun button creation and legacy action handlers. Remove only the touch Gun button and its input interception. Check ContextActionService auto-buttons, Tool.Activated and touch-tap fallbacks. Keep the same equip flow, aim feedback, desktop mouse, gamepad trigger, mobile jump, scan, activated powers and other weapons.
- [ ] Observe touches alongside the camera. Never create a full-screen transparent button, take modal focus, suppress thumbstick gestures globally or route camera input through the shooter. Never write CurrentCamera.CFrame in a second independent pan loop.
- [ ] With Roblox default camera, observe UserInputService.TouchStarted, TouchMoved and TouchEnded passively. Preserve default pan. With an existing custom camera, route the owner's deltas through its existing input function exactly once. Confirm UI handling with actual gameProcessedEvent traces. Exclude handled UI in all cases. If a custom camera marks its own touches processed, reuse its explicit gameplay eligibility instead of globally ignoring processed input.

## Input coordinates and eligibility

Measure the visible play area using one consistent pixel system. Resolve inset handling once for the chosen ScreenGui and hit testing. Use camera ViewportSize, safe areas and actual interactive rectangles, not a fixed phone width. Center split belongs to the right side at x ≥ left + width / 2. Recompute on orientation, viewport or safe-area changes. Test both notches, tablet and hybrid laptop. Do not subtract the top inset twice.

At initial contact require active local main Beast with Gun, alive and equipped in Hunt, touch input, no modal/text focus or system menu, and an available contact in the right half. Exclude thumbstick, jump, chat, buttons, joystick, console keyboard, scroll regions and interactive overlays. Classify by the real control bindings and bounds. Decorative HUD, static reticle and the Flashbang mask must pass through. A touch that began on a control or left half stays ineligible until lifted, even if dragged right.

## Gesture state machine

| State | Event | Operation |
|---|---|---|
| Idle | Eligible contact begins | Save the InputObject itself as owner, active generation and monotonic start time. Pan available immediately. Go to Pending |
| Pending | Same contact moves | Preserve pan and hold timer. Never require a still finger |
| Pending | Released before 140 ms | Clear owner, no shot. A brief swipe remains camera-only |
| Pending | Still held at 140 ms | Submit first shot using current camera aim. Go to Firing |
| Firing | Position changes | Pan once via camera owner. Never stop simply because it crossed the split |
| Pending or Firing | Different finger begins or ends | Keep original owner. No duplicate pump, no stealing or cancellation |
| Firing | Owner ends or cancels | Stop repeat immediately. No automatic transfer to another held finger |
| Any | Modal opens, focus lost, weapon/role changes, elimination, camera replacement, rotation or match exit | Invalidate local generation, clear owner and pending repeat. Require a fresh valid touch |

Do not cancel for a visual flash or ordinary aim motion. Start slide-over buttons only on an appropriate new press, never from the held owner crossing a control. Use the input end event even when gameProcessedEvent becomes true at lift. Observe Cancel as well as End. Bind once per controller lifetime. On reset disconnect listeners and remove render callbacks by their own names only.

## Verify independently

Log only temporary debug values. On a real phone, start walking on the left, press and drag right for five seconds, fire through a turn, jump with a third finger, keep walking after right release, then reverse touch order. Walk and turn when the world is blacked out. Compare camera yaw for the same physical drag before and during firing. Investigate any swallowing of deltas or doubling of yaw. Show evidence for a short swipe with zero shots and a long hold with one stream. Studio mouse simulation cannot prove simultaneous touch handling.
