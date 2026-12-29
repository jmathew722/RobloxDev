--!strict
-- The only code that writes walk speed or jump power, or pushes the Beast through a dash. Other services report states (frozen, boosted,
-- wall-breaking); the speed is always worked out fresh from them, so nothing stale is ever restored.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local MovementRules = require(script.Parent.Parent.Logic.MovementRules)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local MovementService = {}

type State = {
	base: number,
	boosted: boolean,
	frozenUntil: number,
	arrivingUntil: number, -- held until their device has the house
	breakingUntil: number,
	held: BasePart?,
	push: { Instance }?, -- a dash in progress
}

local config = Settings.values
local states: { [string]: State } = {}
local JUMP = StarterPlayer.CharacterJumpPower

local function release(key: string, state: State)
	if state.held then
		state.held.Anchored = false
		if not ActorRules.isHuman(key) and state.held:IsDescendantOf(workspace) then
			state.held:SetNetworkOwner(nil)
		end
		state.held = nil
	end
end

local function apply(key: string, state: State)
	local actor = ActorService.get(key)
	local humanoid = actor and ActorService.humanoid(actor)
	local root = actor and ActorService.root(actor)
	if not humanoid or not root then
		return
	end
	local now = workspace:GetServerTimeNow()
	local frozen = now < state.frozenUntil or now < state.arrivingUntil
	if frozen and state.held ~= root then
		-- Held on the server, so a modified client cannot walk out of it. The camera stays free.
		release(key, state)
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = true
		state.held = root
	elseif not frozen and state.held then
		release(key, state)
	end
	local speed = MovementRules.speed(config, state.base, frozen, now < state.breakingUntil, state.boosted)
	if math.abs(humanoid.WalkSpeed - speed) > 0.001 then
		humanoid.WalkSpeed = speed
	end
	local jump = if frozen then 0 else JUMP
	if not humanoid.UseJumpPower then
		humanoid.UseJumpPower = true
	end
	if humanoid.JumpPower ~= jump then
		humanoid.JumpPower = jump
	end
end

-- Starts a round for one actor with a clean slate. A player's own device moves their figure, so it would
-- drop through any floor that has not loaded there yet: they are held until it has, or time is up.
function MovementService.begin(key: string, base: number)
	MovementService.stop(key)
	local wait = if ActorRules.isHuman(key) then config.MapWaitSeconds else 0
	states[key] = {
		base = base,
		boosted = false,
		frozenUntil = 0,
		arrivingUntil = workspace:GetServerTimeNow() + wait,
		breakingUntil = 0,
	}
	apply(key, states[key])
end

function MovementService.arrived(key: string)
	local state = states[key]
	if state then
		state.arrivingUntil = 0
		apply(key, state)
	end
end

function MovementService.boost(key: string, on: boolean)
	local state = states[key]
	if state and state.boosted ~= on then
		state.boosted = on
		apply(key, state)
	end
end

function MovementService.freeze(key: string, untilTime: number)
	local state = states[key]
	if state then
		state.frozenUntil = untilTime
		apply(key, state)
	end
end

function MovementService.isFrozen(key: string): boolean
	local state = states[key]
	return state ~= nil and workspace:GetServerTimeNow() < state.frozenUntil
end

function MovementService.breaking(key: string, untilTime: number)
	local state = states[key]
	if state then
		state.breakingUntil = untilTime
		apply(key, state)
	end
end

function MovementService.isBreaking(key: string): boolean
	local state = states[key]
	return state ~= nil and workspace:GetServerTimeNow() < state.breakingUntil
end

local function endDash(state: State)
	for _, item in state.push or {} do
		item:Destroy()
	end
	state.push = nil
end

-- Pushes someone along the floor for a moment. It is real movement: walls, doors and furniture stop it,
-- gravity still applies, and walk speed has no part in it.
function MovementService.dash(key: string, direction: Vector3, speed: number, seconds: number)
	local state = states[key]
	local actor = ActorService.get(key)
	local root = actor and ActorService.root(actor)
	if not state or not root then
		return
	end
	endDash(state)
	local attachment = Instance.new("Attachment")
	attachment.Name = "DashPoint"
	attachment.Parent = root
	local push = Instance.new("LinearVelocity")
	push.Name = "Dash"
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * speed
	push.MaxForce = 60000
	push.Parent = root
	local mine: { Instance } = { push, attachment }
	state.push = mine
	task.delay(seconds, function()
		if state.push == mine then
			endDash(state)
		end
	end)
end

function MovementService.stopDash(key: string)
	local state = states[key]
	if state then
		endDash(state)
	end
end

-- Drops every state: tagged, left, or the round is over.
function MovementService.stop(key: string)
	local state = states[key]
	if state then
		state.frozenUntil, state.arrivingUntil, state.breakingUntil = 0, 0, 0
		state.boosted = false
		endDash(state)
		release(key, state)
		apply(key, state)
		states[key] = nil
	end
end

function MovementService.stopAll()
	for key in table.clone(states) do
		MovementService.stop(key)
	end
end

function MovementService.start()
	RunService.Heartbeat:Connect(function()
		for key, state in states do
			apply(key, state)
		end
	end)
end

return MovementService
