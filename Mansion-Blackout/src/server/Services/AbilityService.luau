--!strict
-- The Beast's one ability, fixed when the round locks: Scan, Wallbreaker or Downward Smash, never two.
-- DetectionService does the scanning, and only while this says so.
-- Wallbreaker: a few seconds of double speed during which the Beast smashes the inner walls and
-- furniture in its way. Only pieces the map marks as breakable can go; outside walls, floors, stairs
-- and the lobby never can. What is broken stays broken until the round ends.
-- Downward Smash: the server carries the Beast straight down to the lowest floor, through the ones between, and
-- the stomp catches every Hider near the landing that no wall protects. It breaks nothing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FloorRules = require(ReplicatedStorage.Shared.FloorRules)
local GeometryRules = require(ReplicatedStorage.Shared.GeometryRules)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local SamuraiRules = require(ReplicatedStorage.Shared.SamuraiRules)
local ActorService = require(script.Parent.ActorService)
local DestructionService = require(script.Parent.DestructionService)
local DetectionService = require(script.Parent.DetectionService)
local FlameService = require(script.Parent.FlameService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)
local WeaponService = require(script.Parent.WeaponService)

local AbilityService = {}

type Actor = ActorService.Actor

local config = Settings.values
local equipped = ""
local activeUntil, nextAt, broken = 0, 0, 0
local generation = 0
local smashes = 0
local MAX_STEP = 10 -- farther than this between two looks was a teleport, not a run

local function send(actor: Actor, roundId: string)
	NetworkService.send(NetNames.AbilityState, actor.player, {
		roundId = roundId,
		activeUntil = activeUntil,
		nextAt = nextAt,
		broken = broken,
		limit = config.WallbreakerMaxBreaks,
	})
end

-- Called when the hunt begins, with the ability locked at the start of the round.
function AbilityService.equip(actor: Actor, ability: string, roundId: string, now: number)
	AbilityService.clear()
	equipped = ability
	DetectionService.allow(ability == "Scan")
	if ability == "Wallbreaker" then
		nextAt = now + config.WallbreakerFirstDelaySeconds
		send(actor, roundId)
	elseif ability == "DownwardSmash" then
		nextAt = now + config.SmashFirstDelaySeconds
		send(actor, roundId)
	end
end

function AbilityService.clear()
	generation += 1
	equipped, activeUntil, nextAt, broken = "", 0, 0, 0
	DetectionService.allow(false)
end

function AbilityService.equipped(): string
	return equipped
end

function AbilityService.isReady(id: string, now: number): boolean
	return equipped == id and now >= nextAt
end

-- Which way the Beast is really going. Pressed against a wall it has no speed, only intent.
local function heading(actor: Actor, root: BasePart): Vector3?
	local flat = Vector3.new(1, 0, 1)
	local velocity = root.AssemblyLinearVelocity * flat
	if velocity.Magnitude > 4 then
		return velocity.Unit
	end
	local humanoid = ActorService.humanoid(actor)
	local wanted = if humanoid then humanoid.MoveDirection * flat else Vector3.zero
	return if wanted.Magnitude > 0.1 then wanted.Unit else nil
end

-- Everything breakable the Beast's body has gone through since `last` and is about to run into: all of it, not
-- only the first piece. Floors, stairs, rails, supports and the outside carry no group, and are asked about too.
local function smash(actor: Actor, root: BasePart, last: Vector3, roundId: string)
	local direction = heading(actor, root)
	local reach = config.WallbreakerReach
	local found: { { id: string, distance: number } } = {}
	local listed: { [string]: boolean } = {}
	local function sweep(from: Vector3, way: Vector3, length: number)
		-- As wide and as tall as a body, held off the floor: a storey below or above is never in it.
		local frame = CFrame.lookAt(from, from + way) * CFrame.new(0, 0, (1 - length) / 2)
		for _, part in workspace:GetPartBoundsInBox(frame, Vector3.new(3, 5.4, length + 1)) do
			local id, role = part:GetAttribute("BreakableGroupId"), part:GetAttribute("GeometryRole")
			if type(id) == "string" and not listed[id] and GeometryRules.breaks(role :: any) then
				listed[id] = true
				table.insert(found, { id = id, distance = (part.Position - root.Position).Magnitude })
			end
		end
	end
	local moved = root.Position - last
	if moved.Magnitude > 0.5 and moved.Magnitude < MAX_STEP then
		sweep(last, moved.Unit, moved.Magnitude)
	end
	if direction then
		sweep(root.Position, direction, reach)
	elseif #found == 0 then
		return
	end
	table.sort(found, function(a: { distance: number }, b: { distance: number })
		return a.distance < b.distance
	end)
	local ids = {}
	for _, item in found do
		table.insert(ids, item.id)
	end
	local gone = DestructionService.destroy(
		roundId,
		ids,
		config.WallbreakerMaxBreaks - broken,
		root.Position + (direction or moved.Unit) * reach,
		"Wallbreaker"
	)
	if gone > 0 then
		broken += gone
		send(actor, roundId)
	end
end

-- ---------------------------------------------------------------- Downward Smash

