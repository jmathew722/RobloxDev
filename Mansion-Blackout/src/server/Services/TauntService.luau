--!strict
-- Everything a Hider's Taunt Role can do, and what the Mini Beast and the Angel can do after it. A client
-- says only which action it wants (and, for the syringe, which way it looks). Who, where, when, how far and
-- whether it counts are all worked out here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local FlightRules = require(Shared.FlightRules)
local NetNames = require(Shared.NetNames)
local TauntRules = require(Shared.TauntRules)
local ContactRules = require(script.Parent.Parent.Logic.ContactRules)
local ProximityRules = require(script.Parent.Parent.Logic.ProximityRules)
local WeaponRules = require(script.Parent.Parent.Logic.WeaponRules)
local ActorService = require(script.Parent.ActorService)
local BurstService = require(script.Parent.BurstService)
local DetectionService = require(script.Parent.DetectionService)
local FieldService = require(script.Parent.FieldService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)

local TauntService = {}

type Actor = ActorService.Actor
-- One per Hider for the whole round, whatever they turn into.
type Kit = {
	actor: Actor,
	taunt: string,
	width: number, -- Skull
	sequence: number,
	screamUntil: number,
	exposedUntil: number,
	screamReadyAt: number,
	punchReadyAt: number,
	injector: TauntRules.Injector,
	armedUntil: number?,
	shieldUntil: number?,
	shield: ForceField?,
	protectReadyAt: number,
	alertUntil: number,
	alertReadyAt: number,
	flashSpent: boolean,
	burstReadyAt: number, -- Dash
	safe: CFrame?, -- the last good place, for a protected fall or an Angel out of bounds
	safeAt: number,
}
type Flight = {
	kit: Kit,
	serial: number,
	revision: number,
	origin: Vector3,
	direction: Vector3,
	launchedAt: number,
	life: number,
	at: Vector3,
	time: number,
}
type Impact = { flight: Flight, time: number, position: Vector3, beast: boolean }

local config = Settings.values
local round: any
local kits: { [string]: Kit } = {}
local flights: { Flight } = {}
local serial = 0
local watchers: () -> { Player }, beastWatchers: () -> { Player }

-- What this player may know about their own powers.
local function publish(kit: Kit, note: string?)
	local participant = round.participant(kit.actor)
	if not kit.actor.player or not participant then
		return
	end
	NetworkService.send(NetNames.RoleState, kit.actor.player, {
		roundId = round.context().roundId,
		revision = participant.revision,
		role = participant.role,
		status = participant.status,
		taunt = kit.taunt,
		screamUntil = kit.screamUntil,
		exposedUntil = kit.exposedUntil,
		screamReadyAt = kit.screamReadyAt,
		punchReadyAt = kit.punchReadyAt,
		punches = participant.punches,
		injector = {
			state = kit.injector.state,
			session = kit.injector.session,
			hits = kit.injector.hits,
			readyAt = kit.injector.until_,
		},
		seatTaken = round.miniClaimed(),
		armedUntil = kit.armedUntil or 0,
		armed = kit.armedUntil ~= nil,
		shieldUntil = kit.shieldUntil or 0,
		protectReadyAt = kit.protectReadyAt,
		alertUntil = kit.alertUntil,
		alertReadyAt = kit.alertReadyAt,
		plantedUntil = FieldService.plantedUntil(kit.actor.key) or 0,
		bombSpent = round.bombSpent(),
		flashSpent = kit.flashSpent,
		burstReadyAt = kit.burstReadyAt,
		note = note,
	})
end

-- Everyone who sees the normal world: Hiders, Angels, the Mini and people watching a Hider. The Beast and
-- whoever looks through it get nothing, because a cue has a place in it.
local function allies(): { Player }
	local list = {}
	local hunter = round.hunter()
	local through: { [Player]: boolean } = {}
	for _, player in beastWatchers() do
		through[player] = true
	end
	for _, player in watchers() do
		if not through[player] then
			table.insert(list, player)
		end
	end
	for _, actor in round.playing() :: { Actor } do
		if actor.player and actor ~= hunter then
			table.insert(list, actor.player)
		end
	end
	return list
