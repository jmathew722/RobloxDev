--!strict
-- Every sound the game uses. All are free Creator Store assets; none is original work.
-- docs/V2_AUDIO_MANIFEST.md records where each came from and what was checked.

export type Cue = { id: number, volume: number, speed: number?, stop: number? }

local LASER, SONAR = 115842676995967, 116046084124523

local Manifest = {}

-- Looping layers. They all run the whole time; the game only changes their volume.
Manifest.loops = {
	-- the two calm tracks take turns from round to round
	Calm1 = { id = 1841135312, volume = 0.22 }, -- APM "Secret Sleuth"
	Calm2 = { id = 1843682833, volume = 0.2 }, -- APM "Submission"
	Tense1 = { id = 112905372165942, volume = 0.28 }, -- APM "Cinematic Tension 15 A"
	Tense2 = { id = 86457708563986, volume = 0.28 }, -- APM "Cinematic Tension 10 A"
	Heartbeat = { id = 9043365842, volume = 0.45 }, -- APM "HEARTBEAT 02 96BPM"
} :: { [string]: Cue }

Manifest.cues = {
	Shot = { id = LASER, volume = 0.55 },
	TagConfirm = { id = 1839884744, volume = 0.7 },
	Scan = { id = SONAR, volume = 0.6 },
	ScanWarning = { id = SONAR, volume = 0.5, speed = 0.75 },
	NearStinger = { id = SONAR, volume = 0.35, speed = 0.5 }, -- a Hider enters the circle
	HunterPing = { id = SONAR, volume = 0.4, speed = 1.6 }, -- the Hunter: someone is near
	FinalSeconds = { id = SONAR, volume = 0.55, speed = 0.62 },
	Dash = { id = 9119421596, volume = 0.6, speed = 2.4 },
	FlameCharge = { id = 9119421599, volume = 0.45, speed = 0.45 },
	Flame = { id = 9119421596, volume = 0.4, speed = 1.1 }, -- again and again while it burns
	SweepCharge = { id = 9119421599, volume = 0.7, speed = 0.8 },
	Smash = { id = 9119421599, volume = 0.75, speed = 1.7 }, -- the Wallbreaker breaks something
	Freeze = { id = SONAR, volume = 0.5, speed = 2.2 },
	-- Taunt Roles and the King's Challenge: the same sounds at other speeds until they have their own.
	Scream = { id = 9119421596, volume = 0.9, speed = 3.4 },
	Punch = { id = 9119421596, volume = 0.4, speed = 3 },
	PunchHit = { id = 1839884744, volume = 0.6, speed = 1.3 },
	Hurt = { id = 9119421599, volume = 0.7, speed = 2.2 },
	Throw = { id = 9119421596, volume = 0.45, speed = 2 },
	Jab = { id = SONAR, volume = 0.5, speed = 2.8 },
	MiniBorn = { id = 9119421599, volume = 0.7, speed = 0.6 },
	Alert = { id = SONAR, volume = 0.6, speed = 1.3 },
	AngelBorn = { id = SONAR, volume = 0.6, speed = 1.9 },
	Shield = { id = SONAR, volume = 0.55, speed = 1.7 },
	BombSet = { id = 9119421599, volume = 0.5, speed = 1.2 },
	Blast = { id = 9119421599, volume = 0.8, speed = 0.5 },
	FlashSet = { id = SONAR, volume = 0.45, speed = 1.45 },
	FlashPop = { id = 9119421596, volume = 0.5, speed = 1.6 },
	Katana = { id = 9119421596, volume = 0.55, speed = 2.8 }, -- the Samurai's sword leaves the sheath
	ArmorCrack = { id = 9119421599, volume = 0.65, speed = 2.6 },
	Caltrop = { id = SONAR, volume = 0.45, speed = 3.2 },
	BlackSlash = { id = 9119421596, volume = 0.6, speed = 0.9 },
	BlackHit = { id = 9119421599, volume = 0.65, speed = 0.7 },
	Stomp = { id = 9119421599, volume = 0.85, speed = 0.8 }, -- a Downward Smash lands
	Fizzle = { id = 9119421596, volume = 0.3, speed = 0.8 },
	RobotAim = { id = 136924498052589, volume = 0.25, stop = 0.4 },
	Countdown = { id = 136924498052589, volume = 0.3, stop = 2.9 }, -- beeps at 0, 1 and 2 s
	Release = { id = 1839895012, volume = 0.6 },
	Tagged = { id = 1837950656, volume = 0.6 },
	Win = { id = 120558599391303, volume = 0.5 },
	Lose = { id = 1837950639, volume = 0.6 },
} :: { [string]: Cue }

return Manifest
