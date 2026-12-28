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

	ScytheUnlockWins = 3,
	MeleeCooldownSeconds = 0.85,
	MeleeRange = 8,
	MeleeArcDegrees = 100,
	SweepCooldownSeconds = 40,
	SweepWindupSeconds = 0.75,
	SweepFirstDelaySeconds = 10,
	AttackRecoverySeconds = 0.25,

	VisionDistance = 65,
	HiderWalkSpeed = 16,
	SeekerWalkSpeed = 17,
	HiderMaxZoom = 12,

	-- Studio-only: lets Workspace attributes named Test_<Key> override numbers above,
	-- and Test_ForceSeeker pick the Hunter by username. Ignored outside Studio.
	AllowStudioOverrides = true,
}
