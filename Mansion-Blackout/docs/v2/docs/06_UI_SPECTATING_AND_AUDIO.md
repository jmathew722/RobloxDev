# 06 — Spectating, interface, dark mode and adaptive audio

## 1. Spectator mode
User request: if a Hider or Hunter is currently not in the round, they may spectate the Hunter or another player. A late joiner, eliminated Hider, or nonparticipant during active Hunt can use opt-in Spectate. Active Hider/Hunter cannot spectate another player. During no active round, show normal lobby with "No round to spectate"; don't leave camera detached.

### Eligibility / transitions
- Server computes eligibility from authoritative phase, roster, participant status and connection. Eligible: lobby/late joins not in locked active roster; eliminated or forfeited connected Hiders; connected nonparticipant Hunter of a previous round. Ineligible: active Hunter or active Hider in Hide/Hunt. Don't let active Hunter switch to ordinary Hider POV.
- Default eliminated Hider automatically enters spectator mode if valid targets exist, otherwise lobby/status. Other nonparticipants can opt in/out in lobby. Target roster = current active Hunter + current active Hiders, deterministic display order (Hunter, then Hiders), limited to round. No stable tracking of eliminated/forfeited target. On request server validates viewer and desired active target; client sends only target/direction and active round ID. Client camera controls never grant spectator status by themselves.
- Target can leave, reset or be tagged; reselect next valid target or exit if none. During target respawn, avoid attaching to wrong character generation; short loading screen / safe camera fallback. On phase end/new assignment, automatically exit, restore local camera, vision, UI and inputs, transition role reveal. No old spectator connections or leaked camera when a new round starts.
- UI: status "SPECTATING", target display name and role, previous/next arrows (touch-friendly) and optional target list, exit button/return lobby. Top timer and public remaining count. No weapon buttons, scan button or attack permissions. Keyboard/controller bindings isolated from gameplay. No spectating controls while active.
- Hider spectator mode: follow approved live Hider's character using Roblox CameraSubject or existing camera system; normal dark-mode world; standard limited follow camera (no free-fly/through-wall ghost cam). Respect that POV's camera rules. Restore previous subject and local visibility when switching targets.
- Hunter spectator mode: approximate Hunter first-person POV using approved Hunter character head/root and orientation or a dedicated spectator camera target. Use the **same black/white outline renderer and baseline Hider suppression** as Hunter. When Hunter has an active scan, an authorized Hunter-POV spectator may see exactly its remaining timed reveal, with private grant/expiry verification; no requesting scans and no unbounded trajectory feed. If cannot reliably replicate aim/camera orientation, document limitation as a restricted follow view (not falsely claim exact remote camera parity). Do not forward Hunter private scan to everyone. No overlay residue on target changes.
- Spectator information boundary: legitimate nonparticipants can naturally observe a Hider POV, and may communicate outside the game. Do not promise perfect prevention of collusion or exploit-proof secrecy in Roblox. Within game, no spectator target data to active players; block spectator actions/remotes from participants. If existing chat system has spectator vs active channel separation, preserve/apply supported safe routing when appropriate; don't disable safety controls or invent surveillance.
- Keep spectator player body out of active arena (lobby/staging) and no collisions/attacks. No spectator body in Hunter radius or target hitbox set.
- Safe camera lifecycle: only CameraController sets camera. Store previous local mode/subject/settings at entry; transition with explicit ownership, then restore local player's valid character (or lobby camera) on exit. Use unique generation tokens for pending character waits and avoid stale camera refs. If client respawns or CurrentCamera replaced, reapply only current valid mode.
- QA: 3 players active + late join spectator; eliminated Hider chooses Hunter/Hider; target tagged/leave; Hunter view baseline invisible; Hunter scan only valid window; invalid active player request denied; switch rapidly, round ends mid-switch, next-round role restored, no camera/input leaks, mobile controls.

## 2. UI / control layout
Keep V1 game's established theme and Hunter style. A restrained, original mansion atmosphere: charcoal/dark wood, ivory outlines, muted brass accents, desaturated blue, warm candle-like light. Use readable labels, avoid decorative filler or gratuitous animation. Main tasks immediately actionable. Do not copy another Roblox experience's interface/assets.

