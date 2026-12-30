--!strict
-- How the Beast moves its body with each weapon: endless punches, the dash, holding and charging the
-- flame. Every client poses the figure itself from what the server says it is doing, on top of the
-- ordinary walk. Looks only: no pose ever decides who is tagged.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local LocomotionController = require(script.Parent.LocomotionController)
local Rig = require(script.Parent.Parent.Rig)
local EffectsController = require(script.Parent.EffectsController)

local PoseController = {}

local PUNCH_LOOP = 0.7 -- seconds for a left and a right
local DASH_POSE = 0.5
local BLEND = 12 -- how quickly a pose fades in and out

local JOINTS: { [string]: { string } } = {
	right = { "Torso", "Right Shoulder" },
	left = { "Torso", "Left Shoulder" },
	waist = { "HumanoidRootPart", "RootJoint" },
}

local dashAt = -10
local body: Model? = nil
local joints: { [string]: Motor6D } = {}
local weight = 0
local current: { [string]: CFrame } = {}
PoseController.playing = "" -- the pose showing now; the Studio tests read this

local function release()
	for _, joint in joints do
		if joint.Parent then
			joint.Transform = CFrame.identity
		end
	end
	body, joints, weight, current = nil, {}, 0, {}
end

local function take(character: Model)
	release()
	body = character
	for name, path in JOINTS do
		local limb = character:FindFirstChild(path[1])
		local joint = limb and limb:FindFirstChild(path[2])
		if joint and joint:IsA("Motor6D") then
			joints[name] = joint
		end
	end
end

-- 0 pulled back, 1 fully thrown. `phase` runs from 0 to 1 once per loop.
local function thrust(phase: number): number
	local p = phase % 1
	return if p < 0.22 then math.sin(p / 0.22 * math.pi / 2) else math.max(0, 1 - (p - 0.22) / 0.34)
end
PoseController.thrust = thrust

local function lift(side: number, angle: number, reach: number): CFrame
	return CFrame.Angles(0, 0, side * angle) * CFrame.new(0, -reach, 0)
end

local function wanted(character: Model, clock: number): (string, { [string]: CFrame })
	local weapon, action = character:GetAttribute("BeastWeapon"), character:GetAttribute("BeastAction")
	local sinceDash = clock - dashAt
	if weapon == "Fist" then
		local phase = clock / PUNCH_LOOP
		local right, left = thrust(phase), thrust(phase + 0.5)
		return "Punch",
			{
				right = lift(1, 1.15 + right * 0.45, right * 0.75 - 0.3),
				left = lift(-1, 1.15 + left * 0.45, left * 0.75 - 0.3),
				waist = CFrame.Angles(0, 0, (left - right) * 0.3),
			}
	elseif weapon == "Scythe" and sinceDash < DASH_POSE then
		-- Blade up and back, then swung through while the body leans into the dash.
		local swing = math.clamp(sinceDash / 0.3, 0, 1)
		return "Dash",
			{
				right = lift(1, 2.7 - swing * 2.1, 0.1),
				left = lift(-1, -0.6, 0),
				waist = CFrame.Angles(0.35, 0, 0.35 - swing * 0.7),
			}
	elseif weapon == "Flamethrower" then
		local aim = character:GetAttribute("BeastAim")
		local pitch = if action == "Firing" and typeof(aim) == "Vector3"
			then math.asin(math.clamp(aim.Y, -0.9, 0.9))
			else 0
		local shake = if action == "Charging" then math.sin(clock * 38) * 0.03 else 0
		local held = if action == "Spent" then 0.75 else math.pi / 2
		return `Flame{action or ""}`,
			{
				right = lift(1, held + pitch + shake, 0),
				left = lift(-1, held * 0.85 + pitch - shake, 0.1),
			}
	end
	return "", {}
end

-- ---------------------------------------------------------------- standing about

-- Standing or walking with nothing else to do: slow breath through the shoulders, and one roll of them
-- when a Hider comes near. Worked out from what the walk animation left, so it never adds up.
local BREATH, ROLL_SECONDS = 1.7, 0.7
local rollAt = -10
local breathing: Rig.Body? = nil

local function breathe(character: Model?, idle: boolean, clock: number)
	if not character or not idle then
		if breathing then
			Rig.apply(breathing, nil, 0)
			breathing = nil
		end
		return
	end
	local rig = breathing
	if not rig or rig.model ~= character then
		rig = Rig.of(character)
		breathing = rig
	end
	local t = math.clamp((clock - rollAt) / ROLL_SECONDS, 0, 1)
	Rig.apply(rig :: Rig.Body, {
		lean = 0.07 + math.sin(clock * BREATH) * 0.045,
		twist = math.sin(t * 2 * math.pi) * 0.28,
	}, 1)
end

function PoseController.init()
	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.kind == "Dash" and data.roundId == ClientState.snapshot.roundId then
			dashAt = os.clock()
		end
	end)
	EffectsController.onTier(function(tier)
		if tier > 0 then
			rollAt = os.clock()
		end
	end)
	-- After the ordinary animations have posed the joints and before physics uses them.
	LocomotionController.over(function(dt)
		local s = ClientState.snapshot
		local character = if s.phase == "HuntPhase" then Actors.character(s.hunterKey) else nil
		breathe(character, PoseController.playing == "" and weight == 0, os.clock())
		if character ~= body then
			release()
			if character then
				take(character)
			end
		end
		if not character then
			PoseController.playing = ""
			return
		end
		local name, pose = wanted(character, os.clock())
		PoseController.playing = name
		weight = math.clamp(weight + (if name ~= "" then dt else -dt) * BLEND, 0, 1)
		for joint, motor in joints do
			local target = pose[joint]
			if target then
				current[joint] = target
			elseif name ~= "" then
				current[joint] = nil
			end
			local held = current[joint]
			if held and weight > 0 then
				motor.Transform = motor.Transform:Lerp(held, weight)
			end
		end
		if weight == 0 and next(current) then
			current = {}
			for _, motor in joints do
				motor.Transform = CFrame.identity
			end
			breathing = nil
		end
	end)
end

return PoseController
