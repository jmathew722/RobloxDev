--!strict
-- Moves the arms and waist of any body a player can have: their own R15 or R6 avatar, or the blocky
-- figure. New avatars are held together by constraints and old ones by motors; both have a Transform.

local Rig = {}

-- How far each arm is lifted forwards, spread sideways and pushed out, and how the waist leans and turns.
export type Arm = { raise: number, out: number?, reach: number? }
export type Pose = { right: Arm?, left: Arm?, lean: number?, twist: number? }

type Limb = { joint: any, r15: boolean, side: number, base: CFrame, last: CFrame? }
export type Body = { model: Model, limbs: { [string]: Limb }, weight: number }

local R15 = {
	right = { "RightUpperArm", "RightShoulder" },
	left = { "LeftUpperArm", "LeftShoulder" },
	waist = { "UpperTorso", "Waist" },
}
local R6 = {
	right = { "Torso", "Right Shoulder" },
	left = { "Torso", "Left Shoulder" },
	waist = { "HumanoidRootPart", "RootJoint" },
}

function Rig.of(model: Model): Body
	local r15 = model:FindFirstChild("UpperTorso") ~= nil
	local limbs: { [string]: Limb } = {}
	local paths: { [string]: { string } } = if r15 then R15 :: any else R6 :: any
	for name, path in paths do
		local part = model:FindFirstChild(path[1])
		local joint = if part then part:FindFirstChild(path[2]) else nil
		if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
			limbs[name] = {
				joint = joint,
				r15 = r15,
				side = if name == "left" then -1 else 1,
				base = joint.Transform,
				last = nil,
			}
		end
	end
	return { model = model, limbs = limbs, weight = 0 }
end

local function armTransform(limb: Limb, arm: Arm): CFrame
	local out, reach = arm.out or 0, arm.reach or 0
	if limb.r15 then
		return CFrame.Angles(arm.raise, 0, 0)
			* CFrame.Angles(0, 0, limb.side * out)
			* CFrame.new(0, -reach, 0)
	end
	return CFrame.Angles(0, 0, limb.side * arm.raise) * CFrame.Angles(-out, 0, 0) * CFrame.new(0, -reach, 0)
end

local function waistTransform(limb: Limb, pose: Pose): CFrame
	local lean, twist = pose.lean or 0, pose.twist or 0
	return if limb.r15 then CFrame.Angles(-lean, twist, 0) else CFrame.Angles(lean, 0, twist)
end

-- Lays a pose over whatever the ordinary animation is doing, `weight` of the way. Call every frame, before
-- physics; with a weight of 0 the joints go back to the animation.
function Rig.apply(body: Body, pose: Pose?, weight: number)
	for name, limb in body.limbs do
		local joint = limb.joint
		if not joint.Parent then
			continue
		end
		-- The animator writes most joints every frame. One it left alone still holds our last value.
		if joint.Transform ~= limb.last then
			limb.base = joint.Transform
		end
		local target: CFrame? = nil
		if pose and weight > 0 then
			if name == "waist" then
				if pose.lean or pose.twist then
					target = limb.base * waistTransform(limb, pose)
				end
			else
				local arm = (pose :: any)[name] :: Arm?
				target = if arm then armTransform(limb, arm) else nil
			end
		end
		if target then
			joint.Transform = limb.base:Lerp(target, math.min(weight, 1))
			limb.last = joint.Transform
		elseif limb.last then
			joint.Transform = limb.base
			limb.last = nil
		end
	end
end

return Rig
