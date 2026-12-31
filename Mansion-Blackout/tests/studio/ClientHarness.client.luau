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
		and not string.find(text, "[Roblox][CoreGui.", 1, true) -- Studio's own player list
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
local maskOn, maskGaps = false, 0 -- how often a mask has begun
game:GetService("RunService").RenderStepped:Connect(function()
	local gui = player.PlayerGui:FindFirstChild("Mask")
	local on = gui ~= nil and gui.Enabled
	if on and not maskOn then
		maskGaps += 1
	end
	maskOn = on
end)
local fieldAt: { [string]: number } = {} -- when this client was first told of each device
remotes.FieldState.OnClientEvent:Connect(function(state)
	if state.state == "Placed" then
		fieldAt[state.kind] = fieldAt[state.kind] or workspace:GetServerTimeNow()
	end
end)
local token = ""
remotes.AdminState.OnClientEvent:Connect(function(data)
	token = data.token or token
end)
remotes.ScanWarning.OnClientEvent:Connect(function()
	seen.warnings += 1
end)
remotes.AttackFeedback.OnClientEvent:Connect(function(feedback)
	if feedback.result == "Started" or feedback.attack ~= "Fire" then
		seen.shots += 1
	end
	if feedback.result ~= "Started" then
		seen.lastResult = feedback.result
	end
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
		proBots = 1,
		mode = "Practice",
		rolePreference = "Auto",
		broken = {},
		visionRange = 65,
		clearView = workspace:GetAttribute("HudWeapon") == "FlashStep",
		zoneStep = workspace:GetAttribute("HudZone") or 0,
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
			gem = "NoGem",
			taunt = workspace:GetAttribute("HudTaunt") or "NoTaunt",
		},
		seatHolder = "",
		dueling = false,
		summary = if name == "results"
			then {
				outcome = "HidersSurvive",
				reason = "Time ran out with Hiders still standing.",
				knockout = false,
				conversions = 0,
				tags = 2,
				sacrifices = 1,
				collateral = 0,
				blast = false,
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
				press = 1,
				chargeEndsAt = now + (if flame == "Charging" then 0.8 else 0),
				fireEndsAt = now + (if flame == "Spent" then 0 else 4.5),
			}
		or nil
	local taunt = workspace:GetAttribute("HudTaunt")
	if name == "hider" and taunt then
		require(Client.Controllers.RoleController).state = {
			roundId = "hud",
			revision = 1,
			role = workspace:GetAttribute("HudRole") or "Hider",
			status = "Active",
			taunt = taunt,
			width = 1,
			screamUntil = now + 4,
			exposedUntil = now + 2,
			screamReadyAt = now + 19,
			punchReadyAt = 0,
			punches = 1,
			injector = {
				state = workspace:GetAttribute("HudAim") and "Aiming" or "Stowed",
				session = 1,
				hits = 1,
				readyAt = 0,
			},
			seatTaken = false,
			armedUntil = workspace:GetAttribute("HudArmed") and now + 11 or 0,
			armed = workspace:GetAttribute("HudArmed") == true,
			shieldUntil = 0,
			protectReadyAt = 0,
			alertUntil = 0,
			alertReadyAt = now + 3,
			plantedUntil = if workspace:GetAttribute("HudPlanted") then now + 5 else 0,
			bombSpent = workspace:GetAttribute("HudPlanted") == true,
			flashSpent = false,
			burstReadyAt = workspace:GetAttribute("HudBurst") and now + 5 or 0,
		}
	end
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

local function buttons(hud)
	local list = {}
	for name, action in hud.actions do
		if action.button.Visible then
			table.insert(list, name)
		end
	end
	table.sort(list)
	return table.concat(list, " ")