### Lobby
- "Waiting for players: 2 / 3 needed" below minimum; at 3+ intermission countdown and e.g. "3 / 5 ready". Clear load state and readiness if profile pending. If current hunt in progress show Spectate button (nonparticipants only).
- Display personal lifetime Wins, save status if needed, clear loadout selection cards (Gun, Scythe). A single "Selected" state. Gun always selectable at normal phase. Locked Scythe card displays requirement 3 wins and progress 0/3, 1/3, 2/3. At >=3 "Unlocked"; free select. No Robux icons/pricing.
- Optional concise role tips: Hunter blind until scan; Hider survive 3-minute hunt. Preserve existing title/branding.

### Active Hunter HUD
```
                          02:57
                  Hiders remaining 3 / 4

                   (outline world)
                        +
           proximity: SOMEONE NEARBY (only generic)

           Gun: shoot / readiness       Scan: 14s
        (Scythe alternative: Slash | Room Sweep: 28s)
```
- Top countdown in existing style. Remaining count derived from locked roster, not hardcoded 4. Circle state subtle with text/icon, not exact target markers. Crosshair crisp and small, no overbearing panels. Scan button shows READY or cooldown; separate scan reveal timer if active. Cooldown labels reconcile accepted server timestamps.
- For Gun show large primary Shoot and ready indicator. For Scythe show Slash and Room Sweep separately, with cooldown state; only equipped weapon controls visible. No old duplicate tool bar buttons.
- Desktop instructions concise, pointer/aim center. Phone/tablet primary action large within right thumb; place secondary scan/sweep nearby without blocking joystick/jump/look. Touch buttons not covered by safe area or native menus; test multiple device aspect ratios, orientation, resizing and input changes. Gamepad focus/labels clear.
- No hit marker victim location or identity outside scan. Generic confirmed tag feedback and count. During scan distinct temporary outlines, floor labels and offscreen arrows not present normally.

### Active Hider HUD / dark mode polish
```
                          02:57
                    SURVIVE THE HUNT
          [danger icon + HUNTER NEARBY only if inside]
```
- Existing third-person/normal Hider navigation. Clean dark mode: improve ambient readability, consistent dark materials, soft pool lights around doors/stairs, clear silhouette of hiding cover and route boundaries, restrained contrast and shadows. Preserve suspense; don't turn into pitch-black opaque crush or bright daylight. Avoid unnecessary fog/blur/bloom and particle clutter that hides playable geometry. Keep Hunter outline renderer unchanged.
- Update lighting in compatible way: if role-specific effects must be local, do not globally change Hunter viewport or conflict with role switching. Check device performance, no HDR overexposure or shadow-induced inability to navigate. Ensure stairs, thresholds, furniture gaps and map exits visible.
- Hider sees proximity ring when visible in normal world, local danger icon/text, subtle vignette if existing aesthetic supports it, heartbeat/music on entry. No permanent exact Hunter marker through walls, directional audio cheat, or unfair extra info.
- Use subtle scan warning and final countdown intensity. Accessibility: high contrast, readable text and noncolor-only state; reduced flashes/camera shake, music/SFX volume and optional reduced-intensity warning while retaining text feedback. Don't remove required danger indicator when muted.
- Eliminated: brief clear result then spectator view, no extra gameplay inputs.

### Results screen
Show team outcome, personal role/status, confirmed tags and forfeits as separate numbers, +1 win if eligible / no win if not, confirmed lifetime count or saving status. If unlocked just confirmed at 3 wins, show short non-monetized Scythe unlock toast once, next lobby selection. No purchase prompts. Restore lobby after results deadline, don't trap players behind modal.

## 3. Audio design: original, dramatic, adaptive
The user specifically asked for a couple more soundtracks and sound when the Hunter is close. Keep all existing original/authorized tracks that are good. Add **at least two distinct original or properly licensed new instrumental music loops** that can ship in this experience. Proximity and countdown behavior must be actual runtime logic, not merely two extra asset entries.

