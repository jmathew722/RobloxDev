--!strict
-- The Beast's gun and Scythe, and what a body really touches. The client sends only which attack and, for the gun, which way it
-- looks. Range, walls, timing, rooms and who is tagged are all decided here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local RoomRules = require(ReplicatedStorage.Shared.RoomRules)
local WeaponModels = require(ReplicatedStorage.Shared.WeaponModels)
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local ContactRules = require(script.Parent.Parent.Logic.ContactRules)
local WeaponRules = require(script.Parent.Parent.Logic.WeaponRules)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local WeaponService = {}

type Actor = ActorService.Actor

local config = Settings.values
local equipped = "Gun"
local ready = { Fire = 0, Dash = 0, RoomSweep = 0 }
local recoveryUntil = 0
local shotWaiting = false
local stats: StatsRules.Stats = StatsRules.fresh() -- locked with the loadout
local width = 1 -- 1.1 with Skull: hit areas that much wider, never longer or taller
local wielder: Model? = nil
local sequence = 0
local generation = 0
local tool: Model? = nil
local spectators: () -> { Player } = function()
	return {}
end

function WeaponService.weapon(): string
	return equipped
end

-- Mid-dash or winding up a sweep.
function WeaponService.isBusy(): boolean
	return workspace:GetServerTimeNow() < recoveryUntil
end

function WeaponService.stats(): StatsRules.Stats
	return stats
end

function WeaponService.width(): number
	return width
end

-- Farther than anyone can move between two checks, even wall-breaking or dashing: that was a teleport.
local MAX_STEP = 8

local function bodyOf(root: BasePart): ContactRules.Body
	local right = root.CFrame.RightVector
	return {
		x = root.Position.X,
		y = root.Position.Y,
		z = root.Position.Z,
		yaw = math.atan2(-right.Z, right.X),
	}
end

-- The Hiders whose standard bodies met the Beast's since the last check, with nothing solid between
-- them. `last` remembers the previous positions and is brought up to date.
function WeaponService.touching(
	beast: Actor,
	root: BasePart,
	hiders: { Actor },
	last: { [Actor]: ContactRules.Body },
	tolerance: number
): { Actor }
	local mine = bodyOf(root)
	mine.half = ContactRules.widen(tolerance, width)
	local samples: { [Actor]: ContactRules.Body } = { [beast] = mine }
	local touched: { Actor } = {}
	local params = ActorService.worldParams()
	for _, hider in hiders do
		local other = ActorService.root(hider)
		if not other then
			continue
		end
		local theirs = bodyOf(other)
		samples[hider] = theirs
		if
			ContactRules.swept(last[beast] or mine, mine, last[hider] or theirs, theirs, tolerance, MAX_STEP)
			-- Two people on either side of a thin wall are not touching.
			and workspace:Raycast(root.Position, other.Position - root.Position, params) == nil
		then
			table.insert(touched, hider)
		end
	end
	table.clear(last)
	for who, body in samples do
		last[who] = body
	end
	return touched
end

function WeaponService.clear()
	if tool then
		tool:Destroy()
		tool = nil
	end
	generation += 1 -- cancels a sweep that is still winding up
	ready = { Fire = 0, Dash = 0, RoomSweep = 0 }
	recoveryUntil = 0
	shotWaiting = false
	stats, width = StatsRules.fresh(), 1
	if wielder then
		wielder:SetAttribute("BeastWeapon", nil)
		wielder = nil
	end
end

-- Chunky toy-like weapons welded to the hand, so Hiders can see what is coming.
function WeaponService.equip(actor: Actor, weapon: string, upgrades: StatsRules.Stats, hitWidth: number)
	WeaponService.clear()
	equipped, stats, width = weapon, upgrades, hitWidth
	ready.RoomSweep = workspace:GetServerTimeNow() + config.SweepFirstDelaySeconds
	local character = ActorService.character(actor)
	local hand = character
		and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if character then
		character:SetAttribute("BeastWeapon", weapon) -- clients pose the body from this
		wielder = character
	end
	if not character or not hand or not hand:IsA("BasePart") then
		return
	end
	local model = WeaponModels.build(hand, weapon)
	if model then
		model.Parent = character
	end
	tool = model