-- The place on the lowest floor to come down on, as near below this body as there is one: real floor, no stairs,
-- nothing to stand inside, and in the house. From the map, never from a height somebody wrote down.
function AbilityService.landing(root: BasePart): Vector3?
	local layout, from = MapService.layout, root.Position
	local lowest = math.huge
	for _, room in layout.rooms do
		lowest = math.min(lowest, room.y)
	end
	local params = ActorService.worldParams()
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = params.FilterDescendantsInstances
	for _, offset in SamuraiRules.landings(config.SmashSearch) do
		local x, z = from.X + offset.x, from.Z + offset.z
		local place = FloorRules.place(layout, x, lowest + FloorRules.ROOT, z)
		if not place.floor or place.stair then
			continue
		end
		local hit = workspace:Raycast(Vector3.new(x, lowest + 3, z), Vector3.new(0, -4, 0), params)
		if not hit or hit.Normal.Y < 0.95 or math.abs(hit.Position.Y - lowest) > 0.75 then
			continue
		end
		local free = true
		for _, part in
			workspace:GetPartBoundsInBox(
				CFrame.new(x, hit.Position.Y + 3.1, z),
				Vector3.new(2.2, 4.6, 2.2),
				overlap
			)
		do
			free = free and not part.CanCollide
		end
		if free then
			return Vector3.new(x, hit.Position.Y, z)
		end
	end
	return nil
end

-- Everybody the stomp reaches: near it, on its floor, with nothing solid between.
local function caught(round: any, at: Vector3): { Actor }
	local params = ActorService.worldParams()
	local from = at + Vector3.new(0, FloorRules.ROOT, 0)
	local list: { Actor } = {}
	for _, hider in round.activeHiders() :: { Actor } do
		local root = ActorService.root(hider)
		if not root then
			continue
		end
		local offset = root.Position - from
		if
			math.sqrt(offset.X ^ 2 + offset.Z ^ 2) > config.SmashRadius
			or math.abs(offset.Y) > config.ProximityVertical
			or not MapService.connected(from, root.Position)
		then
			continue
		end
		for _, height in { 0, 1.5 } do
			if workspace:Raycast(from, offset + Vector3.new(0, height, 0), params) == nil then
				table.insert(list, hider)
				break
			end
		end
	end
	return list
end

local function smashDown(round: any, actor: Actor, roundId: string, context: any)
	local root, humanoid = ActorService.root(actor), ActorService.humanoid(actor)
	if
		not root
		or not humanoid
		or context.now < nextAt
		or WeaponService.isBusy()
		or FlameService.isBusy()
		or MovementService.isFrozen(actor.key)
		or MovementService.isGliding(actor.key)
	then
		return
	end
	local at = AbilityService.landing(root)
	if not at then
		NetworkService.send(NetNames.Notice, actor.player, { text = "No room to come down here." })
		return -- costs nothing
	end
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6
		then 3
		else humanoid.HipHeight + root.Size.Y / 2
	local way = at + Vector3.new(0, legs, 0) - root.Position
	local reach = way.Magnitude
	local lands = context.now + config.SmashSeconds
	activeUntil, nextAt = lands, context.now + config.SmashCooldownSeconds
	smashes += 1
	-- Cut short on the way, it is back where it began: never between two floors.
	MovementService.glide(
		actor.key,
		if reach > 0.01 then way.Unit else Vector3.zero,
		reach,
		config.SmashSeconds,
		if reach > 1 then { lo = 0.1, hi = reach - 0.3, key = "Floors", hard = false } else nil
	)
	send(actor, roundId)
	local everyone = WeaponService.audience(round)
	if actor.player then
		table.insert(everyone, actor.player)
	end
	local function cue(kind: string)
		for _, player in everyone do
			NetworkService.send(NetNames.CombatCue, player, {
				roundId = roundId,
				kind = kind,
				at = at,
				radius = config.SmashRadius,
				seconds = config.SmashSeconds,
			})
		end
	end
	cue("SmashWindup")
	local token, swing = generation, `Smash:{smashes}`
	task.spawn(function()
		while MovementService.isGliding(actor.key) and token == generation do
			task.wait()
		end
		local body = ActorService.root(actor)
		if
			token ~= generation
			or not body
			or not round.canAct(actor, roundId)
			or (body.Position - at - Vector3.new(0, legs, 0)).Magnitude > 3
		then
			return
		end
		body.AssemblyLinearVelocity = Vector3.zero
		cue("SmashImpact")
		local tagged = #round.tagMany(actor, caught(round, at), swing)
		if tagged > 0 then
			WeaponService.report(actor, roundId, "Smash", tagged)
		end
	end)
end

function AbilityService.use(round: any, actor: Actor, roundId: any, id: any)
	if id == "DownwardSmash" and equipped == id and round.canAct(actor, roundId) then
		smashDown(round, actor, roundId, round.context())
		return
	end
	if id ~= "Wallbreaker" or equipped ~= "Wallbreaker" or not round.canAct(actor, roundId) then
		return
	end
	local context = round.context()
	if context.now < nextAt or not ActorService.root(actor) then
		return
	elseif WeaponService.isBusy() or FlameService.isBusy() then
		return -- one big move at a time: not mid-dash, mid-sweep or with the flame lit
	end
	generation += 1
	local token = generation
	activeUntil = math.min(context.now + config.WallbreakerSeconds, context.deadline)
	nextAt = context.now + config.WallbreakerCooldownSeconds
	broken = 0
	MovementService.breaking(actor.key, activeUntil)
	send(actor, roundId)
	task.spawn(function()
		local start = ActorService.root(actor)
		local last = if start then start.Position else Vector3.zero
		while token == generation and workspace:GetServerTimeNow() < activeUntil do
			local root = ActorService.root(actor)
			if not root or not round.canAct(actor, roundId) then
				return
			end
			smash(actor, root, last, roundId)
			last = root.Position
			task.wait(1 / 15)
		end
	end)
end

function AbilityService.start(round: any)
	NetworkService.on(NetNames.RequestAbility, function(player: Player, roundId: any, id: any)
		AbilityService.use(round, ActorService.ofPlayer(player), roundId, id)
	end)
end

return AbilityService
