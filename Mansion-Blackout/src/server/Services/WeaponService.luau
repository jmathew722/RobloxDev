--!strict
-- The Hunter's gun and Scythe. The client sends only which attack and, for the gun, which way it
-- looks. Range, walls, timing, rooms and who is tagged are all decided here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local RoomRules = require(ReplicatedStorage.Shared.RoomRules)
local WeaponModels = require(ReplicatedStorage.Shared.WeaponModels)
local WeaponRules = require(script.Parent.Parent.Logic.WeaponRules)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local WeaponService = {}

type Actor = ActorService.Actor

local config = Settings.values
local equipped = "Gun"
local ready = { Fire = 0, Melee = 0, RoomSweep = 0 }
local recoveryUntil = 0
local sequence = 0
local generation = 0
local tool: Model? = nil
local spectators: () -> { Player } = function()
	return {}
end

function WeaponService.weapon(): string
	return equipped
end

function WeaponService.clear()
	if tool then
		tool:Destroy()
		tool = nil
	end
	generation += 1 -- cancels a sweep that is still winding up
	ready = { Fire = 0, Melee = 0, RoomSweep = 0 }
	recoveryUntil = 0
end

-- Chunky toy-like weapons welded to the hand, so Hiders can see what is coming.
function WeaponService.equip(actor: Actor, weapon: string)
	WeaponService.clear()
	equipped = weapon
	ready.RoomSweep = workspace:GetServerTimeNow() + config.SweepFirstDelaySeconds
	local character = ActorService.character(actor)
	local hand = character
		and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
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
	local hx, hy, hz = WeaponRules.hitHalfExtents(config.HitboxInflation, config.HitboxMaxRadius)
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
			if lateral <= config.AimAssistLateral and clearLine(origin, point, params) then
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
		nextMeleeAt = ready.Melee,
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
	if not WeaponRules.ready(context.now, ready.Fire, context.deadline) then
		return
	end
	ready.Fire = context.now + config.GunCooldownSeconds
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

local function melee(actor: Actor, root: BasePart, roundId: string, context: any, round: any)
	if context.now < recoveryUntil or not WeaponRules.ready(context.now, ready.Melee, context.deadline) then
		return
	end
	ready.Melee = context.now + config.MeleeCooldownSeconds
	recoveryUntil = context.now + config.AttackRecoverySeconds
	local params = ActorService.worldParams()
	local facing = root.CFrame.LookVector
	local target: Actor? = nil
	local nearest = math.huge
	for _, hider in round.activeHiders() :: { Actor } do
		local other = ActorService.root(hider)
		if other then
			local offset = other.Position - root.Position
			if
				offset.Magnitude < nearest
				and WeaponRules.inArc(
					facing.X,
					facing.Z,
					offset.X,
					offset.Y,
					offset.Z,
					config.MeleeRange,
					config.MeleeArcDegrees
				)
				and clearLine(root.Position, other.Position, params)
			then
				target, nearest = hider, offset.Magnitude
			end
		end
	end
	local audienceNow = audience(round)
	local tagged = if target then #round.tagMany(actor, { target }) else 0
	feedback(actor, roundId, "Melee", if tagged > 0 then "Hit" else "Miss", tagged)
	cue(audienceNow, { roundId = roundId, kind = "Slash", from = root.Position })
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
	elseif attack == "Melee" and equipped == "Scythe" then
		melee(actor, root, roundId, context, round)
	elseif attack == "RoomSweep" and equipped == "Scythe" then
		sweep(actor, root, roundId, context, round)
	end
end

-- Tells a Beast that its fists connected.
function WeaponService.contact(actor: Actor, roundId: string, tagged: number)
	feedback(actor, roundId, "Contact", "Hit", tagged)
end

function WeaponService.start(round: any, watching: () -> { Player })
	spectators = watching
	NetworkService.on(NetNames.RequestAttack, function(player: Player, roundId: any, attack: any, aim: any)
		WeaponService.attack(round, ActorService.ofPlayer(player), roundId, attack, aim)
	end)
end

return WeaponService
