--!strict
-- The only code that writes walk speed or jump power. Other services report states (frozen, boosted,
-- wall-breaking); the speed is always worked out fresh from them, so nothing stale is ever restored.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local MovementRules = require(script.Parent.Parent.Logic.MovementRules)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local MovementService = {}

type State = { base: number, boosted: boolean, frozenUntil: number, breakingUntil: number, held: BasePart? }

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
	local frozen = now < state.frozenUntil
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

-- Starts a round for one actor with a clean slate.
function MovementService.begin(key: string, base: number)
	MovementService.stop(key)
	states[key] = { base = base, boosted = false, frozenUntil = 0, breakingUntil = 0 }
	apply(key, states[key])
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

-- Drops every state: tagged, left, or the round is over.
function MovementService.stop(key: string)
	local state = states[key]
	if state then
		state.frozenUntil, state.breakingUntil, state.boosted = 0, 0, false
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
