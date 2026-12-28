--!strict
-- Runs the RoundMachine against real players: teleports, equipment, snapshots.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local NetNames = require(Shared.NetNames)
local RoundRules = require(Shared.RoundRules)
local RoundMachine = require(script.Parent.Parent.Logic.RoundMachine)
local NetworkService = require(script.Parent.NetworkService)
local SpawnService = require(script.Parent.SpawnService)
local Settings = require(script.Parent.Settings)

local RoundService = {}

export type Equipment = { equip: (Player) -> (), clear: () -> (), nextShotAt: () -> number }
export type Detection = { reset: () -> (), nextScanAt: () -> number }

local config = Settings.values
local random = Random.new()
local equipment: Equipment
local detection: Detection
local lastReady: { number } = {}
local machine: RoundMachine.RoundMachine

local function now(): number
	return workspace:GetServerTimeNow()
end

local function readyIds(): { number }
	local ids = {}
	for _, player in Players:GetPlayers() do
		if SpawnService.isReady(player) then
			table.insert(ids, player.UserId)
		end
	end
	lastReady = ids
	return ids
end

local function pick(count: number): number
	if Settings.forcedSeeker then
		for index = 1, count do
			local player = Players:GetPlayerByUserId(lastReady[index])
			if player and player.Name == Settings.forcedSeeker then
				return index
			end
		end
	end
	return random:NextInteger(1, count)
end

local function setSpeed(player: Player, speed: number)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = speed
	end
end

local function sendSnapshot(player: Player)
	local participant = machine.participants[player.UserId]
	NetworkService.send(NetNames.RoundSnapshot, player, {
		revision = machine.revision,
		phase = machine.phase,
		roundId = machine.roundId,
		deadline = machine.deadline,
		readyCount = math.min(#readyIds(), config.MaxPlayers),
		minPlayers = config.MinPlayers,
		hidersActive = #machine:activeHiders(),
		hidersTotal = machine:hiderTotal(),
		role = if participant then participant.role else "None",
		status = if participant then participant.status else "Lobby",
		nextShotAt = equipment.nextShotAt(),
		nextScanAt = detection.nextScanAt(),
		summary = machine.summary,
	})
end

local function broadcast()
	for _, player in Players:GetPlayers() do
		sendSnapshot(player)
	end
end

local function prepare(): boolean
	local hiders: { Player } = {}
	local seeker: Player? = nil
	for _, userId in machine.roster do
		local player = Players:GetPlayerByUserId(userId)
		if not player then
			return false
		end
		if userId == machine.seekerId then
			seeker = player
		else
			table.insert(hiders, player)
		end
	end
	if not seeker or not SpawnService.holdSeeker(seeker) or not SpawnService.placeHiders(hiders) then
		return false
	end
	setSpeed(seeker, config.SeekerWalkSpeed)
	for _, player in hiders do
		setSpeed(player, config.HiderWalkSpeed)
	end
	detection.reset()
	return true
end

function RoundService.init(equipmentService: Equipment, detectionService: Detection)
	equipment, detection = equipmentService, detectionService
	machine = RoundMachine.new({
		config = config,
		rules = RoundRules,
		now = now,
		pick = pick,
		readyIds = readyIds,
		hooks = {
			prepare = prepare,
			huntStarted = function()
				local seeker = machine.seekerId and Players:GetPlayerByUserId(machine.seekerId)
				if seeker and SpawnService.releaseSeeker(seeker) then
					equipment.equip(seeker)
				elseif machine.seekerId then
					machine:playerLeft(machine.seekerId)
				end
			end,
			participantOut = function(userId, status)
				local player = Players:GetPlayerByUserId(userId)
				if player then
					NetworkService.send(
						NetNames.EliminationNotice,
						player,
						{ roundId = machine.roundId, status = status }
					)
					if status == "Eliminated" then
						task.spawn(SpawnService.toLobby, player)
					end
				end
			end,
			roundEnded = function()
				equipment.clear()
			end,
			cleanup = function()
				equipment.clear()
				detection.reset()
				for userId, participant in machine.participants do
					local player = Players:GetPlayerByUserId(userId)
					if player and participant.status == "Active" then
						task.spawn(SpawnService.toLobby, player)
					end
				end
			end,
			changed = broadcast,
		},
	})
end

function RoundService.start()
	NetworkService.on(NetNames.RequestSnapshot, function(player)
		SpawnService.markClientReady(player)
		sendSnapshot(player)
	end)
	SpawnService.start(function(player)
		machine:playerDied(player.UserId)
	end)
	Players.PlayerRemoving:Connect(function(player)
		SpawnService.forget(player)
		machine:playerLeft(player.UserId)
	end)
	task.spawn(function()
		local shownReady = -1
		while true do
			machine:step()
			-- Only the waiting room shows the ready count.
			local ready = #readyIds()
			if ready ~= shownReady then
				shownReady = ready
				if not machine:isLive() then
					machine.revision += 1
					broadcast()
				end
			end
			task.wait(0.1)
		end
	end)
end

-- Read-only facts for the weapon and scan services.
function RoundService.canAct(player: Player, roundId: any): boolean
	return machine.phase == "HuntPhase"
		and type(roundId) == "string"
		and roundId == machine.roundId
		and machine:isActive(player.UserId, "Seeker")
		and not RoundRules.isExpired(now(), machine.deadline)
end

function RoundService.context(): { roundId: string, deadline: number, now: number, phase: string }
	return { roundId = machine.roundId, deadline = machine.deadline, now = now(), phase = machine.phase }
end

function RoundService.activeHiders(): { Player }
	local players = {}
	for _, userId in machine:activeHiders() do
		local player = Players:GetPlayerByUserId(userId)
		if player then
			table.insert(players, player)
		end
	end
	return players
end

function RoundService.isActiveHider(player: Player): boolean
	return machine:isActive(player.UserId, "Hider")
end

function RoundService.tag(seeker: Player, target: Player): boolean
	return machine:tag(machine.roundId, seeker.UserId, target.UserId)
end

return RoundService
