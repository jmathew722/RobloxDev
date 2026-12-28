-- Five-client integration test. Built only by test.project.json; never part of the game.
-- Plays real rounds through the real remotes and checks what the server and each client report.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StudioTestService = game:GetService("StudioTestService")

local args = StudioTestService:GetTestArgs()
if type(args) ~= "table" or args.name ~= "bta" then
	return
end
local ask = Instance.new("RemoteFunction")
ask.Name = "HarnessAsk"
ask.Parent = ReplicatedStorage

local Services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")
local Round = require(Services.RoundService)
-- Short phases keep the run brief; weapon and scan numbers stay at their real values.
local settings = require(Services.Settings).values
settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.ResultsSeconds = 3, 6, 120, 3
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)

local lines, failures = {}, 0
local function check(name, ok, detail)
	if not ok then failures += 1 end
	local text = `{if ok then "PASS" else "FAIL"} {name}{if detail ~= nil then ` ({detail})` else ""}`
	table.insert(lines, text)
	print("[HARNESS] " .. text)
end
local function finish()
	table.insert(lines, `{#lines - failures} passed, {failures} failed`)
	StudioTestService:EndTest(table.concat(lines, "\n"))
end
local function waitFor(seconds, test)
	local stop = os.clock() + seconds
	while os.clock() < stop do
		if test() then return true end
		task.wait(0.05)
	end
	return test()
end
local function phase() return Round.context().phase end
local function root(player) return player.Character and player.Character:FindFirstChild("HumanoidRootPart") end
local function put(player, x, y, z, lookX, lookZ)
	local at = Vector3.new(x, y + 3.2, z)
	player.Character:PivotTo(if lookX then CFrame.lookAt(at, Vector3.new(lookX, at.Y, lookZ)) else CFrame.new(at))
end
local function survey()
	local seekers, hiders, states = {}, {}, {}
	for _, player in Players:GetPlayers() do
		local state = ask:InvokeClient(player, "state")
		states[player] = state
		if state.role == "Seeker" then table.insert(seekers, player) elseif state.role == "Hider" then table.insert(hiders, player) end
	end
	return seekers, hiders, states
end
local function heard(player, cue)
	return ask:InvokeClient(player, "state").played[cue] or 0
end
local function fireAt(seeker, target)
	return ask:InvokeClient(seeker, "fireAt", target.Character.HumanoidRootPart.Position)
end

