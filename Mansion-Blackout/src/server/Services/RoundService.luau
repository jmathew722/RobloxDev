--!strict
-- Runs the RoundMachine against real players: map, teleports, equipment, snapshots.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local NetNames = require(Shared.NetNames)
local RoundRules = require(Shared.RoundRules)
local RoundMachine = require(script.Parent.Parent.Logic.RoundMachine)
local NetworkService = require(script.Parent.NetworkService)
local ProfileService = require(script.Parent.ProfileService)
local SpawnService = require(script.Parent.SpawnService)
local MapService = require(script.Parent.MapService)
local WeaponService = require(script.Parent.WeaponService)
local DetectionService = require(script.Parent.DetectionService)
local ProximityService = require(script.Parent.ProximityService)
local SpectatorService = require(script.Parent.SpectatorService)
local Settings = require(script.Parent.Settings)

local RoundService = {}

local config = Settings.values
local random = Random.new()
local lastReady: { number } = {}
local lockedWeapon = "Gun"
local machine: RoundMachine.RoundMachine

local function now(): number
	return workspace:GetServerTimeNow()
end

-- Longest waiting first is not needed: a server holds at most five.
local function readyIds(): { number }
	local ids = {}
	for _, player in Players:GetPlayers() do
		if SpawnService.isReady(player) and ProfileService.isReady(player) then
			table.insert(ids, player.UserId)
		end
	end
	for index = #ids, 2, -1 do
		if #ids <= config.MaxPlayers then
			break
		end
		local other = random:NextInteger(1, index)
		ids[index], ids[other] = ids[other], ids[index]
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

function RoundService.hunter(): Player?
	local id = machine.seekerId
	if not id or not machine:isLive() then
		return nil
	end
	return Players:GetPlayerByUserId(id)
end

function RoundService.statusOf(player: Player): string?
	local participant = machine.participants[player.UserId]
	return if participant then participant.status else nil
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
		rosterSize = #machine.roster,
		mapId = MapService.layout.variant,
		hunterId = machine.seekerId or 0,
		hidersActive = #machine:activeHiders(),
		hidersTotal = machine:hiderTotal(),
		role = if participant then participant.role else "None",
		status = if participant then participant.status else "Lobby",
		weapon = if participant and participant.role == "Seeker"
			then lockedWeapon
			else ProfileService.weapon(player),
		summary = machine.summary,
	})
end

local function broadcast()
	for _, player in Players:GetPlayers() do
		sendSnapshot(player)
	end
	SpectatorService.refresh()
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
	if not seeker or not MapService.load(RoundRules.variantFor(#machine.roster)) then
		return false
	end
	lockedWeapon = ProfileService.weapon(seeker)
	DetectionService.reset()
	if not SpawnService.holdSeeker(seeker) or not SpawnService.placeHiders(hiders) then
		return false
	end
	setSpeed(seeker, config.SeekerWalkSpeed)
	for _, player in hiders do
		setSpeed(player, config.HiderWalkSpeed)
	end
	return true
end

function RoundService.init()
	machine = RoundMachine.new({
		config = config,
		rules = RoundRules,
		now = now,
		pick = pick,
		newId = function()
			return HttpService:GenerateGUID(false)
		end,
		readyIds = readyIds,
		hooks = {
			prepare = prepare,
			huntStarted = function()
				for _, userId in machine.roster do
					local player = Players:GetPlayerByUserId(userId)
					if not player or not SpawnService.livingRoot(player) then
						return false
					end
				end
				local seeker = RoundService.hunter()
				if not seeker or not SpawnService.releaseSeeker(seeker) then
					return false
				end
				WeaponService.equip(seeker, lockedWeapon)
				return true
			end,
			participantOut = function(userId, status)
				DetectionService.remove(userId)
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
				WeaponService.clear()
				ProximityService.reset()
				DetectionService.reset()
			end,
			award = function(roundId, awards, completedAt)
				for _, award in awards do
					ProfileService.award(award.userId, roundId, math.floor(completedAt))
				end
			end,
			cleanup = function()
				WeaponService.clear()
				DetectionService.reset()
				ProximityService.reset()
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
		ProfileService.send(player)
	end)
	ProfileService.start(function(player)
		return not (machine:isLive() and machine.participants[player.UserId])
	end)
	WeaponService.start(RoundService, SpectatorService.all)
	DetectionService.start(RoundService, SpectatorService.hunterWatchers)
	ProximityService.start(RoundService)
	SpectatorService.start(RoundService, function(player)
		DetectionService.join(player, now())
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

-- Read-only facts and the one way to tag, for the other services.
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

function RoundService.tagMany(seeker: Player, targets: { Player }): { number }
	local ids = {}
	for _, target in targets do
		table.insert(ids, target.UserId)
	end
	return machine:tagMany(machine.roundId, seeker.UserId, ids)
end

return RoundService
