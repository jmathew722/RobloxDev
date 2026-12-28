--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local ScanController = require(script.Parent.ScanController)
local SoundController = require(script.Parent.SoundController)
local VisionController = require(script.Parent.VisionController)

local WeaponController = {}
WeaponController.nextShotAt = 0
WeaponController.onResult = nil :: ((string) -> ())?

function WeaponController.request()
	local camera = workspace.CurrentCamera
	if not camera or not ClientState.isHunting() or ClientState.now() < WeaponController.nextShotAt then
		return
	end
	local aim = camera.CFrame.LookVector
	-- Shown straight away; the server's answer corrects it.
	WeaponController.nextShotAt = ClientState.now() + Config.FireCooldownSeconds
	remote(NetNames.RequestFire):FireServer(ClientState.snapshot.roundId, aim)
	SoundController.play("Shot")

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Players.LocalPlayer.Character :: any }
	local origin = camera.CFrame.Position
	local hit = workspace:Raycast(origin, aim * Config.MaxShotDistance, params)
	local finish = if hit then hit.Position else origin + aim * Config.VisionDistance
	VisionController.beam((camera.CFrame * CFrame.new(0.6, -0.6, -1.5)).Position, finish)
end

-- Hiders see the pulse of light.
local function worldBeam(from: Vector3, to: Vector3)
	local length = (to - from).Magnitude
	if length < 0.5 then
		return
	end
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = Color3.fromRGB(150, 200, 255)
	part.Size = Vector3.new(0.18, 0.18, length)
	part.CFrame = CFrame.lookAt((from + to) / 2, to)
	part.Parent = workspace
	task.delay(0.12, function()
		part:Destroy()
	end)
end

function WeaponController.init()
	remote(NetNames.ShotFeedback).OnClientEvent:Connect(function(feedback: Types.ShotFeedback)
		if feedback.roundId ~= ClientState.snapshot.roundId then
			return
		end
		WeaponController.nextShotAt = feedback.nextShotAt
		if feedback.clearMarker then
			ScanController.remove(feedback.clearMarker)
		end
		if WeaponController.onResult then
			WeaponController.onResult(feedback.result)
		end
	end)
	remote(NetNames.ShotEffect).OnClientEvent:Connect(function(effect)
		if not ClientState.isSeeker() then
			worldBeam(effect.from, effect.to)
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			WeaponController.nextShotAt = 0
		end
	end)
end

return WeaponController
