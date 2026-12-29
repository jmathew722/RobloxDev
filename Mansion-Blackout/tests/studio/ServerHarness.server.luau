-- Live-client integration test. Built only by test.project.json; never part of the game.
-- Plays real rounds of 3, 4 and 5 through the real remotes and checks server and client state.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StudioTestService = game:GetService("StudioTestService")

local args = StudioTestService:GetTestArgs()
if type(args) ~= "table" or args.name ~= "mansion" then
	return
end
local ask = Instance.new("RemoteFunction")
ask.Name = "HarnessAsk"
ask.Parent = ReplicatedStorage

local Services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")
local Round = require(Services.RoundService)
local Profiles = require(Services.ProfileService)
local Settings = require(Services.Settings)
local settings = Settings.values
settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.ResultsSeconds =
	4, 5, 150, 6
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local lines, failures = {}, 0
local function check(name, ok, detail)
	if not ok then
		failures += 1
	end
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
		if test() then
			return true
		end
		task.wait(0.05)
	end
	return test()
end
local function phase()
	return Round.context().phase
end
local function root(player)
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function put(player, x, y, z, lookX, lookZ)
	local at = Vector3.new(x, y + 3.2, z)
	root(player).Anchored = true
	player.Character:PivotTo(
		if lookX then CFrame.lookAt(at, Vector3.new(lookX, at.Y, lookZ)) else CFrame.new(at)
	)
end
local function state(player)
	return ask:InvokeClient(player, "state")
end
local function tell(player, command, value)
	return ask:InvokeClient(player, command, value)
end
local function fireAt(hunter, position)
	return tell(hunter, "fireAt", position)
end
local function heard(player, cue)
	return state(player).played[cue] or 0
end
local function alive()
	return #Round.activeHiders()
end

-- Starts a round with `size` players and the named Hunter, and returns the players.
local function startRound(size, hunterName)
	Settings.forcedSeeker = hunterName
	check(
		`{size}p: hide phase begins`,
		waitFor(90, function()
			return phase() == "HidePhase" and alive() == size - 1
		end),
		`{phase()} with {alive()} hiders`
	)
	task.wait(1.5)
	local hunter = Round.hunter().player
	local hiders = {}
	for _, actor in Round.activeHiders() do
		table.insert(hiders, actor.player)
	end
	table.sort(hiders, function(a, b)
		return a.UserId < b.UserId
	end)
	return hunter, hiders
end
local function release(size)
	check(
		`{size}p: hunt begins`,
		waitFor(20, function()
			return phase() == "HuntPhase"
		end)
	)
	task.wait(1)
end
local function mansions()
	local list = {}
	for _, child in workspace:GetChildren() do
		if child.Name == "Mansion" then
			table.insert(list, child)
		end
	end
	return list
end

