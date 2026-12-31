--!strict
-- Walks, runs, sidesteps, jumps and lands every body in sight: people in the lobby, Hiders, the Beast and the
-- Mini, bots and the King's robot. Each client works it out for itself from how the body moves, so there is
-- nothing to load, nothing to replicate and nothing that piles up. This is the only owner of the joints:
-- whatever lays a pose on top (a punch, a throw, the flame) runs after it, through over().
-- Looks only: it never touches a root part, a speed or the camera.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Gait = require(ReplicatedStorage.Shared.Gait)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)

local LocomotionController = {}

local FAR = 260 -- beyond this nobody can tell
local LOOK_EVERY = 0.5 -- seconds between looking for new bodies
local SETTLE = 14 -- how fast one way of moving becomes another: about an eighth of a second
local LANDING = 0.22

type Joints = { [string]: any }
type Walker = {
	model: Model,
	root: BasePart,
	humanoid: Humanoid,
	joints: Joints,
	r15: boolean,
	leg: number,
	phase: number,
	forward: number,
	right: number,
	push: number,
	climb: number,
	air: number,
	airFor: number,
	rising: number,
	landed: number,
	turn: number,
	facing: number,
	kick: number, -- when its gun last fired
	pitch: number, -- and how steeply
	motion: Gait.Motion, -- both filled in again every step
	pose: Gait.Pose,
}

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude
ground.RespectCanCollide = true
local walkers: { [Model]: Walker } = {}
local overlays: { (number) -> () } = {}
local nextLook = 0
LocomotionController.walkers = walkers -- the Studio tests read this

local R6: { [string]: { string } } = {
	root = { "HumanoidRootPart", "RootJoint" },
	neck = { "Torso", "Neck" },
	rightArm = { "Torso", "Right Shoulder" },
	leftArm = { "Torso", "Left Shoulder" },
	rightLeg = { "Torso", "Right Hip" },
	leftLeg = { "Torso", "Left Hip" },
}
local R15: { [string]: { string } } = {
	root = { "LowerTorso", "Root" },
	waist = { "UpperTorso", "Waist" },
	neck = { "Head", "Neck" },
	rightArm = { "RightUpperArm", "RightShoulder" },
	leftArm = { "LeftUpperArm", "LeftShoulder" },
	rightElbow = { "RightLowerArm", "RightElbow" },
	leftElbow = { "LeftLowerArm", "LeftElbow" },
	rightLeg = { "RightUpperLeg", "RightHip" },
	leftLeg = { "LeftUpperLeg", "LeftHip" },
	rightKnee = { "RightLowerLeg", "RightKnee" },
	leftKnee = { "LeftLowerLeg", "LeftKnee" },
	rightAnkle = { "RightFoot", "RightAnkle" },
	leftAnkle = { "LeftFoot", "LeftAnkle" },
}

-- Called every step after the bodies have been posed and before physics uses the joints.
function LocomotionController.over(step: (number) -> ())
	table.insert(overlays, step)
end

-- Roblox's own animations would write the same joints: this player's script for them is switched off, and
-- whatever it had started is stopped. Stopping is seen by everybody.
local function quiet(model: Model, humanoid: Humanoid)
	local script = model:FindFirstChild("Animate")
	if script and script:IsA("LocalScript") then
		script.Enabled = false
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	for _, track in if animator then animator:GetPlayingAnimationTracks() else {} do
		track:Stop(0)
	end
end

local function measure(model: Model): Walker?
	local root = model:FindFirstChild("HumanoidRootPart")
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid then
		return nil
	end
	local r15 = model:FindFirstChild("UpperTorso") ~= nil
	local joints: Joints = {}
	local count, wanted = 0, 0
	for name, path in if r15 then R15 else R6 do
		wanted += 1
		local part = model:FindFirstChild(path[1])
		local joint = part and part:FindFirstChild(path[2])
		if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
			joints[name] = joint
			count += 1
		end
	end
	if count < wanted and count < 6 then
		return nil -- still arriving
	end
	local leg = if r15 then math.max(humanoid.HipHeight, 0.8) else root.Size.Y
	local look = root.CFrame.LookVector
	return {
		model = model,
		root = root,
		humanoid = humanoid,
		joints = joints,
		r15 = r15,
		leg = leg,
		phase = 0,
		forward = 0,
		right = 0,
		push = 0,
		climb = 0,
		air = 0,
		airFor = 0,
		rising = 0,
		landed = 0,
		turn = 0,
		facing = math.atan2(-look.X, -look.Z),
		kick = -10,
		pitch = 0,
		motion = {
			forward = 0,
			right = 0,
			phase = 0,
			clock = 0,
			style = "Hider",
			calm = false,
			turn = 0,
			climb = 0,
			air = 0,
			rising = 0,
			landed = 0,
			leg = leg,
		},
		pose = Gait.newPose(),
	}
end

