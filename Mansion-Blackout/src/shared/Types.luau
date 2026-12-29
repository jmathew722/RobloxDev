--!strict
local Catalog = require(script.Parent.Catalog)
local StatsRules = require(script.Parent.StatsRules)

export type Phase =
	"WaitingForPlayers"
	| "Intermission"
	| "AssignRoles"
	| "HidePhase"
	| "HuntPhase"
	| "RoundEnd"
	| "Cleanup"

export type PlayerRole = "None" | "Seeker" | "Hider"
export type PlayerStatus = "Lobby" | "Active" | "Eliminated" | "Forfeited"
-- "SeekerWins" is shown to players as the Hunter winning.
export type Outcome = "SeekerWins" | "HidersSurvive" | "NoContest" | "Aborted"
export type Mode = "Qualifying" | "Practice"

export type Summary = {
	outcome: Outcome,
	reason: string,
	tags: number,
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
	mode: Mode, -- of the running round, or of the next one while waiting
	rosterSize: number,
	mapId: string,
	hunterKey: string,
	hidersActive: number,
	hidersTotal: number,
	role: PlayerRole,
	status: PlayerStatus,
	loadout: Catalog.Loadout,
	visionRange: number, -- how far the Beast's outlines reach this round
	rolePreference: string,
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
	saving: boolean,
	passes: { [string]: { status: "Unavailable" | "Unknown" | "NotOwned" | "Owned", price: number? } },
}

-- What a finished round really gave this player, sent once it is safely saved.
export type RoundReward =
	{ roundId: string, wins: number, trophies: number, candidate: string, skin: string? }

export type FlameState = {
	roundId: string,
	state: "Ready" | "Charging" | "Firing" | "Recharging",
	chargeEndsAt: number,
	fireEndsAt: number,
	readyAt: number,
}

export type ScanTarget = { key: string, floorId: string? }
export type ScanStart = {
	roundId: string,
	sequence: number,
	expiresAt: number,
	nextScanAt: number,
	targets: { ScanTarget },
}

export type AttackId = "Fire" | "Dash" | "RoomSweep" | "Contact"
export type AttackFeedback = {
	roundId: string,
	sequence: number,
	attack: AttackId,
	result: "Hit" | "Miss" | "Windup" | "Empty" | "NoRoom" | "Cancelled",
	tagged: number,
	nextShotAt: number,
	nextDashAt: number,
	nextSweepAt: number,
}

export type Spectating = { roundId: string, targetKey: string?, role: PlayerRole?, name: string? }

export type AbilityState = {
	roundId: string,
	activeUntil: number,
	nextAt: number,
	broken: number, -- this activation
	limit: number,
}

return nil
