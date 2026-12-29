--!strict
-- The Flamethrower. The client says only "pressed", "still holding, looking that way" or "let go"; the
-- charge, the energy, who is caught and which walls burn through are all worked out here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local TauntRules = require(ReplicatedStorage.Shared.TauntRules)
local FlameRules = require(script.Parent.Parent.Logic.FlameRules)
local WeaponRules = require(script.Parent.Parent.Logic.WeaponRules)
local ActorService = require(script.Parent.ActorService)
local DestructionService = require(script.Parent.DestructionService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)
local WeaponService = require(script.Parent.WeaponService)

local FlameService = {}

type Actor = ActorService.Actor
type Session = {
	actor: Actor,
	roundId: string,
	flame: FlameRules.Flame,
	aim: Vector3?,
	halfAngle: number,
	hiders: { [Actor]: number }, -- seconds each has been in the flame without a break
	walls: { [string]: number },
	broken: number, -- this burst
}

local config = Settings.values
local session: Session? = nil

-- Where the flame looks for things to burn: straight ahead and a tight ring round it.
local RAYS = { Vector2.zero }
for index = 1, 4 do
	local angle = index * math.pi / 2 + math.pi / 4
	table.insert(RAYS, Vector2.new(math.cos(angle), math.sin(angle)) * math.tan(math.rad(11)))
end

local function publish(current: Session)
	local flame, actor = current.flame, current.actor
	NetworkService.send(NetNames.FlameState, actor.player, {
		roundId = current.roundId,
		state = flame.state,
		chargeEndsAt = flame.chargeEndsAt,
		fireEndsAt = flame.fireEndsAt,
		readyAt = flame.readyAt,
	})
	-- What everyone can see: the pose, the glow and the flame itself.
	local character = ActorService.character(actor)
	if character then
		character:SetAttribute("BeastAction", if flame.state == "Ready" then nil else flame.state)
	end
end

local function reset(current: Session)
	current.hiders, current.walls = {}, {}
end

function FlameService.clear()
	local current = session
	session = nil
	if current then
		local character = ActorService.character(current.actor)
		if character then
			character:SetAttribute("BeastAction", nil)
			character:SetAttribute("BeastAim", nil)
		end
	end
end

function FlameService.equip(
	actor: Actor,
	weapon: string,
	stats: StatsRules.Stats,
	roundId: string,
	width: number
)
	FlameService.clear()
	if weapon ~= "Flamethrower" then
		return
	end
	session = {
		actor = actor,
		roundId = roundId,
		flame = FlameRules.new(),
		aim = nil,
		halfAngle = TauntRules.widen(StatsRules.flameHalfAngle(config, stats), width),
		hiders = {},
		walls = {},
		broken = 0,
	}
	publish(session :: Session)
end

-- Charging or burning: Wallbreaker has to wait.
function FlameService.isBusy(): boolean
	local current = session
	return current ~= nil and (current.flame.state == "Charging" or current.flame.state == "Firing")
end

-- The one way to use the trigger, for people (through the remote) and bots alike.
function FlameService.trigger(round: any, actor: Actor, roundId: any, press: any, held: any, aim: any)
	local current = session
	if
		not current
		or current.actor ~= actor
		or type(press) ~= "number"
		or press ~= press
		or press % 1 ~= 0
		or press < 1
		or press > 1e6
		or type(held) ~= "boolean"
		or not round.canAct(actor, roundId)
	then
		return
	end
	if typeof(aim) == "Vector3" then
		local x, y, z = WeaponRules.normalizeAim(aim.X, aim.Y, aim.Z)
		if x and y and z then
			current.aim = Vector3.new(x, y, z)
		end
	end
	local allowed = current.aim ~= nil and not MovementService.isBreaking(actor.key)
	if FlameRules.input(config, current.flame, round.context().now, press, held, allowed) then
		reset(current)
		publish(current)
	end
end

local function burn(round: any, current: Session, dt: number)
	local actor, direction = current.actor, current.aim
	local character, root = ActorService.character(actor), ActorService.root(actor)
	local head = character and character:FindFirstChild("Head")
	if not character or not root or not direction or not head or not head:IsA("BasePart") then
		return
	end
	character:SetAttribute("BeastAim", direction)
	local origin = head.Position
	local params = ActorService.worldParams()
	local function clear(from: Vector3, to: Vector3): boolean
		return workspace:Raycast(from, to - from, params) == nil
	end
	-- A head pushed through a wall must not burn the far side.
	if not clear(root.Position, origin) then
		reset(current)
		return
	end
	local most = 2 / config.FlameChecksPerSecond

	local caught: { [Actor]: number }, done: { Actor } = {}, {}
	for _, hider in round.activeHiders() :: { Actor } do
		local other = ActorService.root(hider)
		if not other or round.isShielded(hider) then
			continue -- a shield also wipes what the flame had built up
		end
		for _, offset in { Vector3.zero, Vector3.new(0, 1.5, 0), Vector3.new(0, -2, 0) } do
			local point = other.Position + offset
			local rel = point - origin
			if
				FlameRules.inCone(
					rel.X,
					rel.Y,
					rel.Z,
					direction.X,
					direction.Y,
					direction.Z,
					config.FlameRange,
					current.halfAngle
				) and clear(origin, point)
			then
				caught[hider] = FlameRules.expose(current.hiders[hider], dt, most)
				if caught[hider] >= config.FlameTagSeconds then
					table.insert(done, hider)
				end
				break
			end
		end
	end
	current.hiders = caught

	-- Only the first thing each ray meets can burn, so a wall protects whatever is behind it.
	local hot: { [string]: number }, through: { string }, at = {}, {}, origin
	local frame = CFrame.lookAt(origin, origin + direction)
	for _, ray in RAYS do
		local toward = frame:VectorToWorldSpace(Vector3.new(ray.X, ray.Y, -1).Unit)
		local hit = workspace:Raycast(origin, toward * config.FlameRange, params)
		local id = hit and hit.Instance:GetAttribute("BreakableGroupId")
		if hit and type(id) == "string" and not hot[id] then
			hot[id] = FlameRules.expose(current.walls[id], dt, most)
			if hot[id] >= config.FlameBreakSeconds then
				table.insert(through, id)
				at = hit.Position
			end
		end
	end
	current.walls = hot
	local left = config.FlameMaxBreaks - current.broken
	if #through > 0 and left > 0 then
		current.broken += DestructionService.destroy(current.roundId, through, left, at, "Flame")
	end

	-- Last, because tagging everyone ends the round and clears this session.
	if #done > 0 then
		local tagged = #round.tagMany(actor, done)
		if tagged > 0 then
			WeaponService.report(actor, current.roundId, "Flame", tagged)
		end
	end
end

function FlameService.start(round: any)
	NetworkService.on(
		NetNames.RequestTrigger,
		function(player: Player, roundId: any, press: any, held: any, aim: any)
			FlameService.trigger(round, ActorService.ofPlayer(player), roundId, press, held, aim)
		end
	)
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(1 / config.FlameChecksPerSecond)
			local dt = os.clock() - last
			last += dt
			local current = session
			if not current then
				continue
			elseif not round.canAct(current.actor, current.roundId) then
				FlameService.clear()
				continue
			end
			local flame = current.flame
			if FlameRules.step(config, flame, round.context().now) then
				reset(current)
				if flame.state == "Firing" then
					current.broken = 0
				end
				publish(current)
			end
			if flame.state == "Firing" then
				burn(round, current, dt)
			end
		end
	end)
end

return FlameService