end

local function clearLine(from: Vector3, to: Vector3, params: RaycastParams): boolean
	return workspace:Raycast(from, to - from, params) == nil
end

-- The nearest Hider whose forgiving volume the aim crosses AND who has a really exposed body point
-- close to the aim line. The second test stops the generous volume reaching through a wall.
local function aimAt(
	origin: Vector3,
	direction: Vector3,
	hiders: { Actor },
	params: RaycastParams,
	blocked: number
): (Actor?, number)
	local best: Actor? = nil
	local bestDistance = math.huge
	local hx, hy, hz =
		WeaponRules.hitHalfExtents(StatsRules.gunInflation(config, stats), config.HitboxMaxRadius)
	hx, hz = hx * width, hz * width
	for _, hider in hiders do
		local root = ActorService.root(hider)
		if not root then
			continue
		end
		local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		local centre = root.Position - Vector3.new(0, 0.25, 0)
		local frame =
			CFrame.lookAt(centre, centre + if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis)
		local o, d = frame:PointToObjectSpace(origin), frame:VectorToObjectSpace(direction)
		local t = WeaponRules.rayBox(o.X, o.Y, o.Z, d.X, d.Y, d.Z, hx, hy, hz)
		if not t or t > config.MaxShotDistance or t > blocked or t >= bestDistance then
			continue
		end
		local side = frame.RightVector * 0.85
		for _, offset in { Vector3.zero, Vector3.new(0, 1.6, 0), side, -side, Vector3.new(0, -2, 0) } do
			local point = root.Position + offset
			local rel = point - origin
			local lateral = WeaponRules.lateral(rel.X, rel.Y, rel.Z, direction.X, direction.Y, direction.Z)
			if lateral <= config.AimAssistLateral * width and clearLine(origin, point, params) then
				best, bestDistance = hider, t
				break
			end
		end
	end
	return best, bestDistance
end

local function feedback(actor: Actor, roundId: string, attack: string, result: string, tagged: number)
	sequence += 1
	NetworkService.send(NetNames.AttackFeedback, actor.player, {
		roundId = roundId,
		sequence = sequence,
		attack = attack,
		result = result,
		tagged = tagged,
		nextShotAt = ready.Fire,
		nextDashAt = ready.Dash,
		nextSweepAt = ready.RoomSweep,
	})
end

local function cue(players: { Player }, data: any)
	for _, player in players do
		NetworkService.send(NetNames.CombatCue, player, data)
	end
end

local function audience(round: any): { Player }
	local list: { Player } = spectators()
	for _, hider in round.activeHiders() :: { Actor } do
		if hider.player then
			table.insert(list, hider.player)
		end
	end
	return list
end

local function fire(actor: Actor, root: BasePart, roundId: string, aim: any, context: any, round: any)
	if typeof(aim) ~= "Vector3" then
		return
	end
	local x, y, z = WeaponRules.normalizeAim(aim.X, aim.Y, aim.Z)
	local character = ActorService.character(actor)
	local head = character and character:FindFirstChild("Head")
	if not (x and y and z) or not head or not head:IsA("BasePart") then
		return
	end
	if context.now < ready.Fire then
		-- Held fire arrives a little early or late with the network. A shot that is only just early waits
		-- its turn; one shot at most is ever waiting, so nothing builds up and nothing fires faster.
		local wait = ready.Fire - context.now
		if wait <= config.GunEarlySeconds and not shotWaiting then
			shotWaiting = true
			local token = generation
			task.delay(wait, function()
				if token == generation then
					shotWaiting = false
					WeaponService.attack(round, actor, roundId, "Fire", aim)
				end
			end)
		end
		return
	elseif context.now >= context.deadline then
		return
	end
	-- Counted from when it was due if that was only just now, so jitter does not stretch the rhythm. After a
	-- real pause it starts afresh: missed shots are never made up.
	ready.Fire = math.max(ready.Fire, context.now - config.GunLateSeconds) + config.GunCooldownSeconds
	local direction = Vector3.new(x, y, z)
	local origin = head.Position
	local params = ActorService.worldParams()
	local audienceNow = audience(round)
	local finish = origin + direction * config.MaxShotDistance
	local target: Actor? = nil
	-- A head pushed through a wall must not shoot from the far side.
	if clearLine(root.Position, origin, params) then
		local wall = workspace:Raycast(origin, direction * config.MaxShotDistance, params)
		if wall then
			finish = wall.Position
		end
		local distance
		target, distance =
			aimAt(origin, direction, round.activeHiders(), params, if wall then wall.Distance else math.huge)
		if target then
			finish = origin + direction * distance
		end
	end
	local tagged = if target then #round.tagMany(actor, { target }) else 0
	feedback(actor, roundId, "Fire", if tagged > 0 then "Hit" else "Miss", tagged)
	cue(audienceNow, { roundId = roundId, kind = "Shot", from = origin, to = finish })
