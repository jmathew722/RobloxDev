--!strict
-- Every balancing number lives here. The server enforces them; clients only display them.

return {
	GameName = "MANSION: BLACKOUT",

	MinPlayers = 3, -- a round starts once this many are ready
	MaxPlayers = 5, -- most in one round, Hunter included; also the server size on Roblox
	IntermissionSeconds = 15,
	HideSeconds = 10, -- the head start
	HuntSeconds = 180,
	MapWaitSeconds = 8, -- longest a player is held still while the house loads on their device
	ResultsSeconds = 8,
	RespawnSeconds = 3,

	ScanCooldownSeconds = 10, -- from one accepted scan to the next; the first is ready when the hunt starts
	ScanRevealSeconds = 3,

	ProximityRadius = 20,
	ProximityCloseRadius = 10,
	ProximityExitMargin = 1, -- leaving takes this much more than entering
	ProximityVertical = 8,
	DarkLordTrophies = 30, -- the price of the Dark Lord with the Red Crystal
	TradingEnabled = true, -- false stops new trades; ones already under way are still finished
	EntrySeconds = 3, -- how long the Beast sees which way somebody came into its circle

	GunCooldownSeconds = 1, -- one shot a second, for everybody who has the gun
	GunEarlySeconds = 0.35, -- a request this early waits its turn, so network jitter loses no shots
	GunBulletSpeed = 120, -- studs per second: a shot has to get there
	MaxShotDistance = 90,
	HitboxInflation = 0.62, -- how much wider than a body a bullet may pass; 0.75 before V12
	HitboxMaxRadius = 2.5,
	AimAssistLateral = 1.7, -- and how far from the aim line at most; 2 before V12

	-- The Scythe's main attack: a short dash that tags whoever the Beast really runs into.
	DashCooldownSeconds = 2, -- from the start of one dash to the start of the next
	DashDistance = 22,
	DashSlide = 1.5, -- how far a body coasts after the push ends; part of the distance, not extra
	DashSeconds = 0.375, -- 59 studs a second
	DashRecoverySeconds = 0.15,
	SweepCooldownSeconds = 15,
	SweepWindupSeconds = 0.75,
	SweepFirstDelaySeconds = 10,
	AttackRecoverySeconds = 0.25,

	-- The Beast's circle classes. Boost: faster while anyone is inside. Freeze: whoever enters is held.
	CircleSpeed = 1.25,
	FreezeSeconds = 2,
	FreezeImmunitySeconds = 6, -- after thawing; a new freeze also needs a new entry

	-- The Dead Zone wears down every Hider in the circle, once for each full second they stay.
	ZoneHealth = 28,
	ZoneStep = 4, -- seven seconds
	ZoneStepFlash = 7, -- four, for a Beast with Flash Step

	FlashStepSpeed = 1.5, -- times whatever the Beast would otherwise walk at
	FlashStepVision = 80, -- how far its outlines reach, at least
	FlashStepClear = 45, -- and how far they stay at full strength

	ContactChecksPerSecond = 20, -- the Fist
	ContactTolerance = 0.15,

	-- The Flamethrower: hold to charge, burn until empty or released. Letting go ends it, and the next press
	-- starts a whole new charge.
	FlameChargeSeconds = 2,
	FlameFireSeconds = 7,
	FlameRange = 20, -- as far as the Beast's own circle
	FlameHalfAngle = 30,
	FlameTagSeconds = 0.35, -- a Hider must stay in the flame this long
	FlameBurnSeconds = 2.5, -- from the first touch until a piece of furniture is gone
	FlameMaxBurns = 12, -- pieces set alight per burst
	FlameChecksPerSecond = 15,
	FlameHoldTimeout = 1, -- no word from the player for this long counts as letting go

	-- What one point of each stat is worth (see StatsRules).
	SpeedPerLevel = 0.025,
	VisionPerLevel = 5,
	GunInflationPerLevel = 0.15,
	FistTolerancePerLevel = 0.02,
	FistToleranceMax = 0.25,
	DashTolerancePerLevel = 0.03,
	FlameAnglePerLevel = 1,

	WallbreakerSpeed = 2, -- replaces the circle's speed, never multiplies it
	WallbreakerSeconds = 5,
	WallbreakerCooldownSeconds = 45,
	WallbreakerFirstDelaySeconds = 10,
	WallbreakerMaxBreaks = 200, -- far more than five seconds of running can meet; 24 before V12
	WallbreakerReach = 3,

	-- Taunt Roles (Hiders).
	BeastHealth = 10, -- punches the whole team needs to knock the Beast out
	PunchesEach = 5, -- that can land, per Hider, per round; a miss costs nothing
	PunchRecoverySeconds = 0.65, -- from the start of one punch to the start of the next
	PunchContactSeconds = 0.12,
	PunchReach = 5, -- in a round a palm finds the Beast by itself, whichever way the Hider looks
	PunchHalfAngle = 45, -- in the King's Challenge the aim still counts
	PunchVertical = 4.5,
	ScreamSpeed = 2,
	ScreamSeconds = 4,
	ScreamRevealSeconds = 3,
	ScreamCooldownSeconds = 20,

	InjectorHits = 3,
	InjectorSpeed = 54,
	InjectorGravity = 64,
	InjectorLife = 0.85,
	InjectorRange = 36,
	InjectorRadius = 0.35,
	InjectorRecoverySeconds = 0.9,
	InjectorAimSeconds = 20, -- an aim left alone this long closes itself
	InjectorMaxPitch = 60,

	MiniScale = 0.7,
	MiniSpeed = 1.15, -- times whatever the Beast is really walking at
	AlertRadius = 18,
	AlertRevealSeconds = 3,
	AlertCooldownSeconds = 5,

	ArmSeconds = 15,
	AngelSpeed = 23, -- times AngelWalk
	AngelWalk = 16, -- a Hider's walk before V12: an Angel flies as fast as it always has
	AngelAcceleration = 460, -- studs per second, per second: a tap is a nudge, a held key is full speed
	AngelPrecision = 0.08, -- of full speed while SLOW is on
	ProtectRadius = 18,
	ProtectSeconds = 5,
	ProtectCooldownSeconds = 35,

	-- Dash: through one inner wall or piece of furniture.
	BurstDistance = 36,
	BurstSeconds = 0.24, -- 150 studs a second
	BurstCooldownSeconds = 8, -- from the start

	-- Self-Destruct: one for the whole team each round.
	BombFuseSeconds = 5,
	BombWarnSeconds = 3, -- the last of the fuse, when the Beast's side can see it
	BombRadius = 18,
	BombSlow = 0.8, -- of whatever the Beast could otherwise walk at, while inside
	BombDamageShare = 0.5, -- of the Beast's full health
	-- Flashbang: one for each Hider who brings it. Aimed first, then thrown.
	FlashRange = 35, -- studs across the floor; before V12 it was left at the thrower's feet
	FlashThrowSpeed = 51,
	FlashThrowGravity = 70,
	FlashThrowLife = 1.5,
	FlashFuseSeconds = 2,
	FlashRadius = 26,
	FlashBlackSeconds = 3.5, -- the Beast
	FlashWhiteSeconds = 3, -- everyone else, the thrower included

	-- Downward Smash (Beast): down through the floors to the bottom of the house, and a stomp.
	SmashSeconds = 0.6, -- from the button to the stomp: the warning, and the fall
	SmashRadius = 12,
	SmashCooldownSeconds = 30,
	SmashFirstDelaySeconds = 10,
	SmashSearch = 10, -- how far beside the spot straight below a landing may be

	-- The Great Samurai (Hiders). Every part of the kit once a round.
	SamuraiTrophies = 150,
	SamuraiRobux = 1000, -- what the developer product must cost; any other price keeps it off the shelf
	SamuraiProductId = 0, -- 0: not set up, and the shop says so
	ArmorContactSeconds = 1, -- the Fist touches without end: for this long it is one hit
	SlashDistance = 14,
	SlashSeconds = 0.35,
	SlashReach = 5,
	SlashVertical = 4.5,
	SlashShare = 0.3, -- of the Beast's full health
	CaltropCount = 3,
	CaltropReach = 5, -- from the thrower
	CaltropApart = 3,
	CaltropRadius = 2,
	CaltropSeconds = 20,
	CaltropShare = 0.02,
	CaltropSlow = 0.9, -- of whatever the Beast could otherwise walk at
	CaltropSlowSeconds = 3,
	BlackDrawSeconds = 0.3,
	BlackRange = 25,
	BlackSpeed = 55,
	BlackRadius = 2.5,
	BlackVertical = 3.5,
	BlackSlow = 0.5,
	BlackSlowSeconds = 10,

	HoldFireSeconds = 0.14, -- touch: a shorter touch on the right half only looks around

	-- The two challenges.
	SkullWidth = 1.1,
	DuelSeconds = 180,
	DuelCountdownSeconds = 3,
	DuelTelegraphSeconds = 0.55,
	DuelRecoverSeconds = 1.2,
	DuelBurst = 2, -- a shot a second, as with every gun

	WheelEvery = 3, -- completed rounds between free wheel spins
	WheelSpinSeconds = 3,

	-- The game passes for the two skins that can also be won. 0 shows one as unavailable in the shop.
	-- The prices here are what Creator Hub should say; the shop always shows the one Roblox reports.
	IcePassId = 2134757201,
	IcePassPrice = 10,
	ElectricPassId = 2134944651,
	ElectricPassPrice = 100,

	AdminCodeSeconds = 20, -- how long the Admin Room's code question stays open
	AdminAttempts = 3, -- per AdminAttemptWindow
	AdminAttemptWindow = 30,

	VisionDistance = 65,
	HiderWalkSpeed = 19.2, -- 16 and 17 before V12
	SeekerWalkSpeed = 20.4,
	HiderMaxZoom = 12,

	-- Studio-only: lets Workspace attributes named Test_<Key> override numbers above,
	-- and Test_ForceSeeker pick the Hunter by username. Ignored outside Studio.
	AllowStudioOverrides = true,
}
