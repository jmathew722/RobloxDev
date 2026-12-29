-- Client half of the live-client tests. Uses the real controllers; "raw" calls skip them on purpose.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local StudioTestService = game:GetService("StudioTestService")
local errors = {}
LogService.MessageOut:Connect(function(text, kind)
	if
		(kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning)
		and #errors < 5
		and not string.find(text, "ChatScript")
	then -- Roblox's own chat start-up race
		table.insert(errors, text)
	end
end)
local ask = ReplicatedStorage:WaitForChild("HarnessAsk", 30)
if not ask then
	return
end
local player = Players.LocalPlayer
local Client = player.PlayerScripts:WaitForChild("Client")
local ClientState = require(Client:WaitForChild("ClientState"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local seen = { scans = 0, warnings = 0, shots = 0, lastResult = "" }
remotes.ScanStart.OnClientEvent:Connect(function()
	seen.scans += 1
end)
local token = ""
remotes.AdminState.OnClientEvent:Connect(function(data)
	token = data.token or token
end)
remotes.ScanWarning.OnClientEvent:Connect(function()
	seen.warnings += 1
end)
remotes.AttackFeedback.OnClientEvent:Connect(function(feedback)
	seen.shots += 1
	seen.lastResult = feedback.result
end)

-- Shows any HUD state without a real round, for checking layouts on emulated devices. Run with
-- { name = "mansion", mode = "hud" }, then in the command bar:
-- workspace:SetAttribute("Hud", "hunter")  -- or reveal, hider, results, watch, lobby
local hudRevision = 1e9
workspace:GetAttributeChangedSignal("Hud"):Connect(function()
	local name = workspace:GetAttribute("Hud")
	hudRevision += 1
	local hunter = name == "hunter" or name == "reveal"
	local playing = hunter or name == "hider"
	ClientState.setSpectating(nil)
	ClientState.apply({
		revision = hudRevision,
		phase = if name == "lobby"
			then "WaitingForPlayers"
			elseif name == "reveal" then "HidePhase"
			elseif name == "results" then "RoundEnd"
			else "HuntPhase",
		roundId = if name == "reveal" then "hud-reveal" else "hud",
		deadline = workspace:GetServerTimeNow() + 600,
		readyCount = 3,
		minPlayers = 3,
		maxPlayers = 5,
		humans = 1,
		bots = 2,
		mode = "Practice",
		rolePreference = "Auto",
		broken = {},
		visionRange = 65,
		rosterSize = 5,
		mapId = "Compact",
		hunterKey = if hunter then `H:{player.UserId}` else "",
		hidersActive = 4,
		hidersTotal = 4,
		role = if hunter then "Seeker" elseif playing or name == "results" then "Hider" else "None",
		status = if playing then "Active" else "Lobby",
		loadout = {
			weapon = workspace:GetAttribute("HudWeapon") or "Scythe",
			circle = "Freeze",
			ability = "Wallbreaker",
			skin = "Default",
		},
		summary = if name == "results"
			then {
				outcome = "HidersSurvive",
				reason = "Time ran out with Hiders still standing.",
				tags = 2,
				forfeits = 0,
				survivors = 2,
				elapsed = 180,
				winners = { [`H:{player.UserId}`] = 3 },
				mode = "Qualifying",
				wheel = workspace:GetAttribute("HudWheel") == true,
				multiplier = 3,
				completed = 3,
			}
			else nil,
	})
	if name == "watch" then
		ClientState.setSpectating({
			roundId = "hud",
			targetKey = `H:{player.UserId}`,
			role = "Hider",
			name = player.DisplayName,
		})
	end
	local flame = workspace:GetAttribute("HudFlame")
	local now = workspace:GetServerTimeNow()
	require(Client.Controllers.WeaponController).flame = flame
			and {
				roundId = "hud",
				state = flame,
				chargeEndsAt = now + 3,
				fireEndsAt = now + 3,
				readyAt = now + 5,
			}
		or nil
	local HUDController = require(Client.Controllers.HUDController)
	HUDController.openMenu(nil)
	HUDController.openMenu(workspace:GetAttribute("HudMenu"))
end)

local Controllers = Client:WaitForChild("Controllers")
local function figures(name)
	local gui = player.PlayerGui:FindFirstChild(name)
	local world = gui and gui:FindFirstChildWhichIsA("WorldModel", true)
	local count = 0
	for _, item in if world then world:GetChildren() else {} do
		if item.Name == "Figure" then
			count += 1
		end
	end
	return count
end

ask.OnClientInvoke = function(command, value)
	if command == "state" then
		local snapshot, profile, watching = ClientState.snapshot, ClientState.profile, ClientState.spectating
		local overlays = 0
		for _, gui in player.PlayerGui:GetChildren() do
			if gui.Name == "SeekerVision" then
				overlays += 1
			end
		end
		local vision = require(Controllers.VisionController)
		local camera = workspace.CurrentCamera
		local hud = require(Controllers.HUDController).ui
		local function status(skin)
			return profile.passes[skin] and profile.passes[skin].status
		end
		return {
			role = snapshot.role,
			status = snapshot.status,
			phase = snapshot.phase,
			mapId = snapshot.mapId,
			weapon = snapshot.loadout.weapon,
			mode = snapshot.mode,
			bots = snapshot.bots,
			ready = snapshot.readyCount,
			broken = vision.brokenCount(),
			wheel = snapshot.summary and snapshot.summary.wheel,
			multiplier = snapshot.summary and snapshot.summary.multiplier,
			outcome = snapshot.summary and snapshot.summary.outcome,
			vision = vision.isActive() and player.PlayerGui.SeekerVision.Enabled,
			firstPerson = player.CameraMode == Enum.CameraMode.LockFirstPerson,
			cameraType = camera.CameraType.Name,
			subject = if camera.CameraSubject and camera.CameraSubject.Parent
				then camera.CameraSubject.Parent.Name
				else "",
			baseline = figures("SeekerVision"),
			revealed = figures("ScanReveal"),
			overlays = overlays,
			ringView = vision.world():FindFirstChild("HunterCircle") ~= nil,
			ringWorld = workspace:FindFirstChild("HunterCircle") ~= nil,
			tier = require(Controllers.EffectsController).tier(),
			music = require(Controllers.SoundController).state,
			watching = watching and watching.targetKey,
			watchingRole = watching and watching.role,
			wins = profile.lifetimeWins,
			trophies = profile.trophies,
			stats = profile.stats,
			items = profile.owned.items,
			preview = profile.owned.preview,
			passes = { Ice = status("Ice"), Electric = status("Electric") },
			range = snapshot.visionRange,
			pose = require(Controllers.PoseController).playing,
			energy = hud.energyText.Text,
			card = hud.cardTitle.Text,
			admin = hud.admin.panel.Visible,
			adminText = hud.admin.message.Text,
			loadout = profile.loadout,
			preferred = profile.loadout.weapon,
			scans = seen.scans,
			warnings = seen.warnings,
			shots = seen.shots,
			lastResult = seen.lastResult,
			played = require(Controllers.SoundController).played,
			errors = errors,
		}
	elseif command == "audio" then
		local folder = game:GetService("SoundService"):FindFirstChild("GameAudio")
		local total, missing = 0, {}
		for _, item in if folder then folder:GetDescendants() else {} do
			if item:IsA("AudioPlayer") then
				total += 1
				if not item.IsReady or item.TimeLength <= 0 then
					table.insert(missing, item.Name)
				end
			end
		end
		return { total = total, missing = missing }
	elseif command == "scan" then
		require(Controllers.ScanController).request()
	elseif command == "rawScan" then
		remotes.RequestScan:FireServer(ClientState.snapshot.roundId)
	elseif command == "raw" then
		remotes.RequestAttack:FireServer(ClientState.snapshot.roundId, value[1], value[2])
	elseif command == "fireAt" then
		local head = player.Character and player.Character:FindFirstChild("Head")
		if head then
			remotes.RequestAttack:FireServer(
				ClientState.snapshot.roundId,
				"Fire",
				(value - head.Position).Unit
			)
		end
	elseif command == "hold" then
		-- Presses and releases the real attack action.
		local action = ReplicatedStorage.HunterContext.Attack
		action:Fire(true)
		task.wait(value)
		action:Fire(false)
	elseif command == "loadout" then
		remotes.RequestLoadout:FireServer(value[1], value[2])
	elseif command == "buy" then
		remotes.RequestBuy:FireServer(value)
	elseif command == "upgrade" then
		remotes.RequestUpgrade:FireServer(value[1], value[2])
	elseif command == "rawFlame" then
		remotes.RequestTrigger:FireServer(ClientState.snapshot.roundId, 1, true, value)
	elseif command == "look" then
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + value)
	elseif command == "code" then
		remotes.RequestAdmin:FireServer("Submit", token, value)
	elseif command == "press" then
		local prompt = workspace.Lobby:FindFirstChild(value, true)
		prompt:InputHoldBegin()
		task.wait(0.1)
		prompt:InputHoldEnd()
	elseif command == "bots" or command == "rawBots" then
		remotes.RequestBots:FireServer(value)
	elseif command == "role" then
		remotes.RequestRole:FireServer(value)
	elseif command == "ability" then
		require(Controllers.AbilityController).request()
	elseif command == "rawAbility" then
		remotes.RequestAbility:FireServer(ClientState.snapshot.roundId, value)
	elseif command == "walk" then
		player.Character.Humanoid:MoveTo(value)
	elseif command == "chat" then
		-- Never answers in an unpublished local file, where Roblox's chat service refuses to run.
		task.spawn(function()
			local channels = game:GetService("TextChatService"):WaitForChild("TextChannels", 5)
			local general = channels and channels:WaitForChild("RBXGeneral", 5)
			if general then
				general:SendAsync(value)
			end
		end)
	elseif command == "spectate" then
		remotes.RequestSpectate:FireServer(ClientState.snapshot.roundId, value)
	elseif command == "leave" then
		task.delay(0.2, function()
			StudioTestService:LeaveTest()
		end)
	end
	return true
end
