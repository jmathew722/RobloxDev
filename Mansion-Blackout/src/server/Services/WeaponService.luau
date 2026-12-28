--!strict
-- The Hunter's gun and Scythe. The client sends only which attack and, for the gun, which way it
-- looks. Range, walls, timing, rooms and who is tagged are all decided here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local RoomRules = require(ReplicatedStorage.Shared.RoomRules)
local WeaponRules = require(script.Parent.Parent.Logic.WeaponRules)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)
local SpawnService = require(script.Parent.SpawnService)
local Settings = require(script.Parent.Settings)

local WeaponService = {}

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

type Piece = { Vector3 | number | Color3 | Enum.Material }

local function build(hand: BasePart, name: string): (Model, (Vector3, CFrame, Color3, Enum.Material) -> Part)
	local model = Instance.new("Model")
	model.Name = name
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	return model,
		function(size: Vector3, offset: CFrame, color: Color3, material: Enum.Material): Part
			local part = Instance.new("Part")
			part.Size = size
			part.Color = color
			part.Material = material
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			part.CFrame = grip * offset
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
			part.Parent = model
			return part
		end
end

-- Chunky toy-like weapons welded to the hand, so Hiders can see what is coming.
function WeaponService.equip(player: Player, weapon: string)
	WeaponService.clear()
	equipped = weapon
	ready.RoomSweep = workspace:GetServerTimeNow() + config.SweepFirstDelaySeconds
	local character = player.Character
	local hand = character
		and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if not character or not hand or not hand:IsA("BasePart") then
		return
	end
	local ivory, black = Color3.fromRGB(232, 228, 218), Color3.fromRGB(24, 22, 28)
	local plastic = Enum.Material.SmoothPlastic
	local model, piece = build(hand, if weapon == "Scythe" then "Scythe" else "TagBlaster")
	if weapon == "Scythe" then
		piece(Vector3.new(0.28, 0.28, 5.2), CFrame.new(0, 0, -1.2), black, plastic)
		piece(Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 0, -3.8), ivory, plastic)
		for index, spec in { { 0.8, 0 }, { 1.7, 0.18 }, { 2.5, 0.55 } } do
			piece(
				Vector3.new(1, 0.14, 0.75 - index * 0.14),
				CFrame.new(spec[1], 0, -3.8 + spec[2]) * CFrame.Angles(0, -math.rad(index * 11), 0),
				ivory,
				plastic
			)
		end
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(190, 120, 255)
		glow.Range = 9
		glow.Parent =
			piece(Vector3.new(0.2, 0.2, 0.2), CFrame.new(1.6, 0, -3.6), glow.Color, Enum.Material.Neon)
	else
		piece(Vector3.new(0.6, 0.8, 2.2), CFrame.new(0, 0, -0.8), ivory, plastic)
		piece(Vector3.new(0.9, 0.5, 0.9), CFrame.new(0, 0.4, -0.4), Color3.fromRGB(52, 58, 84), plastic)
		local tip = piece(
			Vector3.new(0.8, 0.8, 0.4),
			CFrame.new(0, 0, -2),
			Color3.fromRGB(150, 200, 255),
			Enum.Material.Neon
		)
		local glow = Instance.new("PointLight")
		glow.Color = tip.Color
		glow.Range = 10
		glow.Brightness = 1.5
		glow.Parent = tip
	end
	model.Parent = character
	tool = model
end

-- Walls, floors, doors and furniture. No avatar or anything worn by one ever blocks or counts.
local function worldParams(): RaycastParams
	local ignore = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	return params
end

local function clearLine(from: Vector3, to: Vector3, params: RaycastParams): boolean
	return workspace:Raycast(from, to - from, params) == nil
end

-- The nearest Hider whose forgiving volume the aim crosses AND who has a really exposed body point
-- close to the aim line. The second test stops the generous volume reaching through a wall.
local function aimAt(
	origin: Vector3,
	direction: Vector3,
	hiders: { Player },
	params: RaycastParams,
	blocked: number
): (Player?, number)
	local best: Player? = nil
	local bestDistance = math.huge
	local hx, hy, hz = WeaponRules.hitHalfExtents(config.HitboxInflation, config.HitboxMaxRadius)
	for _, hider in hiders do
		local root = SpawnService.livingRoot(hider)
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