local function commonStart(size, variant, hunter, hiders)
	local h = state(hunter)
	check(`{size}p: one Hunter, {size - 1} Hiders`, hunter ~= nil and #hiders == size - 1)
	check(
		`{size}p: the {variant} map and only that one`,
		h.mapId == variant and #mansions() == 1 and mansions()[1]:GetAttribute("Variant") == variant,
		h.mapId
	)
	local layout = MapLayout.build(variant)
	local rooms, count = {}, 0
	for _, hider in hiders do
		local at = root(hider).Position
		local room = MapLayout.roomAt(layout, at.X, at.Y - 1.5, at.Z)
		if room and not rooms[room.id] then
			rooms[room.id] = true
			count += 1
		end
	end
	check(`{size}p: Hiders start in different rooms`, count == size - 1, count)
	check(`{size}p: Hunter waits in the sealed room`, root(hunter).Position.Z > 125)
	check(`{size}p: Hunter has the dark first-person view`, h.vision and h.firstPerson and h.overlays == 1)
	local normal = true
	for _, hider in hiders do
		local s = state(hider)
		normal = normal and not s.vision and not s.firstPerson
	end
	check(`{size}p: Hiders keep normal sight`, normal)
end

-- Keeps one player in the lobby while the client harness previews HUD states.
local function hud()
	coroutine.yield() -- stays up until you press Stop
end

-- Walks every stair both ways and asks the pathfinder for a route to every room.
local function walk()
	local PathfindingService = game:GetService("PathfindingService")
	check(
		"player loads",
		waitFor(30, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil
		end)
	)
	task.wait(2)
	local player = Players:GetPlayers()[1]
	local variant = args.variant or "LargerMedium"
	require(Services.MapService).load(variant)
	local layout = MapLayout.build(variant)
	local unreachable, rooms = {}, 0
	for _, room in layout.rooms do
		if not room.sealed then
			rooms += 1
			local found = false
			-- Try a few points: a room's exact centre may hold furniture.
			for _, offset in { { 0, 0 }, { 0.25, 0.25 }, { -0.25, 0.25 }, { 0.25, -0.25 }, { -0.25, -0.25 } } do
				local x = (room.x0 + room.x1) / 2 + (room.x1 - room.x0) * offset[1]
				local z = (room.z0 + room.z1) / 2 + (room.z1 - room.z0) * offset[2]
				local path = PathfindingService:CreatePath({
					AgentRadius = 1.5,
					AgentHeight = 5,
					AgentCanJump = false,
				})
				path:ComputeAsync(
					Vector3.new(layout.seekerSpawn.x, 1, layout.seekerSpawn.z),
					Vector3.new(x, room.y + 1, z)
				)
				if path.Status == Enum.PathStatus.Success then
					found = true
					break
				end
			end
			if not found then
				table.insert(unreachable, room.id)
			end
		end
	end
	check(
		`pathfinder reaches all {rooms} areas without jumping`,
		#unreachable == 0,
		table.concat(unreachable, ", ")
	)
	local humanoid = player.Character.Humanoid
	local function go(x, z, wantY)
		local stop = os.clock() + 7
		while os.clock() < stop do
			humanoid:MoveTo(Vector3.new(x, root(player).Position.Y, z))
			task.wait(0.1)
			local at = root(player).Position
			if math.abs(at.X - x) < 1.5 and math.abs(at.Z - z) < 1.5 and math.abs(at.Y - 3 - wantY) < 1.5 then
				return true
			end
		end
		return false, tostring(root(player).Position)
	end
	for _, stair in layout.stairs do
		local direction = if stair.to > stair.from then 1 else -1
		local mid, low, high = (stair.c0 + stair.c1) / 2, stair.from - 3 * direction, stair.to + 3 * direction
		local ax, az, bx, bz = low, mid, high, mid
		if stair.axis == "z" then
			ax, az, bx, bz = mid, low, mid, high
		end
		put(player, ax, stair.y, az)
		root(player).Anchored = false
		task.wait(0.4)
		local up, whereUp = go(bx, bz, stair.y + 16)
		check(`walk up {stair.id}`, up, whereUp)
		local down, whereDown = go(ax, az, stair.y)
		check(`walk down {stair.id}`, down, whereDown)
	end
end

-- Everyone is the same blocky figure; `beast` wears a costume and nobody has clothes of their own.
local function plainFigure(character)
	for _, item in character:GetDescendants() do
		if item:IsA("Accessory") or item:IsA("Clothing") or item:IsA("ShirtGraphic") then
			return false
		end
	end
	return character:FindFirstChild("Torso") ~= nil
		and character.Torso.Color == Color3.fromRGB(39, 85, 188)
		and character:FindFirstChild("Outfit") == nil
end

-- One person with bots: practice mode, the shop, the new circle, the Fist, the Wallbreaker and /dev.
local function solo()
	local Bots = require(Services.BotService)
	local Movement = require(Services.MovementService)
	local Map = require(Services.MapService)
	local Dev = require(Services.DevService)
	settings.HuntSeconds, settings.WheelEvery = 200, 1
	settings.IntermissionSeconds = 30 -- the shop checks all happen before the round locks
	Settings.forcedDraw = 86 -- 3x
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(2)
	local me = Players:GetPlayers()[1]
	check("lobby avatar is the plain blocky figure", plainFigure(me.Character))
	check("alone, nothing starts", phase() == "WaitingForPlayers")

	-- Bots in the lobby
	tell(me, "bots", 1)
	task.wait(0.5)
	check("one click adds one bot", Bots.count() == 1 and state(me).bots == 1, Bots.count())
	for _ = 1, 6 do
		tell(me, "bots", 1)
		task.wait(0.3)
	end
	check("never more than five in total", Bots.count() == 4 and state(me).ready == 5, Bots.count())
	tell(me, "rawBots", "many")
	tell(me, "bots", -1)
	task.wait(0.3)
	tell(me, "bots", -1)
	task.wait(0.5)
	check("remove takes one at a time", Bots.count() == 2, Bots.count())
	check("bots are the same figure", plainFigure(Bots.list()[1].model))
	check("the lobby says practice", state(me).mode == "Practice")

	-- Shop and loadout
	Profiles.testSetWins(me, 9, 9)
	task.wait(0.3)
	tell(me, "loadout", { "weapon", "Fist" })
	tell(me, "buyFire")
	task.wait(1)
	local s = state(me)
	check(
		"Fist locked at 9 wins, Fire refused at 9 credits",
		s.preferred == "Gun" and s.credits == 9 and not s.fire
	)
	Profiles.testSetWins(me, 12, 12)
	task.wait(1)
	tell(me, "buyFire")
	tell(me, "buyFire")
	task.wait(2.5)
	s = state(me)
	check(
		"Fire costs ten credits once and no lifetime wins",
		s.credits == 2 and s.wins == 12 and s.fire and Profiles.testStored(me).winCredits == 2,
		`{s.wins}/{s.credits}`
	)
	for _, choice in
		{
			{ "weapon", "Fist" },
			{ "circle", "Freeze" },
			{ "ability", "Wallbreaker" },
			{ "skin", "Fire" },
			{ "skin", "Ice" },
			{ "lifetimeWins", 99 },
		}
	do
		tell(me, "loadout", choice)
		task.wait(0.4)
	end
	s = state(me)
	check(
		"one item per slot, and Ice only for owners of the pass",
		s.loadout.weapon == "Fist"
			and s.loadout.circle == "Freeze"
			and s.loadout.ability == "Wallbreaker"
			and s.loadout.skin == (if s.ice == "Owned" then "Ice" else "Fire"),
		`{s.ice}, wearing {s.loadout.skin}`
	)
	tell(me, "loadout", { "skin", "Fire" })
	check(
		"the shop tells the truth about Ice",
		if settings.IcePassId > 0 then s.ice == "NotOwned" or s.ice == "Owned" else s.ice == "Unavailable",
		s.ice
	)
	tell(me, "role", "Beast")

	-- Round one: the player is the Beast
	check(
		"practice round starts with one person and two bots",
		waitFor(60, function()
			return phase() == "HidePhase"
		end)
	)
	local bots = Round.activeHiders()
	local from = {}
	for index, bot in bots do
		from[index] = bot.model.HumanoidRootPart.Position
	end
	task.wait(1)
	s = state(me)
	check(
		"chosen role is honoured and the round is practice",
		s.role == "Seeker" and s.mode == "Practice",
		s.role
	)
	local outfit = me.Character:FindFirstChild("Outfit")
	check("the Beast wears the Fire costume", outfit ~= nil and outfit:GetAttribute("Skin") == "Fire")
	local solid = false
	for _, item in outfit and outfit:GetDescendants() or {} do
		solid = solid or (item:IsA("BasePart") and (item.CanCollide or item.CanQuery or not item.Massless))
	end
	check("the costume cannot block or be hit", not solid)
	check("bot Hiders are plain figures", plainFigure(bots[1].model) and plainFigure(bots[2].model))
	waitFor(20, function()
		return phase() == "HuntPhase"
	end)
	task.wait(1)
	local moved = 0
	for index, bot in bots do
		moved = math.max(moved, (bot.model.HumanoidRootPart.Position - from[index]).Magnitude)
	end
	check("bots walk to hiding places", moved > 4, string.format("%.1f studs", moved))
	Bots.stop() -- from here the test places them by hand

	local function putBot(bot, x, y, z)
		bot.model.Humanoid:MoveTo(Vector3.new(x, y + 3, z))
		bot.model:PivotTo(CFrame.new(x, y + 3.05, z))
	end
	local a, b = bots[1], bots[2]
	putBot(a, 30, 0, -1)
	putBot(b, -28, 0, -20)
	put(me, -20, 0, -1, 30, -1)
	task.wait(1)
	check("base speeds", me.Character.Humanoid.WalkSpeed == 17 and a.model.Humanoid.WalkSpeed == 16)
	putBot(a, -6, 0, -1)
	task.wait(0.4)
	local human = a.model.Humanoid
	check(
		"entering the Freeze B Circle holds a Hider",
		human.WalkSpeed == 0 and human.JumpPower == 0 and a.model.HumanoidRootPart.Anchored
	)
	check("no speed boost from the freeze circle", me.Character.Humanoid.WalkSpeed == 17)
	task.wait(1.2)
	check("still frozen at 1.6 s", Movement.isFrozen(a.key))
	task.wait(0.9)
	check(
		"free after two seconds",
		human.WalkSpeed == 16 and human.JumpPower > 0 and not a.model.HumanoidRootPart.Anchored
	)
	putBot(a, 30, 0, -1)
	task.wait(0.5)
	putBot(a, -6, 0, -1)
	task.wait(0.4)
	check("immune right after thawing", not Movement.isFrozen(a.key))
	task.wait(6)
	check("staying inside never freezes again", not Movement.isFrozen(a.key))
	putBot(a, 30, 0, -1)
	task.wait(0.5)
	putBot(a, -6, 0, -1)
	task.wait(0.4)
	check("a new entry after immunity freezes again", Movement.isFrozen(a.key))
	putBot(a, 30, 0, -1)

	-- Wallbreaker: stand in front of an inner wall and walk through it
	local layout = MapLayout.build("Compact")
	local params = OverlapParams.new()
	local panel, side
	for _, item in layout.panels do
		if item.hi - item.lo > 4 then
			local middle = (item.lo + item.hi) / 2
			for _, sign in { -1, 1 } do
				local clear = true
				for _, distance in { 2.5, 4.5, 6.5 } do
					local x, z = middle, item.line + sign * distance
					if item.axis == "z" then
						x, z = z, x
					end
					for _, part in
						workspace:GetPartBoundsInBox(
							CFrame.new(x, item.y + 3, z),
							Vector3.new(3.4, 4.5, 3.4),
							params
						)
					do
						clear = clear and not part:GetAttribute("ProxyKind")
					end
				end
				if clear and not panel then
					panel, side = item, sign
				end
			end
		end
	end
	check("found an inner wall to break", panel ~= nil)
	local middle = (panel.lo + panel.hi) / 2
	local x0, z0, x1, z1 = middle, panel.line + side * 7, middle, panel.line - side * 5
	if panel.axis == "z" then
		x0, z0, x1, z1 = z0, x0, z1, x1
	end
	local function wallParts()
		local count = 0
		for _, item in mansions()[1]:GetDescendants() do
			if item:IsA("BasePart") then
				count += 1
			end
		end
		return count
	end
	local whole = wallParts()
	put(me, x0, 0, z0, x1, z1)
	task.wait(0.5)
	root(me).Anchored = false
	tell(me, "walk", Vector3.new(x1, 3, z1))
	task.wait(1.2)
	check("walls hold without the ability", wallParts() == whole)
	put(me, x0, 0, z0, x1, z1)
	task.wait(0.4)
	root(me).Anchored = false
	tell(me, "ability")
	task.wait(0.4)
	check(
		"Wallbreaker doubles the speed",
		me.Character.Humanoid.WalkSpeed == 34,
		me.Character.Humanoid.WalkSpeed
	)
	tell(me, "walk", Vector3.new(x1, 3, z1))
	task.wait(1.5)
	local broken = Map.brokenGroups()
	check("it breaks the wall in the way", table.find(broken, panel.id) ~= nil, table.concat(broken, " "))
	local at = root(me).Position
	local passed = if panel.axis == "x"
		then (at.Z - panel.line) * side < 0
		else (at.X - panel.line) * side < 0
	check("and the Beast runs through the hole", passed, tostring(at))
	check(
		"the outline view loses the same pieces",
		state(me).broken == #broken,
		`{state(me).broken}/{#broken}`
	)
	local protected = true
	for _, id in broken do
		protected = protected and (string.sub(id, 1, 1) == "W" or string.sub(id, 1, 1) == "P")
	end
	check("only marked pieces break", protected and not Map.breakGroup("floor") and #broken <= 24)
	task.wait(4)
	check(
		"speed returns to normal after five seconds",
		me.Character.Humanoid.WalkSpeed == 17,
		me.Character.Humanoid.WalkSpeed
	)
	tell(me, "rawAbility", "Wallbreaker")
	tell(me, "rawAbility", "Everything")
	task.wait(0.4)
	check("the cooldown holds", me.Character.Humanoid.WalkSpeed == 17)

	-- Fist
	putBot(b, -28, 0, -20)
	putBot(a, 8, 0, -1)
	put(me, 4, 0, -1, 30, -1)
	tell(me, "raw", { "Fire", Vector3.xAxis })
	task.wait(1)
	check("the Fist needs contact and cannot shoot", alive() == 2 and state(me).shots == 0)
	root(me).Anchored = false
	tell(me, "walk", Vector3.new(9, 3, -1))
	check(
		"touching a Hider tags them",
		waitFor(3, function()
			return alive() == 1
		end)
	)
	putBot(b, 8, 0, -1)
	put(me, 8, 0, -1.6, 30, -1.6)
	check(
		"the last touch ends the round",
		waitFor(4, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1)
	s = state(me)
	check(
		"practice wins are shown but never saved",
		s.outcome == "SeekerWins" and s.wins == 12 and s.credits == 2 and s.multiplier == 3,
		`{s.outcome} {s.wins}`
	)
	settings.IntermissionSeconds = 12
	tell(me, "role", "Hider")
	check(
		"the next round begins with everything put back",
		waitFor(40, function()
			return phase() == "Intermission" and #Map.brokenGroups() == 0 and wallParts() == whole
		end)
	)
	check(
		"the Beast is a plain figure again",
		waitFor(5, function()
			return root(me) and plainFigure(me.Character)
		end)
	)

	-- Developer preview
	Settings.openPreview = false
	check("a stranger cannot use /dev", Dev.toggle({ UserId = 5 }, function()
		return true
	end) == "Not authorized.")
	Settings.openPreview = true
	tell(me, "chat", "/dev")
	local typed = waitFor(3, function()
		return Dev.isPreviewing(me)
	end)
	if typed then
		check("/dev in chat opens the preview", true)
	else
		print("[HARNESS] NOT TESTED: typed /dev needs a published place; toggled directly instead")
		Dev.toggle(me, function()
			return true
		end)
	end
	tell(me, "loadout", { "skin", "Ice" })
	tell(me, "buyFire")
	task.wait(0.8)
	s = state(me)
	check(
		"preview equips anything and saves nothing",
		s.loadout.skin == "Ice" and s.credits == 2 and Profiles.testStored(me).preferences.skin == "Fire",
		s.loadout.skin
	)
	Dev.toggle(me, function()
		return true
	end)

	-- Round two: a bot is the Beast and plays by itself
	settings.HuntSeconds = 90
	waitFor(40, function()
		return phase() == "HidePhase"
	end)
	task.wait(1)
	local beast = Round.hunter()
	check("a bot can be the Beast", beast ~= nil and beast.player == nil and state(me).role == "Hider")
	check("a bot Beast has the starting loadout", beast.model.Outfit:GetAttribute("Skin") == "Default")
	waitFor(20, function()
		return phase() == "HuntPhase"
	end)
	local start, far, scanned, boosted = beast.model.HumanoidRootPart.Position, 0, false, false
	local still, stillest, last = 0, 0, start
	local stop = os.clock() + 80
	while phase() == "HuntPhase" and os.clock() < stop do
		local body = beast.model and beast.model:FindFirstChild("HumanoidRootPart")
		if body then
			far = math.max(far, (body.Position - start).Magnitude)
			boosted = boosted or beast.model.Humanoid.WalkSpeed == 21.25
			if (body.Position - last).Magnitude < 1 then
				still += 0.1
				stillest = math.max(stillest, still)
			else
				still, last = 0, body.Position
			end
		end
		scanned = scanned or state(me).warnings > 0
		task.wait(0.1)
	end
	check(
		"the bot Beast explores",
		far > 25,
		string.format("%.0f studs, longest pause %.1f s", far, stillest)
	)
	check("the bot Beast is never stuck for long", stillest < 8, stillest)
	check("the bot Beast scans", scanned)
	print(`[HARNESS] boost seen: {boosted}, hiders left: {alive()}, phase: {phase()}`)
	check("someone in the circle speeds the Beast up 1.25x", boosted)
	s = state(me)
	if s.status == "Eliminated" and phase() == "HuntPhase" then
		check(
			"a tagged player can watch bots",
			waitFor(6, function()
				return string.sub(state(me).watching or "", 1, 2) == "B:"
			end)
		)
	end
	waitFor(100, function()
		return phase() == "RoundEnd"
	end)
	s = state(me)
	check("still nothing saved", s.wins == 12 and s.credits == 2)
	check("client log is clean", #s.errors == 0, table.concat(s.errors, " | "))
end

local function run()
	check("two players do not start a round", waitFor(60, function()
		return #Players:GetPlayers() == 2
	end) and not waitFor(6, function()
		return phase() ~= "WaitingForPlayers"
	end))

	-- ================= three players: gun, scan, circle =================
	StudioTestService:AddPlayers(1)
	check(
		"third player arrives",
		waitFor(90, function()
			return #Players:GetPlayers() == 3
		end)
	)
	local first = Players:GetPlayers()[1]
	tell(first, "loadout", { "weapon", "Scythe" })
	task.wait(1)
	check("locked Scythe cannot be chosen", state(first).preferred == "Gun")

	local hunter, hiders = startRound(3, first.Name)
	commonStart(3, "Compact", hunter, hiders)
	local a, b = hiders[1], hiders[2]
	fireAt(hunter, root(a).Position)
	tell(hunter, "rawScan")
	task.wait(0.5)
	check("no shot or scan while hiding", alive() == 2 and state(hunter).scans == 0)
	release(3)
	check(
		"Hunter released into the foyer with the blaster",
		root(hunter).Position.Z < 92 and hunter.Character:FindFirstChild("TagBlaster") ~= nil
	)

	-- Far apart, then together in the hall.
	put(a, 30, 0, -1, -30, -1)
	put(b, -28, 0, -20)
	put(hunter, -20, 0, -1, 30, -1)
	task.wait(1.2)
	local h = state(hunter)
	check(
		"Hunter sees no Hider in plain sight",
		h.baseline == 0 and h.revealed == 0,
		`{h.baseline}/{h.revealed}`
	)
	check("no alert while far apart", h.tier == 0 and state(a).tier == 0)
	check(
		"circle shown in the Hunter view and to Hiders",
		h.ringView and state(a).ringWorld and not h.ringWorld
	)
	put(a, -2, 0, -1, -20, -1)
	task.wait(0.8)
	h = state(hunter)
	check(
		"circle: Hider told near, Hunter told only someone",
		state(a).tier >= 1 and h.tier == 1 and state(b).tier == 0,
		`{state(a).tier}/{h.tier}`
	)
	check(
		"near music and pings",
		state(a).music == "near" and heard(a, "NearStinger") == 1 and heard(hunter, "HunterPing") == 1,
		state(a).music
	)
	check("still no Hider drawn when close", state(hunter).baseline == 0)
	put(a, -15, 0, -1, -20, -1)
	task.wait(0.6)
	check("close tier", state(a).tier == 2, state(a).tier)
	put(a, 30, 0, -1, -30, -1)
	task.wait(3)
	check(
		"alert clears",
		state(a).tier == 0 and state(hunter).tier == 0 and state(a).music == "hunt",
		state(a).music
	)

	-- Scan
	tell(hunter, "scan")
	task.wait(0.5)
	h = state(hunter)
	check("scan outlines both Hiders", h.revealed == 2, h.revealed)
	check("scan data is private", state(a).scans == 0 and state(a).revealed == 0)
	check(
		"Hiders are warned",
		state(a).warnings == 1 and heard(a, "ScanWarning") == 1 and heard(hunter, "Scan") == 1
	)
	tell(hunter, "rawScan")
	task.wait(3.2)
	h = state(hunter)
	check("outlines gone after three seconds", h.revealed == 0 and h.baseline == 0, h.revealed)
	check("second scan inside 20s rejected", h.scans == 1)

	-- Gun
	put(a, 10, 0, -1, -20, -1)
	put(b, -10, 0, -14)
	put(hunter, -10, 0, -1, 30, -1)
	task.wait(0.8)
	tell(a, "raw", { "Fire", Vector3.xAxis })
	for _, bad in { Vector3.new(0 / 0, 0, 0), Vector3.new(5, 0, 0), "aim", 7 } do
		tell(hunter, "raw", { "Fire", bad })
		task.wait(0.15)
	end
	tell(hunter, "raw", { "Melee", false })
	tell(hunter, "raw", { "RoomSweep", false })
	task.wait(0.6)
	check("forged, malformed and wrong-weapon attacks ignored", alive() == 2 and state(hunter).shots == 0)
	fireAt(hunter, root(b).Position)
	task.wait(0.5)
	check(
		"a wall blocks the shot",
		alive() == 2 and state(hunter).lastResult == "Miss",
		state(hunter).lastResult
	)
	fireAt(hunter, root(a).Position + Vector3.new(0, 0, 3.6))
	task.wait(0.5)
	check("a wide shot misses", alive() == 2)
	fireAt(hunter, root(a).Position + Vector3.new(0, 0, 1.6))
	task.wait(0.6)
	check(
		"a near miss tags (forgiving hitbox)",
		alive() == 1 and state(hunter).lastResult == "Hit",
		state(hunter).lastResult
	)

	-- Spectating after being tagged
	check(
		"tagged Hider returns to the lobby",
		waitFor(6, function()
			return root(a) and root(a).Position.X > 500
		end)
	)
	check(
		"tagged Hider starts spectating",
		waitFor(8, function()
			return state(a).watching ~= nil
		end)
	)
	local w = state(a)
	check(
		"Hunter first: dark follow view",
		w.watching == `H:{hunter.UserId}`
			and w.watchingRole == "Seeker"
			and w.vision
			and w.cameraType == "Scriptable"
			and w.baseline == 0,
		`{w.watchingRole} {w.cameraType}`
	)
	tell(a, "spectate", 1)
	task.wait(0.8)
	w = state(a)
	check(
		"next goes to the living Hider, normal view",
		w.watching == `H:{b.UserId}` and not w.vision and w.subject == b.Character.Name,
		w.subject
	)
	tell(a, "spectate", 2)
	task.wait(0.8)
	w = state(a)
	check(
		"leaving spectate restores the camera",
		w.watching == nil and w.cameraType == "Custom" and w.subject == a.Character.Name,
		w.subject
	)
	tell(b, "spectate", 0)
	task.wait(0.6)
	check("an active Hider cannot spectate", state(b).watching == nil)

	-- Hold to fire
	put(b, 10, 0, -1, -20, -1)
	put(hunter, -10, 0, -1, -30, -1) -- facing away, so the held fire cannot end the round
	task.wait(0.8)
	local before = state(hunter).shots
	tell(hunter, "hold", 1.5)
	task.wait(0.5)
	local during = state(hunter).shots - before
	task.wait(1)
	check("holding fires repeatedly at the set rate", during >= 4 and during <= 7, during)
	check("releasing stops", state(hunter).shots - before == during)
	put(hunter, -10, 0, -1, 30, -1)
	task.wait(0.8)
	fireAt(hunter, root(b).Position)
	check(
		"tagging everyone ends the round",
		waitFor(4, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1.5)
	h = state(hunter)
	check(
		"Beast wins and gets exactly one win",
		h.outcome == "SeekerWins" and h.wins == 1 and state(b).wins == 0,
		`{h.outcome} {h.wins}`
	)
	check("results music state", h.music == "results", h.music)

	-- ================= four players: Scythe =================
	StudioTestService:AddPlayers(1)
	Profiles.testSetWins(first, 3)
	task.wait(0.5)
	tell(first, "loadout", { "weapon", "Scythe" })
	hunter, hiders = startRound(4, first.Name)
	commonStart(4, "Medium", hunter, hiders)
	check("Scythe locked in for the round", state(hunter).weapon == "Scythe")
	tell(hunter, "loadout", { "weapon", "Gun" })
	release(4)
	check(
		"Hunter holds only the Scythe",
		hunter.Character:FindFirstChild("Scythe") ~= nil
			and hunter.Character:FindFirstChild("TagBlaster") == nil
	)
	check("no weapon change during the round", state(hunter).preferred == "Scythe")
	local c, d, e = hiders[1], hiders[2], hiders[3]
	put(c, -40, 0, 7)
	put(d, 30, 0, 7)
	put(e, -30, 0, -32)
	put(hunter, 0, 0, 7, 40, 7)
	task.wait(11) -- the sweep's first delay
	tell(hunter, "raw", { "Fire", Vector3.xAxis })
	tell(hunter, "raw", { "RoomSweep", false })
	task.wait(0.6)
	check(
		"no gun with the Scythe; a hall cannot be swept",
		alive() == 3 and state(hunter).lastResult == "NoRoom",
		state(hunter).lastResult
	)
	put(c, -5, 0, 7)
	task.wait(0.8)
	tell(hunter, "raw", { "Melee", false })
	task.wait(1)
	check("slash misses someone behind", alive() == 3)
	put(c, 11, 0, 7)
	task.wait(0.8)
	tell(hunter, "raw", { "Melee", false })
	task.wait(1)
	check("slash misses past its reach", alive() == 3)
	put(c, 5, 0, 7)
	task.wait(0.8)
	tell(hunter, "raw", { "Melee", false })
	task.wait(1)
	check("slash tags in front", alive() == 2 and state(hunter).lastResult == "Hit", state(hunter).lastResult)
	-- Sweep the dining room: e next door in the gallery must survive.
	put(d, 50, 0, -16)
	put(e, 24, 0, -10)
	put(hunter, 36, 0, -16, 50, -16)
	task.wait(0.8)
	local warned = heard(e, "SweepCharge")
	tell(hunter, "raw", { "RoomSweep", false })
	task.wait(0.3)
	check(
		"sweep has a warning windup",
		alive() == 2
			and state(hunter).lastResult == "Windup"
			and heard(d, "SweepCharge") == 1
			and heard(e, "SweepCharge") == warned
	)
	task.wait(1)
	check("sweep tags only the Hunter's room", alive() == 1 and Round.activeHiders()[1].player == e, alive())
	tell(hunter, "raw", { "RoomSweep", false })
	put(hunter, 20, 0, -10, 24, -10)
	task.wait(1.2)
	check("sweep cooldown holds", alive() == 1)
	tell(hunter, "raw", { "Melee", false })
	check(
		"last tag ends it",
		waitFor(4, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1.5)
	check("second Hunter win counted once", state(hunter).wins == 4, state(hunter).wins)

	-- ================= five players: two floors, timer, forfeits =================
	StudioTestService:AddPlayers(1)
	settings.HuntSeconds = 75
	Settings.forcedDraw = 100 -- this is the third round: the wheel spins, and lands on 5x
	hunter, hiders = startRound(5, first.Name)
	commonStart(5, "LargerMedium", hunter, hiders)
	tell(hunter, "loadout", { "weapon", "Gun" })
	local late = hiders[4]
	release(5)
	c, d, e = hiders[1], hiders[2], hiders[3]
	-- One Hider directly above the Hunter, one far away.
	put(hunter, -30, 0, 1, 30, 1)
	put(c, -30, 16, 1)
	put(d, 30, 0, 1)
	put(e, 60, 16, 30)
	put(late, -60, 0, -30)
	task.wait(1)
	check("the floor above is not near", state(c).tier == 0 and state(hunter).tier == 0, state(c).tier)
	tell(hunter, "scan")
	task.wait(0.5)
	check("scan outlines all four across both floors", state(hunter).revealed == 4, state(hunter).revealed)
	c.Character.Humanoid.Health = 0
	check(
		"death forfeits",
		waitFor(3, function()
			return alive() == 3
		end)
	)
	task.wait(0.3)
	check("dead Hider leaves the reveal", state(hunter).revealed <= 3)
	check("forfeit can spectate the Hunter", waitFor(10, function()
		return root(c) ~= nil
	end) and tell(c, "spectate", 0))
	task.wait(1)
	check("spectator gets the dark view with no Hiders drawn", state(c).vision and state(c).baseline == 0)
	tell(d, "leave")
	check(
		"leaving forfeits",
		waitFor(15, function()
			return alive() == 2
		end)
	)
	check(
		"final-minute music",
		waitFor(20, function()
			return state(e).music == "final"
		end),
		state(e).music
	)
	check(
		"time runs out",
		waitFor(90, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1.5)
	check(
		"the third round spins the wheel; survivors each get five wins and credits",
		state(e).outcome == "HidersSurvive"
			and state(e).wins == 5
			and state(e).credits == 5
			and state(late).wins == 5
			and state(e).wheel,
		`{state(e).wins}/{state(late).wins}`
	)
	check("Hunter and forfeit get none", state(hunter).wins == 4 and state(c).wins == 0)
	check("final seconds cue once", heard(e, "FinalSeconds") == 1)
	check("spectating ended with the round", state(c).watching == nil and not state(c).vision)

	check(
		"back to waiting",
		waitFor(30, function()
			return phase() ~= "RoundEnd" and phase() ~= "Cleanup"
		end)
	)
	Settings.forcedSeeker = nil
	for _, player in Players:GetPlayers() do
		local s = state(player)
		check(`{player.Name} client log is clean`, #s.errors == 0, table.concat(s.errors, " | "))
	end
end

-- One match of three with the game's real timers, nothing shortened.
local function full()
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.ResultsSeconds =
		15, 20, 180, 8
	local marks = {}
	check(
		"intermission",
		waitFor(120, function()
			return phase() == "Intermission"
		end)
	)
	marks.intermission = os.clock()
	check(
		"hide",
		waitFor(40, function()
			return phase() == "HidePhase"
		end)
	)
	marks.hide = os.clock()
	check(
		"hunt",
		waitFor(40, function()
			return phase() == "HuntPhase"
		end)
	)
	marks.hunt = os.clock()
	task.wait(5)
	for _, player in Players:GetPlayers() do
		local audio = ask:InvokeClient(player, "audio")
		check(
			`{player.Name}: every sound loads`,
			audio.total >= 21 and #audio.missing == 0,
			`{audio.total}, missing: {table.concat(audio.missing, " ")}`
		)
	end
	check(
		"hunt ends",
		waitFor(200, function()
			return phase() == "RoundEnd"
		end)
	)
	marks.stop = os.clock()
	local function near(actual, wanted)
		return math.abs(actual - wanted) < 1.5
	end
	check(
		"intermission lasts 15s",
		near(marks.hide - marks.intermission, 15),
		marks.hide - marks.intermission
	)
	check("hiding lasts 20s", near(marks.hunt - marks.hide, 20), marks.hunt - marks.hide)
	check("the hunt lasts 180s", near(marks.stop - marks.hunt, 180), marks.stop - marks.hunt)
	task.wait(1.5)
	for _, player in Players:GetPlayers() do
		local s = ask:InvokeClient(player, "state")
		check(
			`{player.Name}: {s.role} result`,
			s.outcome == "HidersSurvive" and s.wins == (if s.role == "Hider" then 1 else 0),
			`{s.outcome} {s.wins}`
		)
		check(`{player.Name} client log is clean`, #s.errors == 0, table.concat(s.errors, " | "))
	end
end

task.spawn(function()
	-- This script can run before the game's own server script has started the round machine.
	while not pcall(Round.context) do
		task.wait()
	end
	local ok, err = xpcall(
		if args.mode == "walk"
			then walk
			elseif args.mode == "full" then full
			elseif args.mode == "hud" then hud
			elseif args.mode == "solo" then solo
			else run,
		debug.traceback
	)
	if not ok then
		check("harness ran to the end", false, err)
	end
	finish()
end)
