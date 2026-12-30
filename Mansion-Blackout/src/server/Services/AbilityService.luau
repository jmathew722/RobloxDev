--!strict
-- Wallbreaker: a few seconds of double speed during which the Beast smashes the inner walls and
-- furniture in its way. Only pieces the map marks as breakable can go; outside walls, floors, stairs
-- and the lobby never can. What is broken stays broken until the round ends.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ActorService = require(script.Parent.ActorService)
local DestructionService = require(script.Parent.DestructionService)
local FlameService = require(script.Parent.FlameService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)
local WeaponService = require(script.Parent.WeaponService)

local AbilityService = {}

type Actor = ActorService.Actor

local config = Settings.values
local equipped = "None"
local activeUntil, nextAt, broken = 0, 0, 0
local generation = 0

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
	if ability == "Wallbreaker" then
		nextAt = now + config.WallbreakerFirstDelaySeconds
		send(actor, roundId)
	end
end

function AbilityService.clear()
	generation += 1
	equipped, activeUntil, nextAt, broken = "None", 0, 0, 0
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

local function smash(actor: Actor, root: BasePart, roundId: string)
	local direction = heading(actor, root)
	if not direction then
		return
	end
	local reach = config.WallbreakerReach
	-- A body-sized box just ahead, held off the floor.
	local frame = CFrame.lookAt(root.Position, root.Position + direction) * CFrame.new(0, 0.2, -reach / 2)
	local found: { { id: string, distance: number } } = {}
	local listed: { [string]: boolean } = {}
	for _, part in workspace:GetPartBoundsInBox(frame, Vector3.new(3, 5, reach + 1)) do
		local id = part:GetAttribute("BreakableGroupId")
		if type(id) == "string" and not listed[id] then
			listed[id] = true
			table.insert(found, { id = id, distance = (part.Position - root.Position).Magnitude })
		end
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
		root.Position + direction * reach,
		"Wallbreaker"
	)
	if gone > 0 then
		broken += gone
		send(actor, roundId)
	end
end

function AbilityService.use(round: any, actor: Actor, roundId: any, id: any)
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
		while token == generation and workspace:GetServerTimeNow() < activeUntil do
			local root = ActorService.root(actor)
			if not root or not round.canAct(actor, roundId) then
				return
			end
			smash(actor, root, roundId)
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