end

local function cue(players: { Player }, data: any)
	data.roundId = round.context().roundId
	for _, player in players do
		NetworkService.send(NetNames.RoleCue, player, data)
	end
end

local function toBeast(data: any)
	local hunter = round.hunter()
	local list = beastWatchers()
	if hunter and hunter.player then
		table.insert(list, hunter.player)
	end
	cue(list, data)
end

-- ---------------------------------------------------------------- Shout & Slap

local function scream(kit: Kit, context: any)
	if context.now < kit.screamReadyAt or MovementService.isFrozen(kit.actor.key) then
		return
	end
	kit.screamUntil = math.min(context.now + config.ScreamSeconds, context.deadline)
	kit.exposedUntil = math.min(context.now + config.ScreamRevealSeconds, context.deadline)
	kit.screamReadyAt = context.now + config.ScreamCooldownSeconds
	MovementService.scream(kit.actor.key, kit.screamUntil)
	DetectionService.grant(
		round.hunter(),
		`Scream:{kit.actor.key}`,
		{ kit.actor },
		context,
		context.now + config.ScreamRevealSeconds
	)
	publish(kit)
	local data = { kind = "Scream", key = kit.actor.key }
	cue(allies(), data)
	toBeast(data) -- it is a scream: the Beast hears it, and sees them anyway
end

-- Would a palm thrown now reach this body, with nothing solid in between? Shared with the duel.
function TauntService.palm(from: Actor, to: Actor, width: number): boolean
	local mine, theirs = ActorService.root(from), ActorService.root(to)
	if not mine or not theirs then
		return false
	end
	local offset, look = theirs.Position - mine.Position, mine.CFrame.LookVector
	if not TauntRules.punchReaches(config, offset.X, offset.Y, offset.Z, look.X, look.Z, width) then
		return false
	end
	local params = ActorService.worldParams()
	for _, height in { 0, 1.5 } do
		local point = theirs.Position + Vector3.new(0, height, 0)
		if workspace:Raycast(mine.Position, point - mine.Position, params) == nil then
			return true
		end
	end
	return false
end

local function punch(kit: Kit, context: any)
	local participant = round.participant(kit.actor)
	if
		context.now < kit.punchReadyAt
		or participant.punches >= config.PunchesEach
		or MovementService.isFrozen(kit.actor.key)
	then
		return
	end
	kit.punchReadyAt = context.now + config.PunchRecoverySeconds
	publish(kit)
	cue(allies(), { kind = "Punch", key = kit.actor.key })
	local revision, roundId = participant.revision, context.roundId
	local body = ActorService.character(kit.actor)
	task.delay(config.PunchContactSeconds, function()
		-- Everything is asked again at the moment of contact.
		local beast = round.hunter()
		if
			kits[kit.actor.key] ~= kit
			or not beast
			or not round.mayAct(kit.actor, roundId, revision, "Hider")
			or ActorService.character(kit.actor) ~= body
			or MovementService.isFrozen(kit.actor.key)
			or not TauntService.palm(kit.actor, beast, kit.width)
		then
			return
		end
		local health = round.beastHealth() - 1
		local everyone = allies()
		if round.punch(roundId, kit.actor) then
			-- That may have been the last one: the round is over by now, and these are only words and light.
			local data = { kind = "Struck", by = kit.actor.key, health = health, roundId = roundId }
			for _, player in everyone do
				NetworkService.send(NetNames.RoleCue, player, data)
			end
			if beast.player then
				NetworkService.send(
					NetNames.RoleCue,
					beast.player,
					{ kind = "Hurt", health = health, roundId = roundId }
				)
			end
			publish(kit)
		end
	end)
end

-- ---------------------------------------------------------------- Beast Cell Extractor