end

-- How far a body can really dash from here: up to the first solid thing, and never off an edge.
local function dashRoom(root: BasePart, direction: Vector3, params: RaycastParams): number
	local reach = config.DashDistance
	-- The box starts just inside the body and clears floor trim and rugs.
	local hit = workspace:Blockcast(
		CFrame.lookAt(root.Position, root.Position + direction) * CFrame.new(0, 0.4, 0.2),
		Vector3.new(1.9, 3.6, 0.8),
		direction * (reach + 0.5),
		params
	)
	if hit then
		reach = math.clamp(hit.Distance - 0.5, 0, reach)
	end
	local floor = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)
	local level = if floor then floor.Position.Y else root.Position.Y - 3
	for step = 1, math.ceil(reach) do
		local ahead = root.Position + direction * math.min(step, reach)
		local under =
			workspace:Raycast(Vector3.new(ahead.X, level + 2, ahead.Z), Vector3.new(0, -4.2, 0), params)
		if not under then
			return step - 1
		end
		level = under.Position.Y
	end
	return reach
end

-- The Scythe's main attack: a short dash forward. Whoever the Beast's body really runs into on the way is
-- tagged. The server watches where the body goes; the planned end point counts for nothing.
local function dash(actor: Actor, root: BasePart, roundId: string, context: any, round: any)
	if
		context.now < recoveryUntil
		or MovementService.isBreaking(actor.key)
		or not WeaponRules.ready(context.now, ready.Dash, context.deadline)
	then
		return
	end
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if flat.Magnitude < 0.1 then
		return
	end
	local direction = flat.Unit
	ready.Dash = context.now + config.DashCooldownSeconds
	recoveryUntil = context.now + config.DashSeconds + config.DashRecoverySeconds
	local drag = MovementService.drag(actor.key)
	local reach = math.min(dashRoom(root, direction, ActorService.worldParams()), config.DashDistance * drag)
	local speed = config.DashDistance / config.DashSeconds * drag
	local from = root.Position
	local pushed = reach - config.DashSlide
	if pushed > 0.25 then
		MovementService.dash(actor.key, direction, speed, pushed / speed)
	end
	feedback(actor, roundId, "Dash", "Started", 0)
	local everyone = audience(round)
	if actor.player then
		table.insert(everyone, actor.player)
	end
	cue(everyone, { roundId = roundId, kind = "Dash", from = from, to = from + direction * reach })
	local token = generation
	local tolerance = StatsRules.dashTolerance(config, stats)
	task.spawn(function()
		-- A player's own movement reaches the server a little late, so the watch lasts slightly longer than
		-- the dash. It stops as soon as the dash has gone as far as it can.
		local stop = context.now + config.DashSeconds + config.DashRecoverySeconds + 0.25
		local last: { [Actor]: ContactRules.Body } = {}
		local total, finished = 0, false
		repeat
			local body = ActorService.root(actor)
			if token ~= generation or not body or not round.canAct(actor, roundId) then
				MovementService.stopDash(actor.key)
				return
			end
			finished = (body.Position - from):Dot(direction) >= reach - 0.1
				and workspace:GetServerTimeNow() >= context.now + reach / speed
			local touched = WeaponService.touching(actor, body, round.activeHiders(), last, tolerance)
			if #touched > 0 then
				total += #round.tagMany(actor, touched)
				if token ~= generation then
					break -- that was the last Hider
				end
			end
			RunService.Heartbeat:Wait()
		until finished or workspace:GetServerTimeNow() >= stop
		feedback(actor, roundId, "Dash", if total > 0 then "Hit" else "Miss", total)
	end)