end
local function anyMenu(hud)
	for _, panel in hud.menus do
		if panel.Visible then
			return true
		end
	end
	return false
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
			energy = if hud.flameBar.frame.Visible then hud.flameBar.label.Text else "",
			fires = require(Controllers.BurnController).count(),
			puffs = require(Controllers.FlameStream).count(),
			hands = (function()
				local list = {}
				for _, item in vision.hands():GetChildren() do
					table.insert(
						list,
						`{item.Name} {item:GetAttribute("Weapon")} {item:GetAttribute("Skin")}`
					)
				end
				return table.concat(list, ",")
			end)(),
			proBots = snapshot.proBots,
			buttons = buttons(hud),
			menus = hud.bar.Visible or hud.status.Visible or anyMenu(hud),
			feedback = hud.feedback.Text,
			notice = hud.notice.Visible and hud.notice.Text or "",
			alert = hud.alert.Text,
			duelTitle = hud.duel.Visible and hud.duelTitle.Text or "",
			fields = { require(Controllers.FieldController).count() },
			fieldParent = (function()
				local ring = vision.world():FindFirstChildWhichIsA("Part")
				return if ring and require(Controllers.FieldController).count() > 0
					then ring.Parent.ClassName
					else "Folder"
			end)(),
			gauge = (function()
				local gauge = require(Controllers.ZoneController).gauge()
				return gauge and { left = gauge.left, of = gauge.of, share = gauge.share, safe = gauge.safe }
			end)(),
			gaugeShown = hud.gauge.frame.Visible,
			zoneParts = if workspace:FindFirstChild("DeadZone") then #workspace.DeadZone:GetChildren() else 0,
			sightParts = (function()
				local count = 0
				for _, item in vision.world():GetChildren() do
					count += if item:IsA("Part") and item.Color == Color3.new(1, 1, 1) then 1 else 0
				end
				return count
			end)(),
			lit = (function()
				-- How many surfaces of the house are not black in the Beast's sight.
				local count = 0
				for _, item in vision.world():GetDescendants() do
					if item:IsA("Part") and item.Transparency < 1 then
						local c = item.Color
						count += if c.B > c.R and c.B < 0.45 then 1 else 0
					end
				end
				return count
			end)(),
			trigger = require(Controllers.HoldFireController).uses(snapshot.loadout.weapon),
			mask = require(Controllers.MaskController).color(),
			maskGaps = maskGaps,
			sheet = (function()
				local sheet = player.PlayerGui.Mask.Sheet
				return `{sheet.BackgroundColor3:ToHex()} {sheet.BackgroundTransparency}`
			end)(),
			cueAt = fieldAt,
			fieldParts = if workspace:FindFirstChild("Fields") then #workspace.Fields:GetChildren() else 0,
			markers = require(Controllers.RoleEffects).markers(),
			candidate = require(Controllers.RoleEffects).candidate,
			flying = require(Controllers.AngelController).isFlying(),
			flySpeed = require(Controllers.AngelController).speed,
			slowText = (function()
				local button = hud.actions.Slow.button
				for _, item in { button, table.unpack(button:GetDescendants()) } do
					local text = (item:IsA("TextLabel") or item:IsA("TextButton")) and item.Text or ""
					if string.find(text, "SLOW") then
						return text
					end
				end
				return ""
			end)(),
			roleState = require(Controllers.RoleController).state,
			duel = ClientState.duel,
			challenges = profile.challenges,
			body = hud.cardBody.Text,
			seatHolder = snapshot.seatHolder,
			arrows = { require(Controllers.EntryController).shown() },
			guide = require(Controllers.RoleEffects).guide,
			bullets = require(Controllers.BulletController).count(),
			eye = hud.eye.gui.Enabled,
			eyeName = hud.eye.button.Name,
			eyeDot = hud.eye.dot.Visible,
			bar = hud.bar.Visible,
			trade = require(Controllers.TradeController).session,
			invite = require(Controllers.TradeController).invite,
			receipt = hud.trade.receipt.Visible and `{hud.trade.result.Text}: {hud.trade.lines.Text}` or "",
			tradeMain = hud.trade.main.Text,
			run = require(Controllers.AdminRunController).state,
			copies = profile.copies,
			grants = profile.grants,
			gems = {
				require(Controllers.GemController).shown,
				require(Controllers.GemController).confirmed,
				require(Controllers.GemController).count(),
			},
			aim = { require(Controllers.RoleController).aim() },
			catches = {
				require(Controllers.CatchController).shown,
				require(Controllers.CatchController).last,
				require(Controllers.CatchController).count(),
			},
			graves = (function()
				-- Where the figures of the caught stand on this screen, and in which of its two worlds.
				local dark, light = 0, 0
				for _, item in vision.world():GetChildren() do
					dark += if string.find(item.Name, "Catch_") then 1 else 0
				end
				for _, item in workspace.CatchEffects:GetChildren() do
					light += if string.find(item.Name, "Catch_") then 1 else 0
				end
				return { dark, light }
			end)(),
			fire = hud.actions.Fire.button.Text,
			dashAt = require(Controllers.WeaponController).nextDashAt,
			wish = snapshot.rolePreference,
			look = workspace.CurrentCamera.CFrame.LookVector,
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
			quest = profile.quest,
			robux = status("GreatSamurai"),
			samurai = { require(Controllers.SamuraiController).count() },
			hazards = (function()
				local count, where = require(Controllers.HazardController).count()
				return { count = count, dark = where ~= nil and where == vision.world() }
			end)(),
			smashes = require(Controllers.HazardController).smashes,
			owned = profile.owned.items,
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
	elseif command == "count" then
		local tracks = 0
		for _, item in workspace:GetDescendants() do
			if item:IsA("Animator") then
				tracks += #item:GetPlayingAnimationTracks()
			end
		end
		return {
			instances = #workspace:GetDescendants(),
			names = (function()
				local names = {}
				for _, item in workspace:GetDescendants() do
					local top = item
					while top.Parent and top.Parent ~= workspace do
						top = top.Parent
					end
					local name = `{top.Name}/{item.ClassName}/{item.Name}`
					names[name] = (names[name] or 0) + 1
				end
				return names
			end)(),
			gui = #player.PlayerGui:GetDescendants(),
			tracks = tracks,
			heap = collectgarbage("count"),
		}
	elseif command == "trade" then
		remotes.RequestTrade:FireServer(value[1], value[2] or false, value[3] or false, value[4] or false)
	elseif command == "run" then
		remotes.RequestAdminRun:FireServer(value[1], value[2] or false, value[3] or false)
	elseif command == "eye" then
		require(Controllers.HUDController).toggleHidden()
	elseif command == "menu" then
		require(Controllers.HUDController).openMenu(value)
		return require(Controllers.HUDController).menu() or ""
	elseif command == "joints" then
		-- How far each joint of a body has moved from rest, sampled for a while.
		local model = if value[1] then workspace.Bots:WaitForChild(value[1], 10) else player.Character
		local most, names = {}, 0
		local stop = os.clock() + value[2]
		while os.clock() < stop do
			for _, item in model:GetDescendants() do
				if item:IsA("Motor6D") or item:IsA("AnimationConstraint") then
					local _, angle = item.Transform:ToAxisAngle()
					most[item.Name] = math.max(most[item.Name] or 0, angle)
				end
			end
			task.wait()
		end
		for _ in require(Controllers.LocomotionController).walkers do
			names += 1
		end
		local tracks = 0
		for _, item in model:GetDescendants() do
			tracks += if item:IsA("Animator") then #item:GetPlayingAnimationTracks() else 0
		end
		return { most = most, walkers = names, tracks = tracks }
	elseif command == "feel" then
		-- Times from a push of the stick to nine tenths of the speed, and from letting go to standing.
		local body, humanoid = player.Character.HumanoidRootPart, player.Character.Humanoid
		local RunService = game:GetService("RunService")
		local function flat(): number
			return (body.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		end
		local want = value
		local driver = RunService.PreAnimation:Connect(function() -- any later and the step has read the stick
			player:Move(want, false)
		end)
		local began, up = os.clock(), nil
		while os.clock() - began < 0.7 do
			RunService.PostSimulation:Wait()
			if not up and flat() >= humanoid.WalkSpeed * value.Magnitude * 0.9 then
				up = os.clock() - began
			end
		end
		local top = flat()
		want = -value
		local turned, back = os.clock(), nil
		while os.clock() - turned < 0.7 do
			RunService.PostSimulation:Wait()
			local v = body.AssemblyLinearVelocity
			if not back and v:Dot(value.Unit) <= -humanoid.WalkSpeed * value.Magnitude * 0.9 then
				back = os.clock() - turned
			end
		end
		want = Vector3.zero
		local let, down = os.clock(), nil
		while os.clock() - let < 0.6 do
			RunService.PostSimulation:Wait()
			if not down and flat() < 0.5 then
				down = os.clock() - let
			end
		end
		driver:Disconnect()
		return { up = up or 9, back = back or 9, down = down or 9, top = top, speed = humanoid.WalkSpeed }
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
		local began = os.clock()
		action:Fire(true)
		task.wait(value)
		action:Fire(false)
		return os.clock() - began
	elseif command == "key" then
		-- A real press and release of one role control.
		local spec = if type(value) == "table" then value else { value, 0.05 }
		local context = ReplicatedStorage.AngelContext:FindFirstChild(spec[1])
				and ReplicatedStorage.AngelContext
			or ReplicatedStorage.RoleContext
		context[spec[1]]:Fire(true)
		task.wait(spec[2])
		context[spec[1]]:Fire(false)
	elseif command == "fists" then
		local hands = require(Controllers.VisionController).hands()
		local seen = { hands = 0, models = 0, turns = 0, both = 0, nearest = 9, size = 0 }
		local ahead, stop = "", os.clock() + value
		local half = math.tan(math.rad(30))
		while os.clock() < stop do
			game:GetService("RunService").RenderStepped:Wait()
			local depth, names = {}, 0
			seen.models = 0
			for _, item in hands:GetChildren() do
				seen.models += if item.Name == "Viewmodel" then 1 else 0
			end
			for _, item in hands:GetDescendants() do
				if item:IsA("Model") and (item.Name == "Right" or item.Name == "Left") then
					names += 1
					local at = item:GetPivot().Position
					depth[item.Name] = -at.Z
					local high = half * -at.Z
					local width = 0.6 * item:GetScale()
					seen.size = math.max(seen.size, if -at.Z < 2.52 then width / high else 0)
					seen.nearest = math.min(seen.nearest, (math.abs(at.X) - width / 2) / high)
				end
			end
			seen.hands = names
			if depth.Right and depth.Left then
				seen.both = math.max(seen.both, math.min(depth.Right, depth.Left) - 2.5)
				local lead = if depth.Right > depth.Left + 0.5
					then "Right"
					elseif depth.Left > depth.Right + 0.5 then "Left"
					else ahead
				if lead ~= ahead then
					seen.turns += 1
					ahead = lead
				end
			end
		end
		return seen
	elseif command == "level" then
		local Quality = require(Controllers.Parent.Quality)
		Quality.force = nil
		Quality.choose(value)
		return Quality.level()
	elseif command == "graphicsButton" then
		-- Presses the real button in Options and says what it reads after each press.
		local button = player.PlayerGui:FindFirstChild("Graphics", true)
		local texts = {}
		for _ = 1, 4 do
			local HUD = require(Controllers.HUDController)
			local before = HUD.ui.settingButtons.Graphics.Text
			require(Controllers.Parent.Quality).next()
			table.insert(texts, before)
		end
		return { found = button ~= nil, high = button and button.AbsoluteSize.Y or 0, texts = texts }
	elseif command == "dress" then
		-- What this screen adds to the Beast's costume, watched for `value` seconds.
		local worn = require(Controllers.CosmeticsController).worn
		local seen = {
			worn = 0,
			hangs = 0,
			moved = 0,
			streaks = 0,
			lit = 0,
			motes = 0,
			aura = false,
			skin = "",
			bad = 0,
		}
		local stop = os.clock() + value
		local first: { [Instance]: CFrame } = {}
		while os.clock() < stop do
			game:GetService("RunService").RenderStepped:Wait()
			seen.worn, seen.hangs, seen.streaks = 0, 0, 0
			for outfit, item in worn do
				seen.worn += 1
				seen.skin = outfit:GetAttribute("Skin")
				seen.hangs += #item.hangs
				seen.streaks += #item.streaks
				for _, hang in item.hangs do
					local now = hang.weld.C0
					first[hang.weld] = first[hang.weld] or now
					seen.moved = math.max(seen.moved, (now.Position - first[hang.weld].Position).Magnitude)
					-- Its lower edge must never come forward through the back it hangs on.
					local rest, low = hang.rest, CFrame.new(0, -hang.half, 0)
					seen.bad += if (now * low).Z < (rest * low).Z - 0.02 then 1 else 0
				end
				for _, made in item.streaks do
					seen.lit += if made.trail.Enabled then 1 else 0
				end
				if item.aura then
					seen.aura, seen.motes = item.aura.Enabled, item.aura.Rate
				end
			end
		end
		return seen
	elseif command == "hands" then
		-- The Beast's own hands and weapon: one picture, of the right thing, touching nothing.
		local hands = require(Controllers.VisionController).hands()
		local seen = { models = 0, parts = 0, bad = 0, lights = 0, neon = 0, weapon = "", skin = "" }
		for _, item in hands:GetChildren() do
			seen.models += 1
			seen.weapon, seen.skin = item:GetAttribute("Weapon"), item:GetAttribute("Skin")
		end
		for _, item in hands:GetDescendants() do
			if item:IsA("BasePart") then
				seen.parts += 1
				seen.neon += if item.Material == Enum.Material.Neon then 1 else 0
				seen.bad += if item.CanCollide
						or item.CanQuery
						or item.CanTouch
						or not item.Anchored
					then 1
					else 0
			elseif item:IsA("Light") then
				seen.lights += 1
			end
		end
		return seen
	elseif command == "wings" then
		local count = 0
		for _, item in workspace.RoleEffects:GetChildren() do
			count += if item.Name == "Wings" then 1 else 0
		end
		return count
	elseif command == "throwTo" then
		player.Character:PivotTo(CFrame.new(value))
	elseif command == "stall" then
		-- Full speed at a wall while the device hangs.
		player:Move(Vector3.new(1, 0, 0), false)
		for _ = 1, 5 do
			local stop = os.clock() + value
			while os.clock() < stop do
			end
			task.wait()
		end
		player:Move(Vector3.zero, false)
		task.wait(0.4)
	elseif command == "indoors" then
		-- Into every wall, corner, floor and roof at full speed with the camera swinging right round.
		local RunService = game:GetService("RunService")
		local CollectionService = game:GetService("CollectionService")
		local FlightRules = require(ReplicatedStorage.Shared.FlightRules)
		local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
		local Angel = require(Controllers.AngelController)
		local layout = MapLayout.build(ClientState.snapshot.mapId)
		local seen = {
			frames = 0,
			body = 0,
			camera = 0,
			faded = 0,
			top = 0,
			rooms = 0,
			shake = 0,
			bodyAt = "",
			cameraAt = "",
		}
		local been = {}
		local began = os.clock()
		local ways = {}
		for turn = 0, 15 do
			table.insert(ways, Vector3.new(math.cos(turn * 2.4), 0, math.sin(turn * 2.4)))
		end
		local eye = { side = 0.9, down = 0.4, up = 1.5 }
		local root = player.Character.HumanoidRootPart
		player.CameraMaxZoomDistance, player.CameraMinZoomDistance = 12, 12
		RunService:BindToRenderStep("HarnessTour", Enum.RenderPriority.Input.Value + 1, function()
			local t = os.clock() - began
			local leg = math.floor(t / 0.55)
			player:Move(ways[leg % #ways + 1], false)
			Angel.up, Angel.down = leg % 5 == 1 or leg % 5 == 2, leg % 5 == 4
			local camera = workspace.CurrentCamera
			camera.CFrame = CFrame.new(camera.CFrame.Position)
				* CFrame.Angles(0, t * 2.1, 0)
				* CFrame.Angles(math.sin(t * 1.3) * 1.25, 0, 0)
		end)
		RunService:BindToRenderStep("HarnessTourLook", Enum.RenderPriority.Last.Value, function()
			seen.frames += 1
			local at, from = root.Position, workspace.CurrentCamera.CFrame.Position
			seen.top = math.max(seen.top, root.AssemblyLinearVelocity.Magnitude)
			local room = MapLayout.roomAt(layout, at.X, at.Y - 1, at.Z)
			if room and not been[room.id] then
				been[room.id] = true
				seen.rooms += 1
			end
			if not FlightRules.inside(layout, at.X, at.Y, at.Z, FlightRules.LATE) then
				seen.body += 1
				seen.bodyAt = tostring(at)
			end
			if not FlightRules.inside(layout, from.X, from.Y, from.Z, eye) then
				seen.camera += 1
				seen.cameraAt = tostring(from)
			end
			for _, item in CollectionService:GetTagged("Shell") do
				seen.faded += if item.LocalTransparencyModifier > 0 then 1 else 0
			end
		end)
		task.wait(value)
		RunService:UnbindFromRenderStep("HarnessTour")
		player:Move(Vector3.new(1, 0, 0), false)
		task.wait(0.8) -- pressed against the east wall
		player:Move(Vector3.zero, false)
		Angel.up, Angel.down = false, false
		task.wait(0.4)
		local still = root.Position
		for _ = 1, 30 do
			RunService.RenderStepped:Wait()
			seen.shake = math.max(seen.shake, (root.Position - still).Magnitude)
		end
		RunService:UnbindFromRenderStep("HarnessTourLook")
		player.CameraMinZoomDistance = 0.5
		return seen
	elseif command == "rawRole" then
		remotes.RequestRoleAction:FireServer(table.unpack(value))
	elseif command == "duel" then
		local duel = ClientState.duel
		remotes.RequestDuel:FireServer(value, duel and duel.id or false, false)
	elseif command == "wild" then
		remotes.RequestChallenge:FireServer("Wild")
	elseif command == "soft" then
		require(Client.UI.Theme).softFlash = value
	elseif command == "snapshot" then
		remotes.RequestSnapshot:FireServer()
	elseif command == "travel" then
		-- How far the figure really gets in a time, over the ground.
		local body = player.Character.HumanoidRootPart
		local RunService = game:GetService("RunService")
		RunService:BindToRenderStep("HarnessTravel", Enum.RenderPriority.Input.Value + 1, function()
			player:Move(value[1], false)
		end)
		-- Behind a locked screen nothing is drawn, so nothing above would run.
		local undrawn = RunService.Heartbeat:Connect(function()
			player:Move(value[1], false)
		end)
		task.wait(0.5)
		local from, began = body.Position, os.clock()
		task.wait(value[2])
		local studs, seconds = (body.Position - from).Magnitude, os.clock() - began
		RunService:UnbindFromRenderStep("HarnessTravel")
		undrawn:Disconnect()
		player:Move(Vector3.zero, false)
		return { studs = studs, seconds = seconds }
	elseif command == "steer" then
		-- Holds a direction the way the thumbstick does; returns the highest speed and where it stopped.
		local root = player.Character.HumanoidRootPart
		local top, stop = 0, os.clock() + value[2]
		game:GetService("RunService")
			:BindToRenderStep("HarnessSteer", Enum.RenderPriority.Input.Value + 1, function()
				player:Move(value[1], false)
				top = math.max(top, root.AssemblyLinearVelocity.Magnitude)
			end)
		local undrawn = game:GetService("RunService").Heartbeat:Connect(function()
			player:Move(value[1], false)
			top = math.max(top, root.AssemblyLinearVelocity.Magnitude)
		end)
		while os.clock() < stop do
			task.wait()
		end
		undrawn:Disconnect()
		game:GetService("RunService"):UnbindFromRenderStep("HarnessSteer")
		player:Move(Vector3.zero, false)
		local released = root.Position
		task.wait(0.4)
		return { top = top, released = released, rest = root.Position }
	elseif command == "loadout" then
		remotes.RequestLoadout:FireServer(value[1], value[2])
	elseif command == "buy" then
		remotes.RequestBuy:FireServer(value)
	elseif command == "upgrade" then
		remotes.RequestUpgrade:FireServer(value[1], value[2])
	elseif command == "rawFlame" then
		remotes.RequestTrigger:FireServer(ClientState.snapshot.roundId, 1, true, value)
	elseif command == "aimAt" then
		-- Keeps the view behind the player, with the middle of the screen on a point, until told otherwise.
		local RunService = game:GetService("RunService")
		pcall(RunService.UnbindFromRenderStep, RunService, "HarnessAim")
		if value then
			RunService:BindToRenderStep("HarnessAim", Enum.RenderPriority.Camera.Value + 1, function()
				local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not body then
					return
				end
				local at = body.Position + Vector3.new(0, 2, 0)
				local back = at - (value - at).Unit * 9
				workspace.CurrentCamera.CFrame = CFrame.lookAt(back, value)
			end)
		end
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
	elseif command == "jump" then
		player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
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
	elseif command == "warned" then
		local hud = require(Controllers.HUDController)
		hud.openMenu("Loadout")
		task.wait(0.2)
		local shown = hud.ui.store.warning.Visible
		hud.openMenu("Loadout")
		return shown
	elseif command == "leave" then
		task.delay(0.2, function()
			StudioTestService:LeaveTest()
		end)
	end
	return true
end