local function launch(kit: Kit, context: any, payload: any)
	if type(payload) ~= "table" or typeof(payload.aim) ~= "Vector3" then
		return
	end
	local aim = payload.aim
	local x, y, z = WeaponRules.normalizeAim(aim.X, aim.Y, aim.Z)
	local root = ActorService.root(kit.actor)
	if not (x and y and z) or not root or round.miniClaimed() then
		return
	end
	if not TauntRules.injectorFire(config, kit.injector, context.now, payload.session) then
		return
	end
	local direction = Vector3.new(TauntRules.clampPitch(x, y, z, config.InjectorMaxPitch))
	local origin = root.Position + Vector3.new(0, 1.2, 0) + direction * 0.8
	serial += 1
	local flight: Flight = {
		kit = kit,
		serial = serial,
		revision = round.participant(kit.actor).revision,
		origin = origin,
		direction = direction,
		launchedAt = context.now,
		life = TauntRules.flightTime(config, direction.X, direction.Z),
		at = root.Position, -- the first step also checks the arm is not through a wall
		time = 0,
	}
	table.insert(flights, flight)
	publish(kit)
	cue(allies(), { kind = "Throw", key = kit.actor.key, from = origin, direction = direction })
end

-- Moves one syringe on and says what it met first, if anything.
local function advance(flight: Flight, now: number, params: RaycastParams): Impact?
	local beast = round.hunter()
	local body = beast and ActorService.root(beast)
	local target = math.min(now - flight.launchedAt, flight.life)
	while flight.time < target do
		local before = flight.time
		local after = math.min(before + 1 / 60, target)
		local x, y, z = TauntRules.flight(
			config,
			flight.origin.X,
			flight.origin.Y,
			flight.origin.Z,
			flight.direction.X,
			flight.direction.Y,
			flight.direction.Z,
			after
		)
		local from, to = flight.at, Vector3.new(x, y, z)
		local step = to - from
		local length = step.Magnitude
		flight.at, flight.time = to, after
		if length < 1e-4 then
			continue
		end
		local wall = workspace:Raycast(from, step, params)
		local reach = if wall then wall.Distance else length
		if body then
			local frame = CFrame.lookAt(
				body.Position,
				body.Position + (body.CFrame.LookVector * Vector3.new(1, 0, 1) + Vector3.new(0, 0, 1e-5)).Unit
			)
			local o, d = frame:PointToObjectSpace(from), frame:VectorToObjectSpace(step / length)
			local radius, width = config.InjectorRadius, flight.kit.width
			local hit = WeaponRules.rayBox(
				o.X,
				o.Y,
				o.Z,
				d.X,
				d.Y,
				d.Z,
				(ContactRules.HALF_WIDTH + radius) * width,
				ContactRules.HALF_HEIGHT + radius,
				(ContactRules.HALF_DEPTH + radius) * width
			)
			-- The widened edge must not reach round a corner: something of the body has to be in the open.
			if hit and hit <= reach then
				local point = from + step / length * hit
				if workspace:Raycast(point, body.Position - point, params) == nil then
					local moment = flight.launchedAt + before + (after - before) * hit / length
					return { flight = flight, time = moment, position = point, beast = true }
				end
			end
		end
		if wall then
			local moment = flight.launchedAt + before + (after - before) * wall.Distance / length
			return { flight = flight, time = moment, position = wall.Position, beast = false }
		end
	end
	if flight.time >= flight.life then
		return { flight = flight, time = flight.launchedAt + flight.life, position = flight.at, beast = false }
	end
	return nil
end

local function closeInjectors()
	flights = {}
	for _, kit in kits do
		if kit.taunt == "Extractor" and round.participant(kit.actor).role == "Hider" then
			TauntRules.injectorCancel(kit.injector)
			publish(kit, "The Mini Beast is taken.")
		end
	end
end

