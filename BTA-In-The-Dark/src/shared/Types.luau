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
export type Outcome = "SeekerWins" | "HidersSurvive" | "Aborted"

export type Summary = {
	outcome: Outcome,
	reason: string,
	tags: number,
	forfeits: number,
	survivors: number,
	elapsed: number,
}

-- Sent to each client separately: "role" and "status" are that client's own.
export type Snapshot = {
	revision: number,
	phase: Phase,
	roundId: string,
	deadline: number,
	readyCount: number,
	minPlayers: number,
	hidersActive: number,
	hidersTotal: number,
	role: PlayerRole,
	status: PlayerStatus,
	nextShotAt: number,
	nextScanAt: number,
	summary: Summary?,
}

export type ScanMarker = { markerId: number, position: Vector3, floorId: string? }

export type ScanResult = {
	roundId: string,
	sequence: number,
	capturedAt: number,
	expiresAt: number,
	nextScanAt: number,
	markers: { ScanMarker },
}

export type ShotFeedback = {
	roundId: string,
	sequence: number,
	nextShotAt: number,
	result: "Hit" | "Miss" | "Blocked",
	clearMarker: number?, -- scan marker of the Hider just tagged, if one is showing
}

return nil
