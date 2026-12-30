# 04 — Angel visual redesign and wing animation

## Direction
Make the existing Angel distinctive and polished: two balanced wings with layered, sculpted feather silhouettes, restrained luminous edges, and elegant animation. Maintain existing brightness, visibility rules, skin identity and general presentation. This is a cosmetic upgrade, not a new Angel power.

- Inspect current Angel avatar, wing attachment, rig and visibility. Reuse existing rig/approved textures/materials, creating original geometric feather groupings if no suitable mesh exists. Do not depend on unverified marketplace IDs or copyrighted game assets.
- Build left/right mirrored wings with a clear root, mid section, primary and secondary feather group. Use coherent ivory/silver or the existing Angel palette; preserve existing glow intensity and global exposure. Add subtle color variation/edge definition, no bloom changes or newly revealing lighting.
- Design compact folded idle, open cruising flight, bank/turn and slow-flight glide poses. Animate with existing AnimationController/Motor6Ds or lean tween/spring interpolation; transitions should feel intentional, not constantly jitter.
- Both wings stay attached across avatar/rig changes, remain proportionate and avoid head/camera obstruction. Use bounded animation transforms and avoid giant invisible hitboxes. Cosmetic parts are noncolliding, massless, nonqueryable, not pathfinding blockers, and do not alter flight physics.
- Preserve role visibility: render wings only to allowed viewers, not through blackout or across hidden actor-information boundaries. Keep any spectator-specific visibility behavior.
- Use one rig instance per Angel, reuse tracks and attachments, cleanup on role end/respawn. Reduce decorative secondary animation/particle count under low quality; silhouette and functional role feedback must remain.
- Inspect actual Studio at multiple distances and screen sizes, idle/flight/slow/turn/transition. Verify before/after brightness and normal movement speed unchanged. If Studio unavailable, document pending visual review rather than claiming it looks right.