local function feedback(player: Player, roundId: string, attack: string, result: string, tagged: number)
	sequence += 1
	NetworkService.send(NetNames.AttackFeedback, player, {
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
	local list: { Player } = round.activeHiders()
	for _, player in spectators() do
		table.insert(list, player)
	end
	return list
end

local function fire(player: Player, root: BasePart, roundId: string, aim: any, context: any, round: any)
	if typeof(aim) ~= "Vector3" then
		return
	end
	local x, y, z = WeaponRules.normalizeAim(aim.X, aim.Y, aim.Z)
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not (x and y and z) or not head or not head:IsA("BasePart") then
		return
	end
	if not WeaponRules.ready(context.now, ready.Fire, context.deadline) then
		return
	end
	ready.Fire = context.now + config.GunCooldownSeconds
	local direction = Vector3.new(x, y, z)
	local origin = head.Position
	local params = worldParams()
	local audienceNow = audience(round)
	local finish = origin + direction * config.MaxShotDistance
	local target: Player? = nil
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
	local tagged = if target then #round.tagMany(player, { target }) else 0
	feedback(player, roundId, "Fire", if tagged > 0 then "Hit" else "Miss", tagged)
	cue(audienceNow, { roundId = roundId, kind = "Shot", from = origin, to = finish })
end

local function melee(player: Player, root: BasePart, roundId: string, context: any, round: any)
	if context.now < recoveryUntil or not WeaponRules.ready(context.now, ready.Melee, context.deadline) then
		return
	end
	ready.Melee = context.now + config.MeleeCooldownSeconds
	recoveryUntil = context.now + config.AttackRecoverySeconds
	local params = worldParams()
	local facing = root.CFrame.LookVector
	local target: Player? = nil
	local nearest = math.huge
	for _, hider in round.activeHiders() :: { Player } do
		local other = SpawnService.livingRoot(hider)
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
	local tagged = if target then #round.tagMany(player, { target }) else 0
	feedback(player, roundId, "Melee", if tagged > 0 then "Hit" else "Miss", tagged)
	cue(audienceNow, { roundId = roundId, kind = "Slash", from = root.Position })
end

local function sweep(player: Player, root: BasePart, roundId: string, context: any, round: any)
	if
		context.now < recoveryUntil or not WeaponRules.ready(context.now, ready.RoomSweep, context.deadline)
	then
		return
	end
	local room = MapService.roomAt(root.Position)
	if not RoomRules.sweepable(room) then
		feedback(player, roundId, "RoomSweep", "NoRoom", 0) -- costs nothing
		return
	end
	ready.RoomSweep = context.now + config.SweepCooldownSeconds
	recoveryUntil = context.now + config.SweepWindupSeconds + config.AttackRecoverySeconds
	local token = generation
	local function inRoom(): { Player }
		local list = {}
		for _, hider in round.activeHiders() :: { Player } do
			local other = SpawnService.livingRoot(hider)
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
	feedback(player, roundId, "RoomSweep", "Windup", 0)
	-- Only those in the room are warned, and nothing about them goes to the Hunter.
	local warned = inRoom()
	for _, spectator in spectators() do
		table.insert(warned, spectator)
	end
	cue(warned, data)
	cue({ player }, data)
	task.delay(config.SweepWindupSeconds, function()
		if token ~= generation then
			return
		end
		local now = SpawnService.livingRoot(player)
		local here = now and MapService.roomAt(now.Position)
		if not round.canAct(player, roundId) or not here or here.id ~= room.id then
			feedback(player, roundId, "RoomSweep", "Cancelled", 0)
			return
		end
		local tagged = #round.tagMany(player, inRoom())
		feedback(player, roundId, "RoomSweep", if tagged > 0 then "Hit" else "Empty", tagged)
	end)
end

function WeaponService.start(round: any, watching: () -> { Player })
	spectators = watching
	NetworkService.on(NetNames.RequestAttack, function(player: Player, roundId: any, attack: any, aim: any)
		if not round.canAct(player, roundId) then
			return
		end
		local root = SpawnService.livingRoot(player)
		if not root then
			return
		end
		local context = round.context()
		if attack == "Fire" and equipped == "Gun" then
			fire(player, root, roundId, aim, context, round)
		elseif attack == "Melee" and equipped == "Scythe" then
			melee(player, root, roundId, context, round)
		elseif attack == "RoomSweep" and equipped == "Scythe" then
			sweep(player, root, roundId, context, round)
		end
	end)
end

return WeaponService
