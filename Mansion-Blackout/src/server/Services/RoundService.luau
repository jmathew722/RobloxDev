--!strict
-- Runs the RoundMachine against real people and bots: map, teleports, equipment, snapshots.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ActorRules = require(Shared.ActorRules)
local Catalog = require(Shared.Catalog)
local NetNames = require(Shared.NetNames)
local TauntService = require(script.Parent.TauntService)
local DuelService = require(script.Parent.DuelService)
local RoundRules = require(Shared.RoundRules)
local Outfits = require(Shared.Outfits)
local RewardRules = require(Shared.RewardRules)
local SamuraiRules = require(Shared.SamuraiRules)
local StatsRules = require(Shared.StatsRules)
local WheelRules = require(Shared.WheelRules)
local RoundMachine = require(script.Parent.Parent.Logic.RoundMachine)
local SeatRules = require(script.Parent.Parent.Logic.SeatRules)
local AbilityService = require(script.Parent.AbilityService)
local AdminRoomService = require(script.Parent.AdminRoomService)
local AdminRunService = require(script.Parent.AdminRunService)
local ActorService = require(script.Parent.ActorService)
local BotService = require(script.Parent.BotService)
local BulletService = require(script.Parent.BulletService)
local BurnService = require(script.Parent.BurnService)
local ContactService = require(script.Parent.ContactService)
local DevService = require(script.Parent.DevService)
local FieldService = require(script.Parent.FieldService)
local FlameService = require(script.Parent.FlameService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local ProfileService = require(script.Parent.ProfileService)
local SpawnService = require(script.Parent.SpawnService)
local TradeService = require(script.Parent.TradeService)
local MapService = require(script.Parent.MapService)
local WeaponService = require(script.Parent.WeaponService)
local DetectionService = require(script.Parent.DetectionService)
local FlashStepService = require(script.Parent.FlashStepService)
local ZoneService = require(script.Parent.ZoneService)
local ZoneRules = require(Shared.ZoneRules)
local ProductService = require(script.Parent.ProductService)
local ProximityService = require(script.Parent.ProximityService)
local SpectatorService = require(script.Parent.SpectatorService)
local Settings = require(script.Parent.Settings)

local RoundService = {}

type Actor = ActorService.Actor

local config = Settings.values
local random = Random.new()
local locked: Catalog.Loadout = table.clone(Catalog.default)
local lockedStats: StatsRules.Stats = StatsRules.fresh()
local rolePreference: { [Player]: string } = {} -- "Auto", "Beast" or "Hider", for the next round with bots
local seat: Player? = nil -- who has reserved the Beast's place in it
local lockedTaunts: { [string]: string } = {}
local gemCount, catchCount = 0, 0
local closing = false
local judging = false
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
		if SpawnService.isReady(actor) and mayPlay(player) and not TradeService.isTrading(player) then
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
	local entries: { SeatRules.Entry } = {}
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
		table.insert(entries, {
			human = actor ~= nil and actor.player ~= nil,
			wish = actor and actor.player and rolePreference[actor.player],
		})
	end
	local pool = SeatRules.pool(entries)
	return pool[random:NextInteger(1, #pool)]
end

-- A wish is for one round only.
local function clearWishes()
	rolePreference, seat = {}, nil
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
		and not DuelService.isDueling(player)
end

-- Everyone in the round and what they are. For an Angel's eyes only.
local function marksFor(participant: any): { { key: string, role: string } }?
	if not participant or participant.role ~= "Angel" or participant.status ~= "Active" then
		return nil
	end
	local marks = {}
	for _, key in machine.roster do
		local other = machine.participants[key]
		if other.status == "Active" and other ~= participant then
			table.insert(marks, { key = key, role = other.role })
		end
	end
	return marks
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
		proBots = BotService.proCount(),
		mode = if running then machine.mode else modeOf(ready),
		rosterSize = #machine.roster,
		mapId = MapService.layout.variant,
		hunterKey = machine.seekerId or "",
		hidersActive = #machine:activeHiders(),
		hidersTotal = machine:hiderTotal(),
		role = if participant then participant.role else "None",
		status = if participant then participant.status else "Lobby",
		cause = if participant then participant.cause else nil,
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
			else StatsRules.visionRange(config, lockedStats, locked.weapon),
		clearView = machine:isLive() and locked.weapon == "FlashStep",
		zoneStep = if machine:isLive() then ZoneRules.step(config, locked.weapon, locked.circle) else 0,
		rolePreference = rolePreference[player] or "Auto",
		seatHolder = if not seat then "" elseif seat.DisplayName ~= "" then seat.DisplayName else seat.Name,
		dueling = DuelService.isDueling(player),
		broken = MapService.brokenGroups(),
		marks = if machine:isLive() then marksFor(participant) else nil,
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
	locked = if beast.player
		then ProfileService.loadout(beast.player)
		else table.clone(Settings.forcedLoadout or BotService.loadoutFor(beast))
	lockedStats = if beast.player then ProfileService.stats(beast.player) else StatsRules.fresh()
	-- Hiders keep the Taunt Role they had chosen when the round locked.
	lockedTaunts = {}
	for _, actor in hiders do
		lockedTaunts[actor.key] = if actor.player
			then ProfileService.loadout(actor.player).taunt
			else BotService.tauntFor(actor)
	end
	ProximityService.setCircle(locked.circle)
	DetectionService.reset()
	if
		not SpawnService.wear(beast, 1)
		or not SpawnService.holdSeeker(beast)
		or not SpawnService.placeHiders(hiders)
	then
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
	clearWishes() -- used now; a round that could not be set up leaves them for the next
	return true
end

-- The Beast took somebody out. Everybody who can see the place sees its gemstone; the Beast and the Mini
-- are only told that it happened, so that nothing in the dark gives anybody away.
local function showGem(key: string, at: Vector3?)
	if locked.gem == "NoGem" then
		return
	end
	gemCount += 1
	local function data(place: Vector3?): any
		return { roundId = machine.roundId, serial = gemCount, gem = locked.gem, at = place }
	end
	local told: { [Player]: boolean } = {}
	for _, actor in RoundService.playing() do
		if actor.player then
			local participant = machine.participants[actor.key]
			local dark = participant.role == "Seeker" or participant.role == "Mini"
			told[actor.player] = true
			NetworkService.send(NetNames.GemCue, actor.player, data(if dark then nil else at))
		end
	end
	local blind: { [Player]: boolean } = {}
	for _, player in SpectatorService.hunterWatchers() do
		blind[player] = true
	end
	for _, player in SpectatorService.all() do
		if not told[player] then
			told[player] = true
			NetworkService.send(NetNames.GemCue, player, data(if blind[player] then nil else at))
		end
	end
	local victim = ActorService.get(key)
	if victim and victim.player and not told[victim.player] then
		NetworkService.send(NetNames.GemCue, victim.player, data(at))
	end
end

-- And its costume leaves its own mark there, with a figure for the one who was caught. This one the Beast sees
-- as well, for a second and never moving: that person is out already, and it says nothing about the others.
local function showCatch(key: string, root: BasePart)
	catchCount += 1
	local _, yaw = root.CFrame:ToOrientation()
	local data =
		{ roundId = machine.roundId, serial = catchCount, skin = locked.skin, at = root.Position, yaw = yaw }
	local told: { [Player]: boolean } = {}
	local function tell(player: Player?)
		if player and not told[player] then
			told[player] = true
			NetworkService.send(NetNames.CatchCue, player, data)
		end
	end
	for _, actor in RoundService.playing() do
		if machine.participants[actor.key].role ~= "Mini" then
			tell(actor.player)
		end
	end
	for _, player in SpectatorService.all() do
		tell(player)
	end
	local victim = ActorService.get(key)
	tell(if victim then victim.player else nil)
end

local function standDown()
	BotService.stop()
	ZoneService.clear()
	FlashStepService.clear()
	FieldService.clear()
	WeaponService.clear()
	FlameService.clear()
	BurnService.clear()
	AbilityService.clear()
	ProximityService.reset()
	DetectionService.reset()
	TauntService.clear()
	MovementService.stopAll(machine.roster)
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
		perks = function(key)
			local actor = ActorService.get(key)
			return if actor and actor.player then ProfileService.perks(actor.player) else {}
		end,
		verdict = function(key, at, attack)
			return TauntService.verdict(key, at or now(), attack)
		end,
		closing = function()
			return closing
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
				local widths: { [string]: number } = {}
				for key, participant in machine.participants do
					widths[key] = if participant.perks.skull then config.SkullWidth else 1
				end
				WeaponService.equip(beast, locked.weapon, lockedStats, widths[beast.key])
				FlameService.equip(beast, locked.weapon, lockedStats, machine.roundId, widths[beast.key])
				if locked.weapon == "FlashStep" then
					FlashStepService.begin(beast)
				end
				ZoneService.begin(
					RoundService.activeHiders(),
					ZoneRules.step(config, locked.weapon, locked.circle)
				)
				TauntService.begin(RoundService.activeHiders(), lockedTaunts, widths)
				AbilityService.equip(beast, locked.ability, machine.roundId, now())
				return true
			end,
			due = function()
				RoundService.due()
			end,
			participantOut = function(key, status, cause)
				FieldService.out(key)
				ProximityService.forget(key)
				ZoneService.forget(key)
				DetectionService.remove(key)
				MovementService.stop(key)
				TauntService.out(key)
				local actor = ActorService.get(key)
				-- The machine calls this once for each person it really took out, whatever the weapon was.
				if actor and status == "Eliminated" and cause == "Tag" then
					local root = ActorService.root(actor)
					showGem(key, if root then root.Position else nil)
					if root then
						showCatch(key, root)
					end
				end
				if actor then
					NetworkService.send(
						NetNames.EliminationNotice,
						actor.player,
						{ roundId = machine.roundId, status = status, cause = cause }
					)
					if status == "Eliminated" then
						task.spawn(SpawnService.toLobby, actor)
					end
				end
			end,
			roleChanged = function(key, role)
				DetectionService.remove(key)
				ProximityService.forget(key)
				ZoneService.forget(key)
				TauntService.become(key, role, RoundService.hunter(), function(body)
					Outfits.beast(body, locked.skin)
				end)
			end,
			quit = function(roundId, id, attempt)
				local userId = ActorRules.userId(id)
				if userId then
					ProfileService.award(userId, {
						roundId = roundId,
						amount = 0,
						candidate = "Trophies",
						wild = { attempt = attempt, decision = "Quit" },
						completedAt = math.floor(now()),
					})
				end
			end,
			roundEnded = function()
				local summary = machine.summary
				if summary and summary.outcome == "Aborted" then
					warn(`[Round] stopped: {summary.reason}`)
				end
				standDown()
			end,
			award = function(roundId, awards, completedAt)
				for _, award in awards do
					local userId = ActorRules.userId(award.id)
					if userId then
						ProfileService.award(userId, {
							roundId = roundId,
							amount = award.amount,
							candidate = award.candidate :: any,
							bonus = award.bonus,
							wild = award.wild :: any,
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
		-- Without bots the Beast is always drawn fairly, so a wish made for practice lapses.
		if BotService.count() == 0 and next(rolePreference) then
			for player in rolePreference do
				NetworkService.send(NetNames.Notice, player, {
					text = "No bots left: the Beast is chosen at random.",
				})
			end
			clearWishes()
			refresh()
		end
	end
end

function RoundService.start()
	NetworkService.on(NetNames.RequestSnapshot, function(player)
		SpawnService.markClientReady(player)
		sendSnapshot(player, readyIds())
		ProfileService.send(player)
		TauntService.resend(player)
		FieldService.resend(player)
		ZoneService.resend(player)
		ProximityService.resend(player)
	end)
	NetworkService.on(NetNames.RequestMapReady, function(player: Player, roundId: any)
		if roundId == machine.roundId then
			MovementService.arrived(ActorRules.humanKey(player.UserId))
		end
	end)
	NetworkService.on(NetNames.RequestBots, function(_player: Player, change: any)
		if change == 1 or change == 2 then -- 2 asks for a ProBot
			if
				ActorRules.canAddBot(
					machine.phase,
					BotService.count(),
					#Players:GetPlayers(),
					config.MaxPlayers
				)
			then
				BotService.add(change == 2)
			end
		elseif change == -1 and not machine:isLive() then
			BotService.remove()
		end
		refresh()
	end)
	NetworkService.on(NetNames.RequestRole, function(player: Player, wish: any)
		if (wish ~= "Auto" and wish ~= "Beast" and wish ~= "Hider") or machine:isLive() then
			return
		elseif not isFree(player) or (wish ~= "Auto" and BotService.count() == 0) then
			return
		end
		if wish == "Beast" then
			local holder = seat and seat.Name
			if not SeatRules.canReserve(BotService.count(), holder, player.Name) then
				NetworkService.send(
					NetNames.Notice,
					player,
					{ text = `{(seat :: Player).DisplayName} has already asked to be the Beast.` }
				)
				return
			end
			seat = player
		elseif seat == player then
			seat = nil
		end
		rolePreference[player] = if wish == "Auto" then nil else wish
		refresh()
	end)
	ProfileService.start(isFree, function(player)
		ProfileService.send(player)
		refresh()
	end)
	ProfileService.products = function()
		return { [SamuraiRules.ID] = ProductService.status() }
	end
	ProfileService.onProduct = ProductService.prompt
	ProductService.start(ProfileService.send)
	MovementService.start()
	BulletService.start()
	WeaponService.start(RoundService, SpectatorService.all)
	DetectionService.start(RoundService, SpectatorService.hunterWatchers)
	ProximityService.start(RoundService)
	ContactService.start(RoundService)
	AbilityService.start(RoundService)
	FlameService.start(RoundService)
	BurnService.start()
	SpectatorService.start(RoundService, function(player)
		DetectionService.join(player, now())
	end)
	TauntService.start(RoundService, SpectatorService.all, SpectatorService.hunterWatchers)
	FieldService.start(RoundService, SpectatorService.all, SpectatorService.hunterWatchers)
	ZoneService.start(RoundService)
	FlashStepService.start()
	DuelService.start(isFree)
	TradeService.start(isFree)
	AdminRunService.start(isFree)
	SpawnService.start(function(actor)
		machine:playerDied(actor.key)
		DuelService.died(actor)
	end)
	game:BindToClose(function()
		closing = true
	end)
	AdminRoomService.start(isFree)
	Players.PlayerRemoving:Connect(function(player)
		local key = ActorRules.humanKey(player.UserId)
		SpawnService.forget(player)
		rolePreference[player] = nil
		if seat == player then
			seat = nil
		end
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
			local text =
				`{#ready} {#Players:GetPlayers()} {BotService.count()} {BotService.proCount()} {modeOf(ready)}`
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

function RoundService.participant(actor: Actor): any
	return machine.participants[actor.key]
end

-- Everyone still in the round, whatever they are now.
function RoundService.playing(): { Actor }
	local actors = {}
	for _, key in machine.roster do
		local actor = ActorService.get(key)
		if actor and RoundService.isPlaying(actor) then
			table.insert(actors, actor)
		end
	end
	return actors
end

-- May this person use a power of this role now? The revision must be the one they have today.
function RoundService.mayAct(actor: Actor, roundId: any, revision: any, role: string): boolean
	local participant = machine.participants[actor.key]
	return machine.phase == "HuntPhase"
		and roundId == machine.roundId
		and participant ~= nil
		and participant.revision == revision
		and machine:isActive(actor.key, role)
		and not RoundRules.isExpired(now(), machine.deadline)
end

function RoundService.isShielded(actor: Actor, at: number?): boolean
	return TauntService.isShielded(actor.key, at or now())
end

-- Everything whose time has come, in the order it fell due: a second in the Dead Zone that filled up before a
-- device went off counts first, and at the very same moment the device does. Never starts over inside itself.
function RoundService.due()
	if judging then
		return
	end
	judging = true
	local ok, problem = pcall(function()
		BulletService.step()
		local device = FieldService.nextDue()
		if device and device <= now() then
			ZoneService.step(device)
		end
		FieldService.step()
		ZoneService.step()
	end)
	judging = false
	if not ok then
		warn(`[Round] {problem}`)
	end
end

function RoundService.drain(roundId: string, keys: { string }, dueAt: number): { string }
	return machine:drain(roundId, keys, dueAt)
end

function RoundService.bombSpent(): boolean
	return machine.bombSpent
end

function RoundService.plant(roundId: string, actor: Actor): boolean
	return machine:plant(roundId, actor.key)
end

function RoundService.blast(
	roundId: string,
	planter: Actor,
	caught: { string },
	beast: boolean,
	dueAt: number
): boolean
	return machine:blast(roundId, planter.key, caught, beast, dueAt)
end

function RoundService.miniClaimed(): boolean
	return machine.miniClaimedBy ~= nil
end

function RoundService.beastHealth(): number
	return machine.beastHealth
end

function RoundService.punch(roundId: string, actor: Actor): boolean
	return machine:punch(roundId, actor.key)
end

function RoundService.wound(roundId: string, actor: Actor, share: number, living: boolean): boolean
	return machine:wound(roundId, actor.key, share, living)
end

-- Only in these does anything count for good.
function RoundService.isQualifying(): boolean
	return machine.mode == "Qualifying"
end

function RoundService.convert(roundId: string, actor: Actor): boolean
	return machine:convert(roundId, actor.key)
end

-- `attack` names the swing, for one that can touch the same Hider again and again.
function RoundService.tagMany(beast: Actor, targets: { Actor }, attack: string?): { string }
	local keys = {}
	for _, target in targets do
		table.insert(keys, target.key)
	end
	return machine:tagMany(machine.roundId, beast.key, keys, attack)
end

return RoundService