local function look()
	local found: { [Model]: boolean } = {}
	local function meet(model: Instance?)
		if model and model:IsA("Model") and model:IsDescendantOf(workspace) then
			found[model] = true
			if not walkers[model] then
				walkers[model] = measure(model) :: any
			end
		end
	end
	for _, player in Players:GetPlayers() do
		meet(player.Character)
	end
	local bots = workspace:FindFirstChild("Bots")
	for _, model in if bots then bots:GetChildren() else {} do
		meet(model)
	end
	for model in walkers do
		if not found[model] then
			walkers[model] = nil
		end
	end
	local ignore: { Instance } = {}
	for model in walkers do
		table.insert(ignore, model)
	end
	ground.FilterDescendantsInstances = ignore
	local mine = Players.LocalPlayer.Character
	local walker = mine and walkers[mine]
	if mine and walker then
		quiet(mine, walker.humanoid)
	end
end

local function limb(
	joint: any,
	r15: boolean,
	side: number,
	swing: number,
	out: number,
	up: number?,
	yaw: number?
)
	if joint then
		joint.Transform = if r15
			then CFrame.Angles(swing, 0, 0) * CFrame.Angles(0, 0, side * out)
			else CFrame.new(0, up or 0, 0) * CFrame.Angles(0, yaw or 0, 0) * CFrame.Angles(
				0,
				0,
				side * swing
			) * CFrame.Angles(-out, 0, 0)
	end
end
local function bend(joint: any, angle: number)
	if joint then
		joint.Transform = CFrame.Angles(angle, 0, 0)
	end
end

local function lay(w: Walker, pose: Gait.Pose, calm: boolean)
	local j, r15 = w.joints, w.r15
	if w.model:GetAttribute("Angel") then
		-- Nothing to walk on: the legs trail behind, crossed a little, and drift.
		local speed = math.clamp(w.forward / 40, -0.5, 1)
		local drift = if calm then 0 else math.sin(os.clock() * 1.6) * 0.06
		for side = -1, 1, 2 do
			local leg = if side > 0 then pose.rightLeg else pose.leftLeg
			leg.swing = -0.25 - speed * 0.6 + drift * side
			leg.out = -0.04
			leg.bend = 0.35
		end
		pose.drop, pose.roll, pose.lean, pose.hips = drift * 2, 0, speed * 0.3, 0
	end
	local weapon = w.model:GetAttribute("BeastWeapon")
	if weapon == "Gun" then
		-- Carried ready; up and level while it fires, with one short kick. The King's robot raises it first.
		local mood = w.model:GetAttribute("RobotMood")
		local since = os.clock() - w.kick
		local up = if mood == "Telegraph" or mood == "Burst"
			then 1
			else math.clamp(1 - (since - 0.9) / 0.25, 0, 1)
		local kick = math.max(0, 1 - since / 0.16) * (if calm then 0.05 else 0.16)
		pose.rightArm.swing = 0.7 + up * (0.87 + w.pitch) + kick
		pose.rightArm.out = 0.04
		pose.rightArm.bend = 0.3 * (1 - up)
	elseif weapon == "FlashStep" and w.forward > 8 then
		-- Arms swept back, the whole body falling forwards.
		pose.rightArm.swing, pose.leftArm.swing = -0.75, -0.75
		pose.rightArm.out, pose.leftArm.out = 0.3, 0.3
		pose.lean += 0.12
	elseif weapon == "Scythe" then
		pose.rightArm.swing = pose.rightArm.swing * 0.4 + 0.35
	end

	if r15 then
		local size = w.leg / 2
		if j.root then
			j.root.Transform = CFrame.new(0, -pose.drop * size, 0) * CFrame.Angles(0, -pose.hips, -pose.roll)
		end
		if j.waist then
			j.waist.Transform = CFrame.Angles(0, pose.hips, 0)
				* CFrame.Angles(-pose.lean, pose.twist, -pose.roll * 0.5)
		end
		if j.neck then
			j.neck.Transform = CFrame.Angles(pose.lean * 0.7, -pose.twist, pose.roll)
		end
		-- The hips come down, so the knees give by as much.
		local give = math.acos(math.clamp(1 - pose.drop * size / math.max(w.leg, 0.5), -1, 1))
		for side = -1, 1, 2 do
			local leg = if side > 0 then pose.rightLeg else pose.leftLeg
			local arm = if side > 0 then pose.rightArm else pose.leftArm
			limb((if side > 0 then j.rightLeg else j.leftLeg), true, side, leg.swing + give, leg.out)
			bend((if side > 0 then j.rightKnee else j.leftKnee), -leg.bend - give * 2)
			bend(
				(if side > 0 then j.rightAnkle else j.leftAnkle),
				math.clamp(leg.bend + give - leg.swing * 0.5, -0.5, 0.6)
			)
			limb((if side > 0 then j.rightArm else j.leftArm), true, side, arm.swing, arm.out)
			bend((if side > 0 then j.rightElbow else j.leftElbow), arm.bend)
		end
	else
		local size = w.leg / 2
		local drop = pose.drop * size
		if j.root then
			j.root.Transform = CFrame.new(0, 0, -drop) * CFrame.Angles(pose.lean, -pose.roll, pose.twist)
		end
		if j.neck then
			j.neck.Transform = CFrame.Angles(-pose.lean * 0.7, pose.roll, -pose.twist)
		end
		-- There is no waist to turn here, so each leg turns with the hips by itself.
		-- These legs have no knees: the hips take up the drop, and the lean is taken out again below the waist.
		limb(
			j.rightLeg,
			false,
			1,
			pose.rightLeg.swing + pose.lean,
			pose.rightLeg.out + pose.roll,
			drop,
			-pose.hips
		)
		limb(
			j.leftLeg,
			false,
			-1,
			pose.leftLeg.swing + pose.lean,
			pose.leftLeg.out - pose.roll,
			drop,
			-pose.hips
		)
		limb(j.rightArm, false, 1, pose.rightArm.swing, pose.rightArm.out)
		limb(j.leftArm, false, -1, pose.leftArm.swing, pose.leftArm.out)
	end
