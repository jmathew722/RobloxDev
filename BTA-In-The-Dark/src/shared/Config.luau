--!strict
-- Every balancing number lives here. The server enforces them; clients only display them.

return {
	GameName = "BTA IN THE DARK",

	MinPlayers = 3, -- a round starts once this many are ready
	MaxPlayers = 5, -- most in one round, Seeker included; also the server size on Roblox
	IntermissionSeconds = 15,
	HideSeconds = 20,
	HuntSeconds = 300,
	ResultsSeconds = 8,
	RespawnSeconds = 3,

	FireCooldownSeconds = 1.25,
	MaxShotDistance = 90,

	VisionDistance = 65,

	ScanCooldownSeconds = 20,
	ScanRevealSeconds = 3,

	HiderWalkSpeed = 16,
	SeekerWalkSpeed = 17,
	HiderMaxZoom = 12,

	-- Studio-only: lets Workspace attributes named Test_<Key> override numbers above,
	-- and Test_ForceSeeker pick the Seeker by username. Ignored outside Studio.
	AllowStudioOverrides = true,
}
