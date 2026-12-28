--!strict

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
export type Weapon = "Gun" | "Scythe"

export type Summary = {
	outcome: Outcome,
	reason: string,
	tags: number,
	forfeits: number,
	survivors: number,
	elapsed: number,
	winners: { [string]: boolean }, -- keyed by tostring(userId)
}

-- Sent to each client separately: "role", "status" and "weapon" are that client's own.
export type Snapshot = {
	revision: number,
	phase: Phase,
	roundId: string,
	deadline: number,
	readyCount: number,
	minPlayers: number,
	rosterSize: number,
	mapId: string,
	hunterId: number,
	hidersActive: number,
	hidersTotal: number,
	role: PlayerRole,
	status: PlayerStatus,
	weapon: Weapon,
	summary: Summary?,
}

export type Profile = {
	state: "Loading" | "Ready" | "Unavailable",
	wins: number,
	weapon: Weapon,
	unlocked: boolean,
	saving: boolean,
}

export type ScanTarget = { userId: number, floorId: string? }
export type ScanStart = {
	roundId: string,
	sequence: number,
	expiresAt: number,
	nextScanAt: number,
	targets: { ScanTarget },
}

export type AttackId = "Fire" | "Melee" | "RoomSweep"
export type AttackFeedback = {
	roundId: string,
	sequence: number,
	attack: AttackId,
	result: "Hit" | "Miss" | "Windup" | "Empty" | "NoRoom" | "Cancelled",
	tagged: number,
	nextShotAt: number,
	nextMeleeAt: number,
	nextSweepAt: number,
}

export type Spectating = { roundId: string, targetId: number?, role: PlayerRole?, name: string? }

return nil