-- Walks every stair both ways and asks the pathfinder for a route to every room.
local function walk()
	local PathfindingService = game:GetService("PathfindingService")
	check("player loads", waitFor(30, function() local p = Players:GetPlayers()[1] return p and root(p) ~= nil end))
	task.wait(2)
	local player = Players:GetPlayers()[1]
	local layout = MapLayout.build()
	local unreachable, rooms = {}, 0
	for _, room in layout.rooms do
		if not room.sealed then
			rooms += 1
			local found = false
			-- Try a few points: a room's exact centre may hold furniture.
			for _, offset in { { 0, 0 }, { 0.25, 0.25 }, { -0.25, 0.25 }, { 0.25, -0.25 }, { -0.25, -0.25 } } do
				local x = (room.x0 + room.x1) / 2 + (room.x1 - room.x0) * offset[1]
				local z = (room.z0 + room.z1) / 2 + (room.z1 - room.z0) * offset[2]
				local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = false })
				path:ComputeAsync(Vector3.new(0, 1, 72), Vector3.new(x, room.y + 1, z))
				if path.Status == Enum.PathStatus.Success then found = true break end
			end
			if not found then table.insert(unreachable, room.id) end
		end
	end
	check(`pathfinder reaches all {rooms} areas without jumping`, #unreachable == 0, table.concat(unreachable, ", "))
	local humanoid = player.Character.Humanoid
	local function go(x, z, wantY)
		local stop = os.clock() + 7
		while os.clock() < stop do
			humanoid:MoveTo(Vector3.new(x, root(player).Position.Y, z))
			task.wait(0.1)
			local at = root(player).Position
			if math.abs(at.X - x) < 1.5 and math.abs(at.Z - z) < 1.5 and math.abs(at.Y - 3 - wantY) < 1.5 then return true end
		end
		return false, tostring(root(player).Position)
	end
	for _, stair in layout.stairs do
		local direction = if stair.to > stair.from then 1 else -1
		local mid, low, high = (stair.c0 + stair.c1) / 2, stair.from - 3 * direction, stair.to + 3 * direction
		local ax, az, bx, bz = low, mid, high, mid
		if stair.axis == "z" then ax, az, bx, bz = mid, low, mid, high end
		put(player, ax, stair.y, az)
		task.wait(0.4)
		local up, whereUp = go(bx, bz, stair.y + 16)
		check(`walk up {stair.id}`, up, whereUp)
		local down, whereDown = go(ax, az, stair.y)
		check(`walk down {stair.id}`, down, whereDown)
	end
end

-- Solo scenes for screenshots. Workspace attribute Scene picks one; the test holds until it is "end".
local function visual()
	waitFor(30, function() local p = Players:GetPlayers()[1] return p and root(p) ~= nil end)
	task.wait(2)
	local player = Players:GetPlayers()[1]
	local remotes = ReplicatedStorage.Remotes
	local revision = 100000
	local function snapshot(role, phaseName, extra)
		revision += 1
		local data = { revision = revision, phase = phaseName, roundId = "visual", deadline = workspace:GetServerTimeNow() + 280, readyCount = 5, minPlayers = 3, hidersActive = 3, hidersTotal = 4, role = role, status = "Active", nextShotAt = 0, nextScanAt = 0 }
		for key, value in extra or {} do data[key] = value end
		remotes.RoundSnapshot:FireClient(player, data)
	end
	local folder = Instance.new("Folder")
	folder.Name = "StandIns"
	player.Character.Archivable = true
	for _, at in { Vector3.new(-9, 3, 38), Vector3.new(7, 3, 36), Vector3.new(16, 3, 60) } do
		local rig = player.Character:Clone()
		for _, item in rig:GetDescendants() do if item:IsA("BaseScript") then item:Destroy() end end
		rig:PivotTo(CFrame.lookAt(at, Vector3.new(0, 3, 52)))
		rig.PrimaryPart.Anchored = true
		rig.Parent = folder
	end
	folder.Parent = workspace
	local sequence = 0
	local scenes = {
		seeker = function()
			put(player, 0, 0, 52, 0, 0)
			snapshot("Seeker", "HuntPhase")
			task.wait(1)
			ask:InvokeClient(player, "look", Vector3.new(0, 4.5, 0))
			ask:InvokeClient(player, "figures")
		end,
		scan = function()
			sequence += 1
			local now = workspace:GetServerTimeNow()
			remotes.ScanResult:FireClient(player, { roundId = "visual", sequence = sequence, capturedAt = now, expiresAt = now + 30, nextScanAt = now + 20, markers = {
				{ markerId = 1, position = Vector3.new(-9, 3, 38), floorId = "Ground" }, { markerId = 2, position = Vector3.new(20, 20, -30), floorId = "Upper" },
				{ markerId = 3, position = Vector3.new(90, 3, 80), floorId = "Ground" }, { markerId = 4, position = Vector3.new(-10, -13, 120), floorId = "Basement" } } })
		end,
		hider = function() put(player, 0, 0, 72, 0, 0) snapshot("Hider", "HuntPhase") end,
		reveal = function() snapshot("None", "WaitingForPlayers", { status = "Lobby" }) task.wait(0.3) snapshot("Seeker", "HidePhase") end,
		results = function()
			snapshot("Hider", "RoundEnd", { deadline = workspace:GetServerTimeNow() + 30, summary = { outcome = "HidersSurvive", reason = "Time ran out.", tags = 2, forfeits = 0, survivors = 2, elapsed = 300 } })
		end,
		lobby = function() put(player, 600, 0, 14, 600, 0) snapshot("None", "WaitingForPlayers", { status = "Lobby", readyCount = 3 }) end,
	}
	workspace:GetAttributeChangedSignal("Scene"):Connect(function()
		local scene = scenes[workspace:GetAttribute("Scene")]
		if scene then scene() end
	end)
	waitFor(args.hold or 240, function() return workspace:GetAttribute("Scene") == "end" end)
	check("visual session ended", true)
end

-- Small matches at the game's real minimum: 2 wait, then rounds of 3, 4 and 5.
local function small()
	settings.HuntSeconds = 5
	check("two players do not start a round", waitFor(40, function() return #Players:GetPlayers() == 2 end) and not waitFor(5, function() return phase() ~= "WaitingForPlayers" end))
	for size = 3, 5 do
		-- The next player joins during the last results screen, except for the first round.
		StudioTestService:AddPlayers(1)
		check(`{size} players are in`, waitFor(60, function() return #Players:GetPlayers() == size end))
		if size > 3 then settings.HuntSeconds, settings.ResultsSeconds = 5, 3 end
		-- Hold the countdown until the newcomer's character is standing in the lobby.
		check(`a round starts with {size}`, waitFor(60, function() return phase() == "HidePhase" and #Round.activeHiders() == size - 1 end), #Round.activeHiders() + 1)
		task.wait(1.5)
		local seekers, hiders, states = survey()
		check(`{size} players: one Seeker, {size - 1} Hiders`, #seekers == 1 and #hiders == size - 1)
		local rooms, count = {}, 0
		for _, hider in hiders do
			local at = root(hider).Position
			local room = MapLayout.roomAt(MapLayout.build(), at.X, at.Y, at.Z)
			if room and not rooms[room.id] then rooms[room.id] = true count += 1 end
		end
		check(`{size} players: Hiders start in different rooms`, count == size - 1)
		settings.HuntSeconds = 60
		check(`{size} players: hunt begins`, waitFor(20, function() return phase() == "HuntPhase" end))
		task.wait(1)
		ask:InvokeClient(seekers[1], "scan")
		task.wait(0.6)
		check(`{size} players: scan marks every Hider`, ask:InvokeClient(seekers[1], "state").markers == size - 1)
		settings.ResultsSeconds = 12 -- time for the next client to load
		for index, hider in hiders do
			put(hider, 20, 0, -60, -20, -60) put(seekers[1], -10, 0, -60, 20, -60)
			task.wait(1.4)
			fireAt(seekers[1], hider)
			waitFor(3, function() return #Round.activeHiders() == #hiders - index end)
		end
		check(`{size} players: tagging all {size - 1} wins for the Seeker`, waitFor(3, function() return phase() == "RoundEnd" end) and ask:InvokeClient(hiders[1], "state").outcome == "SeekerWins")
		if size < 5 then settings.IntermissionSeconds = 25 end
	end
	for _, player in Players:GetPlayers() do
		local errors = ask:InvokeClient(player, "state").errors
		check(`{player.Name} client log is clean`, #errors == 0, table.concat(errors, " | "))
	end
end

-- The full five-player match. The minimum is raised to five so nobody is left out while clients load.
local function run()
	settings.MinPlayers = 5
	check("nobody starts below the minimum", waitFor(40, function() return #Players:GetPlayers() == 4 end) and not waitFor(4, function() return phase() ~= "WaitingForPlayers" end))
	StudioTestService:AddPlayers(1)
	check("fifth player starts the intermission", waitFor(60, function() return phase() == "Intermission" end))
	check("hide phase begins", waitFor(30, function() return phase() == "HidePhase" end))
	task.wait(1.5)

	local seekers, hiders, states = survey()
	check("one Seeker and four Hiders", #seekers == 1 and #hiders == 4)
	local seeker = seekers[1]
	check("Seeker starts sealed in the vestibule", root(seeker).Position.Z > 125, tostring(root(seeker).Position))
	check("Seeker has black vision and first person", states[seeker].vision and states[seeker].firstPerson)
	local normal, apart = true, {}
	for _, hider in hiders do
		if states[hider].vision or states[hider].firstPerson then normal = false end
		local room = MapLayout.roomAt(MapLayout.build(), root(hider).Position.X, root(hider).Position.Y, root(hider).Position.Z)
		apart[if room then room.id else "?"] = true
	end
	local rooms = 0
	for id in apart do if id ~= "?" then rooms += 1 end end
	check("Hiders keep normal sight", normal)
	check("Hiders start in four different rooms", rooms == 4)
	fireAt(seeker, hiders[1])
	ask:InvokeClient(seeker, "rawScan")
	task.wait(0.4)
	check("no shot or scan while hiding", #Round.activeHiders() == 4 and ask:InvokeClient(seeker, "state").markers == 0)

	check("hunt begins", waitFor(20, function() return phase() == "HuntPhase" end))
	task.wait(1)
	check("Seeker released into the entrance", root(seeker).Position.Z < 92)
	check("Seeker holds the blaster", seeker.Character:FindFirstChild("TagBlaster") ~= nil)

	check("countdown and release hit play for both sides", heard(seeker, "Countdown") == 1 and heard(seeker, "Release") == 1 and heard(hiders[1], "Countdown") == 1 and heard(hiders[1], "Release") == 1)

	-- Scan: Hiders on three floors.
	put(hiders[1], 0, 0, -40) put(hiders[2], -96, 16, 60) put(hiders[3], 0, -16, 26) put(hiders[4], 100, 0, -60)
	task.wait(0.8)
	ask:InvokeClient(seeker, "scan")
	task.wait(0.6)
	local seen = ask:InvokeClient(seeker, "state")
	check("scan shows four markers", seen.markers == 4, seen.markers)
	check("scan covers three floors", seen.floors == 3, seen.floors)
	check("other clients never receive scan data", ask:InvokeClient(hiders[1], "state").scans == 0)
	check("Hiders get a warning", ask:InvokeClient(hiders[1], "state").warnings == 1)
	check("scan sound for the Seeker, warning sound for Hiders", heard(seeker, "Scan") == 1 and heard(hiders[1], "ScanWarning") == 1 and heard(hiders[1], "Scan") == 0)
	local before = seen.firstMarker
	put(hiders[1], 0, 0, 60)
	task.wait(0.6)
	check("markers do not follow", ask:InvokeClient(seeker, "state").firstMarker == before)
	ask:InvokeClient(seeker, "rawScan")
	task.wait(0.3)
	check("early second scan rejected", ask:InvokeClient(seeker, "state").scans == 1)
	task.wait(2.2)
	check("markers gone after three seconds", ask:InvokeClient(seeker, "state").markers == 0)

	-- Weapon. The service hall is a clear 120-stud corridor; the ballroom wall is at z = -54.
	put(hiders[1], 20, 0, -60, -20, -60)
	put(seeker, -10, 0, -60, 20, -60)
	task.wait(0.8)
	ask:InvokeClient(hiders[1], "rawFire", Vector3.new(1, 0, 0))
	for _, bad in { Vector3.new(0 / 0, 0, 0), Vector3.new(5, 0, 0), "aim", 7 } do
		ask:InvokeClient(seeker, "rawFire", bad)
		task.wait(0.2)
	end
	task.wait(0.5)
	check("forged and malformed shots ignored", #Round.activeHiders() == 4 and ask:InvokeClient(seeker, "state").shots == 0)
	put(hiders[1], -96, 16, 0)
	put(hiders[2], 0, 0, -47)
	put(seeker, 0, 0, -60, 0, -47)
	task.wait(0.8)
	fireAt(seeker, hiders[2])
	task.wait(0.5)
	check("wall blocks a shot", #Round.activeHiders() == 4 and ask:InvokeClient(seeker, "state").lastShot == "Blocked")
	local hiddenByWall = ask:InvokeClient(seeker, "state").figures
	put(hiders[2], -96, 16, 60)
	put(hiders[1], 20, 0, -60, -20, -60)
	put(seeker, -10, 0, -60, 20, -60)
	task.wait(1.4)
	check("Hider behind a wall has no figure", hiddenByWall == 0, hiddenByWall)
	check("Hider in the open has a figure", ask:InvokeClient(seeker, "state").figures == 1, ask:InvokeClient(seeker, "state").figures)
	put(hiders[1], 56, 0, -60) put(seeker, -56, 0, -60, 56, -60)
	task.wait(1)
	check("no figure beyond 65 studs", ask:InvokeClient(seeker, "state").figures == 0)
	put(hiders[1], 20, 0, -60, -20, -60) put(seeker, -10, 0, -60, 20, -60)
	task.wait(1)
	for _ = 1, 3 do fireAt(seeker, hiders[1]) end
	task.wait(0.8)
	local after = ask:InvokeClient(seeker, "state")
	check("open shot tags exactly one Hider", #Round.activeHiders() == 3 and after.lastShot == "Hit", after.lastShot)
	check("rapid fire gives one shot", after.shots == 2, after.shots)
	check("tag sounds reach the right players", heard(seeker, "TagConfirm") == 1 and heard(hiders[1], "Tagged") == 1 and heard(hiders[2], "Tagged") == 0)
	check("Hiders hear shots in the world", heard(hiders[2], "WorldShot") == 2, heard(hiders[2], "WorldShot"))
	check("tagged Hider returns to the lobby", waitFor(6, function() return root(hiders[1]) and root(hiders[1]).Position.X > 500 end))

	-- Death and leaving count as forfeits.
	hiders[2].Character.Humanoid.Health = 0
	check("death forfeits", waitFor(3, function() return #Round.activeHiders() == 2 end))
	ask:InvokeClient(hiders[3], "leave")
	check("leaving forfeits", waitFor(12, function() return #Round.activeHiders() == 1 end))
	StudioTestService:AddPlayers(1)
	waitFor(40, function() return #Players:GetPlayers() == 5 end)
	task.wait(4)
	local late = nil
	for _, player in Players:GetPlayers() do
		if player ~= seeker and not table.find(hiders, player) then late = player end
	end
	local lateState = late and ask:InvokeClient(late, "state")
	check("late joiner waits in the lobby", lateState and lateState.role == "None" and phase() == "HuntPhase" and root(late).Position.X > 500)

	put(hiders[4], 20, 0, -60, -20, -60) put(seeker, -10, 0, -60, 20, -60)
	task.wait(1)
	fireAt(seeker, hiders[4])
	check("last tag ends the round", waitFor(3, function() return phase() == "RoundEnd" end))
	task.wait(0.5)
	local result = ask:InvokeClient(seeker, "state")
	check("result is a Seeker win", result.outcome == "SeekerWins")
	check("win and lose sounds match the result", heard(seeker, "Win") == 1 and heard(seeker, "Lose") == 0 and heard(hiders[4], "Lose") == 1 and heard(hiders[4], "Win") == 0)
	check("Seeker never hears a Hider-only sound", heard(seeker, "ScanWarning") == 0 and heard(seeker, "Tagged") == 0 and heard(seeker, "WorldShot") == 0)
	check("Seeker sight and weapon removed", not result.vision and not seeker.Character:FindFirstChild("TagBlaster"))

	settings.HuntSeconds = 5
	-- Second round: timer win, then a third: Seeker leaves.
	check("a second round starts by itself", waitFor(60, function() return phase() == "HidePhase" end))
	task.wait(1.5)
	seekers, hiders = survey()
	check("second round roles are correct", #seekers == 1 and #hiders == 4)
	check("second hunt runs out", waitFor(20, function() return phase() == "RoundEnd" end))
	task.wait(0.3)
	check("result is a Hider win", ask:InvokeClient(hiders[1], "state").outcome == "HidersSurvive")
	settings.HuntSeconds = 60
	check("a third round starts", waitFor(60, function() return phase() == "HuntPhase" end))
	task.wait(1)
	seekers, hiders, states = survey()
	check("one overlay only after three rounds", states[seekers[1]].overlays == 1)
	ask:InvokeClient(seekers[1], "leave")
	check("Seeker leaving ends the round", waitFor(12, function() return phase() == "RoundEnd" end))
	task.wait(0.3)
	check("result is an abort", ask:InvokeClient(hiders[1], "state").outcome == "Aborted")
	check("four players return to waiting", waitFor(20, function() return phase() == "WaitingForPlayers" end))
	task.wait(4)
	local home = true
	for _, player in Players:GetPlayers() do
		if not root(player) or root(player).Position.X < 500 then home = false end
	end
	check("everyone is back in the lobby", home)
	for _, player in Players:GetPlayers() do
		local state = ask:InvokeClient(player, "state")
		check(`{player.Name} client log is clean`, #state.errors == 0, table.concat(state.errors, " | "))
	end
end

task.spawn(function()
	local ok, err = xpcall(if args.mode == "walk" then walk elseif args.mode == "small" then small elseif args.mode == "visual" then visual else run, debug.traceback)
	if not ok then check("harness ran to the end", false, err) end
	finish()
end)
