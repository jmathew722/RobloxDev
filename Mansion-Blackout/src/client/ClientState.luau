--!strict
-- The latest server snapshot, profile and spectator choice, plus a change signal.
-- Controllers read this; none of them decide anything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local ChallengeRules = require(ReplicatedStorage.Shared.ChallengeRules)
local Config = require(ReplicatedStorage.Shared.Config)
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local Types = require(ReplicatedStorage.Shared.Types)

local ClientState = {}

ClientState.snapshot = {
	revision = -1,
	phase = "WaitingForPlayers",
	roundId = "",
	deadline = 0,
	readyCount = 0,
	minPlayers = 3,
	maxPlayers = 5,
	humans = 1,
	bots = 0,
	proBots = 0,
	mode = "Qualifying",
	rosterSize = 0,
	mapId = "Compact",
	hunterKey = "",
	hidersActive = 0,
	hidersTotal = 0,
	role = "None",
	status = "Lobby",
	loadout = table.clone(Catalog.default),
	visionRange = Config.VisionDistance,
	rolePreference = "Auto",
	seatHolder = "",
	dueling = false,
	broken = {},
	summary = nil,
} :: Types.Snapshot

ClientState.profile = {
	state = "Loading",
	lifetimeWins = 0,
	trophies = 0,
	stats = StatsRules.fresh(),
	owned = { wins = 0, items = {}, preview = false },
	loadout = table.clone(Catalog.default),
	challenges = ChallengeRules.fresh(),
	copies = {},
	grants = {},
	tradePending = false,
	saving = false,
	quest = { progress = 0, unlocked = false },
	passes = {},
} :: Types.Profile

ClientState.spectating = nil :: Types.Spectating?
ClientState.duel = nil :: Types.DuelState? -- the King's Challenge this player is in

local listeners: { (Types.Snapshot, Types.Snapshot) -> () } = {}

function ClientState.onChange(listener: (new: Types.Snapshot, old: Types.Snapshot) -> ())
	table.insert(listeners, listener)
end

local function emit(old: Types.Snapshot)
	for _, listener in listeners do
		listener(ClientState.snapshot, old)
	end
end

function ClientState.apply(snapshot: Types.Snapshot)
	local old = ClientState.snapshot
	if snapshot.revision < old.revision then
		return -- arrived late
	end
	ClientState.snapshot = snapshot
	emit(old)
end

function ClientState.setSpectating(value: Types.Spectating?)
	ClientState.spectating = value
	emit(ClientState.snapshot)
end

function ClientState.setDuel(value: Types.DuelState?)
	ClientState.duel = value
	emit(ClientState.snapshot)
end

function ClientState.now(): number
	return workspace:GetServerTimeNow()
end

local function live(phase: string): boolean
	return phase == "AssignRoles" or phase == "HidePhase" or phase == "HuntPhase"
end

function ClientState.isSeeker(): boolean
	local s = ClientState.snapshot
	return s.role == "Seeker" and s.status == "Active" and live(s.phase)
end

-- Still in the running round, whatever this player has become.
function ClientState.isPlaying(): boolean
	local s = ClientState.snapshot
	return s.status == "Active" and s.role ~= "None" and (s.phase == "HidePhase" or s.phase == "HuntPhase")
end

-- True while the screen shows the Hunter's restricted view: playing as the Hunter, or watching them.
function ClientState.viewingHunter(): boolean
	local watching = ClientState.spectating
	return ClientState.isSeeker()
		or (watching ~= nil and watching.role == "Seeker" and live(ClientState.snapshot.phase))
end

function ClientState.isHunting(): boolean
	return ClientState.isSeeker()
		and ClientState.snapshot.phase == "HuntPhase"
		and ClientState.now() < ClientState.snapshot.deadline
end

return ClientState
