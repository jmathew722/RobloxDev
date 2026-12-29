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
Settings.forcedRare = 200 -- ordinary trophies unless a check asks for a rare skin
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
	local held = 0
	for _, actor in Round.activeHiders() do
		held += if actor.player.Character.HumanoidRootPart.Anchored then 1 else 0
	end
	print(`[HARNESS] {size}p: {held} still waiting for the house after 1.5 s`)
	check(
		`{size}p: everyone can move once the house has loaded`,
		waitFor(5, function()
			for _, actor in Round.activeHiders() do
				if actor.player.Character.HumanoidRootPart.Anchored then
					return false
				end
			end
			return true
		end)
	)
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
	local rooms, count, places = {}, 0, {}
	for _, hider in hiders do
		local at = root(hider).Position
		local room = MapLayout.roomAt(layout, at.X, at.Y - 1.5, at.Z)
		table.insert(places, `{hider.Name} {if room then room.id else "no room"} {at}`)
		if room and not rooms[room.id] then
			rooms[room.id] = true
			count += 1
		end
	end
	check(`{size}p: Hiders start in different rooms`, count == size - 1, table.concat(places, "; "))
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

-- An inner wall with clear floor on both sides, and the side to stand on.
local function findPanel()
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
	return panel, side
end
local function putBot(bot, x, y, z)
	bot.model.Humanoid:MoveTo(Vector3.new(x, y + 3, z))
	bot.model:PivotTo(CFrame.new(x, y + 3.05, z))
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
	tell(me, "buy", "Fire")
	task.wait(1)
	local s = state(me)
	check(
		"Fist locked at 9 wins, Fire refused at 9 trophies",
		s.preferred == "Gun" and s.trophies == 9 and not s.items.Fire
	)
	Profiles.testSetWins(me, 12, 12)
	task.wait(1)
	tell(me, "buy", "Fire")
	tell(me, "buy", "Fire")
	task.wait(2.5)
	s = state(me)
	check(
		"Fire costs ten trophies once and no lifetime wins",
		s.trophies == 2 and s.wins == 12 and s.items.Fire and Profiles.testStored(me).trophies == 2,
		`{s.wins}/{s.trophies}`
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
			and s.loadout.skin == (if s.passes.Ice == "Owned" then "Ice" else "Fire"),
		`{s.passes.Ice}, wearing {s.loadout.skin}`
	)
	check(
		"the shop tells the truth about Electric",
		if settings.ElectricPassId > 0
			then s.passes.Electric == "NotOwned" or s.passes.Electric == "Owned"
			else s.passes.Electric == "Unavailable",
		s.passes.Electric
	)
	tell(me, "loadout", { "skin", "Fire" })
	check(
		"the shop tells the truth about Ice",
		if settings.IcePassId > 0
			then s.passes.Ice == "NotOwned" or s.passes.Ice == "Owned"
			else s.passes.Ice == "Unavailable",
		s.passes.Ice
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
		return Round.context().deadline - workspace:GetServerTimeNow() < 1.5
	end)
	local moved = 0
	for index, bot in bots do
		moved = math.max(moved, (bot.model.HumanoidRootPart.Position - from[index]).Magnitude)
	end
	check("bots walk to hiding places", moved > 4, string.format("%.1f studs", moved))
	Bots.stop() -- from here the test places them by hand

	local a, b = bots[1], bots[2]
	putBot(a, 30, 0, -1)
	putBot(b, -28, 0, -20)
	waitFor(20, function()
		return phase() == "HuntPhase"
	end)
	task.wait(1)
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
	local panel, side = findPanel()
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
	check("the Beast keeps punching with the Fist", state(me).pose == "Punch", state(me).pose)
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
		s.outcome == "SeekerWins" and s.wins == 12 and s.trophies == 2 and s.multiplier == 3,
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
	tell(me, "buy", "Fire")
	task.wait(0.8)
	s = state(me)
	check(
		"preview equips anything and saves nothing",
		s.loadout.skin == "Ice" and s.trophies == 2 and Profiles.testStored(me).preferences.skin == "Fire",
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
	check("still nothing saved", s.wins == 12 and s.trophies == 2)
	check("client log is clean", #s.errors == 0, table.concat(s.errors, " | "))
end

-- V4 with one person and bots: upgrades, the Admin Room, the dash and the Flamethrower.
local function v4()
	local part = args.part -- shop, dash or flame
	local Bots = require(Services.BotService)
	local Map = require(Services.MapService)
	local Dev = require(Services.DevService)
	settings.HuntSeconds, settings.IntermissionSeconds = 200, 6
	Settings.openPreview = true -- so this passes whoever is running it
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(2)
	local me = Players:GetPlayers()[1]

	if part == "shop" then
		-- Upgrades and the Flamethrower's price
		Profiles.testSetWins(me, 60, 34)
		task.wait(0.4)
		tell(me, "buy", "Flamethrower")
		task.wait(1)
		check(
			"Flamethrower refused at 34 trophies",
			state(me).trophies == 34 and not state(me).items.Flamethrower
		)
		Profiles.testSetWins(me, 60, 46)
		task.wait(3)
		tell(me, "buy", "Flamethrower")
		task.wait(1.5)
		local s = state(me)
		check(
			"Flamethrower costs 35",
			s.trophies == 11 and s.items.Flamethrower == true and s.wins == 60,
			s.trophies
		)
		tell(me, "upgrade", { "speed", 0 })
		tell(me, "upgrade", { "speed", 0 })
		task.wait(1.5)
		s = state(me)
		check(
			"a double click buys one point",
			s.trophies == 6 and s.stats.speed == 1,
			`{s.trophies} {s.stats.speed}`
		)
		tell(me, "upgrade", { "hitbox", 4 })
		tell(me, "upgrade", { "damage", 0 })
		task.wait(1)
		tell(me, "upgrade", { "speed", 1 })
		task.wait(1.5)
		tell(me, "upgrade", { "speed", 2 })
		task.wait(1.5)
		s = state(me)
		check(
			"forged levels do nothing and one trophy buys nothing",
			s.trophies == 1 and s.stats.speed == 2 and s.stats.hitbox == 0,
			`{s.trophies} {s.stats.speed}`
		)
		check(
			"the save agrees",
			Profiles.testStored(me).hunterStats.speed == 2 and Profiles.testStored(me).trophies == 1
		)

		-- The Admin Room
		local lobby = MapLayout.LOBBY
		local function stand(x)
			put(me, lobby.x + x, lobby.y, lobby.z + 9)
			root(me).Anchored = false
		end
		stand(26)
		tell(me, "walk", Vector3.new(lobby.x + 45, 3, lobby.z + 9))
		check(
			"walking up asks for the code",
			waitFor(4, function()
				return state(me).admin
			end)
		)
		task.wait(1.5)
		check("the barrier is solid", root(me).Position.X < lobby.x + 32.5, root(me).Position.X - lobby.x)
		tell(me, "code", "letmein")
		task.wait(0.5)
		check(
			"a developer with the wrong code is refused",
			state(me).adminText == "Incorrect code.",
			state(me).adminText
		)
		tell(me, "code", "admin")
		task.wait(0.6)
		check("the right code opens it", not state(me).admin)
		tell(me, "walk", Vector3.new(lobby.x + 42, 3, lobby.z + 9))
		check(
			"and only then can they walk in",
			waitFor(6, function()
				return root(me).Position.X > lobby.x + 38
			end),
			root(me).Position.X - lobby.x
		)
		task.wait(1)
		tell(me, "press", "MaxPrompt")
		check(
			"the button turns on the preview",
			waitFor(3, function()
				return Dev.isPreviewing(me)
			end)
		)
		task.wait(0.5)
		s = state(me)
		check(
			"everything is unlocked and nothing is saved",
			s.preview and s.trophies == 1 and s.stats.speed == 2
		)
		tell(me, "upgrade", { "speed", 2 })
		task.wait(0.5)
		check("a preview spends nothing", Profiles.testStored(me).trophies == 1)
		check("client log is clean", #state(me).errors == 0, table.concat(state(me).errors, " | "))
		return
	end

	Profiles.testSetWins(me, 60, 1)
	Dev.announce(
		me,
		Dev.set(me, true, function()
			return true
		end)
	)
	task.wait(0.5)
	local s
	for _, choice in
		{
			{ "weapon", if part == "dash" then "Scythe" else "Flamethrower" },
			{ "circle", "Boost" },
			{ "ability", "Wallbreaker" },
			{ "skin", "Electric" },
		}
	do
		tell(me, "loadout", choice)
		task.wait(0.4)
	end

	local function start()
		tell(me, "role", "Beast")
		check(
			"round starts",
			waitFor(60, function()
				return phase() == "HuntPhase"
			end)
		)
		task.wait(1)
		Bots.stop()
		return Round.activeHiders()
	end
	tell(me, "bots", 1)
	task.wait(0.4)
	tell(me, "bots", 1)
	local bots = start()
	local a, b = bots[1], bots[2]
	check(
		"preview stats are the highest: speed and sight",
		math.abs(me.Character.Humanoid.WalkSpeed - 19.125) < 0.01 and state(me).range == 90,
		`{me.Character.Humanoid.WalkSpeed} {state(me).range}`
	)
	check("the Electric costume", me.Character.Outfit:GetAttribute("Skin") == "Electric")

	local function face(x, z, lookX, lookZ)
		tell(me, "look", Vector3.new(lookX - x, 0, lookZ - z))
		put(me, x, 0, z, lookX, lookZ)
		task.wait(0.5)
		root(me).Anchored = false
		task.wait(0.1)
	end
	local panel, side = findPanel()
	local middle = (panel.lo + panel.hi) / 2
	local function off(distance)
		local x, z = middle, panel.line + side * distance
		if panel.axis == "z" then
			x, z = z, x
		end
		return x, z
	end

	if part == "dash" then
		-- The dash
		putBot(a, 30, 0, -1)
		putBot(b, -28, 0, -20)
		face(-20, -1, 30, -1)
		local from = root(me).Position
		tell(me, "raw", { "Dash", false })
		local first = os.clock()
		task.wait(0.15)
		check("the dash pose plays", state(me).pose == "Dash", state(me).pose)
		tell(me, "ability")
		task.wait(0.7)
		local length = (root(me).Position - from).Magnitude
		check("a dash goes 10 to 12 studs", length > 9.8 and length < 12.05, string.format("%.1f", length))
		check("no Wallbreaker mid-dash", me.Character.Humanoid.WalkSpeed < 30)
		from = root(me).Position
		while os.clock() - first < 1.8 do
			tell(me, "raw", { "Dash", false })
			task.wait(0.2)
		end
		check("no second dash inside two seconds", (root(me).Position - from).Magnitude < 1)
		waitFor(2, function()
			return os.clock() - first > 2.15
		end)
		tell(me, "raw", { "Dash", false })
		task.wait(0.8)
		check("ready again after two", (root(me).Position - from).Magnitude > 9)

		local nx, nz = off(5)
		local fx, fz = off(-4)
		putBot(b, fx, 0, fz)
		task.wait(1.2)
		face(nx, nz, fx, fz)
		tell(me, "raw", { "Dash", false })
		task.wait(1)
		local at = root(me).Position
		local depth = ((if panel.axis == "x" then at.Z else at.X) - panel.line) * side
		check(
			"a wall stops the dash, and nobody behind it is tagged",
			depth > 0.4 and alive() == 2,
			string.format("%.1f", depth)
		)
		putBot(b, -28, 0, -20)
		putBot(a, -12, 0, -1)
		task.wait(1.2)
		face(-20, -1, 30, -1)
		tell(me, "raw", { "Dash", false })
		task.wait(1)
		check("a dash tags on contact", alive() == 1 and state(me).lastResult == "Hit", state(me).lastResult)
		putBot(b, -12, 0, -1)
		task.wait(1.2)
		face(-20, -1, 30, -1)
		tell(me, "raw", { "Dash", false })
		check(
			"the last one ends the round",
			waitFor(3, function()
				return phase() == "RoundEnd"
			end)
		)
		return
	end

	local function action()
		return me.Character and me.Character:GetAttribute("BeastAction")
	end
	check("the tank shows ready", state(me).energy == "Ready — hold to charge", state(me).energy)
	putBot(a, -12, 0, -1)
	putBot(b, -28, 0, -20)
	face(-20, -1, 30, -1)
	root(me).Anchored = true
	task.spawn(tell, me, "hold", 2)
	task.wait(1)
	check("holding charges", action() == "Charging" and state(me).pose == "FlameCharging", state(me).energy)
	tell(me, "ability")
	task.wait(0.4)
	check("no Wallbreaker while charging", me.Character.Humanoid.WalkSpeed < 30)
	task.wait(1.2)
	check("letting go early costs nothing", action() == nil and alive() == 2, action())
	-- One long hold: three seconds, three seconds, five seconds, then nothing until pressed again.
	task.spawn(tell, me, "hold", 13)
	local marks = {}
	for _, step in { "Charging", "Firing", "Recharging", "Ready" } do
		waitFor(7, function()
			return (action() or "Ready") == step
		end)
		marks[step] = os.clock()
		if step == "Firing" then
			task.wait(0.15)
			check("nobody burns at once", alive() == 2)
			task.wait(0.9)
			check("a Hider in the flame is tagged", alive() == 1, alive())
		end
	end
	local function took(one, two)
		return marks[two] - marks[one]
	end
	check(
		"three seconds to charge",
		math.abs(took("Charging", "Firing") - 3) < 0.25,
		took("Charging", "Firing")
	)
	check(
		"three seconds of flame",
		math.abs(took("Firing", "Recharging") - 3) < 0.25,
		took("Firing", "Recharging")
	)
	check(
		"five seconds to recharge",
		math.abs(took("Recharging", "Ready") - 5) < 0.25,
		took("Recharging", "Ready")
	)
	task.wait(1)
	check("still holding does not start again", action() == nil, action())
	task.wait(1.5)
	-- Burning through a wall
	local nx, nz = off(5)
	local fx, fz = off(-20)
	face(nx, nz, fx, fz)
	root(me).Anchored = true
	tell(me, "hold", 6.6)
	local gone = Map.brokenGroups()
	check(
		"the flame burns through inner walls, six at most",
		#gone >= 1 and #gone <= 6,
		table.concat(gone, " ")
	)
	check("the outlines lose them too", state(me).broken == #gone, `{state(me).broken}/{#gone}`)
	putBot(b, -12, 0, -1)
	task.wait(5.5)
	face(-20, -1, 30, -1)
	root(me).Anchored = true
	task.spawn(tell, me, "hold", 5)
	check(
		"the flame can end the round",
		waitFor(6, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1)
	s = state(me)
	check("a preview round saves nothing", s.wins == 60 and s.trophies == 1)
	waitFor(20, function()
		return phase() ~= "RoundEnd"
	end)
	Dev.set(me, false, function()
		return true
	end)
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
	-- The Admin Room: test players are nobody's developer, so even the right code is refused.
	local gate = MapLayout.LOBBY
	put(first, gate.x + 30, gate.y, gate.z + 9)
	check(
		"walking up to the Admin Room asks for a code",
		waitFor(3, function()
			return state(first).admin
		end)
	)
	tell(first, "code", "admin")
	task.wait(0.6)
	check(
		"an ordinary player with the right code is refused",
		state(first).adminText == "Access denied.",
		state(first).adminText
	)
	put(first, gate.x + 45, gate.y, gate.z + 9)
	check(
		"getting inside another way puts them back",
		waitFor(3, function()
			return root(first).Position.X < gate.x + 20
		end),
		tostring(root(first).Position)
	)
	root(first).Anchored = false
	tell(first, "press", "MaxPrompt")
	task.wait(0.4)
	check("and nothing is previewed", not require(Services.DevService).isPreviewing(first))
	tell(first, "loadout", { "weapon", "Scythe" })
	task.wait(1)
	check("locked Scythe cannot be chosen", state(first).preferred == "Gun")

	Settings.forcedRare = 3 -- Electric for this round's winner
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
	tell(hunter, "raw", { "Dash", false })
	tell(hunter, "raw", { "RoomSweep", false })
	tell(hunter, "rawFlame", Vector3.xAxis)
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
	check("holding fires repeatedly at the set rate", during >= 4 and during <= 5, during)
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
	check(
		"a rare Electric skin replaces the trophy, never the win",
		h.trophies == 0 and h.items.Electric == true and h.card == "ELECTRIC BEAST UNLOCKED",
		`{h.trophies} {h.card}`
	)
	check(
		"the loser is not told about a draw",
		state(b).card == "BEAST WINS" and state(b).trophies == 0,
		state(b).card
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
	local function dash(x, z, lookX, lookZ)
		tell(hunter, "look", Vector3.new(lookX - x, 0, lookZ - z))
		put(hunter, x, 0, z, lookX, lookZ)
		task.wait(0.6)
		root(hunter).Anchored = false
		tell(hunter, "raw", { "Dash", false })
		task.wait(1)
	end
	put(c, -5, 0, 7)
	task.wait(1.5)
	dash(0, 7, 40, 7)
	check("a dash misses someone behind", alive() == 3)
	put(c, 8, 0, 7)
	task.wait(1.5)
	dash(0, 7, 40, 7)
	check(
		"a dash tags whoever it runs into",
		alive() == 2 and state(hunter).lastResult == "Hit",
		state(hunter).lastResult
	)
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
	put(hunter, 18, 0, -10, 24, -10)
	task.wait(1.2)
	check("sweep cooldown holds", alive() == 1)
	dash(18, -10, 24, -10)
	check(
		"last tag ends it",
		waitFor(4, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1.5)
	check("second Hunter win counted once", state(hunter).wins == 4, state(hunter).wins)
	check("the same rare skin again pays trophies", state(hunter).trophies == 4, state(hunter).trophies)
	Settings.forcedRare = 1 -- Ice for every winner of the next round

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
		"the third round spins the wheel; survivors each get five wins and an Ice skin",
		state(e).outcome == "HidersSurvive"
			and state(e).wins == 5
			and state(e).trophies == 0
			and state(e).items.Ice == true
			and state(late).items.Ice == true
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

-- One person as the Beast against 2, 3 or 4 bots: do the bots really move, hide, flee and recover?
-- Every number is taken from positions on the server.
local function bots()
	local Bots = require(Services.BotService)
	local count = args.count or 2
	settings.HideSeconds, settings.HuntSeconds = 20, args.seconds or 60
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1)
	local me = Players:GetPlayers()[1]
	for _ = 1, count do
		tell(me, "bots", 1)
		task.wait(0.3)
	end
	tell(me, "role", "Beast")
	check(`the person is the Beast against {count} bots`, waitFor(60, function()
		return phase() == "HidePhase"
	end) and Round.hunter().player == me and Bots.count() == count)
	local logs = {}
	for _, bot in Round.activeHiders() do
		local at = bot.model.HumanoidRootPart.Position
		logs[bot] = { start = at, last = at, first = nil, hide = 0, hunt = 0, still = 0, longest = 0 }
	end
	local began = os.clock()
	local function sample(kind)
		for bot, log in logs do
			local part = bot.model and bot.model:FindFirstChild("HumanoidRootPart")
			if part and Round.statusOf(bot) == "Active" then
				local step = (part.Position - log.last).Magnitude
				log.last = part.Position
				log[kind] += step
				if not log.first and (part.Position - log.start).Magnitude >= 8 then
					log.first = os.clock() - began
				end
				log.still = if step < 0.4 then log.still + 0.25 else 0
				if kind == "hunt" then
					log.longest = math.max(log.longest, log.still)
				end
			end
		end
	end
	while phase() == "HidePhase" do
		sample("hide")
		task.wait(0.25)
	end
	put(me, 0, 0, 200) -- out of the way, so nobody is chased
	local stop = os.clock() + settings.HuntSeconds - 5
	while phase() == "HuntPhase" and os.clock() < stop do
		sample("hunt")
		task.wait(0.25)
	end
	for bot, log in logs do
		local text = string.format(
			"first 8 studs at %.1f s, hide %.0f studs, hunt %.0f studs, longest still in the hunt %.1f s",
			log.first or -1,
			log.hide,
			log.hunt,
			log.longest
		)
		check(`{bot.key} starts moving within 10 s`, log.first ~= nil and log.first <= 10, text)
		check(`{bot.key} keeps changing place during the hunt`, log.hunt >= 20 and log.longest <= 12, text)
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
			elseif args.mode == "v4" then v4
			elseif args.mode == "bots" then bots
			else run,
		debug.traceback
	)
	if not ok then
		check("harness ran to the end", false, err)
	end
	finish()
end)
