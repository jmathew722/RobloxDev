--!strict
-- Runs the RoundMachine against real people and bots: map, teleports, equipment, snapshots.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ActorRules = require(Shared.ActorRules)
local Catalog = require(Shared.Catalog)
local NetNames = require(Shared.NetNames)
local RoundRules = require(Shared.RoundRules)
local Outfits = require(Shared.Outfits)
local RewardRules = require(Shared.RewardRules)
local StatsRules = require(Shared.StatsRules)
local WheelRules = require(Shared.WheelRules)
local RoundMachine = require(script.Parent.Parent.Logic.RoundMachine)
local AbilityService = require(script.Parent.AbilityService)
local AdminRoomService = require(script.Parent.AdminRoomService)
local ActorService = require(script.Parent.ActorService)
local BotService = require(script.Parent.BotService)
local ContactService = require(script.Parent.ContactService)
local DevService = require(script.Parent.DevService)
local FlameService = require(script.Parent.FlameService)
local MovementService = require(script.Parent.MovementService)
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

type Actor = ActorService.Actor

local config = Settings.values
local random = Random.new()
local locked: Catalog.Loadout = table.clone(Catalog.default)
local lockedStats: StatsRules.Stats = StatsRules.fresh()
local rolePreference: { [Player]: string } = {} -- "Auto", "Beast" or "Hider", for one person with bots
local machine: RoundMachine.RoundMachine

local function now(): number
	return workspace:GetServerTimeNow()
end

-- Someone whose save will not load can still practise; nothing they win could be stored.
local function mayPlay(player: Player): boolean
	return ProfileService.isReady(player)
		or (ProfileService.isUnavailable(player) and (BotService.count() > 0 or DevService.anyPreview()))
end

-- People first, then bots in whatever room is left.
local function readyIds(): { string }
	local ids = {}
	for _, player in Players:GetPlayers() do
		local actor = ActorService.ofPlayer(player)
		if SpawnService.isReady(actor) and mayPlay(player) then
			table.insert(ids, actor.key)
		end
	end
	for index = #ids, 2, -1 do
		if #ids <= config.MaxPlayers then
			break
		end
		local other = random:NextInteger(1, index)
		ids[index], ids[other] = ids[other], ids[index]
	end
	if #ids > 0 then
		for _, actor in BotService.list() do
			if #ids < config.MaxPlayers and SpawnService.isReady(actor) then
				table.insert(ids, actor.key)
			end
		end
	end
	return ids
end

local function modeOf(roster: { string }): string
	for _, key in roster do
		local actor = ActorService.get(key)
		if not actor or not actor.player or DevService.isPreviewing(actor.player) then
			return "Practice"
		end
	end
	return "Qualifying"
end

