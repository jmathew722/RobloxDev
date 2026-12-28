--!strict
-- First person for the Seeker, capped third person for everyone else. Also blocks menu resets mid-round.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.Parent.ClientState)

local CameraController = {}

local function setReset(enabled: boolean)
	for _ = 1, 10 do
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", enabled) then
			return
		end
		task.wait(0.5)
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
