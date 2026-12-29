--!strict
-- Every balancing number lives here. The server enforces them; clients only display them.

return {
	GameName = "MANSION: BLACKOUT",

	MinPlayers = 3, -- a round starts once this many are ready
	MaxPlayers = 5, -- most in one round, Hunter included; also the server size on Roblox
	IntermissionSeconds = 15,
	HideSeconds = 20,
	HuntSeconds = 180,
	ResultsSeconds = 8,
	RespawnSeconds = 3,

	ScanCooldownSeconds = 20,
	ScanRevealSeconds = 3,

	ProximityRadius = 20,
	ProximityCloseRadius = 10,
	ProximityExitMargin = 2,
	ProximityVertical = 8,

	GunCooldownSeconds = 0.3,
	MaxShotDistance = 90,
	HitboxInflation = 0.75,
	HitboxMaxRadius = 2.5,
	AimAssistLateral = 2,

	MeleeCooldownSeconds = 0.85,
	MeleeRange = 8,
	MeleeArcDegrees = 100,
	SweepCooldownSeconds = 40,
	SweepWindupSeconds = 0.75,
	SweepFirstDelaySeconds = 10,
	AttackRecoverySeconds = 0.25,

	-- The Beast's circle classes. Boost: faster while anyone is inside. Freeze: whoever enters is held.
	CircleSpeed = 1.25,
	FreezeSeconds = 2,
	FreezeImmunitySeconds = 6, -- after thawing; a new freeze also needs a new entry

	ContactChecksPerSecond = 20, -- the Fist
	ContactTolerance = 0.15,

	WallbreakerSpeed = 2, -- replaces the circle's speed, never multiplies it
	WallbreakerSeconds = 5,
	WallbreakerCooldownSeconds = 45,
	WallbreakerFirstDelaySeconds = 10,
	WallbreakerMaxBreaks = 24,
	WallbreakerReach = 3,

	WheelEvery = 3, -- completed rounds between free wheel spins
	WheelSpinSeconds = 3,

	-- The Ice Beast game pass (10 Robux). 0 means "not set up yet": the shop shows it as unavailable.
	IcePassId = 0,
	IcePassPrice = 10,

	VisionDistance = 65,
	HiderWalkSpeed = 16,
	SeekerWalkSpeed = 17,
	HiderMaxZoom = 12,

	-- Studio-only: lets Workspace attributes named Test_<Key> override numbers above,
	-- and Test_ForceSeeker pick the Hunter by username. Ignored outside Studio.
	AllowStudioOverrides = true,
}