local function extracted(impact: Impact, context: any)
	local kit = impact.flight.kit
	if
		not round.mayAct(kit.actor, context.roundId, impact.flight.revision, "Hider")
		or round.miniClaimed()
		or impact.time >= context.deadline
	then
		return
	end
	kit.injector.hits += 1
	cue(allies(), {
		kind = "Extract",
		key = kit.actor.key,
		at = impact.position,
		hits = kit.injector.hits,
	})
	toBeast({ kind = "Jab" }) -- something stung: no direction, no name
	if kit.injector.hits >= config.InjectorHits then
		round.convert(context.roundId, kit.actor)
	else
		publish(kit)
	end
end

local function stepFlights()
	if #flights == 0 then
		return
	end
	local context = round.context()
	if context.phase ~= "HuntPhase" or context.now >= context.deadline then
		flights = {}
		return
	end
	local params = ActorService.worldParams()
	local impacts: { Impact }, flying = {}, {}
	for _, flight in flights do
		local impact = if round.mayAct(flight.kit.actor, context.roundId, flight.revision, "Hider")
			then advance(flight, context.now, params)
			else { flight = flight, time = 0, position = flight.at, beast = false }
		if impact then
			table.insert(impacts, impact)
		else
			table.insert(flying, flight)
		end
	end
	flights = flying
	-- Two on the same tick: the earlier touch first, then the earlier throw.
	table.sort(impacts, function(a: Impact, b: Impact)
		return TauntRules.earlier(a.time, a.flight.serial, b.time, b.flight.serial)
	end)
	for _, impact in impacts do
		if impact.beast then
			extracted(impact, context)
		end
	end
end

-- ---------------------------------------------------------------- Mini Beast

local function alert(kit: Kit, context: any)
	if context.now < kit.alertReadyAt then
		return
	end
	local root = ActorService.root(kit.actor)
	if not root then
		return
	end
	local list: { TauntRules.Candidate } = {}
	for _, hider in round.activeHiders() :: { Actor } do
		local other = ActorService.root(hider)
		if other then
			local offset = other.Position - root.Position
			if math.abs(offset.Y) <= config.ProximityVertical then
				table.insert(list, { key = hider.key, distance = math.sqrt(offset.X ^ 2 + offset.Z ^ 2) })
			end
		end
	end
	local target = ActorService.get(TauntRules.nearest(list, config.AlertRadius))
	if not target then
		publish(kit, "No Hider nearby.")
		return
	end
	kit.alertReadyAt = context.now + config.AlertCooldownSeconds
	kit.alertUntil = math.min(context.now + config.AlertRevealSeconds, context.deadline)
	DetectionService.grant(
		round.hunter(),
		`Alert:{kit.actor.key}`,
		{ target },
		context,
		kit.alertUntil,
		kit.actor.player
	)
	publish(kit)
	cue(allies(), { kind = "Alert", key = kit.actor.key })
end

-- ---------------------------------------------------------------- Angel

local function arm(kit: Kit, context: any)
	local beast = round.hunter()
	local mine, theirs = ActorService.root(kit.actor), beast and ActorService.root(beast)
	if kit.armedUntil or not mine or not theirs or MovementService.isFrozen(kit.actor.key) then
		return
	end
	local offset = mine.Position - theirs.Position
	-- The line where the Beast's circle begins, not the wider one where it lets go.
	if ProximityRules.tier(config, 0, offset.X, offset.Y, offset.Z) == 0 then
		publish(kit, "Get closer to the Beast.")
		return
	end
	kit.armedUntil = math.min(context.now + config.ArmSeconds, context.deadline)
	publish(kit)
	cue(allies(), { kind = "Armed", key = kit.actor.key })
end

local function endShield(kit: Kit)
	kit.shieldUntil = nil
	if kit.shield then
		kit.shield:Destroy()
		kit.shield = nil
	end
end

