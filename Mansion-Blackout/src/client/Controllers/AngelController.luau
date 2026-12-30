--!strict
-- Flying as an Angel: hold a direction to speed up, let go to stop dead, tap the slow control to glide and
-- tap it again for full speed. Inner walls do not matter; the outside of the house does. The server checks
-- the same rooms.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local FlightRules = require(ReplicatedStorage.Shared.FlightRules)
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local ClientState = require(script.Parent.Parent.ClientState)
local RoleController = require(script.Parent.RoleController)

local AngelController = {}
AngelController.up = false
AngelController.down = false
AngelController.mode = FlightRules.NORMAL
AngelController.speed = 0 -- studs per second just asked for; the Studio tests read it

local body: Model? = nil
local push: LinearVelocity? = nil
local upright: AlignOrientation? = nil
local anchor: Attachment? = nil
local safe: CFrame? = nil -- where this body last was inside the house
local toldAt = 0

function AngelController.isFlying(): boolean
	return body ~= nil
end

function AngelController.isSlow(): boolean
	return body ~= nil and AngelController.mode == FlightRules.SLOW
end

local function tell()
	toldAt = os.clock()
	RoleController.fly(AngelController.mode)
end

-- One tap, one change, at once. The server is told what was chosen, not that something changed: a message
-- that arrives late or never can then not turn it round.
function AngelController.toggleSlow()
	if body then
		AngelController.mode = FlightRules.toggle(AngelController.mode)
		tell()
	end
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
	body, push, upright, anchor, safe = nil, nil, nil, nil, nil
	AngelController.speed = 0
	AngelController.up, AngelController.down = false, false
	AngelController.mode = FlightRules.NORMAL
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
		FlightRules.speed(Config, AngelController.speed, pushing, AngelController.isSlow(), dt)
	local v = if pushing then direction.Unit * AngelController.speed * amount else Vector3.zero
	local layout, at, margin = MapLayout.build(s.mapId), root.Position, FlightRules.BODY
	if not FlightRules.inside(layout, at.X, at.Y, at.Z, margin) then
		-- Caught beside a wall or on the floor, or thrown out by a long frame.
		local x, y, z = FlightRules.nearest(layout, at.X, at.Y, at.Z, margin)
		if x and y and z then
			local back = Vector3.new(x, y, z)
			if safe and (back - at).Magnitude > 8 then
				back = safe.Position
			end
			root.CFrame = CFrame.new(back) * root.CFrame.Rotation
			at = back
		end
	end
	safe = CFrame.new(at)
	-- A little more than this step will take, so that even a late next one still finds it inside.
	local ahead = math.max(dt * 1.5, 1 / 30)
	local x, y, z =
		FlightRules.travel(layout, at.X, at.Y, at.Z, v.X * ahead, v.Y * ahead, v.Z * ahead, margin)
	velocity.VectorVelocity = (Vector3.new(x, y, z) - at) / ahead
	if not pushing then
		root.AssemblyLinearVelocity = Vector3.zero
	end
	-- Told once and not heard: say it again.
	local state = RoleController.current()
	if state and state.flight ~= AngelController.mode and os.clock() - toldAt > 0.6 then
		tell()
	end
	if wish.Magnitude > 0.1 then
		turn.CFrame = CFrame.lookAt(Vector3.zero, wish)
	end
end

function AngelController.init()
	RunService.PreSimulation:Connect(fly)
end

return AngelController
