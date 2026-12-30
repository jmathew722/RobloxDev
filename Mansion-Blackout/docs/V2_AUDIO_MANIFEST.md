# Audio manifest

Source of truth: `src/shared/AudioManifest.luau`. Every asset is a free Creator Store upload. **None is an original composition**; the music and heartbeat are from the APM library that Roblox licenses for use in experiences.

| Key | Asset ID | What | Loops | Loaded in test |
|---|---|---|---|---|
| Calm1 | 1841135312 | APM "Secret Sleuth", 62 s | yes | yes |
| Calm2 | 1843682833 | APM "Submission", 118 s | yes | yes |
| Tense1 | 112905372165942 | APM "Cinematic Tension 15 A", 196 s | yes | yes |
| Tense2 | 86457708563986 | APM "Cinematic Tension 10 A", 200 s | yes | yes |
| Heartbeat | 9043365842 | APM "HEARTBEAT 02 96BPM", 60 s | yes | yes |
| Slash | 9119421596 | Pro Sound Effects whoosh, sped up | no | yes |
| SweepCharge | 9119421599 | Pro Sound Effects whoosh, slowed | no | yes |
| Shot | 115842676995967 | carried over from V1 | no | yes |
| Scan, ScanWarning, NearStinger, HunterPing, FinalSeconds | 116046084124523 | one sonar sound at different speeds | no | yes |
| TagConfirm | 1839884744 | carried over from V1 | no | yes |
| Countdown, Release | 136924498052589, 1839895012 | carried over from V1 | no | yes |
| Tagged, Win, Lose | 1837950656, 120558599391303, 1837950639 | carried over from V1 | no | yes |

"Loaded" means the asset reported ready with a length on three Studio clients. **The new mix has not been listened to by a person.** Volumes, loop points and whether the tracks suit the mood need your ears.

States: lobby and hiding (calm, quieter), hunt (calm), Hider inside the circle (tense plus heartbeat), last 60 s (tense), last 15 s (warning cue), results (music off). The two calm and two tense tracks alternate by round. Layers crossfade over 1 s.

## V5

The Taunt Role and duel cues (Scream, Punch, PunchHit, Hurt, Throw, Jab, MiniBorn, Alert, AngelBorn, Shield, RobotAim) are sounds from the table above at other speeds. An original scream, made in code with no recordings, is in `assets/audio/scream.wav`; see [V5_RELEASE_REPORT.md](V5_RELEASE_REPORT.md) for whether the game uses it.
