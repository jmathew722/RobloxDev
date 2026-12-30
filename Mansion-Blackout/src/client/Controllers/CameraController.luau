--!strict
-- The only code that moves the camera: first person for the Hunter, capped third person for everyone
-- else, the spectator views, and an Angel's camera kept inside the house. Also blocks menu resets mid-round.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local FlightRules = require(ReplicatedStorage.Shared.FlightRules)
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)

local CameraController = {}

local FOLLOW = "Mansion_HunterFollow"
local INDOORS = "Mansion_AngelIndoors"
local CLEAR = 0.75 -- as clear as Roblox makes the solid part
local EASE = 9 -- how quickly the camera moves back out once there is room again
local following = false
local watched = false

local function setReset(enabled: boolean)
	for _ = 1, 10 do
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", enabled) then
			return
		end
		task.wait(0.5)
	end
end

local function humanoidOf(character: Model?): Humanoid?
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function follow(on: boolean)
	if on == following then
		return
	end
	following = on
	if not on then
		RunService:UnbindFromRenderStep(FOLLOW)
		local camera = workspace.CurrentCamera
		if camera then
			camera.CameraType = Enum.CameraType.Custom
		end
		return
	end
	-- Runs before the Hunter's view copies the camera.
	RunService:BindToRenderStep(FOLLOW, Enum.RenderPriority.Camera.Value, function()
		local camera = workspace.CurrentCamera
		local character = Actors.character(ClientState.snapshot.hunterKey)
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local head = character and character:FindFirstChild("Head")
		if camera and root and root:IsA("BasePart") and head and head:IsA("BasePart") then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = CFrame.lookAt(head.Position, head.Position + root.CFrame.LookVector)
		end
	end)
end

local function spectate()
	local state = ClientState.spectating
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	follow(state ~= nil and state.role == "Seeker")
	if state and state.role ~= "Seeker" then
		local humanoid = humanoidOf(Actors.character(state.targetKey))
		if humanoid then
			camera.CameraSubject = humanoid
		end
		watched = true
	elseif state then
		watched = true
	elseif watched then
		watched = false
		local humanoid = humanoidOf(Players.LocalPlayer.Character)
		if humanoid then
			camera.CameraSubject = humanoid
		end
	end
end

-- Whoever is on this screen, are they an Angel in a round?
local function seesAngel(): boolean
	local s, state = ClientState.snapshot, ClientState.spectating
	if s.phase ~= "HuntPhase" then
		return false
	end
	local body = if state then Actors.character(state.targetKey) else Players.LocalPlayer.Character
	return body ~= nil and body:GetAttribute("Angel") == true
end

-- Roblox fades the solid part of whatever stands between a camera and its subject, but not the leaves, cushions
-- or panelling on it, which nothing can hit. These follow the piece they belong to.
local cleared: { [string]: { BasePart } } = {}
local function clearView(camera: Camera?, focus: Vector3?)
	local now: { [string]: boolean } = {}
	if camera and focus then
		for _, piece in camera:GetPartsObscuringTarget({ focus }, {}) do
			local group = piece:GetAttribute("BreakableGroupId")
			if type(group) ~= "string" or not piece.Parent then
				continue
			end
			now[group] = true
			if not cleared[group] then
				local trim = {}
				for _, item in piece.Parent:GetChildren() do
					if
						item:IsA("BasePart")
						and not item.CanQuery
						and item:GetAttribute("BreakableGroupId") == group
					then
						item.LocalTransparencyModifier = CLEAR
						table.insert(trim, item)
					end
				end
				cleared[group] = trim
			end
		end
	end
	for group, trim in cleared do
		if not now[group] then
			for _, item in trim do
				item.LocalTransparencyModifier = 0
			end
			cleared[group] = nil
		end
	end
end

-- An Angel flies through inner walls, so nothing solid stops its camera. This does: straight in towards the
-- Angel until all of the camera's surroundings are inside the house, after Roblox has placed it and before
-- anything is drawn. In at once, out gently, and the direction of view is never touched.
local out = math.huge
local function keepIndoors(dt: number)
	local camera = workspace.CurrentCamera
	if not camera or not seesAngel() then
		out = math.huge
		if next(cleared) then
			clearView(nil, nil)
		end
		return
	end
	local layout, margin = MapLayout.build(ClientState.snapshot.mapId), FlightRules.CAMERA
	local focus = camera.Focus.Position
	local fx, fy, fz = FlightRules.nearest(layout, focus.X, focus.Y, focus.Z, margin)
	if not fx or not fy or not fz then
		return
	end
	local from = Vector3.new(fx, fy, fz)
	local offset = camera.CFrame.Position - focus
	local length = offset.Magnitude
	local room = length * FlightRules.view(layout, fx, fy, fz, offset.X, offset.Y, offset.Z, margin)
	out = math.min(room, if out == math.huge then room else out + (length - out) * (1 - math.exp(-dt * EASE)))
	local at = if length > 0.01 then from + offset / length * math.max(out, 0) else from
	camera.CFrame = CFrame.new(at) * camera.CFrame.Rotation
	clearView(camera, focus)
	-- Never the outside of the house.
	for _, piece in CollectionService:GetTagged("Shell") do
		if piece:IsA("BasePart") and piece.LocalTransparencyModifier > 0 then
			piece.LocalTransparencyModifier = 0
		end
	end
end

function CameraController.init()
	local player = Players.LocalPlayer
	RunService:BindToRenderStep(INDOORS, Enum.RenderPriority.Camera.Value + 1, keepIndoors)
	local resetAllowed = true
	ClientState.onChange(function()
		local seeker = ClientState.isSeeker()
		local mode = if seeker then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
		if player.CameraMode ~= mode then
			player.CameraMode = mode
			if not seeker then
				-- Step back out of first person, then restore the normal zoom range.
				player.CameraMinZoomDistance = 8
				task.delay(0.2, function()
					player.CameraMinZoomDistance = 0.5
				end)
			end
		end
		player.CameraMaxZoomDistance = Config.HiderMaxZoom
		spectate()
		local allowed = not ClientState.isPlaying()
		if allowed ~= resetAllowed then
			resetAllowed = allowed
			task.spawn(setReset, allowed)
		end
	end)
end

return CameraController