local function pick(roster: { string }): number
	local people: { number }, bots: { number } = {}, {}
	for index, key in roster do
		local actor = ActorService.get(key)
		if
			Settings.forcedSeeker
			and (
				key == Settings.forcedSeeker
				or (actor and actor.player and actor.player.Name == Settings.forcedSeeker)
			)
		then
			return index
		end
		table.insert(if ActorRules.isHuman(key) then people else bots, index)
	end
	if #people == 1 and #bots > 0 then
		local actor = ActorService.get(roster[people[1]])
		local wish = actor and actor.player and rolePreference[actor.player]
		if wish == "Beast" then
			return people[1]
		elseif wish == "Hider" then
			return bots[random:NextInteger(1, #bots)]
		end
	end
	return random:NextInteger(1, #roster)
end

function RoundService.hunter(): Actor?
	return if machine:isLive() then ActorService.get(machine.seekerId) else nil
end

function RoundService.statusOf(actor: Actor): string?
	local participant = machine.participants[actor.key]
	return if participant then participant.status else nil
end

-- Still in the running round, as either role.
function RoundService.isPlaying(actor: Actor): boolean
	return machine:isLive() and RoundService.statusOf(actor) == "Active"
end

local function isFree(player: Player): boolean
	return not (machine:isLive() and machine.participants[ActorRules.humanKey(player.UserId)])
end

local function sendSnapshot(player: Player, ready: { string })
	local participant = machine.participants[ActorRules.humanKey(player.UserId)]
	local running = machine:isLive() or machine.phase == "RoundEnd"
	NetworkService.send(NetNames.RoundSnapshot, player, {
		revision = machine.revision,
		phase = machine.phase,
		roundId = machine.roundId,
		deadline = machine.deadline,
		readyCount = #ready,
		minPlayers = config.MinPlayers,
		maxPlayers = config.MaxPlayers,
		humans = #Players:GetPlayers(),
		bots = BotService.count(),
		mode = if running then machine.mode else modeOf(ready),
		rosterSize = #machine.roster,
		mapId = MapService.layout.variant,
		hunterKey = machine.seekerId or "",
		hidersActive = #machine:activeHiders(),
		hidersTotal = machine:hiderTotal(),
		role = if participant then participant.role else "None",
		status = if participant then participant.status else "Lobby",
		loadout = if participant
				and participant.role == "Seeker"
				and machine:isLive()
			then locked
			else ProfileService.loadout(player),
		-- Only for eyes that see the Beast's view.
		visionRange = if participant
				and participant.role == "Hider"
				and participant.status == "Active"
			then config.VisionDistance
			else StatsRules.visionRange(config, lockedStats),
		rolePreference = rolePreference[player] or "Auto",
		broken = MapService.brokenGroups(),
		summary = machine.summary,
	})
end

local function broadcast()
	local ready = readyIds()
	for _, player in Players:GetPlayers() do
		sendSnapshot(player, ready)
	end
	SpectatorService.refresh()
end

local function refresh()
	machine.revision += 1
	broadcast()
end

local function prepare(): boolean
	local everyone: { Actor }, hiders: { Actor } = {}, {}
	local beast: Actor? = nil
	for _, key in machine.roster do
		local actor = ActorService.get(key)
		if not actor then
			return false
		end
		table.insert(everyone, actor)
		if key == machine.seekerId then
			beast = actor
		else
			table.insert(hiders, actor)
		end
	end
	if not beast or not MapService.load(RoundRules.variantFor(#machine.roster)) then
		return false
	end
	-- The Beast's loadout and upgrades are fixed here for the whole round. Hiders carry nothing.
	locked = if beast.player then ProfileService.loadout(beast.player) else table.clone(Catalog.default)
	lockedStats = if beast.player then ProfileService.stats(beast.player) else StatsRules.fresh()
	ProximityService.setCircle(locked.circle)
	DetectionService.reset()
	if not SpawnService.holdSeeker(beast) or not SpawnService.placeHiders(hiders) then
		return false
	end
	local body = ActorService.character(beast)
	if body then
		Outfits.beast(body, locked.skin)
	end
	MovementService.begin(beast.key, StatsRules.walkSpeed(config, lockedStats))
	for _, actor in hiders do
		MovementService.begin(actor.key, config.HiderWalkSpeed)
	end
	BotService.play(RoundService, everyone, beast)
	return true
end

local function standDown()
	BotService.stop()
	WeaponService.clear()
	FlameService.clear()
	AbilityService.clear()
	ProximityService.reset()
	DetectionService.reset()
	MovementService.stopAll()
end

function RoundService.init()
	machine = RoundMachine.new({
		config = config,
		rules = {
			canStart = RoundRules.canStart,
			isExpired = RoundRules.isExpired,
			outcome = RoundRules.outcome,
			isWheelRound = WheelRules.isWheelRound,
			multiplier = WheelRules.multiplier,
			candidate = RewardRules.candidate,
			isHuman = ActorRules.isHuman,
		},
		now = now,
		pick = pick,
		mode = modeOf,
		draw = function()
			return Settings.forcedDraw or random:NextInteger(1, 100)
		end,
		rareDraw = function()
			return Settings.forcedRare or random:NextInteger(1, RewardRules.DRAWS)
		end,
		newId = function()
			return HttpService:GenerateGUID(false)
		end,
		readyIds = readyIds,
		hooks = {
			prepare = prepare,
			huntStarted = function()
				for _, key in machine.roster do
					local actor = ActorService.get(key)
					if not actor or not ActorService.root(actor) then
						return false
					end
				end
				local beast = RoundService.hunter()
				if not beast or not SpawnService.releaseSeeker(beast) then
					return false
				end
				WeaponService.equip(beast, locked.weapon, lockedStats)
				FlameService.equip(beast, locked.weapon, lockedStats, machine.roundId)
				AbilityService.equip(beast, locked.ability, machine.roundId, now())
				return true
			end,
			participantOut = function(key, status)
				DetectionService.remove(key)
				MovementService.stop(key)
				local actor = ActorService.get(key)
				if actor then
					NetworkService.send(
						NetNames.EliminationNotice,
						actor.player,
						{ roundId = machine.roundId, status = status }
					)
					if status == "Eliminated" then
						task.spawn(SpawnService.toLobby, actor)
					end
				end
			end,
			roundEnded = standDown,
			award = function(roundId, awards, completedAt)
				for _, award in awards do
					local userId = ActorRules.userId(award.id)
					if userId then
						ProfileService.award(userId, {
							roundId = roundId,
							amount = award.amount,
							candidate = award.candidate :: any,
							completedAt = math.floor(completedAt),
						})
					end
				end
			end,
			cleanup = function()
				standDown()
				for key, participant in machine.participants do
					local actor = ActorService.get(key)
					if actor and participant.status == "Active" then
						task.spawn(SpawnService.toLobby, actor)
					end
				end
				MapService.restore()
			end,
			changed = broadcast,
		},
	})
end

-- Between rounds, gives people the places bots were keeping.
local function tidyBots()
	local humans = #Players:GetPlayers()
	if humans == 0 then
		BotService.trim(0)
	elseif not machine:isLive() then
		BotService.trim(ActorRules.trimBots(BotService.count(), humans, config.MaxPlayers))
	end
end

function RoundService.start()
	NetworkService.on(NetNames.RequestSnapshot, function(player)
		SpawnService.markClientReady(player)
		sendSnapshot(player, readyIds())
		ProfileService.send(player)
	end)
	NetworkService.on(NetNames.RequestMapReady, function(player: Player, roundId: any)
		if roundId == machine.roundId then
			MovementService.arrived(ActorRules.humanKey(player.UserId))
		end
	end)
	NetworkService.on(NetNames.RequestBots, function(_player: Player, change: any)
		if change == 1 then
			if
				ActorRules.canAddBot(
					machine.phase,
					BotService.count(),
					#Players:GetPlayers(),
					config.MaxPlayers
				)
			then
				BotService.add()
			end
		elseif change == -1 and not machine:isLive() then
			BotService.remove()
		end
		refresh()
	end)
	NetworkService.on(NetNames.RequestRole, function(player: Player, wish: any)
		if (wish == "Auto" or wish == "Beast" or wish == "Hider") and isFree(player) then
			rolePreference[player] = wish
			refresh()
		end
	end)
	ProfileService.start(isFree, function(player)
		ProfileService.send(player)
		refresh()
	end)
	MovementService.start()
	WeaponService.start(RoundService, SpectatorService.all)
	DetectionService.start(RoundService, SpectatorService.hunterWatchers)
	ProximityService.start(RoundService)
	ContactService.start(RoundService)
	AbilityService.start(RoundService)
	FlameService.start(RoundService)
	SpectatorService.start(RoundService, function(player)
		DetectionService.join(player, now())
	end)
	SpawnService.start(function(actor)
		machine:playerDied(actor.key)
	end)
	AdminRoomService.start(isFree)
	Players.PlayerRemoving:Connect(function(player)
		local key = ActorRules.humanKey(player.UserId)
		SpawnService.forget(player)
		rolePreference[player] = nil
		MovementService.stop(key)
		machine:playerLeft(key)
		-- Bots never play on by themselves.
		local someone = false
		for _, id in machine.roster do
			local actor = ActorService.get(id)
			someone = someone or (actor ~= nil and actor.player ~= nil and actor.player ~= player)
		end
		if not someone then
			machine:abort("Everyone left.")
		end
	end)
	task.spawn(function()
		local shown = ""
		while true do
			machine:step()
			tidyBots()
			-- Only the waiting room shows who is ready.
			local ready = readyIds()
			local text = `{#ready} {#Players:GetPlayers()} {BotService.count()} {modeOf(ready)}`
			if text ~= shown then
				shown = text
				if not machine:isLive() then
					refresh()
				end
			end
			task.wait(0.1)
		end
	end)
end

-- Read-only facts and the one way to tag, for the other services.
function RoundService.canAct(actor: Actor, roundId: any): boolean
	return machine.phase == "HuntPhase"
		and type(roundId) == "string"
		and roundId == machine.roundId
		and machine:isActive(actor.key, "Seeker")
		and not RoundRules.isExpired(now(), machine.deadline)
end

function RoundService.context(): { roundId: string, deadline: number, now: number, phase: string }
	return { roundId = machine.roundId, deadline = machine.deadline, now = now(), phase = machine.phase }
end

function RoundService.activeHiders(): { Actor }
	local actors = {}
	for _, key in machine:activeHiders() do
		local actor = ActorService.get(key)
		if actor then
			table.insert(actors, actor)
		end
	end
	return actors
end

function RoundService.tagMany(beast: Actor, targets: { Actor }): { string }
	local keys = {}
	for _, target in targets do
		table.insert(keys, target.key)
	end
	return machine:tagMany(machine.roundId, beast.key, keys)
end

return RoundService