local function protect(kit: Kit, context: any, payload: any)
	local root = ActorService.root(kit.actor)
	if context.now < kit.protectReadyAt or not root then
		return
	end
	local wanted = if type(payload) == "table" then payload.target else nil
	local list: { TauntRules.Candidate } = {}
	for _, hider in round.activeHiders() :: { Actor } do
		local other, theirs = ActorService.root(hider), kits[hider.key]
		if
			other
			and theirs
			and (wanted == nil or wanted == hider.key)
			and not FieldService.plantedUntil(hider.key) -- nothing saves the planter
			and not TauntRules.active(context.now, theirs.shieldUntil)
		then
			table.insert(list, { key = hider.key, distance = (other.Position - root.Position).Magnitude })
		end
	end
	local key = TauntRules.nearest(list, config.ProtectRadius)
	local target = if key then kits[key] else nil
	if not key or not target then
		publish(kit, if wanted then "They cannot be protected now." else "No Hider close enough.")
		return
	end
	round.due() -- whatever fell due before this still happened
	if not round.isPlaying(target.actor) or round.participant(target.actor).role ~= "Hider" then
		return
	end
	kit.protectReadyAt = context.now + config.ProtectCooldownSeconds
	endShield(target)
	target.shieldUntil = math.min(context.now + config.ProtectSeconds, context.deadline)
	local body = ActorService.character(target.actor)
	if body then
		local field = Instance.new("ForceField")
		field.Visible = false
		field.Parent = body
		target.shield = field
	end
	publish(kit)
	publish(target)
	cue(allies(), { kind = "Shield", key = key, by = kit.actor.key, untilTime = target.shieldUntil })
end

-- ---------------------------------------------------------------- Self-Destruct and Flashbang

local function plant(kit: Kit, context: any)
	local key = kit.actor.key
	if round.bombSpent() then
		publish(kit, "Self-Destruct already used this round.")
		return
	elseif TauntRules.active(context.now, kit.shieldUntil) then
		publish(kit, "Wait for protection to end.")
		return
	elseif MovementService.isFrozen(key) then
		return
	end
	local placed, note = FieldService.place(kit.actor, "Bomb", function()
		return round.plant(context.roundId, kit.actor)
	end)
	-- One for the whole team: everyone who carries it learns that it is gone.
	for _, other in kits do
		if other == kit then
			publish(kit, note)
		elseif placed and other.taunt == "SelfDestruct" then
			publish(other)
		end
	end
	if placed then
		-- The Mini Beast must not learn of it before the Beast does.
		local list = {}
		for _, player in allies() do
			local other = kits[ActorService.ofPlayer(player).key]
			if not other or round.participant(other.actor).role ~= "Mini" then
				table.insert(list, player)
			end
		end
		cue(list, { kind = "Plant", key = key })
	end
end

local function flash(kit: Kit)
	if kit.flashSpent or MovementService.isFrozen(kit.actor.key) then
		return
	end
	local placed, note = FieldService.place(kit.actor, "Flash", function()
		kit.flashSpent = true
		return true
	end)
	publish(kit, note)
	if placed then
		cue(allies(), { kind = "Flash", key = kit.actor.key })
	end
end

local function burst(kit: Kit, context: any)
	local key = kit.actor.key
	if context.now < kit.burstReadyAt or MovementService.isFrozen(key) or MovementService.isGliding(key) then
		return
	end
	local from, to, note = BurstService.go(kit.actor)
	if from then
		kit.burstReadyAt = context.now + config.BurstCooldownSeconds
		-- Only those who see the normal world: the Beast must learn nothing from it.
		cue(allies(), { kind = "Burst", key = key, from = from, to = to })
	end
	publish(kit, note)
end

-- ---------------------------------------------------------------- requests

