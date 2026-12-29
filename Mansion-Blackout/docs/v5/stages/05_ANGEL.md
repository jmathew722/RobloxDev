# 05 | Angel, flight and protection

## Hider phase

The Angel purchase is permanent. A Hider equipped with Angel gets one Arm button. Check proximity against the actual main Beast's server-side circle at the instant of activation. Reuse V4 same-floor entry distance, nominal 20 studs, instead of the larger exit hysteresis margin. A Mini cannot satisfy this check. Reject a remote in lobby, while frozen, outside range, during a duel or after the deadline. Invalid requests consume nothing.

On success start one activation window [now, now+15s). Show a countdown on the button and an original feather glint visible only to eligible viewers. Leaving the area after arming does not cancel the time. One accepted arm per round is the proposed default. On expiry remain an ordinary Hider and mark the charge spent. Use exact server times. A valid Beast attack at 14.999s qualifies. The same attack at 15.000s does not. Timeouts, reset, falling out of bounds, disconnect and admin actions cannot create Angels.

## One tag function

All Gun hits, Scythe dash contacts, room sweeps, Fist touches, Flame threshold events, bot attacks and any existing playable damage path must use a common resolver. Find direct Humanoid.Health assignments and remove independent gameplay kill paths. Preserve unrelated environmental recovery. Use this order for every target in a hit batch.

1. Check current main Beast cause, valid attacker, round, active Hunt, strict deadline, actual map, current generations and living Hider status.
2. A shield active at the server contact instant rejects the tag. Do not consume an Angel window or queued elimination. Clear stored flame exposure. Active hazards require fresh valid evaluation after immunity ends.
3. If armed in the legal interval, record a confirmed Beast tag, move this Hider to Angel support, clear the mortal body from hit detection and decrement the living count. Perform this before automatic respawn, spectator or terminal handling. Only active Angels get remote permissions for location and protection.
4. A normal Hider becomes eliminated as before. A duplicate contact does nothing. Evaluate the last living Hider once after the whole batch. If no living Hider remains, resolve the result immediately. Angels cannot play indefinitely by protecting each other.

## Flight and visibility

Build an original spectral version of the player's character with paired feather or light wings animated continuously. Flap on acceleration and settle during hovering. Preserve readable motion without screen flashes. Use an approved rig animation or original procedural joint motion on a compatible rig, with no missing asset IDs. Movement control includes planar steering, up/down and precision movement on phone, controller and keyboard. A comfortable follow camera is essential. Keep the player's view upright, damp camera movement and honor reduced-motion settings.

Take the stated top speed literally at 23× ordinary Hider base, equal to 368 studs/s if base is 16. Define a separate flight controller with continuous analog input, short acceleration, fine-control mode and an immediate hover brake. Never add Scream or Hunter stat multipliers. Use per-actor collision groups or a bounded logical flight proxy. Phase through interior walls and objects while enforcing an authored 3D play volume including vertical limits. Sweep to the nearest allowed boundary, clamp each movement segment, and reject client teleports to lobby, outside world or any other encounter. Never disable global map collision or destroy walls. If a model leaves bounds safely return to last valid in-arena position. Test at high latency and low frame rate. If this top speed proves uncomfortable, document measured results and propose alternate settings without silently replacing 23×.

The Angel alone gets live location markers for every active participant in its encounter, main Beast, Mini, Hiders, bots and other Angels included. Exclude lobby players, separate King arenas, departed actors and ordinary spectators. Use private bounded updates or already-replicated positions with correct local rendering, remove immediately at role exit. Do not pass this omniscient overlay to a Beast or ordinary spectator. Prevent other views from learning secret locations from wing trails, markers and target lines. The Angel cannot use weapons, punch, body-block, trigger proximity or contact, be a Mini target or advance a challenge separately. 

## Protect

Proposed support circle radius 18 studs in 3D, centered on the Angel. Show the circle and one candidate highlight in the Angel's local world. An Angel can interact through an interior wall as long as the living target is within the actual 3D radius. Optionally cycle eligible allies using a controller selection. On one click use the selected living allied Hider, falling back to the nearest eligible ally in range if there was no explicit selection. If the chosen ally became invalid, show a brief reason rather than silently spending on someone else.

Server checks round, current Angel, target identity, team, radius, target generation, cooldown and current immunity. No retroactive resurrection. Empty, out-of-range, dead, already protected or transformed targets are invalid and do not trigger a cooldown. Accepted cast creates a shield [t,t+5s), ready again at t+35s. A cast at t=10 expires at 15 and is ready again at 45. Allow an Angel to protect before the actual hit. Do not force an unknowable “about to die” prediction. Keep immunity if the Angel moves away or the ally leaves the radius during the five seconds. Clear at role change or round end. Prevent simultaneous recasts stacking or extending immunity on an already shielded Hider. A second Angel may cast once the first shield expires.

The target gets a brief original protective wing effect and contextual countdown. Suppress target-specific visual effects for unauthorized Beast views. Protected Hiders may move and use their own abilities. Protection prevents gameplay death, including all scripted lethal hazards in the arena. Recover a shielded fall to a safe valid surface. It does not stop the match timer, consume an incoming projectile as an attack against the Angel, prevent voluntary forfeit, cancel freeze, or invalidate an authorized reveal. A continuous Fist overlap must be checked again on expiry. A Flame tag requires fresh exposure after protection. A blocked single-use hit cannot be replayed.

## Failure recovery and cleanup

Tear down flight controls, any force or constraints, bound volume, markers, wings, animation tracks, movement modifiers and all private observer connections on role end or map teardown. Restore actual account character using the existing spawn owner. Invalid wing models may fall back to original simple animated feather geometry. Flight and permission state must remain coherent even if cosmetic loading fails. Test simultaneous Angels, protected armed ally, dead ally at click, role transitions during shield, and no-survivor resolution.
