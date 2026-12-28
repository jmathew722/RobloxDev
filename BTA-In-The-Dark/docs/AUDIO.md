# Audio

All sounds are free Creator Store audio, played by id. Nothing was uploaded. Everything is in `src/client/Controllers/SoundController.luau`.

| When | Who hears it | Asset | Creator |
|---|---|---|---|
| Wind in the background | everyone, quieter in the lobby | [Attic Wind](https://create.roblox.com/store/asset/9113203785) | ProSoundEffects |
| Shot | Seeker, flat; Hiders, from where it was fired, up to 110 studs | [Laser Zap](https://create.roblox.com/store/asset/115842676995967) | DailySoundsFX |
| Tag landed | Seeker | [Church Bell Toll](https://create.roblox.com/store/asset/87058958593472), sped up | DailySoundsFX |
| Scan | Seeker; Hiders get a lower-pitched warning | [Sonar Ping](https://create.roblox.com/store/asset/116046084124523) | DailySoundsFX |
| Last 3 seconds of hiding, and of the hunt | everyone still playing | [Countdown Beeps](https://create.roblox.com/store/asset/136924498052589) | DailySoundsFX |
| Seeker released | everyone playing | [Church Bell Toll](https://create.roblox.com/store/asset/87058958593472) | DailySoundsFX |
| You were found | that Hider | [Shock Chord](https://create.roblox.com/store/asset/1845391028) | APMOfficial |
| Your side won | everyone who had a role | [Wings of Destiny (Sting 1)](https://create.roblox.com/store/asset/120558599391303) | APMOfficial |
| Your side lost | everyone who had a role | [Evil Mind 9](https://create.roblox.com/store/asset/1846887425) | APMOfficial |

- The scan warning has no direction, so it never hints where the Seeker is.
- These sounds never tell the Seeker anything about a Hider. Roblox's own footstep and jump sounds are separate and unchanged, so a careful Seeker can hear someone running nearby.
- To swap a sound, change its id and volume in `CUES`. Players can turn sound off under Options in the lobby.
