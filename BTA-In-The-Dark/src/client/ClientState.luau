--!strict
-- The latest server snapshot plus a change signal. Controllers read this; none of them decide anything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared.Types)

local ClientState = {}

ClientState.snapshot = {
	revision = -1,
	phase = "WaitingForPlayers",
	roundId = "",
	deadline = 0,
	readyCount = 0,
	minPlayers = 3,
	hidersActive = 0,
	hidersTotal = 0,
	role = "None",
	status = "Lobby",
	nextShotAt = 0,
	nextScanAt = 0,
	summary = nil,
} :: Types.Snapshot

local listeners: { (Types.Snapshot, Types.Snapshot) -> () } = {}

function ClientState.onChange(listener: (new: Types.Snapshot, old: Types.Snapshot) -> ())
	table.insert(listeners, listener)
end

function ClientState.apply(snapshot: Types.Snapshot)
	local old = ClientState.snapshot
	if snapshot.revision < old.revision then
		return -- arrived late
	end
	ClientState.snapshot = snapshot
	for _, listener in listeners do
		listener(snapshot, old)
	end
end

function ClientState.now(): number
	return workspace:GetServerTimeNow()
end

function ClientState.isSeeker(): boolean
	local s = ClientState.snapshot
	return s.role == "Seeker"
		and s.status == "Active"
		and (s.phase == "AssignRoles" or s.phase == "HidePhase" or s.phase == "HuntPhase")
end

function ClientState.isHunting(): boolean
	return ClientState.isSeeker()
		and ClientState.snapshot.phase == "HuntPhase"
		and ClientState.now() < ClientState.snapshot.deadline
end

return ClientState