local ROLE_OF: { [string]: string } = {
	Scream = "Hider",
	Punch = "Hider",
	Aim = "Hider",
	Cancel = "Hider",
	Launch = "Hider",
	Arm = "Hider",
	Plant = "Hider",
	Flash = "Hider",
	Burst = "Hider",
	Alert = "Mini",
	Protect = "Angel",
}
local TAUNT_OF: { [string]: string } = {
	Scream = "ShoutSlap",
	Punch = "ShoutSlap",
	Aim = "Extractor",
	Cancel = "Extractor",
	Launch = "Extractor",
	Arm = "Angel",
	Plant = "SelfDestruct",
	Flash = "Flashbang",
	Burst = "Dash",
}

-- The one way in, for the remote and for tests.
function TauntService.act(actor: Actor, roundId: any, revision: any, sequence: any, action: any, payload: any)
	local kit = kits[actor.key]
	local role = if type(action) == "string" then ROLE_OF[action] else nil
	if
		not kit
		or not role
		or type(sequence) ~= "number"
		or sequence ~= sequence
		or sequence <= kit.sequence
		or sequence > 1e9
		or not round.mayAct(actor, roundId, revision, role)
		or (TAUNT_OF[action] and TAUNT_OF[action] ~= kit.taunt)
	then
		return
	end
	kit.sequence = sequence
	local context = round.context()
	if action == "Scream" then
		scream(kit, context)
	elseif action == "Punch" then
		punch(kit, context)
	elseif action == "Aim" then
		if
			not round.miniClaimed()
			and not MovementService.isFrozen(actor.key)
			and TauntRules.injectorAim(config, kit.injector, context.now)
		then
			publish(kit)
			cue(allies(), { kind = "Aim", key = actor.key })
		end
	elseif action == "Cancel" then
		TauntRules.injectorCancel(kit.injector)
		publish(kit)
		cue(allies(), { kind = "Stow", key = actor.key })
	elseif action == "Launch" then
		if not MovementService.isFrozen(actor.key) then
			launch(kit, context, payload)
		end
	elseif action == "Arm" then
		arm(kit, context)
	elseif action == "Plant" then
		plant(kit, context)
	elseif action == "Flash" then
		flash(kit)
	elseif action == "Burst" then
		burst(kit, context)
	elseif action == "Alert" then
		alert(kit, context)
	elseif action == "Protect" then
		protect(kit, context, payload)
	end
end

-- ---------------------------------------------------------------- the round

function TauntService.isShielded(key: string, now: number): boolean
	local kit = kits[key]
	return kit ~= nil and TauntRules.active(now, kit.shieldUntil)
end

-- What a confirmed hit does to this Hider right now.
function TauntService.verdict(key: string, now: number): string
	local kit = kits[key]
	return if kit then TauntRules.verdict(now, kit.shieldUntil, kit.armedUntil) else "Eliminated"
end

local function settle(kit: Kit)
	TauntRules.injectorCancel(kit.injector)
	kit.screamUntil, kit.exposedUntil = 0, 0
	endShield(kit)
end

-- Tagged, or left.
function TauntService.out(key: string)
	local kit = kits[key]
	if kit then
		settle(kit)
		publish(kit)
	end
end

-- The seat was just taken or the tag just landed: the round already knows. This is the body and the powers.
function TauntService.become(key: string, role: string, beast: Actor?, dress: (Model) -> ())
	local kit = kits[key]
	if not kit then
		return
	end
	settle(kit)
	if role == "Mini" then
		closeInjectors()
		if SpawnService.wear(kit.actor, config.MiniScale) then
			local body = ActorService.character(kit.actor)
			if body then
				dress(body)
				body:SetAttribute("Mini", true)
			end
		end
		if beast then
			MovementService.begin(key, config.SeekerWalkSpeed * config.MiniSpeed, false)
			MovementService.follow(key, beast.key)
		end
		toBeast({ kind = "MiniJoined" })
		cue(allies(), { kind = "MiniBorn", key = key })
	else
		MovementService.stop(key)
		SpawnService.makeAngel(kit.actor)
		cue(allies(), { kind = "AngelBorn", key = key })
	end
	kit.safe = nil
	publish(kit)
end

