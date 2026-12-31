--!strict
-- The Flamethrower. The client says only "pressed", "still holding, looking that way" or "let go"; the
-- charge, the energy, who is caught and which furniture catches fire are all worked out here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local TauntRules = require(ReplicatedStorage.Shared.TauntRules)
local FlameRules = require(script.Parent.Parent.Logic.FlameRules)
local WeaponRules = require(ReplicatedStorage.Shared.WeaponRules)
local ActorService = require(script.Parent.ActorService)
local BurnService = require(script.Parent.BurnService)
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
	lit: number, -- pieces of furniture set alight this burst
	burst: number,
}

local config = Settings.values
local session: Session? = nil

-- Where the flame looks for things to burn: straight ahead and two rings round it, inside its cone.
local RAYS = { Vector2.zero }
for _, ring in { { 4, 10 }, { 8, 22 } } do
	for index = 1, ring[1] do
		local angle = (index + 0.5) * 2 * math.pi / ring[1]
		table.insert(RAYS, Vector2.new(math.cos(angle), math.sin(angle)) * math.tan(math.rad(ring[2])))
	end
end

local function publish(current: Session)
	local flame, actor = current.flame, current.actor
	NetworkService.send(NetNames.FlameState, actor.player, {
		roundId = current.roundId,
		state = flame.state,
		press = flame.press,
		chargeEndsAt = flame.chargeEndsAt,
		fireEndsAt = flame.fireEndsAt,
	})
	-- What everyone can see: the pose, the glow and the flame itself.
	local character = ActorService.character(actor)
	if character then
		character:SetAttribute("BeastAction", if flame.state == "Ready" then nil else flame.state)
	end
end

local function reset(current: Session)
	current.hiders = {}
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
		lit = 0,
		burst = 0,
	}
	publish(session :: Session)
end

-- What this Beast's trigger is doing. Its own business: bots ask here instead of looking at a screen.
function FlameService.stateOf(actor: Actor): string?
	local current = session
	return if current and current.actor == actor then current.flame.state else nil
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
	local allowed = current.aim ~= nil
		and not MovementService.isBreaking(actor.key)
		and not MovementService.isGliding(actor.key)
	local refused = held and not allowed and press > current.flame.press -- their screen already shows a charge
	if FlameRules.input(config, current.flame, round.context().now, press, held, allowed) or refused then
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

	-- Only the first thing each ray meets can catch fire, so a wall protects whatever is behind it.
	if current.burst ~= current.flame.burst then
		current.burst, current.lit = current.flame.burst, 0
	end
	local frame = CFrame.lookAt(origin, origin + direction)
	for _, ray in RAYS do
		if current.lit >= config.FlameMaxBurns then
			break
		end
		local toward = frame:VectorToWorldSpace(Vector3.new(ray.X, ray.Y, -1).Unit)
		local hit = workspace:Raycast(origin, toward * config.FlameRange, params)
		if hit and BurnService.ignite(current.roundId, hit.Instance:GetAttribute("BreakableGroupId")) then
			current.lit += 1
		end
	end

	-- Last, because tagging everyone ends the round and clears this session.
	if #done > 0 then
		local tagged = #round.tagMany(actor, done, `Flame:{current.burst}`)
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
			-- The state moves on every frame, so the flame starts and stops on time; who is in it is looked at
			-- a little less often.
			RunService.Heartbeat:Wait()
			local current = session
			if not current then
				last = os.clock()
				continue
			elseif not round.canAct(current.actor, current.roundId) then
				FlameService.clear()
				continue
			end
			local flame = current.flame
			if FlameRules.step(config, flame, round.context().now) then
				reset(current)
				publish(current)
				last = os.clock()
			end
			local dt = os.clock() - last
			if flame.state == "Firing" and dt >= 1 / config.FlameChecksPerSecond then
				last += dt
				burn(round, current, dt)
			end
		end
	end)
end

return FlameService
