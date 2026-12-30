# 07 • Responsive movement and original animation set

## Feel targets

Build a responsive arena movement feel using the existing Roblox character controller. Preserve identity of this mansion game and existing role stats. Avoid importing another game's movement scripts, animation assets, camera effects or maps. Give Hiders quick starts, controlled turns and soft landings. Let the Beast feel deliberate through stronger upper-body poses, planted feet and distinct turns without making input laggy. No new free wall jump, sprint multiplier, slide exploit or invulnerability.

Audit Humanoid movement, custom controller, AutoRotate, root constraints, network ownership and camera. Keep the current single movement writer. Measure acceleration, lateral reversal and deceleration before changing. If a correction is needed use frame-rate-independent input smoothing or the existing motor, never double-filter default analog input. Initial tuning targets are 90% requested speed within 0.12s and stopping on flat ground within 0.16s when legal. Preserve analog magnitude, normalize diagonal acceleration and use consistent normal capped speed on every axis. No dash from repeated jump or key switching. Apply reduced but controllable air steering without changing jump height or inventing flight. Keep moving platforms, ramps, stairs and ledges functional.

Use canonical speed inputs from stats plus allowed buffs. Base 16 normal Gun at all trigger states stays 16. Regular B Circle with eligible Hider becomes 20. Flash Step at 16 becomes 24 or 30 with the default active boost. Bomb slowdown, hard freeze and planting lock keep precedence. Preserve Dash trajectory, authorized Wallbreaker, Scythe motion and collision policies. No aim-induced walking slowdown. Never force the camera or change root CFrame every frame for cosmetic animation.

## Animation deliverables

| Actor | Base set | Role overlays |
|---|---|---|
| Personal lobby avatar and Hider | Relaxed breathing, start, forward walk, run, backward walk, left/right strafe, stop, jump, fall, landing, stair blend | Scream, Punch, Injector aim/throw, Dash, planting and flash placement |
| Main Beast and five looks | Guarded idle, strong stride, forward lean at speed, lateral shift, planted turn, landing compression | Gun raise and brief recoil, scythe charge/dash, Fist motion, fuel charge, passive phase ripple |
| Support | Mini shorter quicker stride, Angel idle hover and moving wings | Alert and Protect gestures |
| Bot and challenge robot | Same role-appropriate locomotion including starts and turns | Telegraph attacks through existing rules |

Use supported Animator ownership and replicating tracks according to actual rig. Check both R6 and R15 if enabled. Preserve personal proportions, feet, hands and attachment alignment. Create original authored keyframes or original procedural joint poses with a tested replication approach and bounded fallback. No fake animation IDs. Load once per character generation. Pool tracks, use an appropriate movement priority, upper-body-only action overlays and short crossfades of about 0.10–0.18s. Avoid concurrent default and custom locomotion owners. Scale stride rate to measured ground-relative planar speed, compensate for conveyors, handle near-zero without foot skating. Footfall markers are for approved sounds only. Damage and cooldowns never depend on animations loading.

Support reduced motion, limited camera recoil and stable aiming. No automatic camera bob in precision aim. Compare first-person, third-person, spectator and remote movement on two clients. Keep hidden Hider motions and shadows invisible to the Beast. Stop old tracks and connections on role or rig changes. Collect video for matched left-right turn, walking while holding Gun, stairs at 1.5×, wall exits, short Dash, Flashbang and moving bot routes. Profile at 30 and 60 FPS.