function TauntService.begin(hiders: { Actor }, taunts: { [string]: string }, widths: { [string]: number })
	TauntService.clear()
	for _, actor in hiders do
		local kit: Kit = {
			actor = actor,
			taunt = taunts[actor.key] or "NoTaunt",
			width = widths[actor.key] or 1,
			sequence = 0,
			screamUntil = 0,
			exposedUntil = 0,
			screamReadyAt = 0,
			punchReadyAt = 0,
			injector = TauntRules.injector(),
			armedUntil = nil,
			shieldUntil = nil,
			shield = nil,
			protectReadyAt = 0,
			alertUntil = 0,
			alertReadyAt = 0,
			flashSpent = false,
			burstReadyAt = 0,
			safe = nil,
			safeAt = 0,
		}
		kits[actor.key] = kit
		publish(kit)
	end
end

function TauntService.clear()
	for _, kit in kits do
		endShield(kit)
		local body = ActorService.character(kit.actor)
		if body then
			body:SetAttribute("Angel", nil)
		end
	end
	kits, flights = {}, {}
end

local function guard(kit: Kit, now: number)
	local root = ActorService.root(kit.actor)
	if not root then
		return
	end
	local participant = round.participant(kit.actor)
	local at = root.Position
	if participant.role == "Angel" then
		local box = FlightRules.bounds(MapService.layout)
		-- The client stops itself at the edge; this is for one that does not.
		if not FlightRules.inside(box, at.X, at.Y, at.Z, 6) then
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = kit.safe
				or CFrame.new((box.x0 + box.x1) / 2, (box.y0 + box.y1) / 2, (box.z0 + box.z1) / 2)
			return
		end
		kit.safe = root.CFrame
		return
	end
	if kit.shieldUntil and now >= kit.shieldUntil then
		round.due() -- a blast due while it still held must find it holding
		endShield(kit)
		publish(kit)
	end
	if participant.role ~= "Hider" then
		return
	end
	-- A protected Hider who falls out of the house is put back. Without protection a fall is a fall.
	local floor = workspace:Raycast(at, Vector3.new(0, -5, 0), ActorService.worldParams())
	if floor and now - kit.safeAt > 0.5 then
		kit.safe, kit.safeAt = root.CFrame, now
	elseif TauntRules.active(now, kit.shieldUntil) and kit.safe and at.Y < kit.safe.Y - 24 then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = kit.safe
	end
end

function TauntService.start(roundService: any, spectators: () -> { Player }, hunterWatchers: () -> { Player })
	round, watchers, beastWatchers = roundService, spectators, hunterWatchers
	NetworkService.on(
		NetNames.RequestRoleAction,
		function(player: Player, roundId: any, revision: any, sequence: any, action: any, payload: any)
			TauntService.act(ActorService.ofPlayer(player), roundId, revision, sequence, action, payload)
		end
	)
	RunService.Heartbeat:Connect(stepFlights)
	task.spawn(function()
		while true do
			task.wait(0.1)
			local context = round.context()
			if context.phase ~= "HuntPhase" then
				continue
			end
			for _, kit in kits do
				if not round.isPlaying(kit.actor) then
					continue
				end
				local before = kit.injector.state
				TauntRules.injectorStep(kit.injector, context.now)
				if before == "Aiming" and MovementService.isFrozen(kit.actor.key) then
					TauntRules.injectorCancel(kit.injector)
				end
				if kit.injector.state ~= before then
					publish(kit)
					if before == "Aiming" then
						cue(allies(), { kind = "Stow", key = kit.actor.key })
					end
				end
				guard(kit, context.now)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local kit = kits[ActorService.ofPlayer(player).key]
		if kit then
			endShield(kit)
		end
	end)
end

-- A client that just asked for everything again gets what is left of its powers, never more.
function TauntService.resend(player: Player)
	local kit = kits[ActorService.ofPlayer(player).key]
	if kit then
		publish(kit)
	end
end

return TauntService