Do not request or recreate recognizable music from an existing film/game/artist; use original music. Use Sound plugin (if the implementing environment has it and appropriate generation is requested) for original tracks and effects. If Claude Code lacks audio generation, use only original user-provided or documented authorized assets. Never fetch a protected soundtrack or substitute an unrequested music model. Provide production briefs below; no fake Roblox IDs, no placeholders masquerading as successful integration. Creator-owned audio upload/approval may need a manual Studio/Creator Dashboard step. Respect Roblox asset permissions and content moderation.

### Original soundtrack briefs (new tracks)
**TRACK_A — "Portraits in the Dark"** — exploration/search bed. Original seamless instrumental loop, ~45–60 seconds, approximately 72–84 BPM, sparse low piano notes (original pattern), airy bowed texture, muted analog pad and very light distant ticking texture, restrained suspense with open space for footsteps/cues, no vocals, no recognizable motifs, restrained reverb. Stable dynamics and loop-friendly ending that can crossfade; no cinematic sudden climax that conflicts with gameplay. Used during normal hunt when Hider not near Hunter, optionally soft lobby variant if existing lobby soundtrack missing.

**TRACK_B — "The Closing Hall"** — pursuit/final tension. Original seamless instrumental loop, ~45–60 seconds, roughly 105–120 BPM, deep controlled pulse, bowed string ostinato (original), subtle low percussion and dark synth texture, rising tension without overwhelming cues; no vocals, no recognizable themes or sampled soundtrack. A distinct musical identity from TRACK_A, compatible tonal palette with existing approved game music. Loop edges stable; crossfade from calmer hunt ambience when danger/final-minute requires. Keep dynamic headroom.

**DANGER_STEM — "Pulse Behind the Door"** — 8–12 second seamless heartbeat/tension overlay. Close, muffled double heartbeat with restrained breathing-like abstract texture and low suspense tone; no voices, no actual heartbeat medical claim. Start/end loop at consistent rhythm; no sudden clipping. Designed for Hider proximity only. Optionally use separate gentle near-warning one-shot, not repeated every update.

**Cues:** distinct short original non-graphic effects: near entry (0.3–0.7s), Hunter generic near ping (0.25–0.5s), scan activation (0.5s), scan warning (0.4s), accepted gun discharge (0.15–0.3s), confirmed tag (0.25s), Scythe slash (0.4–0.6s), room sweep telegraph (0.75s) and cast tail (0.5s), last seconds cue if helpful, round results win/lose/abort. Keep cues audible across music, non-jarring and non-realistic, no excessive layering.

