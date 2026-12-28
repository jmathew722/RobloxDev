--!strict
-- The only code that moves the camera: first person for the Hunter, capped third person for everyone
-- else, and the spectator views. Also blocks menu resets mid-round.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.Parent.ClientState)

local CameraController = {}

local FOLLOW = "Mansion_HunterFollow"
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

local function humanoidOf(player: Player?): Humanoid?
	return player and player.Character and player.Character:FindFirstChildOfClass("Humanoid") or nil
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
		local target = Players:GetPlayerByUserId(ClientState.snapshot.hunterId)
		local character = target and target.Character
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
	if state and state.role == "Hider" then
		local humanoid = humanoidOf(Players:GetPlayerByUserId(state.targetId :: number))
		if humanoid then
			camera.CameraSubject = humanoid
		end
		watched = true
	elseif state then
		watched = true
	elseif watched then
		watched = false
		local humanoid = humanoidOf(Players.LocalPlayer)
		if humanoid then
			camera.CameraSubject = humanoid
		end
	end
end

function CameraController.init()
	local player = Players.LocalPlayer
	local resetAllowed = true
	ClientState.onChange(function(new)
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
		local allowed = not (
			new.status == "Active" and (new.phase == "HidePhase" or new.phase == "HuntPhase")
		)
		if allowed ~= resetAllowed then
			resetAllowed = allowed
			task.spawn(setReset, allowed)
		end
	end)
end

return CameraController
