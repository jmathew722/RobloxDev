# 02 • Required mobile movement and weapon repair

## Fix the actual obstruction

Trace right-side touch from UserInputService or the existing control controller through UI selection, pan, weapon activation, movement modifiers and camera animation. Inspect full-screen transparent buttons, UIActive state, modal captures, priority actions that sink input, repeated Tool.Activated calls, per-shot AutoRotate or WalkSpeed writes, direct root orientation, forced zoom and synchronous loading. Fix the first conflicting owner. A shot must not force aim mode, lock a thumb, suppress normal speed, restart a blocking animation or take over camera yaw.

Remove the mobile primary Shoot button and its hidden interaction region. Observe the existing pan stream passively. Never build an invisible half-screen button. For default Roblox camera, let it continue to receive pan input. With a custom camera reuse its single existing delta path. Handle actual processed UI and system input, distinguishing custom gameplay pan from menus. Use the current viewport, actual GUI insets and safe areas in one coordinate space. The free right half starts at its midpoint. Exclude Jump, ability controls, chat, thumbstick, inventory, scroll areas, system menus and text focus. Decorative effects and blindness masks are pass-through.

## Gesture contract

1. Eligible living main Beast in active Hunt, active primary equipped and no owning touch. Capture the specific InputObject that began in free right-side gameplay. Keep left movement independent in either start order. Only a new valid press may claim the trigger.
2. Moving the owner immediately rotates the camera. At 140 ms of continuous contact start primary fire even while dragging. Short swipes pan only. Crossing left later does not cancel. A touch beginning on a control or on left never turns into a trigger. Additional fingers do not replace the owner.
3. While held update the current reticle ray after camera movement. Read the center or existing crosshair, never aim at the thumb coordinates. Handle once per frame locally and transmit only bounded action updates required by the active weapon. Do not call a fresh attack loop on every movement event.
4. Stop on that contact's End or Cancel even over UI. Release of another finger cannot stop it. Clear trigger on focus loss, rotation, controller swap, menu, loadout, role change, death, results or respawn. No automatic transfer to already held fingers. Fresh press required. Remove legacy handlers to prevent double submission.
5. A V6 blackout hides the world, while legal movement and weapon input still work. No auto-aim or tracking information. Keep visible ability buttons usable with another finger and suppress accidental trigger when pressing them. New right-side presses still work under blackout.

## Per-weapon mapping

| Equipped weapon | Right-side hold | Release and secondary |
|---|---|---|
| Gun | One shot at eligibility, then one per full second using current aim | Stop new requests immediately. A previously launched bullet continues |
| Scythe | Existing forward dash on eligible hold and each ready 2s interval. Use current direction | No delayed new dash after lift. Preserve the separate approved room-sweep ability button |
| Flamethrower | Hold starts existing 3s charge, then consumes fuel at established rate | Early release cancels charge. Stop flames on lift. Retain existing fuel and 5s full recharge rule |
| Fist | Passive contact continues without a primary press | Free pan only. No manual punch |
| Flash Step | Passive wall passage, 1.5× speed and enhanced environment | Free pan only. No attack, projectile or weapon damage |

Keep existing immediate mouse and gamepad equivalents aligned with weapon timing. A hybrid device may have one active attack stream. No cooldown reset by alternating devices. The active server owner must bound an abandoned continuous input and invalidate it immediately on role loss.

## Proof

Use three matched flat five-second walks on a phone, with and without holding fire. Compare median displacement within 5% with identical buffs and direction. Test turning separately against a matched pan gesture. Capture same-finger aim during sustained shooting, joystick retained on release, third-finger Scan and rapid switches between Gun and passive Flash Step. Profile at 30 and 60 FPS. Include physical phone evidence separately from emulator results. Repeat after stage 07 and on the final build.