### Sound catalog / source manifest
Use existing Roblox Sound assets and SoundGroups (or the project's current supported audio objects) and explicit asset manifest. Fill actual approved asset IDs, not invented strings.
| Key | Role | Asset status | Loop / target |
|---|---|---|---|
| ExistingLobby | all lobby | verify existing authorization | loop |
| PortraitsInTheDark | calm Hider hunt | **import required if not already generated/uploaded** | 45–60s |
| TheClosingHall | tense/final Hider hunt | **import required** | 45–60s |
| PulseBehindDoor | Hider proximity stem | **import required** | 8–12s |
| NearEnterHider | Hider only | verify/original import | 0.3–0.7s |
| NearEnterHunter | Hunter only | verify/original import | short generic ping |
| HunterSearchBed | Hunter | keep existing or approved optional bed | loop low |
| ScanUse / ScanWarning | Hunter / active Hider | verify or import | one-shot |
| GunFire / ConfirmTag | accepted action / relevant client | verify or import | one-shot |
| ScytheSlash / SweepWindup / SweepEnd | recipient/context appropriate | original import | one-shot |
| RoundWin / RoundEnd | result | verify/original import | one-shot |

For each asset record: key, filename/source path, generation/source/license, length, loop status, asset ID after owner upload, experience permission verified, playback test result. Keep original masters or source references and attribution; don't use audio ripped from existing games, famous tracks, or copied titles. Add Studio import instructions: owner uploads permitted assets via current Roblox Creator dashboard/Studio workflow, grants experience permission where required, records real IDs in catalog, sync/test in private place. No automatic upload/publish/spending without authorization. If no actual audio IDs exist for new files, leave manifest clearly **BLOCKED: asset import**; runtime must avoid missing-ID spam/crashes, log once and use authorized existing bed/fallback silence, not claim completed new soundtrack integration. Complete code and prompt user only for exact asset import step.

### Adaptive mix state machine
AudioController uses authoritative RoundController signals, local viewer role, ProximityState, remaining time derived from server deadline. Do not run separate proximity detector or send positions for audio. One base music bus plus optional heartbeat stem + cue bus; SoundGroups for Music, Danger, SFX and UI (preserve existing volume controls). Use TweenService or supported smooth gain transitions; cancel older fades with generation tokens.
| Game state / condition | Base bed | Danger stem / cue |
|---|---|---|
| Lobby / no round | existing lobby ambience | off |
| Hide grace | quiet eerie bed | off |
| Active Hider >60s, not near | calm music rotation incl. Track A + existing authorized tracks | off |
| Active Hider inside circle | Track B or compatible tense bed, crossfade ~1s | entry stinger once; heartbeat starts |
| Active Hider close tier | maintain tense bed | heartbeat volume/pulse rises modestly; no repeated one-shot each tick |
| Active Hider exits >R+margin | revert to appropriate time bed, fade ~1s | fade heartbeat out, no restart spam |
| Active Hider <=60s | high tension Track B regardless of proximity | heartbeat only during own near state |
| Active Hider <=15s | maintain intense bed, subtle rising/final countdown cue once | danger stem only if near, avoid over-volume |
| Active Hunter | existing search bed low / restrained (keep spatial navigation readable) | generic near ping on aggregate near transition; no bearing/distance music encoding |
| Spectator following Hider/Hunter | optional neutral low bed or selected POV mix | no private target-location cues; if POV presentation allowed, only approved view |
| Eliminated/results/abort | fade hunt/danger promptly; appropriate short result cue | off |
| Cleanup/role switch | fade/reset/cancel old layers | stop all old loops/markers |

Choose priority in order: cleanup/results > no active role / spectator > final countdown > final minute > proximity > normal hunt. Proximity modifies Hider danger stem even under final-minute priority. Avoid restarting same track when multiple flags update; maintain current track identity and playhead if feasible; switch only when desired state changes. Rotate approved calm tracks without immediate repeats; if only one calm track available, use it without errors. Preserve V1's audio unless unauthorized/broken. New Track A and B should genuinely be heard during ordinary gameplay; test transitions.
- Hider proximity event uses server confirmed per-recipient state, sound local to that player. A same-floor through-wall near alert can still increase tension without exact direction; no 3D spatial origin attached to hidden Hunter needed for this cue. Default proximity layer is non-positional.
- Use moderate starting volumes (relative gains configurable, e.g. music ~0.35, danger ~0.35, cues ~0.55 in their own groups) and profile real mix; avoid clipping/loud stingers, SFX navigation remains audible. No guaranteed absolute loudness without reviewing actual assets. Keep mute/volume settings and text alternatives.
- Hunter weapon cues must not expose hidden Hider positions, voices or directional hits beyond approved gameplay. Preserve existing world sounds only if consistent with strict visual rule; be careful not to add unintended exact hidden-location pings. Scythe windup recipients same room per server, no global target reveal.
- Cache/create sounds once per role session or reuse bounded pool; don't instantiate sounds every heartbeat tick or gun spam. Stop/fade and destroy as appropriate on role/round/character transitions; handle unavailable asset with clear diagnostic.
- Test with actual sound assets in Studio: tracks audible to correct role, near cue only on entry, 2 Hiders have separate per-client mix, no stacking after repeated radius crossing, final 60/15 transitions, scan/room sweep cues, muted audio visual indicators, late join, results, spectator switch, role change, repeated rounds. No claims of listening to assets not imported.
