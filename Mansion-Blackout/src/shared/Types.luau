--!strict
local Catalog = require(script.Parent.Catalog)
local ChallengeRules = require(script.Parent.ChallengeRules)
local Collection = require(script.Parent.Collection)
local StatsRules = require(script.Parent.StatsRules)

export type Phase =
	"WaitingForPlayers"
	| "Intermission"
	| "AssignRoles"
	| "HidePhase"
	| "HuntPhase"
	| "RoundEnd"
	| "Cleanup"

export type PlayerRole = "None" | "Seeker" | "Hider" | "Mini" | "Angel"
export type PlayerStatus = "Lobby" | "Active" | "Eliminated" | "Forfeited"
-- "SeekerWins" is shown to players as the Hunter winning.
export type Outcome = "SeekerWins" | "HidersSurvive" | "NoContest" | "Aborted"
export type Mode = "Qualifying" | "Practice"

export type Summary = {
	outcome: Outcome,
	reason: string,
	knockout: boolean, -- ten punches landed
	tags: number,
	conversions: number,
	sacrifices: number, -- blew themselves up
	collateral: number, -- Hiders caught in it
	blast: boolean, -- the knockout came from the blast
	forfeits: number,
	survivors: number,
	elapsed: number,
	winners: { [string]: number }, -- actor key -> how many wins this round was worth to them
	mode: Mode,
	wheel: boolean, -- the free wheel spun this round
	multiplier: number,
	completed: number,
}

-- Sent to each client separately: "role", "status", "loadout" and "rolePreference" are that client's own.
export type Snapshot = {
	revision: number,
	phase: Phase,
	roundId: string,
	deadline: number,
	readyCount: number, -- people and bots
	minPlayers: number,
	maxPlayers: number,
	humans: number,
	bots: number,
	proBots: number, -- how many of them are ProBots
	mode: Mode, -- of the running round, or of the next one while waiting
	rosterSize: number,
	mapId: string,
	hunterKey: string,
	hidersActive: number,
	hidersTotal: number,
	role: PlayerRole,
	status: PlayerStatus,
	cause: string?, -- why this player stopped being a living Hider
	loadout: Catalog.Loadout,
	visionRange: number, -- how far the Beast's outlines reach this round
	clearView: boolean, -- a Beast with Flash Step sees the house itself, not only its outlines
	zoneStep: number, -- what a second in the Dead Zone costs; 0 without one
	rolePreference: string,
	seatHolder: string, -- who has asked to be the Beast against the bots, or ""
	dueling: boolean,
	marks: { { key: string, role: string } }?, -- an Angel only: everyone in the round
	broken: { string },
	summary: Summary?,
}

export type Profile = {
	state: "Loading" | "Ready" | "Unavailable",
	lifetimeWins: number,
	trophies: number,
	stats: StatsRules.Stats, -- what is saved, even while a preview shows everything at 5
	owned: Catalog.Owned,
	loadout: Catalog.Loadout,
	challenges: ChallengeRules.Challenges,
	copies: Collection.Copies,
	grants: Collection.Grants,
	tradePending: boolean, -- a trade is still being settled: its items rest
	saving: boolean,
	quest: { progress: number, unlocked: boolean }, -- the Black Sword Quest
	passes: {
		[string]: { status: "Pending" | "Unavailable" | "Unknown" | "NotOwned" | "Owned", price: number? },
	},
}

-- What a finished round really gave this player, sent once it is safely saved.
export type RoundReward = {
	roundId: string,
	wins: number,
	trophies: number, -- with the bonus
	bonus: number,
	candidate: string,
	skin: string?,
	wild: ChallengeRules.Wild?, -- where Call of the Wild stands after it
}

export type FlameState = {
	roundId: string,
	state: "Ready" | "Charging" | "Firing" | "Spent",
	press: number, -- which pull of the trigger this is about
	chargeEndsAt: number,
	fireEndsAt: number,
}

export type ScanTarget = { key: string, floorId: string? }
export type ScanStart = {
	source: string,
	roundId: string,
	sequence: number,
	expiresAt: number,
	nextScanAt: number,
	targets: { ScanTarget },
}

export type AttackId = "Fire" | "Dash" | "RoomSweep" | "Contact" | "Flame" | "Smash"
export type AttackFeedback = {
	roundId: string,
	sequence: number,
	attack: AttackId,
	result: "Started" | "Hit" | "Miss" | "Windup" | "Empty" | "NoRoom" | "Cancelled",
	tagged: number,
	nextShotAt: number,
	nextDashAt: number,
	nextSweepAt: number,
}

-- A caltrop on the floor, for everybody in the round. It never says whose it is.
export type HazardState = {
	roundId: string,
	id: number,
	at: Vector3,
	untilAt: number,
	state: "Placed" | "Sprung" | "Gone",
}

export type Spectating = { roundId: string, targetKey: string?, role: PlayerRole?, name: string? }

-- Where somebody came into the Beast's circle. Without `at`, that arrow is over.
export type EntryCue = { roundId: string, id: number, at: Vector3?, untilAt: number?, replaces: number? }

export type AbilityState = {
	roundId: string,
	activeUntil: number,
	nextAt: number,
	broken: number, -- this activation
	limit: number,
}

-- A Hider's, Mini's or Angel's own powers. Times are server times.
export type RoleState = {
	roundId: string,
	revision: number,
	role: PlayerRole,
	status: PlayerStatus,
	taunt: string,
	screamUntil: number,
	exposedUntil: number,
	screamReadyAt: number,
	punchReadyAt: number,
	punches: number,
	width: number, -- how much wider Skull makes what they throw
	injector: { state: "Stowed" | "Aiming" | "Recovering", session: number, hits: number, readyAt: number },
	seatTaken: boolean,
	armedUntil: number,
	armed: boolean, -- used, whether or not it is still running
	shieldUntil: number,
	protectReadyAt: number,
	alertUntil: number,
	alertReadyAt: number,
	plantedUntil: number, -- standing in their own Self-Destruct
	bombSpent: boolean, -- by anyone on the team
	flashSpent: boolean,
	burstReadyAt: number, -- Dash
	flight: string, -- an Angel's NORMAL or SLOW
	-- The Great Samurai: what is left, what is used, and how many of the black blade's three conditions are met.
	samurai: {
		armor: boolean,
		slash: boolean,
		caltrops: boolean,
		black: boolean,
		sword: boolean,
		met: number,
		ready: boolean,
	}?,
	note: string?,
}

-- A device on the floor, sent only to those who may know of it.
export type FieldState = {
	roundId: string,
	id: number,
	state: "Placed" | "Burst" | "Fizzle",
	kind: "Bomb" | "Flash",
	at: Vector3, -- on the floor
	floor: string,
	warnAt: number,
	dueAt: number,
	planter: string?, -- a bomb's, who cannot move from it
}
-- What the Dead Zone has done to this Hider. Nobody else is told.
export type ZoneState = {
	roundId: string,
	left: number, -- steps until they are caught
	of: number,
	nextAt: number, -- when the running second is full, or 0
	safe: boolean, -- standing in the ring, but protected
}
-- What a flash did to this player's eyes. An end in the past means nothing.
export type SenseState = { roundId: string, version: number, color: "Black" | "White", untilAt: number }

export type DuelState = {
	id: string,
	state: "Countdown" | "Fight" | "Won" | "Lost" | "Ended" | "Closed",
	startsAt: number,
	endsAt: number,
	health: number,
	punchReadyAt: number,
	reason: string,
	robotKey: string,
	unranked: boolean?, -- a developer trying it out
}

return nil