end

local function sweep(actor: Actor, root: BasePart, roundId: string, context: any, round: any)
	if
		context.now < recoveryUntil or not WeaponRules.ready(context.now, ready.RoomSweep, context.deadline)
	then
		return
	end
	local room = MapService.roomAt(root.Position)
	if not RoomRules.sweepable(room) then
		feedback(actor, roundId, "RoomSweep", "NoRoom", 0) -- costs nothing
		return
	end
	ready.RoomSweep = context.now + config.SweepCooldownSeconds
	recoveryUntil = context.now + config.SweepWindupSeconds + config.AttackRecoverySeconds
	local token = generation
	local function inRoom(): { Actor }
		local list = {}
		for _, hider in round.activeHiders() :: { Actor } do
			local other = ActorService.root(hider)
			if other then
				local theirs = MapService.roomAt(other.Position)
				if theirs and theirs.id == room.id then
					table.insert(list, hider)
				end
			end
		end
		return list
	end
	local data = {
		roundId = roundId,
		kind = "SweepWindup",
		room = { x0 = room.x0, x1 = room.x1, z0 = room.z0, z1 = room.z1, y = room.y },
		seconds = config.SweepWindupSeconds,
	}
	feedback(actor, roundId, "RoomSweep", "Windup", 0)
	-- Only those in the room are warned, and nothing about them goes to the Hunter.
	local warned = spectators()
	for _, hider in inRoom() do
		if hider.player then
			table.insert(warned, hider.player)
		end
	end
	if actor.player then
		table.insert(warned, actor.player)
	end
	cue(warned, data)
	task.delay(config.SweepWindupSeconds, function()
		if token ~= generation then
			return
		end
		local now = ActorService.root(actor)
		local here = now and MapService.roomAt(now.Position)
		if not round.canAct(actor, roundId) or not here or here.id ~= room.id then
			feedback(actor, roundId, "RoomSweep", "Cancelled", 0)
			return
		end
		local tagged = #round.tagMany(actor, inRoom())
		feedback(actor, roundId, "RoomSweep", if tagged > 0 then "Hit" else "Empty", tagged)
	end)
end

-- The one way to attack, for people (through the remote) and bots alike.
function WeaponService.attack(round: any, actor: Actor, roundId: any, attack: any, aim: any)
	local root = ActorService.root(actor)
	if not root or not round.canAct(actor, roundId) then
		return
	end
	local context = round.context()
	if attack == "Fire" and equipped == "Gun" then
		fire(actor, root, roundId, aim, context, round)
	elseif attack == "Dash" and equipped == "Scythe" then
		dash(actor, root, roundId, context, round)
	elseif attack == "RoomSweep" and equipped == "Scythe" then
		sweep(actor, root, roundId, context, round)
	end
end

-- Tells a Beast that its fists or its flame caught someone.
function WeaponService.report(actor: Actor, roundId: string, attack: string, tagged: number)
	feedback(actor, roundId, attack, "Hit", tagged)
end

function WeaponService.start(round: any, watching: () -> { Player })
	spectators = watching
	NetworkService.on(NetNames.RequestAttack, function(player: Player, roundId: any, attack: any, aim: any)
		WeaponService.attack(round, ActorService.ofPlayer(player), roundId, attack, aim)
	end)
end

return WeaponService