end

local function walk(w: Walker, dt: number, calm: boolean)
	local root = w.root
	local floorReach = root.Size.Y / 2 + (if w.r15 then w.humanoid.HipHeight else w.leg) + 0.9
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -floorReach, 0), ground)
	local velocity = root.AssemblyLinearVelocity
	if hit then
		velocity -= hit.Instance:GetVelocityAtPosition(hit.Position) -- as the floor sees it
	end
	local seen = root.CFrame:VectorToObjectSpace(velocity)
	local settle = 1 - math.exp(-SETTLE * dt)
	-- How far its speed is from what it was a moment ago, along the way it goes: that is a start or a stop.
	local was = math.sqrt(w.forward * w.forward + w.right * w.right)
	local gain = math.sqrt(seen.Z * seen.Z + seen.X * seen.X) - was
	w.push += (math.clamp(gain / 9, -1, 1) - w.push) * settle
	w.forward += (-seen.Z - w.forward) * settle
	w.right += (seen.X - w.right) * settle

	local facing = math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z)
	local turned = (facing - w.facing + math.pi) % (2 * math.pi) - math.pi
	w.facing = facing
	if dt > 0 then
		w.turn += (math.clamp(turned / dt, -12, 12) - w.turn) * settle
	end

	if hit then
		if w.airFor > 0.12 and w.rising < -6 then
			w.landed = math.clamp(-w.rising / 45, 0.25, 1)
		end
		w.airFor = 0
		w.climb += (velocity.Y - w.climb) * settle
		w.rising = 0
	else
		w.airFor += dt
		w.climb -= w.climb * settle
		w.rising = velocity.Y
	end
	-- A step down is not a jump.
	w.air += ((if w.airFor > 0.06 then 1 else 0) - w.air) * settle
	w.landed = math.max(0, w.landed - dt / LANDING)

	local style: Gait.Style = if w.model:GetAttribute("Mini")
		then "Mini"
		elseif w.model:FindFirstChild("Outfit") then "Beast"
		else "Hider"
	local speed = math.sqrt(w.forward * w.forward + w.right * w.right)
	w.phase = (w.phase + Gait.advance(style, speed, w.leg, dt) * (1 - w.air)) % (2 * math.pi)
	local m = w.motion
	m.forward, m.right, m.phase, m.clock = w.forward, w.right, w.phase, os.clock()
	m.style, m.calm, m.turn, m.climb = style, calm, w.turn, w.climb
	m.air, m.rising, m.landed = w.air, w.rising, w.landed
	m.push = w.push * (if w.forward < -2 then -1 else 1)
	lay(w, Gait.pose(m, w.pose), calm)
end

local function step(dt: number)
	local clock = os.clock()
	if clock >= nextLook then
		nextLook = clock + LOOK_EVERY
		look()
	end
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local calm = Theme.reducedFlashes
	for model, w in walkers do
		if not model.Parent or not w.root.Parent then
			walkers[model] = nil
		elseif (w.root.Position - eye).Magnitude < FAR then
			walk(w, math.min(dt, 0.1), calm)
		end
	end
	for _, over in overlays do
		over(dt)
	end
end

-- The gun of whoever is meant goes up and kicks.
local function shoot(key: string?, direction: Vector3)
	for model, w in walkers do
		if model:GetAttribute("BeastWeapon") == "Gun" and (key == nil or model.Name == key) then
			w.kick = os.clock()
			w.pitch = math.asin(math.clamp(direction.Unit.Y, -0.9, 0.9))
		end
	end
end

function LocomotionController.init()
	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.kind == "Shot" and data.roundId == ClientState.snapshot.roundId then
			shoot(nil, data.direction)
		end
	end)
	remote(NetNames.RoleCue).OnClientEvent:Connect(function(data)
		if data.kind == "RobotShot" and ClientState.duel then
			shoot(ClientState.duel.robotKey, data.direction)
		end
	end)
	local function mine(character: Model)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			quiet(character, humanoid)
			nextLook = 0
		end
	end
	Players.LocalPlayer.CharacterAdded:Connect(mine)
	if Players.LocalPlayer.Character then
		task.spawn(mine, Players.LocalPlayer.Character)
	end
	-- After any animation has written the joints and before physics uses them.
	RunService.PreSimulation:Connect(step)
end

return LocomotionController
