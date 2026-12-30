# 08 — Input, single HUD bar, networking and cleanup

## Single bottom-center flamethrower bar
Only display when flamethrower equipped, role eligible and HUD visible. One simple horizontal bar at bottom center above mobile safe area; no duplicate gauges, giant overlays or extra buttons. Use color and minimal accessibility-readable status text inside/near same bar:
- Idle: empty, “Hold to charge”
- Charging: fills 0→100% over 2s, “Charging”
- Firing: full→empty over 7s, “Fire” or time remaining
- Release required: empty, “Release to recharge”
- Interrupted: returns to authoritative idle/release state.
Use existing design language, anchor point center-bottom, scale with viewport and keep out of movement controls. The bar itself is informational, not a second trigger. If HUD is hidden, attacks still work as existing controls allow; restore accurate bar state on show. No color-only distinction; use compact state label and fill direction.

## Input
- Mobile: a held touch on the right attack region starts charge without repeated tap. Respect existing look gestures and existing shoot input behavior. Define ownership of trigger touch ID, prevent movement-side touch or UI interaction from starting attacks, and allow camera aim while holding per existing control style. Release/cancel owned touch ends input even if it moves off region. Handle multi-touch, GUI processed events and device focus loss; do not prevent camera movement gratuitously.
- Desktop: preserve existing mouse attack binding (hold); gamepad preserve assigned trigger; no new key required. Use existing input router, context binding lifetime only while correct role/weapon.
- If hold continues after expiry, require release and re-press; don't get stuck after touch cancel, rapid swap or UI toggles. Server receives transitions, validates them; HUD can predict charge start but correct to server timestamps and stop stale FX immediately.
- Audit remotes and replication across multiple clients; late packets, retries, stale activation IDs, spectator transition, character replacement, and round changes must not leak damage or UI. Ensure Seeker sees own colored weapon/stream without changing global vision, Hider sees non-owner world fire, and spectators see only allowable views.
- Verify all V8 controls and inventory, existing mobile shoot buttons for other weapons, Pulse and proximity circles, Dash/Sweep readiness, round result UI, shop and skin changes, NPC fill behavior and spectator options remain functional. No new persistent data writes for ProBots.
- Optimize instance/task counts and pathfinding budget; no unbounded loops, event listeners or per-render network traffic. Check repeated rounds and mobile representative settings.
