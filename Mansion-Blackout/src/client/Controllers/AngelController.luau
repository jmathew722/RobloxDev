--!strict
-- Flying as an Angel: hold a direction to speed up, let go to stop dead, hold the slow control to move
-- gently. Walls do not matter; the edge of the mansion does. The server checks the same box.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local FlightRules = require(ReplicatedStorage.Shared.FlightRules)
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local ClientState = require(script.Parent.Parent.ClientState)

local AngelController = {}
AngelController.up = false
AngelController.down = false
AngelController.slow = false
AngelController.speed = 0 -- studs per second just asked for; the Studio tests read it

local body: Model? = nil
local push: LinearVelocity? = nil
local upright: AlignOrientation? = nil
local anchor: Attachment? = nil

function AngelController.isFlying(): boolean
	return body ~= nil
end

local function land()
	for _, item in { push, upright, anchor } :: { Instance? } do
		if item then
			item:Destroy()
		end
	end
	if body then
		local humanoid = body:FindFirstChildOfClass("Humanoid")
		if humanoid and body.Parent then
			humanoid.PlatformStand = false
		end
	end
	body, push, upright, anchor = nil, nil, nil, nil
	AngelController.speed = 0
	AngelController.up, AngelController.down, AngelController.slow = false, false, false
end

local function takeOff(character: Model, root: BasePart, humanoid: Humanoid)
	land()
	body = character
	humanoid.PlatformStand = true
	local point = Instance.new("Attachment")
	point.Name = "FlightPoint"
	point.Parent = root
	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "Flight"
	velocity.Attachment0 = point
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.ForceLimitsEnabled = false
	velocity.VectorVelocity = Vector3.zero
	velocity.Parent = root
	local turn = Instance.new("AlignOrientation")
	turn.Name = "FlightUpright"
	turn.Mode = Enum.OrientationAlignmentMode.OneAttachment
	turn.Attachment0 = point
	turn.RigidityEnabled = false
	turn.Responsiveness = 30
	turn.MaxTorque = math.huge
	turn.CFrame = root.CFrame.Rotation
	turn.Parent = root
	anchor, push, upright = point, velocity, turn
end

local function fly(dt: number)
	local s = ClientState.snapshot
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local should = s.role == "Angel" and s.status == "Active" and s.phase == "HuntPhase"
	if not should or not character or not root or not root:IsA("BasePart") or not humanoid then
		if body then
			land()
		end
		return
	end
	if body ~= character then
		takeOff(character, root, humanoid)
	end
	local velocity, turn = push, upright
	if not velocity or not turn then
		return
	end
	-- MoveDirection already covers keys, thumbsticks and touch.
	local wish = humanoid.MoveDirection * Vector3.new(1, 0, 1)
	local lift = (if AngelController.up then 1 else 0) - (if AngelController.down then 1 else 0)
	local direction = wish + Vector3.new(0, lift, 0)
	local amount = math.min(direction.Magnitude, 1)
	local pushing = amount > 0.05
	AngelController.speed =
		FlightRules.speed(Config, AngelController.speed, pushing, AngelController.slow, dt)
	local v = if pushing then direction.Unit * AngelController.speed * amount else Vector3.zero
	local box, at = FlightRules.bounds(MapLayout.build(s.mapId)), root.Position
	local ahead = math.max(dt * 1.5, 1 / 30)
	v = Vector3.new(
		FlightRules.limit(at.X, v.X, box.x0, box.x1, ahead),
		FlightRules.limit(at.Y, v.Y, box.y0, box.y1, ahead),
		FlightRules.limit(at.Z, v.Z, box.z0, box.z1, ahead)
	)
	velocity.VectorVelocity = v
	if not pushing then
		root.AssemblyLinearVelocity = Vector3.zero
	end
	if not FlightRules.inside(box, at.X, at.Y, at.Z, 0.5) then
		root.CFrame = CFrame.new(
			math.clamp(at.X, box.x0, box.x1),
			math.clamp(at.Y, box.y0, box.y1),
			math.clamp(at.Z, box.z0, box.z1)
		) * root.CFrame.Rotation
	end
	if wish.Magnitude > 0.1 then
		turn.CFrame = CFrame.lookAt(Vector3.zero, wish)
	end
end

function AngelController.init()
	RunService.PreSimulation:Connect(fly)
end

return AngelController
