--!strict
-- The only code that writes walk speed or jump power, or pushes the Beast through a dash. Other services report states (frozen, boosted,
-- wall-breaking); the speed is always worked out fresh from them, so nothing stale is ever restored.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local DashRules = require(ReplicatedStorage.Shared.DashRules)
local MovementRules = require(script.Parent.Parent.Logic.MovementRules)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local MovementService = {}

type Glide = {
	from: CFrame,
	direction: Vector3,
	reach: number,
	crossed: DashRules.Span?,
	startedAt: number,
	seconds: number,
}
type State = {
	base: number,
	flash: boolean, -- Flash Step
	glide: Glide?, -- a Hider's Dash: the server carries them, so nothing in the way can hold them
	boosted: boolean,
	frozenUntil: number,
	arrivingUntil: number, -- held until their device has the house
	breakingUntil: number,
	screamUntil: number,
	planted: boolean, -- rooted by their own Self-Destruct, for as long as it is armed
	slows: { [string]: MovementRules.Slow }, -- each under the name of what caused it
	follows: string?, -- the Mini Beast: always a little faster than the Beast really is
	held: BasePart?,
	push: { Instance }?, -- a dash in progress
}

local config = Settings.values
local states: { [string]: State } = {}
local JUMP = StarterPlayer.CharacterJumpPower

local function release(key: string, state: State)
	if state.held then
		state.held.Anchored = false
		if state.held:IsDescendantOf(workspace) then
			local actor = ActorService.get(key)
			state.held:SetNetworkOwner(if actor then actor.player else nil)
		end
		state.held = nil
	end
end

-- What the Mini measures itself against: the Beast's walk, with its circle or Wallbreaker, but never its
-- freezes, dashes, the wait for the house or the drag of a Self-Destruct field.
local function baseOf(state: State, now: number): number
	local leader = state.follows and states[state.follows]
	if not leader then
		return state.base
	end
	return config.MiniSpeed
		* MovementRules.speed(
			config,
			leader.base,
			false,
			now < leader.breakingUntil,
			leader.boosted,
			false,
			nil,
			leader.flash
		)
end

local function apply(key: string, state: State)
	local actor = ActorService.get(key)
	local humanoid = actor and ActorService.humanoid(actor)
	local root = actor and ActorService.root(actor)
	if not humanoid or not root then
		return
	end
	local now = workspace:GetServerTimeNow()
	local frozen = state.planted or now < state.frozenUntil or now < state.arrivingUntil
	local fixed = frozen or state.glide ~= nil
	if fixed and state.held ~= root then
		-- Held on the server, so a modified client cannot walk out of it. The camera stays free.
		release(key, state)
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = true
		state.held = root
	elseif not fixed and state.held then
		release(key, state)
	end
	local speed = MovementRules.speed(
		config,
		baseOf(state, now),
		frozen,
		now < state.breakingUntil,
		state.boosted,
		now < state.screamUntil,
		MovementRules.slow(state.slows, now),
		state.flash
	)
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
function MovementService.begin(key: string, base: number, wait: boolean?)
	MovementService.stop(key)
	states[key] = {
		base = base,
		flash = false,
		glide = nil,
		boosted = false,
		frozenUntil = 0,
		arrivingUntil = workspace:GetServerTimeNow()
			+ (if wait ~= false and ActorRules.isHuman(key) then config.MapWaitSeconds else 0),
		breakingUntil = 0,
		screamUntil = 0,
		planted = false,
		slows = {},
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

-- Changes the plain walk of someone already moving: the robot in the duel slows down to recover.
function MovementService.setBase(key: string, base: number)
	local state = states[key]
	if state then
		state.base = base
		apply(key, state)
	end
end

function MovementService.follow(key: string, leader: string)
	local state = states[key]
	if state then
		state.follows = leader
		apply(key, state)
	end
end

function MovementService.scream(key: string, untilTime: number)
	local state = states[key]
	if state then
		state.screamUntil = untilTime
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

function MovementService.flashStep(key: string)
	local state = states[key]
	if state then
		state.flash = true
		apply(key, state)
	end
end

-- Moves a carried body on. Cut short, it stands before whatever it was passing through.
local function carry(key: string, state: State, now: number, cut: boolean?)
	local glide = state.glide
	local actor = ActorService.get(key)
	local root = actor and ActorService.root(actor)
	if not glide then
		return
	elseif not root or root ~= state.held then
		state.glide = nil
		return
	end
	local share = math.clamp((now - glide.startedAt) / glide.seconds, 0, 1)
	local at = glide.reach * share
	if cut then
		at = DashRules.legal(at, glide.crossed)
	end
	root.CFrame = glide.from + glide.direction * at
	if cut or share >= 1 then
		state.glide = nil
	end
end

function MovementService.glide(
	key: string,
	direction: Vector3,
	reach: number,
	seconds: number,
	crossed: DashRules.Span?
)
	local state = states[key]
	local actor = ActorService.get(key)
	local root = actor and ActorService.root(actor)
	if state and root then
		state.glide = {
			from = root.CFrame,
			direction = direction,
			reach = reach,
			crossed = crossed,
			startedAt = workspace:GetServerTimeNow(),
			seconds = seconds,
		}
		apply(key, state)
	end
end

function MovementService.isGliding(key: string): boolean
	local state = states[key]
	return state ~= nil and state.glide ~= nil
end

function MovementService.freeze(key: string, untilTime: number)
	local state = states[key]
	if state then
		carry(key, state, workspace:GetServerTimeNow(), true)
		state.frozenUntil = untilTime
		apply(key, state)
	end
end

function MovementService.plant(key: string, on: boolean)
	local state = states[key]
	if state and state.planted ~= on then
		state.planted = on
		apply(key, state)
	end
end

-- Leaves this share of their speed until then, or for good without a time. No share takes that slow away.
function MovementService.slow(key: string, source: string, share: number?, untilAt: number?)
	local state = states[key]
	if state then
		state.slows[source] = if share then { share = share, untilAt = untilAt or math.huge } else nil
		apply(key, state)
	end
end

-- What a push such as the dash is scaled by: walk speed has no part in it, but whatever slows them does.
function MovementService.drag(key: string): number
	local state = states[key]
	return if state then MovementRules.slow(state.slows, workspace:GetServerTimeNow()) else 1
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
		carry(key, state, workspace:GetServerTimeNow(), true)
		state.flash = false
		state.frozenUntil, state.arrivingUntil, state.breakingUntil, state.screamUntil = 0, 0, 0, 0
		state.follows = nil
		state.boosted, state.planted, state.slows = false, false, {}
		endDash(state)
		release(key, state)
		apply(key, state)
		states[key] = nil
	end
end

function MovementService.stopAll(keys: { string })
	for _, key in keys do
		MovementService.stop(key)
	end
end

function MovementService.start()
	RunService.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for key, state in states do
			carry(key, state, now)
			apply(key, state)
		end
	end)
end

return MovementService
