-- Client half of the five-client test. Uses the real controllers; "raw" calls skip them on purpose.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local StudioTestService = game:GetService("StudioTestService")
local errors = {}
LogService.MessageOut:Connect(function(text, kind)
	if (kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning) and #errors < 5 and not string.find(text, "ChatScript") then -- Roblox's own chat start-up race
		table.insert(errors, text)
	end
end)
local ask = ReplicatedStorage:WaitForChild("HarnessAsk", 30)
if not ask then return end
local player = Players.LocalPlayer
local Client = player.PlayerScripts:WaitForChild("Client")
local ClientState = require(Client:WaitForChild("ClientState"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local seen = { scans = 0, warnings = 0, shots = 0, lastShot = "", floors = 0, firstMarker = "" }
remotes.ScanResult.OnClientEvent:Connect(function(result)
	seen.scans += 1
	local floors, count = {}, 0
	for _, marker in result.markers do
		if marker.floorId and not floors[marker.floorId] then floors[marker.floorId] = true count += 1 end
	end
	seen.floors, seen.firstMarker = count, tostring(result.markers[1].position)
end)
remotes.ScanWarning.OnClientEvent:Connect(function() seen.warnings += 1 end)
remotes.ShotFeedback.OnClientEvent:Connect(function(feedback) seen.shots += 1 seen.lastShot = feedback.result end)

ask.OnClientInvoke = function(command, value)
	if command == "state" then
		local snapshot, figures, overlays = ClientState.snapshot, 0, 0
		for _, gui in player.PlayerGui:GetChildren() do
			if gui.Name == "SeekerVision" then
				overlays += 1
				for _, item in gui:FindFirstChildWhichIsA("WorldModel", true):GetChildren() do
					if item.Name == "Figure" then figures += 1 end
				end
			end
		end
		return {
			role = snapshot.role, status = snapshot.status, phase = snapshot.phase,
			outcome = snapshot.summary and snapshot.summary.outcome,
			vision = require(Client.Controllers.VisionController).isActive() and player.PlayerGui.SeekerVision.Enabled,
			firstPerson = player.CameraMode == Enum.CameraMode.LockFirstPerson,
			markers = require(Client.Controllers.ScanController).markerCount(),
			figures = figures, overlays = overlays, errors = errors,
			scans = seen.scans, warnings = seen.warnings, shots = seen.shots, lastShot = seen.lastShot, floors = seen.floors, firstMarker = seen.firstMarker,
			played = require(Client.Controllers.SoundController).played,
		}
	elseif command == "scan" then
		require(Client.Controllers.ScanController).request()
	elseif command == "rawScan" then
		remotes.RequestScan:FireServer(ClientState.snapshot.roundId)
	elseif command == "rawFire" then
		remotes.RequestFire:FireServer(ClientState.snapshot.roundId, value)
	elseif command == "fireAt" then
		local head = player.Character and player.Character:FindFirstChild("Head")
		if head then remotes.RequestFire:FireServer(ClientState.snapshot.roundId, (value - head.Position).Unit) end
	elseif command == "figures" then
		-- Draws stand-in avatars with the real figure code, for solo screenshots.
		local world = player.PlayerGui.SeekerVision:FindFirstChildWhichIsA("WorldModel", true)
		local people = {}
		for _, rig in workspace.StandIns:GetChildren() do table.insert(people, { Character = rig }) end
		local proxies = require(Client.Controllers.CharacterProxies).new(world, 65, function() return people end)
		game:GetService("RunService").RenderStepped:Connect(function()
			proxies:refresh(workspace.CurrentCamera.CFrame.Position)
			proxies:move()
		end)
	elseif command == "look" then
		workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, value)
	elseif command == "leave" then
		task.delay(0.2, function() StudioTestService:LeaveTest() end)
	end
	return true
end
