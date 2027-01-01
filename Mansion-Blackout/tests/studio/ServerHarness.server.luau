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
-- These were written with round speeds; the ones the game ships are used by every other test, V12's included.
if table.find({ "solo", "v4", "bots", "taunts", "fields", "zones", "v8", "v9", "v10", "v11" }, args.mode) then
	settings.HiderWalkSpeed, settings.SeekerWalkSpeed = 16, 17
end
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
-- Something to read afterwards that is neither right nor wrong.
local function info(...)
	local text = table.concat({ ... }, " ")
	table.insert(lines, `INFO {text}`)
	print("[HARNESS]", text)
end
-- What the client logged, without the assets that Studio could not fetch because nobody is signed in to it.
local function faults(list)
	local real = {}
	for _, text in list do
		if
			not string.find(text, "Authentication required")
			and not string.find(text, "failed to load, assetId")
			and not string.find(text, "Context.StarterScript", 1, true) -- Roblox's own menus
			and not string.find(text, "No asset content representation", 1, true) -- a new material Roblox is still packing
			and not string.find(text, "Place universe not found", 1, true) -- pictures need a published game; this copy has none
			and not string.find(text, "Request must have a PlaceId set", 1, true)
		then
			table.insert(real, text)
		end
	end
	return real
end
local function finish()
	local passed = 0
	for _, text in lines do
		passed += if string.sub(text, 1, 4) == "PASS" then 1 else 0
	end
	table.insert(lines, `{passed} passed, {failures} failed`)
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

-- A person's own avatar: not a costume, and not the blocky figure in its plain colours.
local function ownAvatar(character)
	return character:GetAttribute("Costume") == nil
		and character:FindFirstChild("Outfit") == nil
		and character:FindFirstChildOfClass("Humanoid") ~= nil
		and not plainFigure(character)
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
-- The ends of the house that is standing now.
local function houseBox()
	local box = { x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge }
	for _, room in require(Services.MapService).layout.rooms do
		if not room.sealed then
			box.x0, box.x1 = math.min(box.x0, room.x0), math.max(box.x1, room.x1)
			box.z0, box.z1 = math.min(box.z0, room.z0), math.max(box.z1, room.z1)
		end
	end
	return box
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
	check("in the lobby people wear their own avatar", ownAvatar(me.Character))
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
	check(
		"only marked pieces break",
		protected and not Map.breakGroup("floor") and #broken <= settings.WallbreakerMaxBreaks
	)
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
		"the Beast has their own avatar again",
		waitFor(5, function()
			return root(me) and ownAvatar(me.Character)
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
		far > 25 or alive() == 0, -- unless it has found everybody before it got that far
		string.format("%.0f studs, longest pause %.1f s, %d left", far, stillest, alive())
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
	check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
end

-- V4 with one person and bots: upgrades, the Admin Room, the dash and the Flamethrower.
local function v4()
	local part = args.part -- shop, dash, flame or touch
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
		check(
			"client log is clean",
			#faults(state(me).errors) == 0,
			table.concat(faults(state(me).errors), " | ")
		)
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
	-- Bots roam now, and one inside the Boost circle would rightly speed the Beast up.
	putBot(a, -12, 0, -3)
	putBot(b, -12, 0, -1) -- well past the 21 studs at which one who was inside counts as gone
	waitFor(3, function() -- until the last of them has left the circle
		return me.Character.Humanoid.WalkSpeed < 20
	end)
	check(
		"preview stats are the highest: speed and sight",
		math.abs(me.Character.Humanoid.WalkSpeed - 19.125) < 0.01 and state(me).range == 90,
		`{me.Character.Humanoid.WalkSpeed} {state(me).range} {root(me).Position} {a.model:GetPivot().Position} {b.model:GetPivot().Position}`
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
		putBot(a, -28, 0, -16)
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
		check(
			"a dash goes 22 studs, twice what it did",
			length > 20.5 and length < 23.6,
			string.format("%.1f", length)
		)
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
		check("ready again after two", (root(me).Position - from).Magnitude > 15)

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

	if part == "touch" then
		coroutine.yield() -- a hunt with the Flamethrower, to try by hand; stays up until you press Stop
	end
	local function action()
		return me.Character and me.Character:GetAttribute("BeastAction")
	end
	check("the bar shows ready", state(me).energy == "HOLD TO CHARGE", state(me).energy)
	putBot(a, -12, 0, -1)
	putBot(b, -28, 0, -20)
	face(-20, -1, 30, -1)
	root(me).Anchored = true
	task.spawn(tell, me, "hold", 1.6)
	task.wait(0.8)
	check("holding charges", action() == "Charging" and state(me).pose == "FlameCharging", state(me).energy)
	tell(me, "ability")
	task.wait(0.4)
	check("no Wallbreaker while charging", me.Character.Humanoid.WalkSpeed < 30)
	task.wait(1.2)
	check("letting go early costs nothing", action() == nil and alive() == 2, action())
	-- One long hold: two seconds, seven seconds, then nothing until it is let go and pressed again.
	task.spawn(tell, me, "hold", 13)
	local marks = {}
	for _, step in { "Charging", "Firing", "Spent" } do
		waitFor(9, function()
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
		"two seconds to charge",
		math.abs(took("Charging", "Firing") - 2) < 0.15,
		took("Charging", "Firing")
	)
	check("seven seconds of flame", math.abs(took("Firing", "Spent") - 7) < 0.15, took("Firing", "Spent"))
	task.wait(1)
	check(
		"still holding does not start again",
		action() == "Spent" and state(me).energy == "RELEASE TO RECHARGE",
		state(me).energy
	)
	check(
		"letting go is all it takes",
		waitFor(5, function()
			return action() == nil
		end)
	)
	task.wait(0.4)
	-- Walls stay, however long the flame is on them.
	local nx, nz = off(5)
	local fx, fz = off(-20)
	face(nx, nz, fx, fz)
	root(me).Anchored = true
	tell(me, "hold", 6)
	local walls = 0
	for _, id in Map.brokenGroups() do
		walls += if string.sub(id, 1, 1) == "W" then 1 else 0
	end
	check("the flame never takes a wall", walls == 0, walls)
	task.wait(3)
	check(
		"the outlines agree on what is gone",
		state(me).broken == #Map.brokenGroups(),
		`{state(me).broken}/{#Map.brokenGroups()}`
	)
	putBot(b, -12, 0, -1)
	task.wait(1)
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
	check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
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
	check("second scan inside 10s rejected", h.scans == 1)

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
	task.wait(0.6)
	fireAt(hunter, root(a).Position + Vector3.new(0, 0, 3.6))
	task.wait(1.1)
	check("a wide shot misses", alive() == 2)
	fireAt(hunter, root(a).Position + Vector3.new(0, 0, 1.3))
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
	tell(hunter, "hold", 3.5)
	task.wait(0.5)
	local during = state(hunter).shots - before
	task.wait(1)
	check("holding fires repeatedly at the set rate", during == 4, during)
	check("releasing stops", state(hunter).shots - before == during)
	put(hunter, -10, 0, -1, 30, -1)
	task.wait(1)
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
		check(
			`{player.Name} client log is clean`,
			#faults(s.errors) == 0,
			table.concat(faults(s.errors), " | ")
		)
	end
end

-- One match of three with the game's real timers, nothing shortened.
local function full()
	local real = require(ReplicatedStorage.Shared.Config) -- the clocks people will play with
	for _, name in { "IntermissionSeconds", "HideSeconds", "HuntSeconds", "ResultsSeconds" } do
		settings[name] = real[name]
	end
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
	check("hiding lasts 10s", near(marks.hunt - marks.hide, 10), marks.hunt - marks.hide)
	check("the hunt lasts 180s", near(marks.stop - marks.hunt, 180), marks.stop - marks.hunt)
	task.wait(1.5)
	for _, player in Players:GetPlayers() do
		local s = ask:InvokeClient(player, "state")
		check(
			`{player.Name}: {s.role} result`,
			s.outcome == "HidersSurvive" and s.wins == (if s.role == "Hider" then 1 else 0),
			`{s.outcome} {s.wins}`
		)
		check(
			`{player.Name} client log is clean`,
			#faults(s.errors) == 0,
			table.concat(faults(s.errors), " | ")
		)
	end
end

-- Taunt Roles and challenges, one person and two bots standing where they are put.
local function taunts()
	local part = args.part -- shop, shout, extract, late, angel, shield, duel
	local Bots = require(Services.BotService)
	local Movement = require(Services.MovementService)
	local Detection = require(Services.DetectionService)
	local Taunt = require(Services.TauntService)
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds = 4, 3, args.seconds or 100
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(2)
	local me = Players:GetPlayers()[1]
	local myKey = `H:{me.UserId}`
	local function clean()
		local s = state(me)
		check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
	end

	if part == "shop" then
		for _, spec in { { "ShoutSlap", 5 }, { "Angel", 10 }, { "Extractor", 40 } } do
			Profiles.testSetWins(me, 60, spec[2] - 1)
			task.wait(1.2)
			tell(me, "buy", spec[1])
			task.wait(1.2)
			local s = state(me)
			check(
				`{spec[1]} refused at {spec[2] - 1}`,
				s.trophies == spec[2] - 1 and not s.items[spec[1]],
				s.trophies
			)
			tell(me, "loadout", { "taunt", spec[1] })
			task.wait(0.5)
			check(`{spec[1]} cannot be equipped unowned`, state(me).loadout.taunt == "NoTaunt")
		end
		Profiles.testSetWins(me, 60, 55)
		task.wait(1.2)
		for _, id in { "ShoutSlap", "Angel", "Extractor" } do
			tell(me, "buy", id)
			tell(me, "buy", id)
			task.wait(2.5)
		end
		local s = state(me)
		check(
			"55 trophies buy all three, once each",
			s.trophies == 0 and s.items.ShoutSlap and s.items.Angel and s.items.Extractor,
			s.trophies
		)
		check("lifetime wins unchanged", s.wins == 60, s.wins)
		check("the save agrees", Profiles.testStored(me).trophies == 0)
		tell(me, "loadout", { "taunt", "Angel" })
		task.wait(0.4)
		tell(me, "loadout", { "taunt", "ShoutSlap" })
		task.wait(0.4)
		check("one equipped at a time", state(me).loadout.taunt == "ShoutSlap")
		tell(me, "loadout", { "taunt", "NoTaunt" })
		task.wait(0.4)
		check("None can be chosen", state(me).loadout.taunt == "NoTaunt")
		tell(me, "wild")
		tell(me, "wild")
		task.wait(1.2)
		local wild = state(me).challenges.wild
		check(
			"Call of the Wild starts once, by hand",
			wild.state == "Active" and wild.streak == 0 and wild.attempt == 1,
			wild.attempt
		)
		clean()
		return
	end

	if part == "duel" then
		local Duel = require(Services.DuelService)
		local before = state(me)
		tell(me, "duel", "Start")
		tell(me, "duel", "Start")
		check(
			"the duel opens without owning any role",
			waitFor(8, function()
				return state(me).duel ~= nil
			end)
		)
		local session = Duel.session(me)
		check(
			"one robot, in a hall of its own",
			session ~= nil and #workspace.Bots:GetChildren() == 1 and root(me).Position.X < -900
		)
		check(
			"out of the lobby's count",
			waitFor(1.5, function()
				return state(me).ready == 0
			end),
			state(me).ready
		)
		check("nobody moves during the countdown", session.duel.state == "Countdown" and root(me).Anchored)
		check(
			"the fight starts",
			waitFor(5, function()
				return session.duel.state == "Fight"
			end)
		)
		task.wait(0.3)
		local s = state(me)
		check("only PUNCH, and no menus", s.buttons == "RoleB" and not s.menus, s.buttons)
		tell(me, "rawScan")
		tell(me, "raw", { "Fire", Vector3.xAxis })
		check(
			"standing in the open loses",
			waitFor(60, function()
				if session.duel.state == "Fight" and session.robot.model then
					local at = session.robot.model.HumanoidRootPart
					put(
						me,
						at.Position.X + at.CFrame.LookVector.X * 9,
						session.origin.Y,
						at.Position.Z + at.CFrame.LookVector.Z * 9
					)
				end
				return session.duel.state == "Lost"
			end),
			session.duel.reason
		)
		task.wait(0.4)
		check("and says so", state(me).duelTitle == "CHALLENGE FAILED", state(me).duelTitle)
		check("nothing earned", not state(me).challenges.king)
		tell(me, "duel", "Retry")
		check(
			"Retry opens a fresh one",
			waitFor(12, function()
				local now = Duel.session(me)
				return now ~= nil and now ~= session and now.duel.state == "Fight"
			end)
		)
		session = Duel.session(me)
		check("one hall at a time", #workspace.Bots:GetChildren() == 1)
		-- Circle it, never standing still for as long as it takes to aim, and punch whenever ready.
		local swings, turn, punchAt = 0, 0, 0
		while session.duel.state == "Fight" and swings < 40 do
			local body = session.robot.model and session.robot.model:FindFirstChild("HumanoidRootPart")
			if not body then
				break
			end
			turn += math.pi / 2
			local offset = Vector3.new(math.cos(turn), 0, math.sin(turn)) * 3.4
			local at = body.Position + offset
			root(me).Anchored = false
			me.Character:PivotTo(
				CFrame.lookAt(
					Vector3.new(at.X, root(me).Position.Y, at.Z),
					Vector3.new(body.Position.X, root(me).Position.Y, body.Position.Z)
				)
			)
			task.wait(0.12)
			if os.clock() >= punchAt then
				punchAt = os.clock() + 0.68
				tell(me, "key", "RoleB")
				swings += 1
			end
			task.wait(0.16)
		end
		check(
			"ten punches win, past the usual three",
			session.duel.state == "Won" and session.duel.health == 0,
			`{session.duel.state} after {swings}`
		)
		task.wait(1.5)
		s = state(me)
		check(
			"King's Challenge saved for good",
			s.challenges.king
				and Profiles.testStored(me).challenges.king == true
				and s.duelTitle == "THE KING FALLS",
			s.duelTitle
		)
		check("and nothing else", s.wins == before.wins and s.trophies == before.trophies)
		tell(me, "duel", "Return")
		check(
			"back in the lobby with the own avatar",
			waitFor(10, function()
				return root(me)
					and root(me).Position.X > 500
					and state(me).duel == nil
					and ownAvatar(me.Character)
			end)
		)
		check("the hall is gone", #workspace.Bots:GetChildren() == 0 and Duel.session(me) == nil)
		task.wait(1)
		s = state(me)
		check("lobby controls are back", s.menus and s.buttons == "" and s.ready == 1, s.buttons)
		clean()
		return
	end

	local role = if part == "shout"
		then "ShoutSlap"
		elseif part == "extract" or part == "late" then "Extractor"
		else "Angel"
	Profiles.testSetWins(me, 0, 40)
	task.wait(1)
	tell(me, "buy", role)
	task.wait(1.5)
	tell(me, "loadout", { "taunt", role })
	tell(me, "bots", 1)
	task.wait(0.4)
	tell(me, "bots", 1)
	task.wait(0.4)
	if part == "shield" then
		tell(me, "bots", 1)
		task.wait(0.4)
	end
	tell(me, "role", "Hider")
	check("hiding with a bot Beast", waitFor(40, function()
		return phase() == "HidePhase"
	end) and Round.hunter().player == nil)
	task.wait(1)
	local s = state(me)
	check("own avatar while hiding", ownAvatar(me.Character))
	check("nothing on screen while hiding", s.buttons == "" and not s.menus, s.buttons)
	waitFor(12, function()
		return phase() == "HuntPhase"
	end)
	Bots.stop() -- at once, or the Beast bot may catch somebody first
	task.wait(0.4)
	local beast = Round.hunter()
	local mate
	for _, actor in Round.activeHiders() do
		if not actor.player then
			mate = actor
		end
	end
	local function speed()
		return me.Character.Humanoid.WalkSpeed
	end
	local function revealed()
		return table.concat(Detection.revealed(workspace:GetServerTimeNow()), " ")
	end
	putBot(beast, -20, 0, -1)
	putBot(mate, -28, 0, -20)
	put(me, 30, 0, -1, -20, -1)
	root(me).Anchored = false
	task.wait(0.5)

	if part == "shout" then
		check(
			"two buttons and nothing else",
			state(me).buttons == "RoleA RoleB" and not state(me).menus,
			state(me).buttons
		)
		check("base speed", speed() == 16, speed())
		tell(me, "key", "RoleA")
		waitFor(1, function()
			return speed() == 32
		end)
		local kit = state(me).roleState
		local began = kit.screamUntil - 4
		local function at(seconds)
			task.wait(began + seconds - workspace:GetServerTimeNow())
		end
		check("a scream doubles the speed", speed() == 32, speed())
		check("and shows only the screamer", revealed() == myKey, revealed())
		at(2.85)
		check("still seen at 2.85 s", revealed() == myKey, revealed())
		at(3.1)
		check("unseen after 3 s, still fast", revealed() == "" and speed() == 32, revealed())
		Movement.freeze(myKey, workspace:GetServerTimeNow() + 0.4)
		task.wait(0.15)
		check("a freeze wins", speed() == 0 and root(me).Anchored, speed())
		at(3.7)
		check("thawed into what is left of the sprint", speed() == 32, speed())
		at(3.93)
		check("still fast just before 4 s", speed() == 32, speed())
		at(4.08)
		check("back to walking after 4 s", speed() == 16, speed())
		tell(me, "key", "RoleA")
		task.wait(0.3)
		check("the cooldown holds", speed() == 16)

		-- Punches
		local function punchFrom(x, z, lookX, lookZ)
			put(me, x, 0, z, lookX, lookZ)
			task.wait(0.35)
			tell(me, "key", "RoleB")
			task.wait(0.7)
		end
		punchFrom(-12, -1, -20, -1)
		check("too far away: no damage", Round.beastHealth() == 10, Round.beastHealth())
		local panel, side = findPanel()
		local middle = (panel.lo + panel.hi) / 2
		local function off(distance)
			local x, z = middle, panel.line + side * distance
			if panel.axis == "z" then
				x, z = z, x
			end
			return x, z
		end
		local bx, bz = off(-2.5)
		local px, pz = off(2)
		putBot(beast, bx, 0, bz)
		task.wait(0.3)
		punchFrom(px, pz, bx, bz)
		check(
			"through a wall: no damage, no punch used",
			Round.beastHealth() == 10 and state(me).roleState.punches == 0
		)
		putBot(beast, -20, 0, -1)
		task.wait(0.5) -- let the body settle, so that only a punch could move it
		for count, look in { { -20, -1 }, { 0, -1 }, { -16, 20 }, { -16, -20 }, { -20, 6 } } do
			-- Straight at it, with the back to it, and to either side: it lands all the same, once.
			local was = beast.model.HumanoidRootPart.Position
			punchFrom(-16, -1, look[1], look[2])
			check(
				`punch {count} lands without aiming`,
				Round.beastHealth() == 10 - count,
				Round.beastHealth()
			)
			check(
				`and {5 - count} are left to use`,
				state(me).roleState.punches == count,
				state(me).roleState.punches
			)
			local moved = (beast.model.HumanoidRootPart.Position - was).Magnitude
			check("nobody is pulled along", moved < 1, moved)
		end
		check(
			"said once under the crosshair",
			string.find(state(me).feedback, "HIT") ~= nil or state(me).roleState.punches == 5,
			state(me).feedback
		)
		punchFrom(-16, -1, -20, -1)
		for more = 1, 6 do
			tell(
				me,
				"rawRole",
				{ Round.context().roundId, state(me).roleState.revision, 9990 + more, "Punch", false }
			)
		end
		task.wait(0.9)
		check(
			"a sixth does nothing, however often it is sent",
			Round.beastHealth() == 5 and state(me).roleState.punches == 5,
			Round.beastHealth()
		)
		tell(me, "rawRole", { Round.context().roundId, state(me).roleState.revision, 10001, "Alert", false })
		tell(me, "rawRole", { Round.context().roundId, 99, 10002, "Scream", false })
		tell(me, "rawRole", { 5, "x", 0 / 0, {}, "bad" })
		task.wait(0.3)
		check(
			"another role's action and stale packets do nothing",
			state(me).role == "Hider" and speed() == 16
		)
		waitFor(20, function()
			return workspace:GetServerTimeNow() > state(me).roleState.screamReadyAt + 0.1
		end)
		-- The packets above used up the sequence numbers a real button would send next.
		tell(me, "rawRole", { Round.context().roundId, state(me).roleState.revision, 20000, "Scream", false })
		task.wait(0.4)
		local screaming = speed() == 32 and revealed() == myKey
		Round.tagMany(beast, { { key = myKey } })
		task.wait(0.5)
		check(
			"caught while screaming: no sprint, outline or buttons left",
			screaming and speed() == 16 and revealed() == "" and state(me).buttons == "",
			`{screaming} {speed()} {revealed()} {state(me).buttons}`
		)
		clean()
		return
	end

	if part == "extract" or part == "late" then
		check("one button", state(me).buttons == "RoleA", state(me).buttons)
		local function face()
			put(me, -8, 0, -1, -20, -1)
			tell(me, "aimAt", Vector3.new(-20, 3, -1))
			task.wait(0.35)
		end
		putBot(beast, -20, 0, -1)
		task.wait(0.4)
		face()
		tell(me, "key", { "RoleA", 0.6 })
		task.wait(0.2)
		s = state(me)
		check(
			"first press only aims",
			s.roleState.injector.state == "Aiming" and s.buttons == "RoleA RoleB",
			s.roleState.injector.state
		)
		tell(me, "key", "RoleA")
		task.wait(0.3)
		check("AIM again puts it away", state(me).roleState.injector.state == "Stowed")
		-- A wall in the way
		local panel, side = findPanel()
		local function off(distance)
			local x, z = (panel.lo + panel.hi) / 2, panel.line + side * distance
			if panel.axis == "z" then
				x, z = z, x
			end
			return x, z
		end
		local bx, bz = off(-2.5)
		local px, pz = off(2.5)
		putBot(beast, bx, 0, bz)
		put(me, px, 0, pz, bx, bz)
		tell(me, "aimAt", Vector3.new(bx, 3, bz))
		task.wait(0.35)
		tell(me, "key", "RoleA")
		task.wait(0.35)
		tell(me, "key", "RoleB")
		task.wait(1.2)
		s = state(me)
		check(
			"a wall stops the syringe",
			s.roleState.injector.hits == 0 and s.roleState.injector.state ~= "Aiming",
			`{s.roleState.injector.hits} {s.roleState.injector.state}`
		)
		putBot(beast, -20, 0, -1)
		task.wait(0.4)
		local hits = 0
		for attempt = 1, 3 do
			face()
			tell(me, "key", "RoleA")
			task.wait(0.3)
			tell(me, "aimAt", Vector3.new(-20, 3, -1))
			task.wait(0.05)
			local a = state(me)
			print(
				"[HARNESS] aim",
				a.aim[1],
				a.aim[2],
				"look",
				a.look,
				"beast",
				beast.model.HumanoidRootPart.Position,
				a.roleState.injector.state
			)
			if attempt == 3 and part == "late" then
				tell(me, "key", "RoleB")
				Round.tagMany(beast, { { key = myKey } }) -- while the syringe is in the air
				task.wait(1.5)
				s = state(me)
				check(
					"caught before it lands: no Mini Beast, and the seat stays free",
					s.role ~= "Mini" and s.status == "Eliminated" and not Round.miniClaimed(),
					`{s.role} {s.status}`
				)
				clean()
				return
			end
			-- The last one is held down right through the change.
			tell(me, "key", { "RoleB", if attempt == 3 then 1.2 else 0.05 })
			task.wait(0.8)
			hits = if state(me).role == "Mini" then 3 else state(me).roleState.injector.hits
			check(`syringe {attempt} lands`, hits == attempt, hits)
			task.wait(0.4)
		end
		task.wait(0.8)
		s = state(me)
		check("three make the Mini Beast", s.role == "Mini" and Round.miniClaimed(), s.role)
		check(
			"a button held through the change does not press the new one",
			s.feedback ~= "No Hider nearby." and s.roleState.alertReadyAt == 0,
			s.feedback
		)
		check("no Beast health was spent", Round.beastHealth() == 10)
		root(me).Anchored = false
		task.wait(0.5)
		local height = me.Character.Head.Position.Y - root(me).Position.Y
		check(
			"smaller body, right camera",
			me.Character:GetAttribute("Mini")
				and math.abs(height - 1.05) < 0.1
				and s.subject == me.Character.Name,
			`{height} {s.subject}`
		)
		check("it stands on the floor", math.abs(root(me).Position.Y - 2.1) < 0.5, root(me).Position.Y)
		check(
			"faster than the Beast",
			math.abs(speed() - beast.model.Humanoid.WalkSpeed * 1.15) < 0.05,
			speed()
		)
		check("one button: ALERT", s.buttons == "RoleB", s.buttons)
		local from = root(me).Position
		tell(me, "walk", from + Vector3.new(12, 0, 0))
		task.wait(1)
		check("it can walk", (root(me).Position - from).Magnitude > 8, (root(me).Position - from).Magnitude)
		put(me, 30, 0, -1)
		task.wait(0.4)
		tell(me, "raw", { "Fire", Vector3.xAxis })
		tell(me, "key", "RoleB")
		task.wait(0.4)
		s = state(me)
		check(
			"nobody near: nothing spent",
			s.roleState.alertReadyAt == 0 and s.feedback == "No Hider nearby.",
			s.feedback
		)
		putBot(mate, 20, 0, -1)
		task.wait(0.4)
		tell(me, "key", "RoleB")
		task.wait(0.5)
		s = state(me)
		check(
			"the nearest Hider is marked, for the Beast too",
			s.markers == 1 and revealed() == mate.key,
			`{s.markers} {revealed()}`
		)
		local ready = s.roleState.alertReadyAt
		task.wait(ready - 5 + 3.15 - workspace:GetServerTimeNow())
		check("for three seconds", state(me).markers == 0 and revealed() == "", state(me).markers)
		task.wait(ready - 0.35 - workspace:GetServerTimeNow())
		tell(me, "key", "RoleB")
		check("not ready before five", state(me).roleState.alertReadyAt == ready)
		task.wait(math.max(0, ready + 0.05 - workspace:GetServerTimeNow()))
		tell(me, "key", "RoleB")
		task.wait(0.4)
		check("ready at five", state(me).roleState.alertReadyAt > ready)
		Round.tagMany(beast, { mate })
		check(
			"the last Hider's tag ends it",
			waitFor(3, function()
				return phase() == "RoundEnd"
			end)
		)
		task.wait(1)
		s = state(me)
		check(
			"the Mini wins with the Beast",
			s.outcome == "SeekerWins" and string.find(s.body, "You won this practice round") ~= nil,
			s.body
		)
		check(
			"own avatar again",
			waitFor(20, function()
				return phase() ~= "RoundEnd" and root(me) and ownAvatar(me.Character)
			end)
		)
		clean()
		return
	end

	-- Angel
	check("one button: ARM", state(me).buttons == "RoleB", state(me).buttons)
	tell(me, "key", "RoleB")
	task.wait(0.4)
	check(
		"too far to arm, and nothing spent",
		not state(me).roleState.armed and state(me).feedback == "Get closer to the Beast.",
		state(me).feedback
	)
	put(me, -6, 0, -1, -20, -1)
	task.wait(0.4)
	tell(me, "key", "RoleB")
	task.wait(0.4)
	s = state(me)
	check("armed inside the circle", s.roleState.armed, s.roleState.armed)
	root(me).Anchored = false
	Round.tagMany(beast, { me and { key = myKey } })
	task.wait(0.8)
	s = state(me)
	check(
		"a tag inside the window makes an Angel",
		s.role == "Angel" and s.status == "Active" and alive() == (if part == "shield" then 2 else 1),
		s.role
	)
	if part == "shield" then
		-- What a shield does against weapons that hurt for as long as they touch, and the exact cooldown.
		local Weapons = require(Services.WeaponService)
		local Flame = require(Services.FlameService)
		local other
		for _, actor in Round.activeHiders() do
			if actor ~= mate then
				other = actor
			end
		end
		local function now()
			return workspace:GetServerTimeNow()
		end
		local function untilTime(at)
			task.wait(math.max(0, at - now()))
		end
		putBot(other, -28, 0, 14)
		me.Character:PivotTo(CFrame.new(-24, 8, -20))
		task.wait(0.6)
		tell(me, "key", "RoleB")
		task.wait(0.3)
		local ready = state(me).roleState.protectReadyAt
		local ends = ready - 30
		check("protected", Taunt.isShielded(mate.key, now()), ready)
		Weapons.equip(beast, "Fist", Weapons.stats(), 1)
		putBot(beast, -28, 0, -20)
		untilTime(ends - 0.3)
		check("a Fist held against a shield does nothing", alive() == 2, alive())
		untilTime(ends + 1)
		check(
			"and tags the moment it is gone",
			alive() == 1 and Round.statusOf(mate) == "Eliminated",
			alive()
		)
		putBot(beast, 20, 0, -1)
		tell(me, "key", "RoleB")
		task.wait(0.3)
		check(
			"a Hider already caught cannot be saved",
			Round.statusOf(mate) == "Eliminated" and state(me).roleState.protectReadyAt == ready,
			Round.statusOf(mate)
		)
		me.Character:PivotTo(CFrame.new(-24, 8, 14))
		untilTime(ready - 0.4)
		tell(me, "key", "RoleB")
		task.wait(0.1)
		check("still cooling down just before 35 s", not Taunt.isShielded(other.key, now()))
		untilTime(ready + 0.05)
		tell(me, "key", "RoleB")
		task.wait(0.3)
		check("ready at 35 s", Taunt.isShielded(other.key, now()))
		-- The flame lights while the shield is up and is still burning when it ends.
		ends = state(me).roleState.protectReadyAt - 30
		Weapons.equip(beast, "Flamethrower", Weapons.stats(), 1)
		Flame.equip(beast, "Flamethrower", Weapons.stats(), Round.context().roundId, 1)
		putBot(other, -28, 0, 14)
		putBot(beast, -22, 0, 14)
		local burning = true
		task.spawn(function()
			while burning do
				local from, to = beast.model.Head.Position, other.model.HumanoidRootPart.Position
				Flame.trigger(Round, beast, Round.context().roundId, 1, true, (to - from).Unit)
				task.wait(0.1)
			end
		end)
		untilTime(ends - 0.1)
		check(
			"a flame held on a shield does nothing",
			alive() == 1 and beast.model:GetAttribute("BeastAction") == "Firing",
			beast.model:GetAttribute("BeastAction")
		)
		untilTime(ends + 0.15)
		check("and saves nothing up for when it ends", alive() == 1, alive())
		check(
			"then burns as usual",
			waitFor(1.5, function()
				return phase() == "RoundEnd"
			end)
		)
		burning = false
		waitFor(20, function()
			return phase() ~= "RoundEnd"
		end)
		clean()
		return
	end
	check("still their own body", ownAvatar(me.Character) and me.Character:GetAttribute("Angel"))
	check("flying", s.flying and s.buttons == "Rise RoleB Sink Slow", s.buttons)
	check("private markers for Beast and Hider", s.markers == 2, s.markers)
	local height = root(me).Position.Y
	tell(me, "key", { "Rise", 0.25 })
	task.wait(0.2)
	check("up goes up", root(me).Position.Y > height + 3, root(me).Position.Y - height)
	local box = houseBox()
	local run_ = tell(me, "steer", { Vector3.new(1, 0, 0), 1.6 })
	local rest = root(me).Position
	check(
		"through every wall to the edge and no farther",
		rest.X > box.x1 - 3 and rest.X <= box.x1 + 1,
		`{rest.X} of {box.x1}`
	)
	local back = tell(me, "steer", { Vector3.new(-1, 0, 0), 1.6 })
	check(
		"and back",
		root(me).Position.X < box.x0 + 3 and root(me).Position.X >= box.x0 - 1,
		root(me).Position.X
	)
	print(`[HARNESS] top speed {math.max(run_.top, back.top)} of 368 in a house {box.x1 - box.x0} studs wide`)
	check("full acceleration", math.max(run_.top, back.top) > 180, math.max(run_.top, back.top))
	local small = tell(me, "steer", { Vector3.new(1, 0, 0), 0.25 })
	check(
		"letting go stops dead",
		(small.rest - small.released).Magnitude < 1.5,
		(small.rest - small.released).Magnitude
	)
	tell(me, "key", "Slow")
	task.wait(0.5)
	local slow = tell(me, "steer", { Vector3.new(1, 0, 0), 0.8 })
	check("one tap, let go: still slow", slow.top > 20 and slow.top < 32, slow.top)
	check(
		"and the server and the button know",
		state(me).roleState.flight == "SLOW"
			and state(me).slowText == "SLOW ON"
			and me.Character:GetAttribute("Gliding") == true,
		state(me).slowText
	)
	tell(me, "key", { "Slow", 1.2 })
	task.wait(0.3)
	check("holding it changes it once", state(me).roleState.flight == "NORMAL", state(me).roleState.flight)
	for _ = 1, 4 do
		tell(me, "key", { "Slow", 0.05 })
		task.wait(0.07)
	end
	task.wait(0.8)
	check(
		"four quick taps end where they began",
		state(me).roleState.flight == "NORMAL" and state(me).slowText == "SLOW",
		state(me).roleState.flight
	)
	putBot(mate, -28, 0, -20)
	me.Character:PivotTo(CFrame.new(20, 6, -20))
	task.wait(0.6)
	tell(me, "key", "RoleB")
	task.wait(0.4)
	check("nobody in reach: nothing spent", state(me).roleState.protectReadyAt == 0, state(me).feedback)
	me.Character:PivotTo(CFrame.new(-22, 8, -20))
	task.wait(0.6)
	check("the nearest friend is picked out", state(me).candidate == mate.key, state(me).candidate)
	tell(me, "key", "RoleB")
	task.wait(0.4)
	local ready = state(me).roleState.protectReadyAt
	check("protected", Taunt.isShielded(mate.key, workspace:GetServerTimeNow()) and ready > 0)
	Round.tagMany(beast, { mate })
	task.wait(0.2)
	check("a tag does nothing", alive() == 1)
	task.wait(ready - 35 + 4.8 - workspace:GetServerTimeNow())
	Round.tagMany(beast, { mate })
	check("nor at 4.8 s", alive() == 1)
	local again = ready
	tell(me, "key", "RoleB")
	task.wait(0.35)
	check("the cooldown holds", state(me).roleState.protectReadyAt == again)
	Round.tagMany(beast, { mate })
	check(
		"after five it does, and an Angel alone cannot play on",
		waitFor(3, function()
			return phase() == "RoundEnd"
		end)
	)
	task.wait(1)
	s = state(me)
	check(
		"the Angel loses with the Hiders",
		s.outcome == "SeekerWins" and not s.flying and s.markers == 0,
		s.outcome
	)
	check(
		"a normal body in the lobby",
		waitFor(20, function()
			return phase() ~= "RoundEnd"
				and root(me)
				and not me.Character:GetAttribute("Angel")
				and root(me):FindFirstChild("Flight") == nil
		end)
	)
	clean()
end

-- One person as the Beast against 2, 3 or 4 bots: do the bots really move, hide, flee and recover?
-- Every number is taken from positions on the server.
local function bots()
	local Bots = require(Services.BotService)
	local count = args.count or 2
	settings.HideSeconds, settings.HuntSeconds = 10, args.seconds or 60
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
	task.wait(0.3)
	print("[HARNESS] wish", state(me).wish, phase(), Bots.count())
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
	if count == 4 then
		-- A spot against the kitchen counter that no path leads out of. A bot once stood here for a whole hunt.
		for bot, log in logs do
			putBot(bot, 25.3, 0, -29.09)
			log.last = bot.model.HumanoidRootPart.Position
			break
		end
	end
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

-- Studio rarely manages to open five clients at once, so they are added one by one.
local function gather(count)
	for size = 1, count do
		if
			not waitFor(if size <= 2 then 90 else 3, function()
				return #Players:GetPlayers() >= size
			end)
		then
			StudioTestService:AddPlayers(1)
			waitFor(90, function()
				return #Players:GetPlayers() >= size
			end)
		end
	end
end

-- Five people. Round 1: four punchers knock the Beast out. Round 2: two Angels and two Hiders.
-- Round 3: two Extractor users race for the one Mini seat. Round "devices": bombs and flashes between people. Each part can be run alone with args.round.
local function crew()
	local Taunt = require(Services.TauntService)
	local Actors = require(Services.ActorService)
	local Detection = require(Services.DetectionService)
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.WheelEvery =
		45, 3, 120, 1
	Settings.forcedDraw = 100 -- the wheel's last slice: 5x
	settings.IntermissionSeconds += 60 -- the clock starts at the third
	gather(5)
	check(
		"five players load",
		waitFor(90, function()
			local list = Players:GetPlayers()
			for _, player in list do
				if not root(player) or not Profiles.isReady(player) then
					return false
				end
			end
			return #list == 5
		end)
	)
	task.wait(1)
	local function equip(role)
		for _, player in Players:GetPlayers() do
			Profiles.testSetWins(player, 60, 55)
			for _, id in { "ShoutSlap", "Angel", "Extractor" } do
				tell(player, "buy", id)
				task.wait(0.15)
			end
		end
		task.wait(1.5)
		for _, player in Players:GetPlayers() do
			for _, id in { "ShoutSlap", "Angel", "Extractor" } do
				if not state(player).items[id] then
					tell(player, "buy", id)
					task.wait(0.8)
				end
			end
			tell(player, "loadout", { "taunt", role })
		end
		task.wait(0.5)
		check(
			"everyone is equipped before the round locks",
			state(Players:GetPlayers()[5]).loadout.taunt == role and phase() == "Intermission",
			phase()
		)
	end
	local function begin()
		check(
			"the hunt starts",
			waitFor(150, function()
				return phase() == "HuntPhase"
			end)
		)
		task.wait(0.8)
		local beast = Round.hunter()
		local hiders = {}
		for _, actor in Round.activeHiders() do
			table.insert(hiders, actor.player)
		end
		put(beast.player, -20, 0, -1, 0, -1)
		return beast, hiders
	end
	local function actorOf(player)
		return Actors.ofPlayer(player)
	end
	local function clock()
		return workspace:GetServerTimeNow()
	end
	local which = args.round

	if which == "devices" then
		local people = Players:GetPlayers()
		table.sort(people, function(a, b)
			return a.UserId < b.UserId
		end)
		local h1, h2, h3, h4, b = table.unpack(people)
		Settings.forcedSeeker = b.Name
		for _, player in people do
			Profiles.testSetWins(player, 60, 25)
			for _, id in { "SelfDestruct", "Flashbang" } do
				tell(player, "buy", id)
				task.wait(1)
			end
		end
		tell(h1, "loadout", { "taunt", "SelfDestruct" })
		tell(h4, "loadout", { "taunt", "SelfDestruct" })
		tell(h2, "loadout", { "taunt", "Flashbang" })
		tell(h3, "loadout", { "taunt", "Flashbang" })
		task.wait(0.6)
		check("equipped before the round locks", phase() == "Intermission", phase())
		local beast = begin()
		check("the Beast is who was asked", beast.player == b)
		for index, hider in { h1, h2, h3, h4 } do
			put(hider, 6 + index * 3, 0, -1, 0, -1)
		end
		put(b, 40, 0, -20)
		task.wait(0.5)
		for _, hider in { h1, h2, h3, h4 } do
			root(hider).Anchored = false
		end
		task.wait(0.3)
		task.spawn(tell, h1, "key", "RoleB")
		tell(h4, "key", "RoleB")
		waitFor(1, Round.bombSpent)
		task.wait(0.4)
		local FieldService = require(Services.FieldService)
		local one, four =
			FieldService.plantedUntil(actorOf(h1).key), FieldService.plantedUntil(actorOf(h4).key)
		check("two press together: exactly one plants", (one ~= nil) ~= (four ~= nil))
		local planter, other = h1, h4
		if four then
			planter, other = h4, h1
		end
		local due = (one or four) :: number
		check("the other knows it is gone", state(other).roleState.bombSpent, state(other).feedback)
		local told = 0
		for _, hider in { h1, h2, h3, h4 } do
			told += if state(hider).cueAt.Bomb then 1 else 0
		end
		check("all four Hiders see it at once", told == 4, told)
		check("the Beast's computer has not been told", state(b).cueAt.Bomb == nil)
		task.wait(due - 2.5 - clock())
		local at = state(b).cueAt.Bomb
		check(
			"it is, for the last three seconds",
			at ~= nil and math.abs(due - 3 - at) < 0.3,
			at and string.format("%.2f s before", due - at)
		)
		check("and sees one outline", state(b).revealed == 1, state(b).revealed)
		local gone
		local leaving = Players.PlayerRemoving:Connect(function(player)
			gone = if player == planter then clock() else gone
		end)
		-- Put out by the server: a client that leaves by itself can take longer than the fuse on a busy computer.
		planter:Kick()
		check("the planter leaves the game in time", waitFor(4, function()
			return #Players:GetPlayers() == 4
		end) and gone ~= nil and gone < due, gone and string.format("%.2f s before", due - gone))
		leaving:Disconnect()
		task.wait(math.max(0, due + 0.5 - clock()))
		check("no blast", Round.beastHealth() == 10 and phase() == "HuntPhase" and alive() == 3, alive())
		check("no ring and no outline left", state(b).fields[1] == 0 and state(b).revealed == 0)
		tell(other, "key", "RoleB")
		task.wait(0.4)
		check("and nobody gets another", FieldService.plantedUntil(actorOf(other).key) == nil)
		-- The tagged one watches the Beast while the others flash it.
		Round.tagMany(beast, { actorOf(other) })
		task.wait(1.5)
		tell(other, "spectate", beast.key)
		task.wait(1)
		put(b, 0, 0, -1, 10, -1)
		task.wait(0.3)
		local function throw(hider) -- aim, then the button of its own
			tell(hider, "aimAt", Vector3.new(4, 0.2, -1))
			tell(hider, "key", "RoleA")
			task.wait(0.5)
			tell(hider, "key", "RoleB")
			waitFor(2, function()
				return #FieldService.threats("Hider", clock()) > 0
			end)
			task.wait(0.4)
		end
		throw(h2)
		check("the flash is known to everybody", state(b).cueAt.Flash ~= nil and state(h3).cueAt.Flash ~= nil)
		waitFor(4, function()
			return FieldService.isMasked(beast.key, clock())
		end)
		task.wait(0.5)
		check("black for the Beast", state(b).mask == "Black", state(b).mask)
		check("white for both Hiders", state(h2).mask == "White" and state(h3).mask == "White")
		check("nothing for who watches the Beast", state(other).mask == nil, state(other).watching)
		tell(h3, "snapshot")
		task.wait(0.4)
		check("asking for the state again keeps it", state(h3).mask == "White" and state(h3).maskGaps == 1)
		check("the Hiders see again first", waitFor(4, function()
			return state(h2).mask == nil and state(h3).mask == nil
		end) and state(b).mask == "Black", state(b).mask)
		check(
			"then the Beast",
			waitFor(2, function()
				return state(b).mask == nil
			end)
		)
		throw(h3)
		check("the other flash still works", state(b).fields[1] == 1, state(b).fields[1])
		tell(b, "leave")
		check("the Beast leaves: it stops, cleanly", waitFor(6, function()
			return phase() ~= "HuntPhase"
		end) and waitFor(4, function()
			return state(h2).fields[1] == 0 and state(h2).mask == nil
		end))
	elseif which == "knockout" then
		equip("ShoutSlap")
		check("everyone owns all three for 55", state(Players:GetPlayers()[1]).trophies == 0)
		for _, player in Players:GetPlayers() do
			Profiles.beatKing(player.UserId)
			tell(player, "wild")
		end
		local beast, hiders = begin()
		check(
			"four Hiders, all with Shout & Slap",
			#hiders == 4 and state(hiders[1]).buttons == "RoleA RoleB"
		)
		local s = state(beast.player)
		check("the Beast has no Hider buttons", not string.find(s.buttons, "Role"), s.buttons)
		for index, hider in hiders do
			put(hider, 20 + index * 3, 0, -20)
		end
		task.wait(0.3)
		-- One screams while a scan is running: the scan's outlines must outlive neither grant wrongly.
		tell(hiders[1], "key", "RoleA")
		task.wait(0.5)
		check(
			"only the screamer is outlined, among four",
			table.concat(Detection.revealed(workspace:GetServerTimeNow()), " ") == actorOf(hiders[1]).key
				and state(beast.player).revealed == 1,
			state(beast.player).revealed
		)
		check("the Beast hears it", heard(beast.player, "Scream") > 0)
		check("so do the others", heard(hiders[2], "Scream") > 0)
		tell(beast.player, "rawScan")
		task.wait(2.75)
		check(
			"a scan outlives the scream it overlapped",
			#Detection.revealed(workspace:GetServerTimeNow()) == 4
				or #Detection.revealed(workspace:GetServerTimeNow()) == 0,
			#Detection.revealed(workspace:GetServerTimeNow())
		)
		local tally = {}
		for index, hider in hiders do
			if phase() ~= "HuntPhase" then
				break
			end
			put(hider, -16, 0, -1, -20, -1)
			task.wait(0.4)
			local before = Round.beastHealth()
			for _ = 1, 6 do -- one more than anybody has
				tell(hider, "key", "RoleB")
				task.wait(0.72)
				if phase() ~= "HuntPhase" then
					break
				end
			end
			table.insert(tally, before - (if phase() == "HuntPhase" then Round.beastHealth() else 0))
			put(hider, 20 + index * 3, 0, -20)
		end
		check("five punches each: two Hiders are a knockout", waitFor(2, function()
			return phase() == "RoundEnd"
		end) and table.concat(tally, "+") == "5+5", table.concat(tally, "+"))
		task.wait(2)
		s = state(hiders[4])
		check(
			"everybody is told the Hiders won",
			s.outcome == "HidersKnockout" or string.find(s.outcome, "Hiders"),
			s.outcome
		)
		check(
			"5x wheel and King's Foot: five wins, six trophies",
			s.wins == 65 and s.trophies == 6,
			`{s.wins} wins, {s.trophies} trophies`
		)
		check(
			"Call of the Wild counts one win, not five",
			s.challenges.wild.streak == 1,
			s.challenges.wild.streak
		)
		s = state(beast.player)
		check(
			"the Beast gets nothing, not even the King's bonus",
			s.wins == 60 and s.trophies == 0,
			s.trophies
		)
		check("and their attempt has failed", s.challenges.wild.state == "Failed", s.challenges.wild.state)
		check("one award each", Profiles.testStored(hiders[1]).lifetimeWins == 65)
	elseif which == "angels" then
		equip("Angel")
		local beast, hiders = begin()
		local a1, a2, h1, h2 = hiders[1], hiders[2], hiders[3], hiders[4]
		put(h1, 24, 0, -20)
		put(h2, 28, 0, -20)
		for index, player in { a1, a2 } do
			put(player, -8, 0, if index == 1 then -3 else 1, -20, -1)
		end
		task.wait(0.5)
		tell(a1, "key", "RoleB")
		tell(a2, "key", "RoleB")
		task.wait(0.4)
		check("both armed", state(a1).roleState.armed and state(a2).roleState.armed)
		root(a1).Anchored, root(a2).Anchored = false, false
		Round.tagMany(beast, { actorOf(a1), actorOf(a2) })
		task.wait(1)
		local s1, s2 = state(a1), state(a2)
		check("two Angels", s1.role == "Angel" and s2.role == "Angel" and s1.flying and s2.flying)
		check("each sees the other three", s1.markers == 4 or s1.markers == 3, `{s1.markers} {s2.markers}`)
		check(
			"the Beast and the Hiders are sent no markers",
			state(beast.player).markers == 0 and state(h1).markers == 0
		)
		check("the Beast sees no Angel", state(beast.player).revealed == 0)
		a1.Character:PivotTo(CFrame.new(24, 9, -20))
		a2.Character:PivotTo(CFrame.new(24, 9, -20))
		task.wait(0.8)
		check(
			"both have the same friend in reach",
			state(a1).candidate == state(a2).candidate,
			state(a1).candidate
		)
		task.spawn(tell, a1, "key", "RoleB")
		task.spawn(tell, a2, "key", "RoleB")
		task.wait(0.6)
		local now = workspace:GetServerTimeNow()
		local shields = (if Taunt.isShielded(actorOf(h1).key, now) then 1 else 0)
			+ (if Taunt.isShielded(actorOf(h2).key, now) then 1 else 0)
		local charged = (if state(a1).roleState.protectReadyAt > 0 then 1 else 0)
			+ (if state(a2).roleState.protectReadyAt > 0 then 1 else 0)
		check(
			"one shield per cooldown spent",
			shields == charged and shields >= 1,
			`{shields} shields, {charged} charged`
		)
		local safe = if Taunt.isShielded(actorOf(h1).key, now) then h1 else h2
		-- A lethal fall must not take somebody who is protected.
		root(safe).Anchored = false
		safe.Character:PivotTo(CFrame.new(24, -60, -20))
		task.wait(1)
		check(
			"a protected Hider is brought back from a fall",
			root(safe) ~= nil and root(safe).Position.Y > -10 and Round.statusOf(actorOf(safe)) == "Active",
			root(safe) and root(safe).Position.Y
		)
		local open = if safe == h1 then h2 else h1
		waitFor(6, function()
			return not Taunt.isShielded(actorOf(open).key, workspace:GetServerTimeNow())
		end)
		local tagged = Round.tagMany(beast, { actorOf(h1), actorOf(h2), actorOf(a1), actorOf(a2) })
		check("Angels are never tagged", #tagged <= 2, #tagged)
		waitFor(6, function()
			return not Taunt.isShielded(actorOf(safe).key, workspace:GetServerTimeNow())
		end)
		if phase() == "HuntPhase" then
			Round.tagMany(beast, { actorOf(h1), actorOf(h2) })
		end
		check(
			"two Angels alone cannot play on",
			waitFor(3, function()
				return phase() == "RoundEnd"
			end)
		)
		task.wait(1)
		check("the Angels lose with the Hiders", state(a1).outcome == "SeekerWins" and state(a1).wins == 60)
		check("no markers or flight left", state(a1).markers == 0 and not state(a1).flying)
	else
		equip("Extractor")
		local beast, hiders = begin()
		local e1, e2, h1, h2 = hiders[1], hiders[2], hiders[3], hiders[4]
		for index, player in hiders do
			put(player, 20 + index * 3, 0, -20)
		end
		local function throw(player)
			put(player, -8, 0, -1, -20, -1)
			tell(player, "aimAt", Vector3.new(-20, 3, -1))
			task.wait(0.4)
			tell(player, "key", "RoleA")
			task.wait(0.35)
			tell(player, "key", "RoleB")
			task.wait(1)
			local s = state(player)
			tell(player, "aimAt")
			put(player, if player == e1 then 20 else 24, 0, -20)
			return s
		end
		for _ = 1, 2 do
			throw(e1)
			throw(e2)
		end
		local s1, s2 = state(e1), state(e2)
		check(
			"two each, and neither changes: hits are never shared",
			s1.roleState.injector.hits == 2 and s2.roleState.injector.hits == 2 and not Round.miniClaimed(),
			`{s1.roleState.injector.hits} and {s2.roleState.injector.hits}`
		)
		throw(e2)
		task.wait(1)
		check("the first with three is the Mini Beast", state(e2).role == "Mini" and Round.miniClaimed())
		local s = state(e1)
		check("the other's button is gone", s.role == "Hider" and s.buttons == "", s.buttons)
		put(e2, 23, 0, -20)
		put(h1, 26, 0, -20)
		put(h2, 30, 0, -20)
		put(e1, 23, 0, -30)
		task.wait(0.5)
		tell(e2, "key", "RoleB")
		task.wait(0.5)
		check(
			"ALERT marks exactly the nearest of three",
			table.concat(Detection.revealed(workspace:GetServerTimeNow()), " ") == actorOf(h1).key,
			table.concat(Detection.revealed(workspace:GetServerTimeNow()), " ")
		)
		check("the Beast sees one outline", state(beast.player).revealed == 1, state(beast.player).revealed)
		check("the Hiders are told nothing", state(h1).markers == 0)
		Round.tagMany(beast, { actorOf(h1) })
		task.wait(0.5)
		check(
			"the mark goes when they are caught, and moves to nobody",
			#Detection.revealed(workspace:GetServerTimeNow()) == 0
				and state(beast.player).revealed == 0
				and state(e2).markers == 0,
			`{state(beast.player).revealed} {state(e2).markers}`
		)
		e2.Character.Humanoid.Health = 0
		task.wait(1)
		check(
			"the Mini is gone, the seat is not",
			Round.statusOf(actorOf(e2)) ~= "Active" and Round.miniClaimed()
		)
		throw(e1)
		s = state(e1)
		check("nobody can take it again", s.role == "Hider", s.role)
		Round.tagMany(beast, { actorOf(e1), actorOf(h2) })
		check(
			"the round ends",
			waitFor(3, function()
				return phase() == "RoundEnd"
			end)
		)
	end
	waitFor(20, function()
		return phase() ~= "RoundEnd"
	end)
	task.wait(3)
	for _, player in Players:GetPlayers() do
		local s = state(player)
		check(
			`{player.Name} is back to normal`,
			ownAvatar(player.Character) and s.buttons == "" and s.markers == 0,
			s.buttons
		)
		check(
			`{player.Name} client log is clean`,
			#faults(s.errors) == 0,
			table.concat(faults(s.errors), " | ")
		)
	end
end

-- Ten short rounds with every Taunt Role in turn. What is left over afterwards must not grow.
local function soak()
	local Taunt = require(Services.TauntService)
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.ResultsSeconds =
		2, 2, 7, 2
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1)
	local me = Players:GetPlayers()[1]
	Profiles.testSetWins(me, 60, 80)
	for _, id in { "ShoutSlap", "Angel", "Extractor", "SelfDestruct", "Flashbang" } do
		tell(me, "buy", id)
		task.wait(1.5)
	end
	for _ = 1, 2 do
		tell(me, "bots", 1)
		task.wait(0.3)
	end
	local counts, ids, played = {}, {}, 0
	local rounds = args.count or 10
	for number = 1, rounds do
		-- The odd rounds are the hiding ones, and take all five in turn.
		local all = { "ShoutSlap", "Angel", "Extractor", "SelfDestruct", "Flashbang" }
		tell(me, "loadout", { "taunt", all[number % 5 + 1] })
		tell(me, "role", if number % 2 == 0 then "Beast" else "Hider")
		waitFor(20, function()
			return phase() == "HuntPhase"
		end)
		task.wait(0.4)
		if phase() == "HuntPhase" and not ids[Round.context().roundId] then
			ids[Round.context().roundId] = true
			played += 1
		end
		local kit = state(me)
		if kit.role == "Hider" then
			tell(me, "key", "RoleB")
			if kit.loadout.taunt == "ShoutSlap" then
				tell(me, "key", "RoleA")
			elseif kit.loadout.taunt == "Angel" or kit.loadout.taunt == "Extractor" then
				Round.convert(
					Round.context().roundId,
					Round.participant({ key = `H:{me.UserId}` }) and { key = `H:{me.UserId}`, player = me }
				)
			end
		end
		waitFor(15, function()
			return phase() == "RoundEnd"
		end)
		waitFor(15, function()
			return phase() ~= "RoundEnd"
		end)
		waitFor(6, function()
			return phase() == "Intermission" and root(me) ~= nil
		end)
		task.wait(1)
		local client = tell(me, "count")
		local older = counts[#counts]
		if older and client.instances > older.client then
			for name, number in client.names do
				if number > (older.names[name] or 0) then
					table.insert(lines, `NOTE round {played}: {name} {older.names[name] or 0} -> {number}`)
				end
			end
		end
		table.insert(counts, {
			names = client.names,
			server = #workspace:GetDescendants(),
			client = client.instances,
			gui = client.gui,
			tracks = client.tracks,
			heap = client.heap,
			mem = collectgarbage("count"),
		})
	end
	check(`{rounds} rounds were played`, played == rounds, played)
	local function text(field)
		local out = {}
		for _, count in counts do
			table.insert(out, tostring(math.floor(count[field])))
		end
		return table.concat(out, " ")
	end
	-- Rounds alternate, so compare like with like: the third against the ninth.
	for _, field in { "server", "client", "gui", "tracks" } do
		local a, b = counts[math.max(1, rounds - 6)][field], counts[rounds][field]
		check(`{field} objects do not grow`, b <= a * 1.03 + 8, text(field))
	end
	-- Memory climbs until it is collected and then drops, so compare the low points of the two halves.
	local function low(field, first, last)
		local least = math.huge
		for index = first, last do
			least = math.min(least, counts[index][field])
		end
		return least
	end
	local half = math.floor(rounds / 2)
	check("server memory settles", low("mem", half + 1, rounds) < low("mem", 1, half) * 1.15, text("mem"))
	check("client memory settles", low("heap", half + 1, rounds) < low("heap", 1, half) * 1.15, text("heap"))
	local s = state(me)
	check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
	check("one vision overlay at most", s.overlays <= 1, s.overlays)
end

-- One bot at a time, put in trouble: a Beast in view, a wall in the way, a wall gone, a freeze.
local function trouble()
	local Bots = require(Services.BotService)
	local Movement = require(Services.MovementService)
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds = 4, 8, 90
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1)
	local me = Players:GetPlayers()[1]
	for _ = 1, 2 do
		tell(me, "bots", 1)
		task.wait(0.3)
	end
	tell(me, "role", "Beast")
	check("the person is the Beast", waitFor(60, function()
		return phase() == "HuntPhase"
	end) and Round.hunter().player == me)
	task.wait(1)
	local bot = Round.activeHiders()[1]
	local function body()
		return bot.model.HumanoidRootPart
	end
	local params = require(Services.ActorService).worldParams()
	local function inView()
		return workspace:Raycast(root(me).Position, body().Position - root(me).Position, params) == nil
	end
	local fled, broke, second = 0, 0, 0
	for _ = 1, 3 do
		putBot(bot, -8, 0, -1)
		put(me, -20, 0, -1, 0, -1)
		task.wait(0.3)
		local from = body().Position
		local start = (from - root(me).Position).Magnitude
		if waitFor(3, function()
			return (body().Position - from).Magnitude > 6
		end) then
			fled += 1
		end
		if
			waitFor(7, function()
				return not inView() or (body().Position - root(me).Position).Magnitude > start + 25
			end)
		then
			broke += 1
		end
		local rest = body().Position
		put(me, 0, 0, 200)
		if waitFor(12, function()
			return (body().Position - rest).Magnitude > 10
		end) then
			second += 1
		end
	end
	check("a seen bot runs, three times out of three", fled == 3, fled)
	check("and gets out of sight", broke == 3, broke)
	check("and moves on to another place later", second == 3, second)

	-- Something solid dropped in front of a walking bot, twice as wide as a doorway.
	put(me, 0, 0, 200)
	local block = Instance.new("Part")
	block.Anchored, block.Size = true, Vector3.new(9, 8, 1)
	local moving = body().Position
	waitFor(12, function()
		local step = body().AssemblyLinearVelocity
		return step.Magnitude > 8
	end)
	local ahead = body().AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local at = body().Position + ahead.Unit * 5
	block.CFrame = CFrame.lookAt(at, at + ahead)
	block.Parent = workspace
	moving = body().Position
	local far = 0
	local stop = os.clock() + 14
	while os.clock() < stop and phase() == "HuntPhase" do
		far = math.max(far, (body().Position - moving).Magnitude)
		task.wait(0.2)
	end
	block:Destroy()
	check("a blocked bot finds another way", far > 12, far)

	-- Frozen: not a step, then on its way again with nothing left anchored.
	local now = workspace:GetServerTimeNow()
	Movement.freeze(bot.key, now + 2)
	task.wait(0.3)
	local held = body().Position
	task.wait(1.4)
	check(
		"a frozen bot does not move",
		(body().Position - held).Magnitude < 0.3,
		(body().Position - held).Magnitude
	)
	check("and walks again after thawing", waitFor(12, function()
		return (body().Position - held).Magnitude > 8
	end) and not body().Anchored)
	check("nothing warned", Bots.count() == 2)
	local s = state(me)
	check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
end

-- A King's Challenge beside a real round of four.
local function beside()
	local Duel = require(Services.DuelService)
	local Detection = require(Services.DetectionService)
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.WheelEvery =
		20, 3, 60, 2
	settings.IntermissionSeconds += 60 -- the clock starts at the third
	gather(5)
	check(
		"five players load",
		waitFor(90, function()
			for _, player in Players:GetPlayers() do
				if not root(player) or not Profiles.isReady(player) then
					return false
				end
			end
			return #Players:GetPlayers() == 5
		end)
	)
	task.wait(1)
	local loner = Players:GetPlayers()[3]
	tell(loner, "duel", "Start")
	check(
		"one person leaves for the duel",
		waitFor(12, function()
			return Duel.session(loner) ~= nil and Duel.session(loner).duel.state == "Fight"
		end)
	)
	local session = Duel.session(loner)
	-- Behind a pillar of their own: kept well away from the robot so the duel lasts.
	local keep = true
	task.spawn(function()
		while keep and session.duel.state == "Fight" do
			local at = session.robot.model and session.robot.model:FindFirstChild("HumanoidRootPart")
			if at and root(loner) then
				local turn = os.clock() * 9
				root(loner).Anchored = false
				loner.Character:PivotTo(
					CFrame.new(at.Position + Vector3.new(math.cos(turn), 0, math.sin(turn)) * 4)
				)
			end
			task.wait(0.05)
		end
	end)
	check("a round of four starts without them", waitFor(150, function()
		return phase() == "HuntPhase"
	end) and alive() == 3, alive())
	local beast = Round.hunter().player
	check("they are in no roster", beast ~= loner and Round.statusOf({ key = `H:{loner.UserId}` }) == nil)
	if session.duel.state ~= "Fight" then -- a lucky shot while the round was filling up
		tell(loner, "duel", "Retry")
	end
	check(
		"a duel can start and be fought during the round",
		waitFor(12, function()
			local now = Duel.session(loner)
			return now ~= nil and now.duel.state == "Fight"
		end)
	)
	session = Duel.session(loner)
	tell(beast, "rawScan")
	task.wait(0.6)
	local seen = Detection.revealed(workspace:GetServerTimeNow())
	check(
		"a scan finds the three and nobody else",
		#seen == 3 and not table.find(seen, `H:{loner.UserId}`),
		#seen
	)
	check(
		"the duellist is sent no outlines or markers",
		state(loner).revealed == 0 and state(loner).markers == 0
	)
	local before = Round.beastHealth()
	tell(loner, "key", "RoleB")
	task.wait(0.5)
	check("a punch there does not hurt the Beast here", Round.beastHealth() == before)
	local targets = {}
	for _, actor in Round.activeHiders() do
		table.insert(targets, actor)
	end
	Round.tagMany(Round.hunter(), targets)
	task.wait(1.5)
	local s = state(loner)
	check("the round's result is not theirs", s.wins == 0 and s.trophies == 0 and s.duel ~= nil, s.wins)
	keep = false
	waitFor(60, function()
		return session.duel.state ~= "Fight"
	end)
	task.wait(1)
	tell(loner, "duel", "Return")
	check(
		"back in the lobby",
		waitFor(12, function()
			return root(loner) and root(loner).Position.X > 500 and state(loner).duel == nil
		end)
	)
	for _, player in Players:GetPlayers() do
		local errors = faults(state(player).errors)
		check(`{player.Name} client log is clean`, #errors == 0, table.concat(errors, " | "))
	end
end

-- Two people and a bot: both want to be the Beast.
local function wishes()
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.ResultsSeconds =
		12, 3, 6, 3
	check(
		"two people load",
		waitFor(90, function()
			for _, player in Players:GetPlayers() do
				if not root(player) or not Profiles.isReady(player) then
					return false
				end
			end
			return #Players:GetPlayers() == 2
		end)
	)
	task.wait(1)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	tell(b, "bots", 1)
	task.wait(0.4)
	tell(b, "role", "Beast")
	task.wait(0.3)
	tell(a, "role", "Beast")
	task.wait(0.4)
	check(
		"the first request holds the seat",
		state(b).wish == "Beast" and state(a).wish ~= "Beast",
		state(a).wish
	)
	local s = state(a)
	check(
		"the other sees whose it is",
		s.seatHolder == b.Name,
		`{s.seatHolder}, bots {s.bots}, ready {s.ready}, {s.phase}, asked by {b.Name}`
	)
	check("and the first gets it", waitFor(30, function()
		return phase() == "HidePhase"
	end) and Round.hunter().player == b)
	waitFor(30, function()
		return phase() == "Intermission"
	end)
	task.wait(1)
	tell(a, "role", "Hider")
	tell(b, "role", "Hider")
	check("two who want to hide get a bot Beast", waitFor(30, function()
		return phase() == "HidePhase"
	end) and Round.hunter().player == nil)
	for _, player in { a, b } do
		local errors = faults(state(player).errors)
		check(`{player.Name} client log is clean`, #errors == 0, table.concat(errors, " | "))
	end
end

-- Version 6. The devices, the masks and the gun, one part at a time with args.part:
-- shop, bomb, tag, reset, shield, last, late (with seconds = 12), flash, brains, beast, gun.
-- touch and show stay up, to try by hand (show with beast = true for its side). One person; the bots stand where they are put.
local function fields()
	local part = args.part
	local Bots = require(Services.BotService)
	local Movement = require(Services.MovementService)
	local Detection = require(Services.DetectionService)
	local Taunt = require(Services.TauntService)
	local Fields = require(Services.FieldService)
	local Map = require(Services.MapService)
	local asBeast = part == "beast" or part == "gun" or part == "touch" or args.beast == true
	settings.IntermissionSeconds, settings.HideSeconds = 4, 3
	settings.HuntSeconds = args.seconds or 100
	settings.SeekerWalkSpeed, settings.CircleSpeed = 16, 1 -- round numbers; its circle is tried by itself
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(2)
	local me = Players:GetPlayers()[1]
	local mine = require(Services.ActorService).ofPlayer(me)
	if part == "shop" then
		for _, spec in { { "SelfDestruct", 15 }, { "Flashbang", 10 } } do
			Profiles.testSetWins(me, 60, spec[2] - 1)
			task.wait(1.2)
			tell(me, "buy", spec[1])
			task.wait(1.2)
			local s = state(me)
			check(
				`{spec[1]} refused at {spec[2] - 1}`,
				s.trophies == spec[2] - 1 and not s.items[spec[1]],
				s.trophies
			)
			tell(me, "loadout", { "taunt", spec[1] })
			task.wait(0.5)
			check(`{spec[1]} cannot be equipped unowned`, state(me).loadout.taunt == "NoTaunt")
		end
		Profiles.testSetWins(me, 60, 15)
		task.wait(1.2)
		tell(me, "buy", "SelfDestruct")
		tell(me, "buy", "Flashbang")
		tell(me, "buy", "SelfDestruct")
		task.wait(3)
		local s = state(me)
		check("both at once with 15: one of them", s.trophies == 0 and s.items.SelfDestruct, s.trophies)
		check("and not the other", not s.items.Flashbang)
		Profiles.testSetWins(me, 60, 10)
		task.wait(1.2)
		tell(me, "buy", "Flashbang")
		task.wait(2.5)
		s = state(me)
		check("then the other for 10", s.trophies == 0 and s.items.Flashbang, s.trophies)
		check("lifetime wins unchanged", s.wins == 60, s.wins)
		local stored = Profiles.testStored(me)
		check(
			"the save agrees",
			stored.trophies == 0 and stored.ownedTaunts.SelfDestruct and stored.ownedTaunts.Flashbang
		)
		tell(me, "loadout", { "taunt", "SelfDestruct" })
		task.wait(0.4)
		tell(me, "loadout", { "taunt", "Flashbang" })
		task.wait(0.4)
		check("one at a time", state(me).loadout.taunt == "Flashbang", state(me).loadout.taunt)
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
		return
	end
	for _ = 1, 4 do
		tell(me, "bots", 1)
		task.wait(0.35)
	end
	tell(me, "role", if asBeast then "Beast" else "Hider")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	Bots.stop() -- at once, or the Beast bot may catch somebody first
	task.wait(0.4)
	local beast = Round.hunter()
	local mates, taunts = {}, {}
	for _, actor in Round.activeHiders() do
		if actor ~= mine then
			table.insert(mates, actor)
		end
	end
	local clock = function()
		return workspace:GetServerTimeNow()
	end
	-- Hands out roles without the shop, which has its own test.
	local function roles(own, ...)
		taunts = { [mine.key] = own }
		for index, id in { ... } do
			taunts[mates[index].key] = id
		end
		Taunt.begin(Round.activeHiders(), taunts, {})
	end
	local sequence = 1000
	local function act(actor, action, payload)
		sequence += 1
		local participant = Round.participant(actor)
		Taunt.act(actor, Round.context().roundId, participant.revision, sequence, action, payload)
	end
	-- A Flashbang aimed and thrown, straight down unless told otherwise.
	local function flash(actor, aim)
		act(actor, "Aim")
		act(actor, "Launch", {
			aim = aim or Vector3.new(0, -1, 0),
			session = Taunt.kitOf(actor.key, workspace:GetServerTimeNow()).session,
		})
		task.wait(0.2)
	end
	local function hold(actor, x, y, z)
		if actor.player then
			put(actor.player, x, y, z)
		else
			putBot(actor, x, y, z)
			actor.model.Humanoid:MoveTo(Vector3.new(x, y + 3, z))
		end
	end
	local function speed()
		return math.floor(
			(if beast.player then beast.player.Character else beast.model).Humanoid.WalkSpeed * 100 + 0.5
		) / 100
	end
	local function revealed()
		return table.concat(Detection.revealed(clock()), " ")
	end
	local function clean()
		local s = state(me)
		check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
	end
	local function out(actor)
		return Round.statusOf(actor) ~= "Active"
	end
	-- Everyone apart to begin with, on the ground floor.
	hold(beast, -20, 0, -1)
	for index, mate in mates do
		hold(mate, 20 + index * 4, 0, -20)
	end
	local at = Vector3.new(0, 0, -1)
	if not asBeast then
		hold(mine, at.X, at.Y, at.Z)
		root(me).Anchored = false
	end
	task.wait(0.6)

	if part == "touch" then
		-- The Gun in hand on a long flat strip, to try by hand; stays up until you press Stop.
		local strip = Instance.new("Part")
		strip.Anchored, strip.Size, strip.Position = true, Vector3.new(400, 2, 400), Vector3.new(0, 300, 0)
		strip.Parent = workspace
		put(me, 0, 301, 0, 0, -20)
		task.wait(0.5)
		root(me).Anchored = false
		coroutine.yield()
	elseif part == "show" then
		-- The devices to look at: workspace:SetAttribute("Show", "Bomb") or "Flash", on the server.
		workspace:GetAttributeChangedSignal("Show"):Connect(function()
			local kind = workspace:GetAttribute("Show")
			if kind ~= "Bomb" and kind ~= "Flash" then
				return
			end
			roles(nil, "SelfDestruct", "Flashbang")
			hold(if asBeast then mates[3] else beast, 30, 0, -20)
			hold(mates[1], if kind == "Bomb" then 0 else 40, 0, -1)
			hold(mates[2], if kind == "Bomb" then 40 else 0, 0, -1)
			put(me, -15, 0, -1, 0, -1)
			tell(me, "look", Vector3.new(1, -0.25, 0))
			task.wait(0.4)
			if kind == "Bomb" then
				act(mates[1], "Plant")
			else
				flash(mates[2])
			end
		end)
		coroutine.yield()
	elseif part == "bomb" then
		roles("SelfDestruct", "SelfDestruct")
		task.wait(0.4)
		check("one button and nothing else", state(me).buttons == "RoleB", state(me).buttons)
		check("nobody is slowed yet", speed() == 16, speed())
		tell(me, "key", "RoleB")
		waitFor(1, function()
			return Round.bombSpent()
		end)
		local kit = state(me).roleState
		local began = kit.plantedUntil - 5
		local function until_(seconds)
			task.wait(began + seconds - clock())
		end
		check("planted, and it knows until when", kit.plantedUntil > clock() + 4.5 and kit.bombSpent)
		check(
			"rooted to the spot",
			root(me).Anchored
				and me.Character.Humanoid.WalkSpeed == 0
				and me.Character.Humanoid.JumpPower == 0
		)
		local stood = root(me).Position
		task.spawn(tell, me, "steer", { Vector3.new(1, 0, 0), 0.5 })
		act(mates[1], "Plant")
		check("a teammate cannot plant another", Fields.plantedUntil(mates[1].key) == nil)
		local site = Vector3.new(stood.X, 0, stood.Z)
		hold(beast, site.X + 10, 0, site.Z)
		task.wait(0.15)
		check("the Beast slows before it is told why", speed() == 12.8 and revealed() == "", speed())
		settings.CircleSpeed = 1.25
		task.wait(0.15)
		check("with its circle 20 becomes 16", speed() == 16, speed())
		settings.CircleSpeed = 1
		hold(beast, site.X - 22, 0, site.Z)
		task.wait(0.15)
		check("out of the ring it is back to 16", speed() == 16, speed())
		until_(1.85)
		check("unseen at 1.85 s", revealed() == "", revealed())
		local s = state(me)
		check("my screen shows the ring", s.fields[1] == 1 and s.fields[2] == 1)
		check("and says what is coming", string.find(s.alert, "ARMED") ~= nil, s.alert)
		until_(2.1)
		check("the Beast sees the planter for the last 3 s", revealed() == mine.key, revealed())
		check("still on the spot", (root(me).Position - stood).Magnitude < 0.05)
		hold(mates[1], site.X, 16, site.Z) -- the floor above, if there is one
		hold(mates[2], site.X + 8, 0, site.Z + 2)
		hold(mates[3], site.X - 22, 0, site.Z)
		Movement.freeze(beast.key, clock() + 1)
		hold(beast, site.X + 17.6, 0, site.Z)
		task.wait(0.1)
		check("a freeze is still a freeze", speed() == 0, speed())
		until_(4.7)
		check("and thaws into the slow", speed() == 12.8, speed())
		check("nothing has gone off at 4.7 s", Round.beastHealth() == 10 and not out(mine))
		local floors = {}
		for _, mate in mates do
			table.insert(floors, tostring(Map.floorAt(mate.model.HumanoidRootPart.Position)))
		end
		waitFor(2, function()
			return Round.beastHealth() ~= 10
		end)
		local late = clock() - began - 5
		check("it goes off at 5 s", late >= 0 and late < 0.12, string.format("%.3f s late", late))
		check("half the Beast's health", Round.beastHealth() == 5, Round.beastHealth())
		check("the planter dies", out(mine) and Round.participant(mine).cause == "SelfSacrifice")
		check("a teammate inside dies too", Round.participant(mates[2]).cause == "BlastCollateral")
		check("one outside does not", not out(mates[3]))
		check("nor one on another floor", not out(mates[1]), table.concat(floors, " "))
		check("the slow and the reveal are gone", speed() == 16 and revealed() == "", speed())
		check("the round goes on", phase() == "HuntPhase" and alive() == 2, alive())
		check("no Explosion was made", workspace:FindFirstChildWhichIsA("Explosion", true) == nil)
		task.wait(0.8)
		s = state(me)
		check("I am told what happened", s.card == "YOU BLEW YOURSELF UP", s.card)
		check("the ring is gone", s.fields[1] == 0 and s.buttons == "", s.buttons)
		check(
			"back in the lobby, free to walk",
			waitFor(5, function()
				return root(me) and root(me).Position.X > 500 and not root(me).Anchored
			end)
		)
		act(mates[1], "Plant")
		check("spent for the whole round", Fields.plantedUntil(mates[1].key) == nil)
		local parts = state(me).fieldParts
		check("nothing is left lying about", parts == 0, parts)
	elseif part == "tag" then
		roles("SelfDestruct")
		task.wait(0.4)
		local ground, height = root(me).Position.Y, 0
		tell(me, "jump")
		waitFor(2, function()
			height = root(me).Position.Y - ground
			return height > 3
		end)
		act(mine, "Plant")
		check("not in the air, and nothing is spent", height > 3 and not Round.bombSpent(), height)
		task.wait(1)
		Movement.freeze(mine.key, clock() + 0.5)
		act(mine, "Plant")
		check("not while frozen", not Round.bombSpent())
		task.wait(0.7)
		act(mine, "Plant")
		check("on the ground it works", Round.bombSpent())
		hold(beast, 8, 0, -1)
		task.wait(3)
		check("it is slowed and sees me", speed() == 12.8 and revealed() == mine.key)
		check("V12: the Beast cannot tag the planter", #Round.tagMany(beast, { mine }) == 0)
		check(
			"nor by any other way in",
			#Round.drain(Round.context().roundId, { mine.key }, clock()) == 0 and not out(mine)
		)
		act(mine, "Plant")
		task.wait(0.1)
		check("the slow and the reveal go on", speed() == 12.8 and revealed() == mine.key, speed())
		waitFor(3, function()
			return out(mine)
		end)
		task.wait(0.2)
		check("the blast comes all the same, once", Round.beastHealth() == 5, Round.beastHealth())
		check("and the planter dies of it", Round.participant(mine).cause == "SelfSacrifice")
		check("the use stays spent", Round.bombSpent())
		task.wait(0.4)
		check("the ring is gone", state(me).fields[1] == 0)
	elseif part == "reset" then
		roles("SelfDestruct")
		task.wait(0.4)
		act(mine, "Plant")
		hold(beast, 8, 0, -1)
		task.wait(2.5)
		check("slowed and shown", speed() == 12.8 and revealed() == mine.key, speed())
		me.Character.Humanoid.Health = 0
		check(
			"a reset ends it at once",
			waitFor(0.6, function()
				return speed() == 16 and revealed() == ""
			end),
			speed()
		)
		task.wait(3)
		check("no blast", Round.beastHealth() == 10 and phase() == "HuntPhase")
		check(
			"the use stays spent, and it is no tag",
			Round.bombSpent() and Round.participant(mine).cause ~= "Tag"
		)
		check("back on my feet in the lobby", waitFor(8, function()
			return root(me) and root(me).Position.X > 500 and not root(me).Anchored
		end) and me.Character.Humanoid.WalkSpeed == 16)
	elseif part == "shield" then
		settings.ProtectCooldownSeconds = 10 -- so the refusal below is about the planter, not the wait
		roles("SelfDestruct", "Angel", "NoTaunt", "Extractor")
		local angel, friend, mini = mates[1], mates[2], mates[3]
		hold(beast, 8, 0, -1)
		hold(angel, 6, 0, 3)
		task.wait(0.3)
		act(angel, "Arm")
		Round.tagMany(beast, { angel })
		check("there is an Angel", Round.participant(angel).role == "Angel")
		task.wait(0.5)
		angel.model:PivotTo(CFrame.new(2, 4, 2))
		task.wait(0.2)
		act(angel, "Protect", { target = mine.key })
		check(
			"it protects me",
			Round.isShielded(mine),
			`{Round.statusOf(mine)} {Round.participant(mine).cause} {root(me) and root(me).Position} {angel.model:GetPivot().Position}`
		)
		local angelReady = clock() + settings.ProtectCooldownSeconds
		tell(me, "key", "RoleB")
		task.wait(0.3)
		check("no planting under protection, and nothing spent", not Round.bombSpent())
		check("I am told why", state(me).feedback == "Wait for protection to end.", state(me).feedback)
		waitFor(7, function()
			return not Round.isShielded(mine)
		end)
		waitFor(20, function()
			return clock() > angelReady
		end)
		check("a Mini joins", Round.convert(Round.context().roundId, mini))
		task.wait(0.8)
		hold(friend, 6, 0, -4)
		hold(mini, 5, 0, 4)
		hold(beast, 9, 0, -1)
		angel.model:PivotTo(CFrame.new(3, 4, 1))
		act(mine, "Plant")
		check("planted once it has worn off", Round.bombSpent())
		local due = Fields.plantedUntil(mine.key)
		task.wait(0.6)
		angel.model:PivotTo(CFrame.new(3, 4, 1))
		task.wait(0.05)
		act(angel, "Protect", { target = mine.key })
		local covered = me.Character and me.Character:FindFirstChildOfClass("ForceField")
		check(
			"an Angel's shield is refused to the planter, who is safe already",
			not covered and Round.isShielded(mine)
		)
		act(angel, "Protect", { target = friend.key })
		check("and the refusal cost the Angel nothing", Round.isShielded(friend))
		hold(mini, 5, 0, 4)
		angel.model:PivotTo(CFrame.new(3, 4, 1))
		task.wait(due - clock() + 0.3)
		check("the blast takes half", Round.beastHealth() == 5, Round.beastHealth())
		check("the protected friend lives", not out(friend))
		check("the Angel is untouched", not out(angel))
		check("the Mini loses its powers", out(mini) and Round.miniClaimed())
		check("no Hider was tagged by it", Round.participant(mini).cause == "Conversion")
	elseif part == "last" then
		roles("SelfDestruct")
		local id = Round.context().roundId
		for index, count in { 3, 2 } do
			for _ = 1, count do
				Round.punch(id, mates[index])
			end
		end
		Round.tagMany(beast, mates)
		check("the last Hider, and a Beast at five", alive() == 1 and Round.beastHealth() == 5)
		act(mine, "Plant")
		hold(beast, 8, 0, -1)
		check(
			"the round ends with the blast",
			waitFor(6.5, function()
				return phase() == "RoundEnd"
			end)
		)
		task.wait(1)
		local s = state(me)
		check("the Hiders win", s.outcome == "HidersSurvive", s.outcome)
		check("with my blast", string.find(s.body, "Your blast won it.", 1, true) ~= nil, s.body)
		check("it says practice pays nothing", string.find(s.body, "Practice", 1, true) ~= nil)
		check("no trophies", s.trophies == 0, s.trophies)
	elseif part == "late" then
		roles("SelfDestruct", "Flashbang")
		task.wait(Round.context().deadline - clock() - 3)
		tell(me, "key", "RoleB")
		task.wait(0.4)
		check("a late one is allowed, with a word", Round.bombSpent(), state(me).feedback)
		check("it says so", state(me).feedback == "The round ends before it goes off.")
		task.wait(1)
		hold(beast, 6, 0, -1)
		hold(mates[1], 4, 0, -4)
		task.wait(0.1)
		flash(mates[1])
		check(
			"time runs out first",
			waitFor(4, function()
				return phase() == "RoundEnd"
			end)
		)
		task.wait(1)
		local s = state(me)
		check("no blast, no flash", Round.beastHealth() == 10 and not s.mask and s.fields[1] == 0)
		check("the Hiders outlast the Beast", s.outcome == "HidersSurvive", s.outcome)
		check("the next lobby is clean", waitFor(12, function()
			return phase() == "Intermission" or phase() == "WaitingForPlayers"
		end) and waitFor(4, function()
			return root(me) and not root(me).Anchored and me.Character.Humanoid.WalkSpeed == 16
		end), me.Character.Humanoid.WalkSpeed)
	elseif part == "flash" then
		roles("Flashbang", "Flashbang", "Flashbang")
		hold(beast, 10, 0, -1)
		hold(mates[2], 0, 0, -20)
		task.wait(0.4)
		check("one button", state(me).buttons == "RoleA", state(me).buttons)
		local before = clock()
		flash(mine)
		check("both sides know of it at once", #Fields.threats("Seeker", clock()) == 1)
		check("the caster can still walk", me.Character.Humanoid.WalkSpeed == 16 and not root(me).Anchored)
		check("not masked before it goes off", not Fields.isMasked(mine.key, clock()))
		check(
			"I am in it at 2 s",
			waitFor(3, function()
				return Fields.isMasked(mine.key, clock())
			end)
		)
		local burst = clock()
		check(
			"two seconds after the press",
			burst - before > 1.95 and burst - before < 2.4,
			string.format("%.2f s", burst - before)
		)
		task.wait(0.15)
		local s = state(me)
		check("white over everything", s.mask == "White", s.mask)
		check("no words, only the button", s.alert == "" and s.notice == "" and s.buttons == "RoleA")
		check("the Beast is blinded", Fields.isMasked(beast.key, clock()))
		check("so is a friend in range", Fields.isMasked(mates[2].key, clock()))
		check("one further off is not", not Fields.isMasked(mates[3].key, clock()))
		check("nobody is slowed or held", me.Character.Humanoid.WalkSpeed == 16 and speed() == 16)
		flash(mine)
		check("one each", #Fields.threats("Hider", clock()) == 0)
		-- A second one, a second later, by someone who is then caught.
		task.wait(burst + 0.6 - clock())
		hold(mates[1], 6, 0, -6)
		task.wait(0.2)
		flash(mates[1])
		check("a teammate still has theirs", #Fields.threats("Hider", clock()) == 1)
		Round.tagMany(beast, { mates[1] })
		check("it outlives its caster", out(mates[1]) and #Fields.threats("Hider", clock()) == 1)
		local second = clock() + 2
		task.wait(second - clock() + 0.15)
		s = state(me)
		check("still white, without a gap", s.mask == "White" and s.maskGaps == 1, s.maskGaps)
		check("the Beast stays black through the second", Fields.isMasked(beast.key, burst + 3.6))
		task.wait(second + 2.8 - clock())
		check("white to the end", state(me).mask == "White")
		task.wait(second + 3.25 - clock())
		check("and then it is over", state(me).mask == nil and not Fields.isMasked(mine.key, clock()))
		tell(me, "soft", true)
		flash(mates[2])
		task.wait(2.2)
		s = state(me)
		local grey, clear = table.unpack(string.split(s.sheet, " "))
		check(
			"reduced brightness is grey and hides just as much",
			s.mask == "White" and string.lower(grey) ~= "ffffff" and tonumber(clear) == 0,
			s.sheet
		)
		tell(me, "soft", false)
	elseif part == "brains" then
		-- Bots that think for themselves, next to devices.
		roles("SelfDestruct", "NoTaunt", "Flashbang")
		local function distance(actor)
			local offset = require(Services.ActorService).root(actor).Position - at
			return math.sqrt(offset.X ^ 2 + offset.Z ^ 2)
		end
		hold(beast, 0, 16, -1) -- upstairs, out of the way
		hold(mates[1], 6, 0, -1)
		hold(mates[3], 40, 0, -20)
		task.wait(0.4)
		act(mine, "Plant")
		local due = Fields.plantedUntil(mine.key)
		check(
			"planted",
			due ~= nil,
			`{Round.statusOf(mine)} {Round.participant(mine).cause} {root(me) and root(me).Position} {state(
				me
			).feedback}`
		)
		Bots.play(Round, { mates[1] }, beast)
		task.wait(0.6)
		check(
			"a Hider bot decides to clear out",
			Bots.diary[mates[1].key] == "Clear",
			Bots.diary[mates[1].key]
		)
		local trail = {}
		while clock() < due - 0.15 do
			table.insert(trail, string.format("%.0f", distance(mates[1])))
			task.wait(0.3)
		end
		print("[HARNESS] on its way out", table.concat(trail, " "))
		check("and is outside in time", distance(mates[1]) > 18, distance(mates[1]))
		task.wait(0.4)
		check("so it lives", not out(mates[1]) and out(mine))
		task.wait(2)
		local from = mates[1].model.HumanoidRootPart.Position
		local walked = 0
		for _ = 1, 40 do
			task.wait(0.25)
			local now = mates[1].model.HumanoidRootPart.Position
			walked += (now - from).Magnitude
			from = now
		end
		check("afterwards it hides again", walked > 5, walked)
		Bots.stop()
		-- The Beast bot, beside a flash it may see at once.
		hold(mates[2], 0, 0, -1)
		hold(beast, 5, 0, -1)
		hold(mates[1], 40, 0, -20)
		task.wait(0.5)
		flash(mates[2])
		Bots.play(Round, { beast }, beast)
		local steps = {}
		for _ = 1, 9 do
			task.wait(0.2)
			table.insert(steps, string.format("%.0f", distance(beast)))
		end
		print("[HARNESS] the Beast's way out", table.concat(steps, " "))
		check("a Beast bot runs from a flash", distance(beast) > 14, distance(beast))
		-- Somebody walks into its circle: it needs a moment, as a person would.
		Bots.stop()
		task.wait(5)
		hold(mates[1], 40, 0, -20)
		hold(beast, 0, 0, -1)
		task.wait(1)
		hold(mates[1], 8, 0, -1)
		local came = clock()
		Bots.play(Round, { beast }, beast)
		local Bullets = require(Services.BulletService)
		waitFor(10, function() -- it may have to walk to where they came in first
			return Bullets.count() > 0
		end)
		local took = clock() - came
		check("a Beast bot needs a moment before it shoots at whoever comes in", took > 0.3, took)
		Bots.stop()
	elseif part == "beast" then
		roles(nil, "SelfDestruct", "Flashbang")
		put(me, -20, 0, -1, 0, -1)
		root(me).Anchored = false
		hold(mates[1], 0, 0, -1)
		task.wait(0.5)
		check("nothing to press but the Beast's own", not string.find(state(me).buttons, "Role"))
		act(mates[1], "Plant")
		local due = Fields.plantedUntil(mates[1].key)
		task.wait(due - 3.2 - clock())
		local s = state(me)
		check("my screen knows nothing before the warning", s.fields[1] == 0 and s.revealed == 0, s.fields[1])
		task.wait(due - 2.7 - clock())
		s = state(me)
		check("then the ring, the clock and one outline", s.fields[2] == 1 and s.revealed == 1, s.revealed)
		check("the ring is in the dark world", s.fieldParent == "WorldModel", s.fieldParent)
		check("and a word", string.find(s.alert, "SELF%-DESTRUCT") ~= nil, s.alert)
		tell(me, "scan")
		task.wait(0.4)
		check("a scan shows all four", state(me).revealed == 4, state(me).revealed)
		check("a tag does nothing to the planter", #Round.tagMany(mine, { mates[1] }) == 0)
		waitFor(4, function()
			return out(mates[1])
		end)
		task.wait(0.1) -- the scan itself ends half a second after the blast
		s = state(me)
		check("the blast ends the bomb and not the scan", s.fields[1] == 0 and s.revealed == 3, s.revealed)
		hold(mates[2], -16, 0, 2)
		task.wait(3.2)
		flash(mates[2])
		task.wait(0.3)
		s = state(me)
		check(
			"the flash is shown at once, and nobody with it",
			s.fields[2] == 1 and s.revealed == 0,
			s.revealed
		)
		task.spawn(tell, me, "hold", 3.6) -- firing from before the burst until well after it
		task.wait(1.95)
		s = state(me)
		check("black", s.mask == "Black", s.mask)
		local through = s.shots
		task.wait(1.3)
		check("shots go on through the burst", state(me).shots - through >= 1, state(me).shots - through)
		task.wait(0.3)
		check("the buttons stay", s.buttons ~= "", s.buttons)
		local shots = s.shots
		tell(me, "hold", 1.05)
		task.wait(0.2)
		check("the gun still fires", state(me).shots - shots >= 1, state(me).shots - shots)
		local moved = tell(me, "steer", { Vector3.new(1, 0, 0), 0.4 })
		check("and the legs still walk", moved.top > 12, moved.top)
		task.wait(2)
		check("the sight comes back", state(me).mask == nil and state(me).vision)
	else
		-- The gun: rhythm and walking, on a long flat strip away from everything.
		local strip = Instance.new("Part")
		strip.Anchored, strip.Size, strip.Position = true, Vector3.new(400, 2, 40), Vector3.new(0, 300, 0)
		strip.Parent = workspace
		local function trial(name, firing)
			put(me, -180, 301, 0, 0, 0)
			task.wait(0.5)
			root(me).Anchored = false
			task.wait(0.4)
			if firing then
				task.spawn(tell, me, "hold", 6)
				task.wait(0.4)
			end
			local result = tell(me, "travel", { Vector3.new(1, 0, 0), 5 })
			print(string.format("[HARNESS] %s: %.2f studs in %.3f s", name, result.studs, result.seconds))
			task.wait(1.2)
			return result.studs / result.seconds
		end
		local walking = trial("walking", false)
		local shooting = trial("walking and firing", true)
		check(
			"firing does not change the walking speed by 5%",
			math.abs(shooting / walking - 1) < 0.05,
			string.format("%.2f against %.2f studs a second", shooting, walking)
		)
		check("base speed", math.abs(walking - 16) < 0.8, walking)
		put(me, -180, 301, 0, 0, 0)
		task.wait(1)
		local shots = state(me).shots
		local held = tell(me, "hold", 9.95)
		task.wait(0.4)
		local count = state(me).shots - shots
		check("ten seconds held is ten shots", count == 10, string.format("%d in %.3f s", count, held))
		task.wait(0.5)
		check("and none after letting go", state(me).shots - shots == count)
		shots = state(me).shots
		local began = os.clock()
		for _ = 1, 30 do
			tell(me, "raw", { "Fire", Vector3.new(1, 0, 0) })
		end
		task.wait(0.5)
		local most = math.floor(os.clock() - began) + 1
		count = state(me).shots - shots
		check("hammering the remote is no faster", count <= most, `{count} of at most {most}`)
	end
	clean()
end

-- V7: the Dead Zone, Flash Step and Dash. One person with four bots that stand where they are put.
local function zones()
	local part = args.part
	local Bots = require(Services.BotService)
	local Movement = require(Services.MovementService)
	local Taunt = require(Services.TauntService)
	local Zone = require(Services.ZoneService)
	local Map = require(Services.MapService)
	local Flash = require(Services.FlashStepService)
	local Weapon = require(Services.WeaponService)
	local asBeast = part == "flash" or part == "alone"
	settings.IntermissionSeconds, settings.HideSeconds = 4, 3
	settings.HuntSeconds = args.seconds or 100
	settings.SeekerWalkSpeed = 16
	if part == "drain" or part == "last" or part == "mates" then
		Settings.forcedLoadout = {
			weapon = if part == "last" then "FlashStep" else "Gun",
			circle = "DeadZone",
			ability = "Scan",
			skin = "Default",
			gem = "NoGem",
			taunt = "NoTaunt",
		}
	end
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(2)
	local me = Players:GetPlayers()[1]
	local mine = require(Services.ActorService).ofPlayer(me)
	if part == "shop" then
		check("Dash needs no purchase and is not worn unasked", state(me).loadout.taunt == "NoTaunt")
		tell(me, "loadout", { "taunt", "Dash" })
		task.wait(0.5)
		check("Dash can be worn at once", state(me).loadout.taunt == "Dash", state(me).loadout.taunt)
		for _, spec in { { "weapon", "FlashStep", 10 }, { "circle", "DeadZone", 20 } } do
			Profiles.testSetWins(me, 60, spec[3] - 1)
			task.wait(1.2)
			tell(me, "buy", spec[2])
			task.wait(1.2)
			local s = state(me)
			check(`{spec[2]} refused at {spec[3] - 1}`, s.trophies == spec[3] - 1 and not s.items[spec[2]])
			tell(me, "loadout", { spec[1], spec[2] })
			task.wait(0.5)
			check(`{spec[2]} cannot be worn unowned`, state(me).loadout[spec[1]] ~= spec[2])
			Profiles.testSetWins(me, 60, spec[3])
			task.wait(2.5)
			tell(me, "buy", spec[2])
			tell(me, "buy", spec[2])
			task.wait(3)
			s = state(me)
			check(`{spec[2]} bought once for {spec[3]}`, s.trophies == 0 and s.items[spec[2]], s.trophies)
			tell(me, "loadout", { spec[1], spec[2] })
			task.wait(0.5)
			check(`{spec[2]} worn`, state(me).loadout[spec[1]] == spec[2])
			if spec[2] == "FlashStep" then
				check("the lobby says it has no attack", tell(me, "warned"))
			end
		end
		check("lifetime wins unchanged", state(me).wins == 60)
		local stored = Profiles.testStored(me)
		check("the save agrees", stored.ownedCircles.DeadZone and stored.ownedWeapons.FlashStep)
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
		return
	end
	if asBeast then
		Profiles.testSetWins(me, 60, 30)
		task.wait(1.2)
		tell(me, "buy", "FlashStep")
		task.wait(2.5)
		if part == "flash" then
			tell(me, "buy", "DeadZone")
			task.wait(2.5)
			tell(me, "loadout", { "circle", "DeadZone" })
		end
		tell(me, "loadout", { "weapon", "FlashStep" })
		task.wait(0.5)
	else
		tell(me, "loadout", { "taunt", if part == "dash" then "Dash" else "NoTaunt" })
	end
	for _ = 1, 4 do
		tell(me, "bots", 1)
		task.wait(0.35)
	end
	tell(me, "role", if asBeast then "Beast" else "Hider")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	task.wait(0.4)
	if part ~= "brains" then
		Bots.stop()
	end
	local beast = Round.hunter()
	local mates = {}
	for _, actor in Round.activeHiders() do
		if actor ~= mine then
			table.insert(mates, actor)
		end
	end
	local clock = function()
		return workspace:GetServerTimeNow()
	end
	local sequence = 1000
	local function act(actor, action, payload)
		sequence += 1
		Taunt.act(
			actor,
			Round.context().roundId,
			Round.participant(actor).revision,
			sequence,
			action,
			payload
		)
	end
	local function hold(actor, x, y, z)
		if actor.player then
			put(actor.player, x, y, z)
		else
			putBot(actor, x, y, z)
			actor.model.Humanoid:MoveTo(Vector3.new(x, y + 3, z))
		end
	end
	local function hp(actor)
		local life = Zone.life(actor.key)
		return life and life.hp or -1
	end
	local function out(actor)
		return Round.statusOf(actor) ~= "Active"
	end
	local function clean()
		local s = state(me)
		check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
	end
	local params = require(Services.ActorService).worldParams
	-- A place before an inner wall with `before` studs clear in front and `after` clear behind it.
	local function wallSpot(before, after, beyond)
		for _, panel in Map.layout.panels do
			local parts = {}
			if panel.floor ~= "Ground" then
				continue
			end
			local along = (panel.lo + panel.hi) / 2
			for _, side in { 1, -1 } do
				local direction = if panel.axis == "x"
					then Vector3.new(0, 0, side)
					else Vector3.new(side, 0, 0)
				local middle = if panel.axis == "x"
					then Vector3.new(along, panel.y + 3, panel.line)
					else Vector3.new(panel.line, panel.y + 3, along)
				local from = middle - direction * before
				local size = Vector3.new(2.2, 4.4, 2.2)
				local hit = workspace:Blockcast(CFrame.new(from), size, direction * before, params())
				local far =
					workspace:Blockcast(CFrame.new(middle + direction * 2), size, direction * after, params())
				local second = far and far.Instance:GetAttribute("BreakableGroupId")
				local good = if beyond == "wall"
					then far ~= nil and type(second) == "string" and string.sub(second, 1, 1) == "W"
					else far == nil
				if
					good
					and hit
					and hit.Instance:GetAttribute("BreakableGroupId") == panel.id
					and #workspace:GetPartBoundsInBox(CFrame.new(from), size) == 0
					and workspace:Raycast(from, Vector3.new(0, -4, 0), params())
				then
					return from - Vector3.new(0, 3, 0), direction, panel, parts
				end
			end
		end
		return nil
	end
	for index, mate in mates do
		hold(mate, 20 + index * 4, 0, -20)
	end

	if part == "drain" then
		hold(beast, -20, 0, -1)
		hold(mine, 3, 0, -1)
		task.wait(1)
		local s = state(me)
		check("the ring is on my screen from the start", s.zoneParts > 100, s.zoneParts)
		check("the plain circle is gone", not s.ringWorld)
		check("nothing about me while I am outside", not s.gaugeShown and hp(mine) == 28)
		hold(mine, -2, 0, -1)
		local began = clock()
		task.wait(0.8)
		check("nothing before the first second is full", hp(mine) == 28, hp(mine))
		s = state(me)
		check(
			"my seconds show",
			s.gaugeShown and s.gauge.of == 7 and s.gauge.left == 7,
			s.gauge and s.gauge.of
		)
		check("and the running one fills", s.gauge.share > 0.5, s.gauge.share)
		waitFor(1, function()
			return hp(mine) < 28
		end)
		check("then one step", hp(mine) == 24 and math.abs(clock() - began - 1) < 0.2, clock() - began)
		task.wait(0.5)
		hold(mine, 3, 0, -1)
		task.wait(2)
		check("outside nothing runs and nothing heals", hp(mine) == 24, hp(mine))
		check("what is left stays on screen", state(me).gauge.left == 6)
		hold(mine, -2, 0, -1)
		began = clock()
		task.wait(0.7)
		check("a new second, from its beginning", hp(mine) == 24)
		waitFor(8, function()
			return out(mine)
		end)
		local took = clock() - began
		check("six more seconds and I am caught", math.abs(took - 6) < 0.25, took)
		check("it is the Beast's tag", Round.participant(mine).cause == "Tag", Round.participant(mine).cause)
		check("nobody else was touched", hp(mates[1]) == 28)
		task.wait(1)
		check("the gauge goes with it", not state(me).gaugeShown)
	elseif part == "mates" then
		hold(beast, -20, 0, -1)
		hold(mine, 20, 0, -1)
		-- One upstairs right above it, one protected, one armed as an Angel, one with a bomb.
		Taunt.begin(Round.activeHiders(), {
			[mates[2].key] = "Angel",
			[mates[3].key] = "SelfDestruct",
			[mates[1].key] = "Dash",
		}, {})
		hold(mates[1], -20, 16, -1)
		task.wait(1.3)
		check("a floor above is safe", hp(mates[1]) == 28, hp(mates[1]))
		hold(mates[2], -14, 0, -1)
		task.wait(0.2)
		act(mates[2], "Arm")
		waitFor(9, function()
			return Round.participant(mates[2]).role == "Angel"
		end)
		check("worn out while armed: an Angel", Round.participant(mates[2]).role == "Angel")
		hold(mates[3], -8, 0, -1)
		task.wait(2.5)
		local before = hp(mates[3])
		check("the next one is wearing down", before < 28, before)
		-- The Angel protects them: the second under way is thrown away.
		local angel = require(Services.ActorService).root(mates[2])
		angel.CFrame = CFrame.new(-8, 8, -1)
		task.wait(0.2)
		before = hp(mates[3])
		act(mates[2], "Protect")
		check("protected", Round.isShielded(mates[3]))
		task.wait(4.6)
		check("protection holds the zone off", hp(mates[3]) == before, hp(mates[3]))
		task.wait(0.8)
		check("and a whole second starts again after it", hp(mates[3]) == before, hp(mates[3]))
		task.wait(0.8)
		check("then it goes on", hp(mates[3]) == before - 4, hp(mates[3]))
		act(mates[3], "Plant")
		check("a bomb can be set in the ring", Round.bombSpent())
		waitFor(6, function()
			return out(mates[3])
		end)
		check(
			"a bomb in the ring: the ring cannot take the planter, its own blast does",
			Round.participant(mates[3]).cause == "SelfSacrifice",
			Round.participant(mates[3]).cause
		)
	elseif part == "last" then
		settings.HuntSeconds = args.seconds or 100
		-- Everyone at once, four seconds, and the end of the round decided once.
		check(
			"it moves at one and a half",
			beast.model.Humanoid.WalkSpeed == 24,
			beast.model.Humanoid.WalkSpeed
		)
		hold(beast, -20, 0, -1)
		task.wait(0.4)
		local began = clock()
		hold(mine, -12, 0, -1)
		for index, mate in mates do
			hold(mate, -14 - index, 0, 2)
		end
		task.wait(0.4)
		check("four marks for me", state(me).gauge and state(me).gauge.of == 4)
		waitFor(6, function()
			return phase() ~= "HuntPhase"
		end)
		check("four seconds for everyone", math.abs(clock() - began - 4) < 0.4, clock() - began)
		check("the Beast wins", state(me).outcome == "SeekerWins", state(me).outcome)
		waitFor(20, function()
			return phase() == "WaitingForPlayers" or phase() == "Intermission"
		end)
		check("the ring is gone afterwards", state(me).zoneParts == 0, state(me).zoneParts)
	elseif part == "flash" or part == "alone" then
		hold(mine, -20, 0, -1)
		root(me).Anchored = false
		task.wait(0.8)
		local s = state(me)
		local human = me.Character.Humanoid
		check("one and a half times the walk", human.WalkSpeed == 24, human.WalkSpeed)
		check(
			"no attack button and no trigger",
			not string.find(s.buttons, "Fire") and not s.trigger,
			s.buttons
		)
		check("the house itself is drawn", s.vision and s.lit > 40, s.lit)
		check("80 studs of sight", s.range == 80, s.range)
		check("no Hider in it", s.baseline == 0 and s.revealed == 0)
		local shots = s.shots
		tell(me, "hold", 0.6)
		tell(me, "raw", { "Fire", Vector3.new(1, 0, 0) })
		tell(me, "raw", { "Dash", false })
		task.wait(0.4)
		check("firing does nothing", state(me).shots == shots and Weapon.weapon() == "FlashStep")
		local from, direction, panel = wallSpot(5, 7)
		check("found a wall to walk through", from ~= nil)
		put(me, from.X, from.Y, from.Z)
		task.wait(0.4)
		root(me).Anchored = false
		task.wait(0.3)
		local start = root(me).Position
		tell(me, "steer", { direction, 0.45 })
		local gone = (root(me).Position - start):Dot(direction)
		check(`through {panel.id} at a walk`, gone > 7, gone)
		check("and not stuck in it", not Flash.inWall(root(me).CFrame))
		check("the wall is still there", Map.brokenCount() == 0)
		-- The outer wall and furniture stay solid.
		local box = { x0 = math.huge, x1 = -math.huge }
		for _, room in Map.layout.rooms do
			box.x0, box.x1 = math.min(box.x0, room.x0), math.max(box.x1, room.x1)
		end
		tell(me, "steer", { Vector3.new(1, 0, 0), 5 })
		local where = root(me).Position
		check("never out of the house", where.X < box.x1 and where.Y > -1, where)
		tell(me, "steer", { Vector3.new(-1, 0, 0), 7 })
		where = root(me).Position
		check("nor on the other side", where.X > box.x0 and where.Y > -1, where)
		if part == "flash" then
			hold(mine, -20, 0, -1)
			task.wait(0.3)
			local mate = mates[1]
			hold(mate, -10, 0, -1)
			local began = clock()
			waitFor(6, function()
				return out(mate)
			end)
			check("four seconds in my ring", math.abs(clock() - began - 4) < 0.35, clock() - began)
			check("I see the ring", state(me).sightParts > 100, state(me).sightParts)
			for index = 2, 4 do
				hold(mates[index], -10 - index, 0, -1)
			end
			task.wait(2)
			-- The hunt ends while I stand inside a wall.
			put(me, from.X, from.Y, from.Z)
			task.wait(0.4)
			local wall = from + direction * 5 + Vector3.new(0, 3.2, 0)
			root(me).CFrame = CFrame.new(wall)
			check("standing in a wall", Flash.inWall(root(me).CFrame))
			Round.tagMany(mine, { mates[2], mates[3], mates[4] })
			task.wait(0.6)
			check(
				"put back beside it when the hunt ends",
				phase() == "RoundEnd" and not Flash.inWall(root(me).CFrame)
			)
			check("with an ordinary body", root(me).CollisionGroup == "Avatars", root(me).CollisionGroup)
		else
			hold(mine, -20, 0, -1)
			hold(mates[1], -14, 0, -1)
			task.wait(4.5)
			check("without the Dead Zone nobody is hurt", not out(mates[1]))
		end
	elseif part == "dash" then
		hold(beast, 30, 16, -20)
		local from, direction, panel = wallSpot(5, 15)
		check("found a wall with room behind", from ~= nil, panel and panel.id)
		local function face(at, toward)
			put(me, at.X, at.Y, at.Z, at.X + toward.X * 10, at.Z + toward.Z * 10)
			task.wait(0.5)
			root(me).Anchored = false
			task.wait(0.4)
		end
		face(from, direction)
		local s = state(me)
		check("one button", s.buttons == "RoleB", s.buttons)
		local start = root(me).Position
		tell(me, "key", "RoleB")
		tell(me, "key", "RoleB")
		task.wait(0.6)
		local gone = (root(me).Position - start):Dot(direction)
		check("through one wall, and never past thirty-six studs", gone > 14 and gone < 36.8, gone)
		check("once", state(me).roleState.burstReadyAt - clock() > 6.5)
		check("I can walk on", not root(me).Anchored and tell(me, "steer", { -direction, 0.4 }).top > 10)
		start = root(me).Position
		tell(me, "key", "RoleB")
		task.wait(0.4)
		check("not again before eight seconds", (root(me).Position - start).Magnitude < 1)
		task.wait(8)
		-- Two walls: only up to the second.
		from, direction, panel = wallSpot(5, 12, "wall")
		check("found two walls in a row", from ~= nil)
		if from then
			face(from, direction)
			start = root(me).Position
			tell(me, "key", "RoleB")
			task.wait(0.6)
			gone = (root(me).Position - start):Dot(direction)
			check("through one and stopped by the next", gone > 5 and gone < 35.5, gone)
			check("beside it, not in it", not Flash.inWall(root(me).CFrame))
			check("walking on", tell(me, "steer", { -direction, 0.3 }).top > 8)
		end
		task.wait(8)
		-- The outside of the house: straight at it from close by.
		local room = Map.layout.rooms[1]
		for _, other in Map.layout.rooms do
			if other.floor == "Ground" and not other.sealed and other.x0 < room.x0 then
				room = other
			end
		end
		local edge = nil
		for step = 1, 40 do
			local z = room.z0 + 1.5 + (room.z1 - room.z0 - 3) * step / 41
			local point = Vector3.new(room.x0 + 2.2, room.y + 3, z)
			local hit = workspace:Blockcast(
				CFrame.new(point),
				Vector3.new(0.5, 4, 2),
				Vector3.new(-3, 0, 0),
				params()
			)
			if
				hit
				and not hit.Instance:GetAttribute("BreakableGroupId")
				and #workspace:GetPartBoundsInBox(CFrame.new(point), Vector3.new(1.6, 4, 2)) == 0
			then
				edge = point - Vector3.new(0, 3, 0)
				break
			end
		end
		if edge then
			face(edge, Vector3.new(-1, 0, 0))
			tell(me, "key", "RoleB")
			task.wait(0.5)
			check("never out of the house", root(me).Position.X > room.x0, root(me).Position.X)
		else
			print("[HARNESS] no clear stretch of outer wall in " .. room.id)
		end
		-- Frozen in the middle of it: before the wall, never in it.
		task.wait(8)
		from, direction = wallSpot(5, 15)
		face(from, direction)
		act(mine, "Burst")
		task.wait(0.05)
		Movement.freeze(mine.key, clock() + 1)
		task.wait(0.4)
		check("frozen halfway: not inside the wall", not Flash.inWall(root(me).CFrame))
		check("and held", root(me).Anchored)
		task.wait(1)
		check("then free", not root(me).Anchored)
		check("the Beast's circle is an ordinary one", state(me).ringWorld)
	end
	clean()
end

-- V8: bullets with a flight, arrows to where somebody came in, and a guide that ends where the throw does.
-- One person with bots that stand where they are put.
local function v8()
	local part = args.part
	local Bots = require(Services.BotService)
	local Actors = require(Services.ActorService)
	local Taunt = require(Services.TauntService)
	settings.IntermissionSeconds, settings.HideSeconds = 4, 3
	settings.HuntSeconds = args.seconds or 100
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(2)
	local me = Players:GetPlayers()[1]
	local mine = Actors.ofPlayer(me)
	if part == "guide" then
		Profiles.testSetWins(me, 60, 60)
		task.wait(1)
		tell(me, "buy", "Extractor")
		task.wait(2.5)
		tell(me, "loadout", { "taunt", "Extractor" })
	end
	for _ = 1, 4 do
		tell(me, "bots", 1)
		task.wait(0.35)
	end
	tell(me, "role", if part == "guide" then "Hider" else "Beast")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	local huntAt = workspace:GetServerTimeNow()
	Bots.stop()
	local function out(actor)
		return Round.statusOf(actor) ~= "Active"
	end
	local function hold(actor, x, y, z)
		putBot(actor, x, y, z)
		actor.model.HumanoidRootPart.Anchored = true
	end
	local function clean()
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
	end
	local function block(size, at)
		local item = Instance.new("Part")
		item.Anchored, item.Size, item.Position = true, size, at
		item.Parent = workspace
		return item
	end
	-- A long flat strip in the sky, away from everything. It is no floor of the house, and since V12 only what is
	-- joined by the house's floors is near: `v12 floors` tests that, so here everything is joined.
	require(Services.MapService).connected = function()
		return true
	end
	block(Vector3.new(400, 2, 60), Vector3.new(0, 300, 0))
	local bots = {}
	for _, actor in Round.activeHiders() do
		if actor ~= mine then
			table.insert(bots, actor)
			hold(actor, 150, 301, #bots * 6 - 30)
		end
	end

	if part == "gun" then
		put(me, 0, 301, 0, 50, 0)
		task.wait(1)
		local function fire(at)
			local head = me.Character.Head.Position
			local before = state(me).lastResult
			tell(me, "raw", { "Fire", (at - head).Unit })
			return workspace:GetServerTimeNow(), before
		end
		for index, distance in { 20, 80 } do
			local bot = bots[index]
			hold(bot, distance, 301, 0)
			task.wait(0.3)
			local gap = distance - 0.6 - settings.HitboxInflation -- the front of the box, side on
			local began = fire(bot.model.HumanoidRootPart.Position)
			check(`{distance} studs: nothing is hit at the click`, not out(bot))
			waitFor(2, function()
				return out(bot)
			end)
			local took = workspace:GetServerTimeNow() - began
			check(
				`{distance} studs: hit when the bullet gets there`,
				out(bot) and math.abs(took - gap / 120) < 0.09,
				string.format("%.3f s, %.3f expected", took, gap / 120)
			)
			task.wait(1.2)
		end
		local bot = bots[3]
		hold(bot, 80, 301, 0)
		local target = Vector3.new(80, 304.2, 0)
		local wall = block(Vector3.new(0.2, 12, 12), Vector3.new(78, 306, 0))
		fire(target)
		task.wait(1.1)
		check("a wall two tenths of a stud thick stops it", not out(bot) and state(me).lastResult == "Miss")
		wall.Position = Vector3.new(60, 330, 0)
		fire(target)
		task.wait(0.2)
		wall.Position = Vector3.new(60, 306, 0)
		task.wait(0.9)
		check("a wall that closes before it arrives stops it", not out(bot))
		wall.Material, wall.Transparency = Enum.Material.Glass, 0.6
		fire(target)
		task.wait(1.1)
		check("glass stops it", not out(bot))
		-- The edge: a sliver of shoulder outside, the aim just inside.
		wall.Size, wall.Position = Vector3.new(1, 12, 12), Vector3.new(78.5, 306, -6)
		fire(Vector3.new(78, 304.2, -0.4))
		task.wait(1.1)
		check("aimed at the edge of a wall: the wall", not out(bot))
		-- The muzzle through a wall
		local near = block(Vector3.new(0.4, 12, 12), Vector3.new(1.2, 306, 0))
		me.Character:PivotTo(CFrame.lookAt(Vector3.new(0.2, 304.2, 0), Vector3.new(50, 304.2, 0)))
		wall.Position = Vector3.new(60, 330, 0)
		task.wait(0.3)
		fire(target)
		task.wait(1.1)
		check("nothing shoots through the wall in front of the muzzle", not out(bot))
		near:Destroy()
		put(me, 0, 301, 0, 50, 0)
		wall.Size, wall.Position = Vector3.new(0.2, 12, 12), Vector3.new(60, 306, 0)
		task.wait(0.3)
		fire(target)
		task.wait(0.2)
		wall:Destroy()
		task.wait(0.9)
		check("a door that opens before it arrives lets it by", out(bot))
		task.wait(0.3)
		local shots = state(me).shots
		local began = fire(Vector3.new(0, 330, 50))
		task.wait(0.55)
		fire(Vector3.new(0, 330, 50))
		task.wait(0.1)
		check("pressed again after 0.55 s: no shot", state(me).shots == shots + 1)
		task.wait(1.05 - (workspace:GetServerTimeNow() - began))
		fire(Vector3.new(0, 330, 50))
		task.wait(0.2)
		check("after a second: one", state(me).shots == shots + 2, state(me).shots - shots)
		-- The round ends with one in the air.
		local Bullets = require(Services.BulletService)
		task.wait(1)
		fire(Vector3.new(0, 330, 50))
		task.wait(0.1)
		local up = Bullets.count()
		Round.tagMany(mine, { bots[4] })
		task.wait(0.3)
		check("the end of the round takes bullets with it", up == 1 and Bullets.count() == 0, up)
		check("and their pictures", state(me).bullets == 0, state(me).bullets)
		check("the Beast won", phase() == "RoundEnd")
	elseif part == "entry" then
		check(
			"the first scan is ready with the hunt",
			(function()
				tell(me, "scan")
				task.wait(0.4)
				return state(me).scans == 1
			end)()
		)
		put(me, 0, 301, 0, 0, -50) -- facing north
		tell(me, "look", Vector3.new(0, 0, -1))
		task.wait(1)
		check("nobody near, no arrow", state(me).arrows[1] == 0)
		local a, b = bots[1], bots[2]
		local function walk(bot, x0, z0, x1, z1, seconds)
			local began = os.clock()
			while true do
				local t = math.min((os.clock() - began) / seconds, 1)
				hold(bot, x0 + (x1 - x0) * t, 301, z0 + (z1 - z0) * t)
				if t >= 1 then
					return
				end
				task.wait()
			end
		end
		walk(a, 26, 0, 15, 0, 0.7)
		local at = workspace:GetServerTimeNow()
		task.wait(0.25)
		local s = state(me)
		check("one arrow to the east", s.arrows[1] == 1 and math.abs(s.arrows[2] - 90) < 4, s.arrows[2])
		check("the boost", me.Character.Humanoid.WalkSpeed == 17 * 1.25, me.Character.Humanoid.WalkSpeed)
		walk(a, 15, 0, 0, -15, 0.5)
		task.wait(0.15)
		s = state(me)
		check("it does not follow them", s.arrows[1] == 1 and math.abs(s.arrows[2] - 90) < 4, s.arrows[2])
		tell(me, "look", Vector3.new(1, 0, 0))
		task.wait(0.2)
		s = state(me)
		check("turning to face it brings it to the top", math.abs(s.arrows[2] or 99) < 6, s.arrows[2])
		tell(me, "look", Vector3.new(0, 0, -1))
		walk(b, 0, 26, 0, 15, 0.5)
		task.wait(0.2)
		s = state(me)
		check(
			"a second one has an arrow of their own",
			s.arrows[1] == 2 and math.abs(math.abs(s.arrows[2]) - 180) < 4,
			`{s.arrows[1]} {s.arrows[2]}`
		)
		waitFor(3, function()
			return state(me).arrows[1] < 2
		end)
		local lasted = workspace:GetServerTimeNow() - at
		check("three seconds", lasted > 2.5 and lasted < 3.35, lasted)
		waitFor(3, function()
			return state(me).arrows[1] == 0
		end)
		check("then none, though both are still inside", state(me).arrows[1] == 0 and state(me).tier == 1)
		for _ = 1, 6 do
			walk(a, 0, -20.4, 0, -19.6, 0.2)
			walk(a, 0, -19.6, 0, -20.4, 0.2)
		end
		check("shuffling at the edge is no new entry", state(me).arrows[1] == 0)
		walk(a, 0, -20.4, -24, 0, 0.6)
		task.wait(0.3)
		walk(a, -24, 0, -18, 0, 0.4)
		task.wait(0.25)
		s = state(me)
		check("a real return is", s.arrows[1] == 1 and math.abs(s.arrows[2] + 90) < 5, s.arrows[2])
		Round.tagMany(mine, { a })
		task.wait(0.3)
		check("it goes when they are caught", state(me).arrows[1] == 0)
		hold(b, 150, 301, 0)
		task.wait(0.4)
		check("the last one out ends the boost", me.Character.Humanoid.WalkSpeed == 17)
		-- Now the Beast walks up to somebody who stands still.
		hold(bots[3], 30, 301, 0)
		tell(me, "look", Vector3.new(0, 0, -1))
		root(me).Anchored = false
		task.wait(0.2)
		tell(me, "steer", { Vector3.new(1, 0, 0), 1 })
		task.wait(0.2)
		s = state(me)
		check("the Beast coming to them counts too", s.arrows[1] == 1, s.arrows[1])
		-- Scan times, by the server's own clock
		local Detection = require(Services.DetectionService)
		local before = state(me).scans
		waitFor(11, function()
			return workspace:GetServerTimeNow() > Detection.nextScanAt() + 0.2
		end)
		tell(me, "rawScan")
		task.wait(0.3)
		check("a second scan when it is ready", state(me).scans == before + 1, state(me).scans)
		before += 1
		local ready = Detection.nextScanAt()
		task.wait(ready - workspace:GetServerTimeNow() - 0.6)
		tell(me, "rawScan")
		task.wait(0.15)
		check("no second scan before ten seconds", state(me).scans == before, state(me).scans)
		task.wait(math.max(0, ready + 0.2 - workspace:GetServerTimeNow()))
		tell(me, "rawScan")
		task.wait(0.4)
		check("a second one after ten", state(me).scans == before + 1, state(me).scans)
	elseif part == "guide" then
		local beast = Round.hunter()
		hold(beast, 150, 301, 20)
		put(me, 0, 301, 0, 50, 0)
		local wall = block(Vector3.new(1, 30, 30), Vector3.new(20, 310, 0))
		local function try(name, target, kind)
			tell(me, "aimAt", target)
			task.wait(0.3)
			tell(me, "key", "RoleA")
			task.wait(0.45)
			local guide = state(me).guide
			Taunt.lastImpact = nil
			tell(me, "key", "RoleB")
			tell(me, "key", "RoleB")
			waitFor(2, function()
				return Taunt.lastImpact ~= nil
			end)
			local impact = Taunt.lastImpact
			local apart = if guide and impact then (guide.at - impact.position).Magnitude else 99
			check(
				`{name}: the guide ends where the throw does`,
				apart <= 0.5 and guide.kind == kind,
				string.format("%.3f studs, %s", apart, guide and guide.kind or "no guide")
			)
			task.wait(1.1)
			return guide
		end
		for _, distance in { 8, 20, 34 } do
			wall.Position = Vector3.new(distance + 0.5, 310, 0)
			local guide = try(`{distance} studs`, Vector3.new(distance, 304, 0), "Ring")
			check(`{distance} studs: in reach`, guide and guide.reaches)
		end
		wall.Position = Vector3.new(0, 350, 0)
		local guide = try("out of reach", Vector3.new(70, 312, 0), "Bracket")
		check("and says so", guide and not guide.reaches)
		wall.Size, wall.Position = Vector3.new(60, 1, 30), Vector3.new(20, 308.5, 0)
		try("a low ceiling", Vector3.new(30, 308, 0), "Ring")
		wall.Position = Vector3.new(0, 350, 0)
		try("nearly straight up", Vector3.new(0.4, 340, 0), "Bracket")
		wall.Size, wall.Position = Vector3.new(0.4, 12, 12), Vector3.new(0.6, 306, 0)
		try("right behind a wall", Vector3.new(30, 304, 0), "Cross")
		wall.Position = Vector3.new(0, 350, 0)
		hold(beast, 15, 301, 0)
		try("the Beast itself", Vector3.new(15, 304, 0), "Ring")
		check("that one counts", state(me).roleState.injector.hits == 1, state(me).roleState.injector.hits)
		tell(me, "key", "RoleA")
		task.wait(0.4)
		check("the guide is up", state(me).guide ~= nil)
		root(me).Anchored = false
		tell(me, "aimAt")
		check("walking goes on while aiming", tell(me, "steer", { Vector3.new(0, 0, 1), 0.5 }).top > 14)
		check(
			"jumping too",
			(function()
				local y = root(me).Position.Y
				tell(me, "jump")
				task.wait(0.25)
				return root(me).Position.Y > y + 1
			end)()
		)
		Round.tagMany(beast, { mine })
		task.wait(0.4)
		check("caught: no guide left", state(me).guide == nil and state(me).buttons == "")
	end
	print("[HARNESS] hunt began", huntAt)
	clean()
end

-- One person: the collection, gemstones, movement, the eye and the developers' test runs.
local function keep()
	local Trade = require(Services.TradeService)
	local Runs = require(Services.AdminRunService)
	local Dev = require(Services.DevService)
	local Duel = require(Services.DuelService)
	settings.HuntSeconds = 120
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(3)
	local me = Players:GetPlayers()[1]
	local id = me.UserId

	-- Movement, on the lobby floor
	for _, spec in
		{
			{ "forwards", Vector3.new(0, 0, -1) },
			{ "sideways", Vector3.new(1, 0, 0) },
			{ "on the diagonal", Vector3.new(1, 0, 1).Unit },
			{ "half a stick", Vector3.new(0.5, 0, 0) },
		}
	do
		local feel = tell(me, "feel", spec[2])
		local name = spec[1]
		check(`{name}: 90% within 0.12 s`, feel.up <= 0.125, string.format("%.3f", feel.up))
		check(`{name}: the other way within 0.2 s`, feel.back <= 0.2, string.format("%.3f", feel.back))
		check(`{name}: stands within 0.16 s`, feel.down <= 0.165, string.format("%.3f", feel.down))
		check(
			`{name}: the right speed`,
			math.abs(feel.top - feel.speed * spec[2].Magnitude) < 0.6,
			string.format("%.2f of %.2f", feel.top, feel.speed * spec[2].Magnitude)
		)
	end
	local still = tell(me, "joints", { false, 0.6 })
	check("standing: hardly anything moves", (still.most.RightHip or still.most["Right Hip"] or 9) < 0.15)
	check("no animation of Roblox's own runs", still.tracks == 0, still.tracks)
	-- What comes with a skin
	Profiles.testSetWins(me, 45, 45)
	task.wait(0.4)
	tell(me, "buy", "Fire")
	task.wait(2.5)
	tell(me, "buy", "DarkLord")
	task.wait(2.5)
	local s = state(me)
	check("Fire brings its gem, both with an identity", s.copies[`{id}:Fire`] and s.copies[`{id}:GemFire`])
	check(
		"Dark Lord costs 30 and brings the Red Crystal",
		s.trophies == 5 and s.copies[`{id}:DarkLord`] and s.copies[`{id}:GemRed`],
		s.trophies
	)
	tell(me, "buy", "DarkLord")
	task.wait(1.5)
	check("never twice", state(me).trophies == 5)
	-- The Studio account may really own the Electric pass, and then its gemstone too.
	local other = if s.copies[`{id}:GemPlasma`] then "GemNobodyHas" else "GemPlasma"
	for _, choice in { { "skin", "DarkLord" }, { "gem", "GemFire" }, { "gem", other } } do
		tell(me, "loadout", choice)
		task.wait(0.5)
	end
	s = state(me)
	check(
		"any gem with any skin, and only what is owned",
		s.loadout.skin == "DarkLord" and s.loadout.gem == "GemFire",
		`{s.loadout.skin} {s.loadout.gem}`
	)
	task.wait(3)
	Profiles.testReload(me)
	task.wait(1.5)
	s = state(me)
	check(
		"the same after coming back",
		s.loadout.skin == "DarkLord" and s.loadout.gem == "GemFire" and s.copies[`{id}:GemRed`] ~= nil
	)

	-- The eye
	check("the eye is there in the lobby", s.eye and s.eyeName == "Hide interface" and s.bar)
	for index = 1, 10 do
		tell(me, "eye")
		local hidden = state(me)
		tell(me, "eye")
		local back = state(me)
		if hidden.menus or not hidden.eye or not back.bar then
			check(`hide and show {index}`, false)
		end
	end
	tell(me, "menu", "Shop")
	tell(me, "eye")
	s = state(me)
	check("hiding closes what was open", not s.menus and s.eye and s.eyeName == "Show interface")
	check("nothing opens while it is hidden", tell(me, "menu", "Shop") == "" and not state(me).menus)

	-- Developers' runs
	local real = Dev.isAuthorized
	Dev.isAuthorized = function()
		return false
	end
	tell(me, "run", { "Start", "King", "Practice" })
	task.wait(0.6)
	check("nobody else can start one", Runs.testRun(me) == nil and not Duel.isDueling(me))
	check("or even see the panel", state(me).run == nil or state(me).run.admin == false)
	Dev.isAuthorized = function()
		return true
	end
	local before = Profiles.testStored(me)
	for _, mode in { "Qualifying", "Practice" } do
		tell(me, "run", { "Start", "Wild", mode })
		task.wait(0.5)
		for _ = 1, 3 do
			tell(me, "run", { "Round", "Win" })
			task.wait(0.4)
		end
		local run = Runs.testRun(me)
		check(
			`Call of the Wild as {mode}`,
			if mode == "Qualifying"
				then run.state == "Won" and run.wild.challenges.wild.state == "Complete"
				else run.state == "Running" and run.wild.challenges.wild.streak == 0,
			run.state
		)
	end
	tell(me, "run", { "Start", "Wild", "Qualifying" })
	task.wait(0.4)
	tell(me, "run", { "Round", "Win" })
	task.wait(0.4)
	tell(me, "run", { "Round", "Loss" })
	task.wait(0.4)
	check("a loss fails it", Runs.testRun(me).state == "Lost")
	tell(me, "run", { "Restart" })
	task.wait(0.4)
	check("restarted from nothing", Runs.testRun(me).wild.challenges.wild.streak == 0)
	tell(me, "run", { "Start", "King", "Qualifying" })
	check(
		"the King's hall opens",
		waitFor(4, function()
			return Duel.session(me) ~= nil and Runs.testRun(me).state == "Running"
		end)
	)
	task.wait(3.5)
	local session = Duel.session(me)
	waitFor(5, function()
		return session.duel.state == "Fight"
	end)
	session.duel.health = 1
	root(me).Anchored = false
	local turn = 0
	waitFor(12, function()
		if session.duel.state == "Fight" and session.robot.model then
			turn += math.pi / 2
			local at = session.robot.model.HumanoidRootPart.Position
			me.Character:PivotTo(CFrame.lookAt(at + Vector3.new(math.cos(turn), 0, math.sin(turn)) * 3.4, at))
			task.wait(0.15)
			tell(me, "duel", "Punch")
			task.wait(0.3)
		end
		return Runs.testRun(me).state ~= "Running"
	end)
	task.wait(0.4)
	local title = state(me).duelTitle
	check("it can be won", Runs.testRun(me).state == "Won", Runs.testRun(me).state)
	local stored = Profiles.testStored(me)
	check(
		"and nothing was saved",
		not stored.challenges.king
			and stored.trophies == before.trophies
			and stored.lifetimeWins == before.lifetimeWins
			and stored.challenges.wild.state == "Idle"
	)
	check("the screen says so", string.find(title, "TEST RUN") ~= nil, title)
	tell(me, "run", { "Restart" })
	check(
		"again",
		waitFor(6, function()
			local now = Duel.session(me)
			return now ~= nil and now ~= session
		end)
	)
	tell(me, "run", { "End" })
	check(
		"ended: back in the lobby",
		waitFor(8, function()
			return not Duel.isDueling(me) and root(me) ~= nil and Runs.testRun(me) == nil
		end)
	)
	check("each step is in the log", #Runs.log >= 10, #Runs.log)

	-- Queued during a round, and the gemstone
	tell(me, "bots", 1)
	task.wait(0.3)
	tell(me, "role", "Beast") -- only taken once there is a bot
	tell(me, "bots", 1)
	check(
		"a round starts",
		waitFor(60, function()
			return phase() == "HidePhase"
		end)
	)
	task.wait(1)
	local walker
	for _, actor in Round.activeHiders() do
		walker = if actor.player then walker else actor
	end
	check("asked to be the Beast, and is", state(me).role == "Seeker", `{state(me).role} {state(me).wish}`)
	local walk = tell(me, "joints", { walker.key, 1.5 })
	check(
		"a bot that walks swings its legs",
		walk.most["Right Hip"] > 0.4,
		`{walk.most["Right Hip"]}, {walker.model.HumanoidRootPart.AssemblyLinearVelocity.Magnitude} studs/s`
	)
	check("and its arms", walk.most["Right Shoulder"] > 0.2, walk.most["Right Shoulder"])
	check("one walker for each body", walk.walkers == 3, walk.walkers)
	s = state(me)
	check("no eye in a round", not s.eye and not s.bar)
	check("the Beast wears the Dark Lord", me.Character.Outfit:GetAttribute("Skin") == "DarkLord")
	tell(me, "run", { "Start", "King", "Practice" })
	task.wait(1.2)
	check(
		"asked for in a round: it waits, and the round goes on",
		Runs.testRun(me).state == "Queued" and phase() ~= "WaitingForPlayers"
	)
	tell(me, "run", { "End" })
	waitFor(20, function()
		return phase() == "HuntPhase"
	end)
	require(Services.BotService).stop()
	task.wait(0.5)
	local list = Round.activeHiders()
	Round.tagMany(Round.hunter(), { list[1] })
	task.wait(0.3)
	s = state(me)
	check(
		"one catch, one flash at the Beast's edge and nothing in the world",
		s.gems[1] == 0 and s.gems[2] == 1,
		`{s.gems[1]} {s.gems[2]}`
	)
	Round.tagMany(Round.hunter(), { list[1] })
	task.wait(0.2)
	check("the same one again: nothing", state(me).gems[2] == 1)
	Round.tagMany(Round.hunter(), { list[2] })
	waitFor(20, function()
		return phase() == "WaitingForPlayers" or phase() == "Intermission"
	end)
	task.wait(2)
	s = state(me)
	check("back in the lobby it is still hidden", s.eye and s.eyeName == "Show interface" and not s.bar)
	tell(me, "eye")
	check("and comes back", state(me).bar)
	check("in their own body", ownAvatar(me.Character))
	Dev.isAuthorized = real
	check("trading alone: nobody to trade with", not Trade.isTrading(me))
	local errors = faults(state(me).errors)
	check("client log is clean", #errors == 0, table.concat(errors, " | "))
end

-- Two people: the table, every refusal, a trade that loses its connection and one that does not.
local function trade()
	local Trade = require(Services.TradeService)
	check(
		"two load",
		waitFor(60, function()
			local list = Players:GetPlayers()
			return #list == 2
				and root(list[1])
				and root(list[2])
				and Profiles.isReady(list[1])
				and Profiles.isReady(list[2])
		end)
	)
	task.wait(3)
	local list = Players:GetPlayers()
	table.sort(list, function(x, y)
		return x.UserId < y.UserId
	end)
	local a, b = list[1], list[2]
	Trade.testPolicy = { [a.Name] = true, [b.Name] = false }
	Profiles.testGrant(a, { Fire = "Earned", Ice = "Paid" })
	Profiles.testGrant(b, { DarkLord = "Earned", Fire = "Earned" })
	task.wait(0.5)
	tell(a, "loadout", { "skin", "Fire" })
	tell(a, "loadout", { "gem", "GemFire" })
	task.wait(0.5)

	tell(a, "trade", { "Invite", a.UserId })
	task.wait(0.3)
	check("nobody trades with themselves", state(a).invite == nil)
	tell(b, "eye")
	tell(a, "trade", { "Invite", b.UserId })
	task.wait(0.6)
	local s = state(b)
	check("asked by name", s.invite and s.invite.userId == a.UserId and s.invite.name == a.Name)
	check("with the lobby hidden: only a dot", s.eyeDot and not s.menus)
	tell(b, "eye")
	tell(b, "trade", { "Answer", s.invite.id, false })
	task.wait(0.4)
	check("no is no", not Trade.isTrading(a) and state(b).invite == nil)
	task.wait(3)
	tell(a, "trade", { "Invite", b.UserId })
	task.wait(0.4)
	check("and not asked again at once", state(b).invite == nil)
	tell(b, "trade", { "Invite", a.UserId })
	task.wait(0.4)
	s = state(a)
	tell(a, "trade", { "Answer", s.invite and s.invite.id or "", true })
	task.wait(1)
	local sa, sb = state(a).trade, state(b).trade
	check("both at one table", sa and sb and sa.id == sb.id and sa.revision == sb.revision)
	check(
		"the eye does not hide it",
		(function()
			tell(a, "eye")
			return state(a).bar and tell(a, "menu", "Shop") == "Trade"
		end)()
	)
	local A, B = `{a.UserId}:`, `{b.UserId}:`
	local function offer(player, id, on)
		local now = state(player).trade
		tell(player, "trade", { "Offer", now.id, now.revision, { id = id, on = on } })
		task.wait(0.35)
	end
	local function act(player, action, revision)
		local now = state(player).trade
		tell(player, "trade", { action, now.id, revision or now.revision })
		task.wait(0.35)
	end
	offer(a, `{A}Ice`, true)
	check("something paid for stays when one may not trade it", #state(a).trade.give == 0)
	offer(a, `{B}DarkLord`, true)
	check("nobody offers what is not theirs", #state(a).trade.give == 0)
	offer(a, "Default", true)
	offer(a, "NoGem", true)
	check("the plain ones cannot be offered", #state(a).trade.give == 0)
	act(a, "Lock")
	check("an empty table cannot be locked", not state(a).trade.locked)
	offer(a, `{A}Fire`, true)
	offer(b, `{B}DarkLord`, true)
	offer(b, `{B}GemRed`, true)
	sa, sb = state(a).trade, state(b).trade
	check("a gives one, gets two", #sa.give == 1 and #sa.get == 2 and #sb.get == 1 and #sb.give == 2)
	local old = sa.revision
	act(a, "Lock")
	act(b, "Lock")
	sa = state(a).trade
	check("both locked: a look before a yes", sa.state == "Review")
	act(a, "Confirm")
	check("a yes in the first three seconds is none", not state(a).trade.confirmed)
	act(b, "Unlock")
	sa = state(a).trade
	check("unlocking opens both", sa.state == "Editing" and not sa.locked and sa.revision > old)
	act(a, "Lock")
	act(b, "Lock")
	task.wait(3.1)
	act(a, "Confirm", old)
	check("a yes to an older table is none", not state(a).trade.confirmed)
	act(a, "Confirm")
	check("one yes changes nothing", state(a).trade.confirmed and state(a).copies[`{A}Fire`] ~= nil)
	act(b, "Confirm")
	check(
		"both: settled",
		waitFor(8, function()
			return not Trade.isTrading(a) and not Trade.isTrading(b)
		end)
	)
	task.wait(0.6)
	sa, sb = state(a), state(b)
	check(
		"each thing changed hands, with its identity",
		sa.copies[`{B}DarkLord`]
			and sa.copies[`{B}GemRed`]
			and not sa.copies[`{A}Fire`]
			and sb.copies[`{A}Fire`]
			and sb.copies[`{B}Fire`]
			and not sb.copies[`{B}DarkLord`]
	)
	check("nothing is on hold", not sa.copies[`{A}Ice`].hold and not Profiles.isTradePending(a))
	check(
		"the last one comes off, the gem stays on",
		sa.loadout.skin == "Default" and sa.loadout.gem == "GemFire"
	)
	check("a receipt", string.find(sa.receipt, "TRADE COMPLETE") ~= nil, sa.receipt)
	Profiles.testReload(a)
	Profiles.testReload(b)
	task.wait(1.5)
	check(
		"the same after coming back",
		state(a).copies[`{B}DarkLord`] ~= nil and state(b).copies[`{A}Fire`] ~= nil
	)
	tell(a, "buy", "Fire")
	task.wait(1.5)
	check("what was traded away is not sold again", state(a).copies[`{A}Fire`] == nil)

	-- The store goes away right after the decision.
	tell(b, "trade", { "Invite", a.UserId })
	task.wait(3.2)
	tell(b, "trade", { "Invite", a.UserId })
	task.wait(0.4)
	s = state(a)
	tell(a, "trade", { "Answer", s.invite and s.invite.id or "", true })
	task.wait(0.8)
	offer(a, `{B}DarkLord`, true)
	offer(b, `{A}Fire`, true)
	act(a, "Lock")
	act(b, "Lock")
	task.wait(3.1)
	local id = state(a).trade.id
	local writes = 0
	Trade.testCut = function(kind)
		writes += 1
		local deal = Trade.testJournal(id)
		return kind == "profile" and deal ~= nil and deal.state == "COMMITTED"
	end
	act(a, "Confirm")
	act(b, "Confirm")
	task.wait(1.5)
	sa = state(a)
	check("said to be still settling", string.find(sa.receipt, "SETTLING") ~= nil, sa.receipt)
	check("nobody can use or trade them meanwhile", Profiles.isTradePending(a))
	Trade.testCut = nil
	check(
		"finished by itself later",
		waitFor(20, function()
			return not Profiles.isTradePending(a) and not Profiles.isTradePending(b)
		end)
	)
	task.wait(0.5)
	sa, sb = state(a), state(b)
	local function count(copies, other)
		local number = 0
		for _, copies_ in { copies, other } do
			for _ in copies_ do
				number += 1
			end
		end
		return number
	end
	check(
		"both halves, once",
		sa.copies[`{A}Fire`]
			and sb.copies[`{B}DarkLord`]
			and not sa.copies[`{B}DarkLord`]
			and count(sa.copies, sb.copies) == 8,
		count(sa.copies, sb.copies)
	)

	-- The Great Samurai: only where both may trade what was paid for. The quest stays with the person who did it.
	local Rules = require(ReplicatedStorage.Shared.Collection)
	Profiles.testChange(a, function(profile)
		profile.copies = Rules.give(profile.copies, a.UserId, "GreatSamurai", "test", "Earned")
		profile.blackSword = { progress = 3, unlocked = false, rounds = { r1 = 1, r2 = 2, r3 = 3 } }
		return profile
	end)
	task.wait(0.4)
	tell(a, "loadout", { "taunt", "GreatSamurai" })
	task.wait(0.4)
	check("worn before the trade", state(a).loadout.taunt == "GreatSamurai", state(a).loadout.taunt)
	local role = `{a.UserId}:GreatSamurai:test`
	local function sit()
		task.wait(3.2)
		tell(b, "trade", { "Invite", a.UserId })
		task.wait(0.4)
		local invite = state(a).invite
		tell(a, "trade", { "Answer", invite and invite.id or "", true })
		task.wait(0.8)
		check("a table for the role", Trade.isTrading(a))
	end
	sit()
	offer(a, role, true)
	check("the role stays when one may not trade it", #state(a).trade.give == 0)
	act(a, "Cancel")
	Trade.testPolicy = { [a.Name] = true, [b.Name] = true }
	sit()
	for _, other in { "Dash", "DownwardSmash", "BlackSword", "ScreamPunch" } do
		offer(a, other, true)
	end
	check("no other role, ability or quest can be offered", #state(a).trade.give == 0)
	offer(a, role, true)
	offer(b, `{B}DarkLord`, true)
	check("the role is on the table when both may", #state(a).trade.give == 1, #state(a).trade.give)
	act(a, "Lock")
	act(b, "Lock")
	task.wait(3.1)
	act(a, "Confirm")
	act(b, "Confirm")
	check(
		"the role: settled",
		waitFor(8, function()
			return not Trade.isTrading(a) and not Trade.isTrading(b)
		end)
	)
	task.wait(0.8)
	sa, sb = state(a), state(b)
	check("the role changed hands", sb.copies[role] ~= nil and sa.copies[role] == nil)
	check("it came off", sa.loadout.taunt ~= "GreatSamurai", sa.loadout.taunt)
	check("the quest did not go with it", sa.quest.progress == 3 and sb.quest.progress == 0)
	Profiles.testReload(a)
	Profiles.testReload(b)
	task.wait(1.5)
	check("the same after coming back", state(b).copies[role] ~= nil and state(a).copies[role] == nil)
	task.wait(3)

	-- Off means off, and a cancel gives nothing away.
	tell(b, "trade", { "Invite", a.UserId })
	task.wait(0.4)
	s = state(a)
	tell(a, "trade", { "Answer", s.invite and s.invite.id or "", true })
	task.wait(0.6)
	check("a third table", Trade.isTrading(a))
	settings.TradingEnabled = false
	task.wait(0.8)
	check("switched off: it closes", not Trade.isTrading(a) and not Trade.isTrading(b))
	settings.TradingEnabled = true
	tell(a, "trade", { "Open", false })
	task.wait(3)
	tell(b, "trade", { "Invite", a.UserId })
	task.wait(0.4)
	check("not asked when invites are off", state(a).invite == nil)
	for _, player in { a, b } do
		local errors = faults(state(player).errors)
		check(`{player.Name}: client log is clean`, #errors == 0, table.concat(errors, " | "))
	end
end

-- V9. fire: burning furniture, by a person. beast: a ProBot as the Beast, once with each preset. hiders: ProBots
-- hiding from a person. rounds: whole rounds of bots only watched, for leaks.
local function v9()
	local part = args.part
	local Bots = require(Services.BotService)
	local Burn = require(Services.BurnService)
	local Map = require(Services.MapService)
	local Taunt = require(Services.TauntService)
	local BurnRules = require(ReplicatedStorage.Shared.BurnRules)
	local Skill = require(ServerScriptService.Server.Logic.BotSkill)
	local CollectionService = game:GetService("CollectionService")
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.ResultsSeconds =
		8, 6, args.seconds or 120, 4
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1)
	local me = Players:GetPlayers()[1]
	local function hunt()
		check(
			"the hunt starts",
			waitFor(60, function()
				return phase() == "HuntPhase"
			end)
		)
		task.wait(0.3)
	end
	local function clean()
		local s = state(me)
		check("client log is clean", #faults(s.errors) == 0, table.concat(faults(s.errors), " | "))
	end

	if part == "fire" then
		settings.HuntSeconds, settings.WheelEvery = 400, 99
		Settings.openPreview = true
		local Dev = require(Services.DevService)
		Dev.announce(
			me,
			Dev.set(me, true, function()
				return true
			end)
		)
		task.wait(0.5)
		tell(me, "loadout", { "weapon", "Flamethrower" })
		task.wait(0.3)
		tell(me, "bots", 1)
		task.wait(0.3)
		tell(me, "bots", 2)
		task.wait(0.4)
		check(
			"one Bot and one ProBot, by name",
			Bots.count() == 2
				and Bots.proCount() == 1
				and Bots.list()[2].name == "ProBot 2"
				and state(me).proBots == 1,
			`{Bots.count()} {Bots.proCount()} {Bots.list()[2].name}`
		)
		for round = 1, 2 do
			tell(me, "role", "Beast")
			hunt()
			Bots.stop()
			for index, bot in Round.activeHiders() do
				putBot(bot, 0, 301, index * 6)
				bot.model.HumanoidRootPart.Anchored = true
			end
			local tagged, wrong, kinds = 0, 0, {}
			for _, item in CollectionService:GetTagged(BurnRules.TAG) do
				if item:IsDescendantOf(workspace) then
					tagged += 1
					kinds[item.Name] = true
					wrong += if BurnRules.allowed(item.Name, item:GetAttribute("BreakableGroupId"))
						then 0
						else 1
				end
			end
			check(`round {round}: burnable parts are marked`, tagged > 20 and wrong == 0, tagged)
			check(
				`round {round}: a fresh house`,
				Burn.count() == 0
					and Map.brokenCount() == 0
					and #CollectionService:GetTagged(BurnRules.BURNING) == 0
			)
			-- Standing before each of the first few pieces, close by and level with it.
			local groups, spots = {}, {}
			for _, item in CollectionService:GetTagged(BurnRules.TAG) do
				local id = item:GetAttribute("BreakableGroupId")
				if item:IsDescendantOf(workspace) and not groups[id] and item.Position.Y < 9 then
					groups[id] = true
					for turn = 0, 7 do
						local way = Vector3.new(math.cos(turn * math.pi / 4), 0, math.sin(turn * math.pi / 4))
						local at = Vector3.new(item.Position.X, 3.2, item.Position.Z) + way * 9
						local eye = at + Vector3.new(0, 1.5, 0)
						local params = require(Services.ActorService).worldParams()
						local hit = workspace:Raycast(eye, item.Position - eye, params)
						if
							hit
							and hit.Instance:GetAttribute("BreakableGroupId") == id
							and #workspace:GetPartBoundsInBox(CFrame.new(at), Vector3.new(2, 4, 2)) == 0
						then
							table.insert(spots, { id = id, at = at, item = item, kind = item.Name })
							break
						end
					end
				end
			end
			check(`round {round}: pieces to burn`, #spots >= 4, #spots)
			local burst = 0
			for index = 1, math.min(#spots, if round == 1 then 3 else 1) do
				local spot = spots[index]
				if Map.isBroken(spot.id) or Burn.isBurning(spot.id) then
					continue
				end
				local aim = spot.item.Position - (spot.at + Vector3.new(0, 1.5, 0))
				tell(me, "look", aim)
				put(me, spot.at.X, 0, spot.at.Z, spot.item.Position.X, spot.item.Position.Z)
				task.wait(0.5)
				task.spawn(tell, me, "hold", 3.2)
				local lit = waitFor(4, function()
					return Burn.isBurning(spot.id)
				end)
				local from = os.clock()
				check(`{spot.kind} {spot.id} catches fire`, lit)
				if not lit then
					continue
				end
				burst += 1
				local standing = #Map.partsOf(spot.id) > 0 and spot.item.Parent ~= nil
				local gone = waitFor(4, function()
					return Map.isBroken(spot.id)
				end)
				check(
					`{spot.kind} {spot.id} is gone after 2.5 s, touched all the while`,
					standing and gone and math.abs(os.clock() - from - 2.5) < 0.25,
					string.format("%.2f", os.clock() - from)
				)
				local solid = 0
				for _, item in Map.partsOf(spot.id) do
					solid += if item.Parent and item.CanCollide then 1 else 0
				end
				check(`{spot.kind} {spot.id} blocks nobody any more`, solid == 0, solid)
				task.wait(1.5)
			end
			waitFor(4, function()
				return Burn.count() == 0
			end)
			task.wait(0.4)
			local bad = {}
			for _, id in Map.brokenGroups() do
				for _, item in Map.partsOf(id) do
					if not BurnRules.allowed(item.Name, id) then
						table.insert(bad, item.Name)
					end
				end
			end
			check("only furniture on the list is gone", #bad == 0, table.concat(bad, " "))
			check("the Beast's outlines lost it too", state(me).broken == Map.brokenCount(), state(me).broken)
			info("hands", state(me).hands, "bar", state(me).energy)
			-- Every protected piece, right in the flame's own way in.
			local refused, asked = 0, 0
			for _, item in mansions()[1]:GetDescendants() do
				if item:IsA("BasePart") and not CollectionService:HasTag(item, BurnRules.TAG) then
					asked += 1
					refused += if Burn.ignite(Round.context().roundId, item:GetAttribute("BreakableGroupId"))
						then 0
						else 1
				end
			end
			check(
				"nothing else in the house can be lit",
				asked > 200 and refused == asked,
				`{refused}/{asked}`
			)
			-- Something still burning when the round ends must not go off in the next.
			local last = nil
			for id in groups do
				if not Map.isBroken(id) then
					last = id
					break
				end
			end
			check("one more, just before the end", last ~= nil and Burn.ignite(Round.context().roundId, last))
			Round.tagMany(Round.hunter(), Round.activeHiders())
			check("the round ends and every fire is out", waitFor(5, function()
				return phase() == "RoundEnd"
			end) and Burn.count() == 0 and #CollectionService:GetTagged(BurnRules.BURNING) == 0)
			waitFor(20, function()
				return phase() ~= "RoundEnd"
			end)
			task.wait(1)
			check("nothing burnt is left behind on the screen", state(me).fires == 0 and state(me).puffs == 0)
			check("no weapon left on the screen", state(me).hands == "", state(me).hands)
		end
		clean()
		return
	end

	-- A person who only hides, out of the way, with ProBots round them; or bots alone against the clock.
	if part == "beast" then
		settings.WheelEvery = 99
		for _ = 1, 3 do
			tell(me, "bots", if args.normal then 1 else 2)
			task.wait(0.3)
		end
		local list = if args.normal then { { name = "Normal" } } else Skill.PRESETS
		for index, preset in list do
			if args.only and args.only ~= index then
				continue
			end
			Settings.forcedSeeker = "B:1"
			if args.normal then
				Settings.forcedLoadout = nil
			else
				local loadout = table.clone(require(ReplicatedStorage.Shared.Catalog).default)
				loadout.weapon, loadout.circle, loadout.ability = preset.weapon, preset.circle, preset.ability
				Settings.forcedLoadout = loadout
			end
			table.clear(Bots.decisions)
			Bots.fastestTurn, Bots.paths = 0, 0
			hunt()
			local beast = Round.hunter()
			check(`{preset.name}: the bot is the Beast`, beast.key == "B:1", beast.name)
			if args.stand then
				put(me, 0, 0, -1) -- in the middle of the hall, standing still
			else
				put(me, 0, 301, 0) -- on the roof of the world: only the bots are hunted
			end
			local caught = nil
			local fire = { seconds = 0, near = 0, inCone = 0, open = 0 }
			local began, moved, last = os.clock(), 0, beast.model.HumanoidRootPart.Position
			local actions, still, longest = {}, 0, 0
			while phase() == "HuntPhase" and os.clock() - began < (args.watch or 60) do
				task.wait(0.1)
				local body = beast.model and beast.model:FindFirstChild("HumanoidRootPart")
				if not body then
					break
				end
				local step = (body.Position - last).Magnitude
				moved += step
				still = if step < 0.1 then still + 0.1 else 0
				longest = math.max(longest, still)
				last = body.Position
				local action = beast.model:GetAttribute("BeastAction")
				if action then
					actions[action] = (actions[action] or 0) + 1
				end
				if args.stand and not caught and state(me).status ~= "Active" then
					caught = os.clock() - began
				end
				local aim = beast.model:GetAttribute("BeastAim")
				if action == "Firing" and typeof(aim) == "Vector3" then
					fire.seconds += 0.1
					local near, cone, open = 0, 0, 0
					for _, actor in Round.activeHiders() do
						local other = require(Services.ActorService).root(actor)
						local way = other and other.Position - body.Position
						if way and way.Magnitude < 20 then
							near = 0.1
							if way.Unit:Dot(aim) > 0.866 then
								cone = 0.1
								local params = require(Services.ActorService).worldParams()
								if not workspace:Raycast(body.Position, way, params) then
									open = 0.1
								end
							end
						end
					end
					fire.near += near
					fire.inCone += cone
					fire.open += open
				end
			end
			local took = os.clock() - began
			local d = Bots.decisions
			local least, most, sources, waits = math.huge, 0, {}, 0
			for _, item in d do
				least = math.min(least, item.waited)
				sources[item.source] = (sources[item.source] or 0) + 1
			end
			local gaps = {}
			for at = 2, #d do
				table.insert(gaps, d[at].clock - d[at - 1].clock)
			end
			table.sort(gaps)
			local skill = if args.normal then Skill.Normal else Skill.Pro
			local text = {}
			for key, value in sources do
				table.insert(text, `{key} {value}`)
			end
			for key, value in actions do
				table.insert(text, `{key} {value / 10}s`)
			end
			info(
				string.format(
					"%s: %d attacks in %.0f s, walked %.0f, longest still %.1f, %d hiders left, first wait %.2f, turn %.0f, paths %.1f/s, %s",
					preset.name,
					#d,
					took,
					moved,
					longest,
					alive(),
					least,
					Bots.fastestTurn,
					Bots.paths / took,
					table.concat(text, ", ")
				)
			)
			if args.stand then
				info(preset.name, "caught the person after", tostring(caught))
			end
			if fire.seconds > 0 then
				info(
					string.format(
						"%s: fire %.1fs, somebody in reach %.1fs, in the cone %.1fs, nothing between %.1fs",
						preset.name,
						fire.seconds,
						fire.near,
						fire.inCone,
						fire.open
					)
				)
			end
			check(`{preset.name}: it hunts and attacks`, #d >= 2 and moved > 40, `{#d} {moved}`)
			check(`{preset.name}: never faster than its reaction`, least >= skill.react[1] - 0.02, least)
			check(
				`{preset.name}: never turns faster than it can`,
				Bots.fastestTurn <= skill.turn + 1,
				Bots.fastestTurn
			)
			check(`{preset.name}: never stands stuck`, longest < 12, longest)
			check(`{preset.name}: paths stay cheap`, Bots.paths / took < 12, Bots.paths / took)
			if phase() == "HuntPhase" then
				Round.tagMany(beast, Round.activeHiders())
			end
			waitFor(30, function()
				return phase() ~= "HuntPhase" and phase() ~= "RoundEnd"
			end)
		end
		clean()
		return
	end

	if part == "hiders" then
		settings.WheelEvery = 99
		Settings.openPreview = true
		for _ = 1, 4 do
			tell(me, "bots", if args.normal then 1 else 2)
			task.wait(0.3)
		end
		Settings.forcedSeeker = me.Name
		hunt()
		local used, kinds = {}, {}
		local kits = 0
		for _, bot in Round.activeHiders() do
			local taunt = (Taunt.kitOf(bot.key, 0) or { taunt = "?" }).taunt
			kinds[bot.key] = taunt
			kits += if table.find(Skill.TAUNTS, taunt) then 1 else 0
			info(bot.name, taunt)
		end
		check("each ProBot has exactly one of the three abilities", args.normal or kits == 4, kits)
		-- Follow the nearest of them about, as a person would, without ever touching one.
		local began = os.clock()
		local ready = {}
		while phase() == "HuntPhase" and os.clock() - began < (args.watch or 60) do
			local best, bestDistance
			for _, bot in Round.activeHiders() do
				local body = bot.model and bot.model:FindFirstChild("HumanoidRootPart")
				if body then
					local distance = (body.Position - root(me).Position).Magnitude
					if not bestDistance or distance < bestDistance then
						best, bestDistance = body, distance
					end
				end
				local kit = Taunt.kitOf(bot.key, workspace:GetServerTimeNow())
				if kit then
					if ready[bot.key] and not kit.ready then
						used[kit.taunt] = (used[kit.taunt] or 0) + 1
						print(
							"[HARNESS]",
							bot.name,
							"used",
							kit.taunt,
							string.format("%.0f studs", bestDistance or -1)
						)
					end
					ready[bot.key] = kit.ready
				end
			end
			if best then
				-- Seven studs from it, on whichever side is open.
				local toward = (root(me).Position - best.Position) * Vector3.new(1, 0, 1)
				local way = if toward.Magnitude > 1 then toward.Unit else Vector3.xAxis
				local at = best.Position + way * 7
				if Map.roomAt(at) then
					put(me, at.X, at.Y - 3, at.Z, best.Position.X, best.Position.Z)
				end
			end
			task.wait(1.5)
		end
		local total = 0
		for _, count in used do
			total += count
		end
		check("ProBots use what they brought when chased", args.normal or total >= 1, total)
		check("nobody was hurt by following", alive() >= 3, alive())
		clean()
		return
	end

	if part == "rounds" then
		settings.WheelEvery, settings.HuntSeconds = 99, args.seconds or 45
		for index = 1, 4 do
			tell(me, "bots", if index <= 2 then 2 else 1)
			task.wait(0.3)
		end
		local before = nil
		for round = 1, args.rounds or 5 do
			Settings.forcedSeeker = `B:{(round - 1) % 4 + 1}`
			hunt()
			local beast = Round.hunter()
			local weapon = beast.model:GetAttribute("BeastWeapon")
			local fits = not beast.pro
			for _, preset in Skill.PRESETS do
				fits = fits or (preset.weapon == weapon and preset.name == Bots.preset)
			end
			check(`round {round}: {beast.name} is the Beast with {weapon}`, fits, Bots.preset)
			put(me, 0, 301, 0)
			local began, left = os.clock(), alive()
			waitFor(60, function()
				return phase() ~= "HuntPhase"
			end)
			info(
				string.format(
					"round %d: %s with %s, %d hiders at the start, lasted %.0f s",
					round,
					beast.name,
					weapon,
					left,
					os.clock() - began
				)
			)
			waitFor(20, function()
				return phase() ~= "RoundEnd" and phase() ~= "HuntPhase"
			end)
			task.wait(1.5)
			local now = #workspace:GetDescendants()
			if round == 2 then
				before = now
			end
			info(`round {round}: {now} things in the world, {Burn.count()} fires`)
			check(
				`round {round}: no fire and no body left`,
				Burn.count() == 0 and #CollectionService:GetTagged(BurnRules.BURNING) == 0
			)
			if before and round > 2 then
				check(`round {round}: the world does not grow`, now < before + 150, now - before)
			end
		end
		clean()
		return
	end
end

-- V11. skins: every costume and level as a Hider sees them. hands: every weapon with every skin in the Beast's
-- own view. menu: the Graphics button.
local function v11()
	local part = args.part
	local Bots = require(Services.BotService)
	local Weapons = require(Services.WeaponService)
	local Outfits = require(ReplicatedStorage.Shared.Outfits)
	local WeaponModels = require(ReplicatedStorage.Shared.WeaponModels)
	local SKINS = { "Default", "Fire", "Ice", "Electric", "DarkLord" }
	settings.IntermissionSeconds, settings.HideSeconds, settings.ResultsSeconds = 4, 3, 4
	settings.HuntSeconds, settings.WheelEvery = args.seconds or 150, 99
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1.5)
	local me = Players:GetPlayers()[1]
	local function clean()
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
	end
	if part == "menu" then
		local seen = tell(me, "graphicsButton")
		check("the Graphics button is there", seen.found and seen.high >= 36, seen.high)
		check(
			"it goes round, and says so",
			#seen.texts == 4
				and string.find(seen.texts[1], "auto", 1, true)
				and seen.texts[2] == "Graphics: low"
				and seen.texts[3] == "Graphics: medium"
				and seen.texts[4] == "Graphics: high",
			table.concat(seen.texts, " > ")
		)
		for _, level in { "Low", "Medium", "High" } do
			check(`{level} can be chosen`, tell(me, "level", level) == level)
		end
		clean()
		return
	end
	for _ = 1, args.count or 2 do
		tell(me, "bots", 1)
		task.wait(0.35)
	end
	tell(me, "role", if part == "hands" then "Beast" else "Hider")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	Bots.stop()
	task.wait(0.5)
	local beast = Round.hunter()
	local body = if part == "hands" then me.Character else beast.model
	local function wear(skin, weapon)
		Outfits.beast(body, skin)
		for _, name in { "TagBlaster", "Scythe", "Flamethrower" } do
			local old = body:FindFirstChild(name)
			if old then
				old:Destroy()
			end
		end
		local model = WeaponModels.build(body["Right Arm"], weapon)
		if model then
			model.Parent = body
		end
		body:SetAttribute("BeastWeapon", weapon)
	end
	if part == "hands" then
		check("the weapons service is the game's own", Weapons ~= nil)
		for _, skin in SKINS do
			for _, weapon in { "Gun", "Scythe", "Flamethrower", "Fist", "FlashStep" } do
				wear(skin, weapon)
				task.wait(0.35)
				local seen = tell(me, "hands")
				check(
					`{weapon} of {skin}: one picture, its own`,
					seen.models == 1 and seen.weapon == weapon and seen.skin == skin,
					`{seen.models} {seen.weapon} {seen.skin}`
				)
				check(
					`{weapon} of {skin}: only a picture`,
					seen.bad == 0 and seen.lights == 0 and seen.neon == 0 and seen.parts > 15,
					`{seen.bad} {seen.lights} {seen.neon} {seen.parts}`
				)
			end
		end
		local view = tell(me, "dress", 0.4)
		check("nothing is added to it in its own view", view.streaks == 0 and view.lit == 0, view.streaks)
		clean()
		return
	end
	-- As a Hider, looking at the Beast.
	putBot(beast, 0, 0, 0)
	for index, skin in SKINS do
		wear(skin, "Fist")
		task.wait(0.5)
		tell(me, "level", "Medium")
		local seen = tell(me, "dress", 1)
		check(`{skin}: seen once`, seen.worn == 1 and seen.skin == skin, `{seen.worn} {seen.skin}`)
		check(`{skin}: its cloak moves`, seen.hangs >= 3 and seen.moved > 0.001, `{seen.hangs} {seen.moved}`)
		check(`{skin}: never into its back`, seen.bad == 0, seen.bad)
		check(`{skin}: two fists, two streaks`, seen.streaks == 2, seen.streaks)
		local fine = tell(me, "level", "High") == "High" and tell(me, "dress", 0.3)
		check(`{skin}: High adds only to the air`, fine and fine.motes >= seen.motes, fine and fine.motes)
		check(`{skin}: Low is chosen`, tell(me, "level", "Low") == "Low")
		task.wait(0.2)
		local plain = tell(me, "dress", 0.3)
		check(
			`{skin}: Low has none of it`,
			plain.streaks == 0 and not plain.aura and plain.moved < 0.001,
			`{plain.streaks} {plain.moved}`
		)
		check(`{skin}: and the same costume`, plain.worn == 1 and plain.hangs == seen.hangs, index)
	end
	tell(me, "level", "Medium")
	wear("Ice", "Scythe")
	task.wait(0.6)
	check("a scythe: one streak, not lit", tell(me, "dress", 0.3).streaks == 1)
	Outfits.plain(body)
	task.wait(0.5)
	check("undressed: nothing is kept", tell(me, "dress", 0.1).worn == 0)
	clean()
end

-- V10. fists: the Beast's two hands. crew: a ProBot with Shout & Slap. house: an Angel against every wall of the
-- house, with its camera, and what is left of the house when all of it is broken. look: stays up for pictures.
local function v10()
	local part = args.part
	local Bots = require(Services.BotService)
	local Taunt = require(Services.TauntService)
	local Destruction = require(Services.DestructionService)
	local FlightRules = require(ReplicatedStorage.Shared.FlightRules)
	local CollectionService = game:GetService("CollectionService")
	settings.IntermissionSeconds, settings.HideSeconds, settings.ResultsSeconds = 4, 3, 4
	settings.HuntSeconds, settings.WheelEvery = args.seconds or 150, 99
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1.5)
	local me = Players:GetPlayers()[1]
	local myKey = `H:{me.UserId}`
	for _ = 1, args.count or 2 do
		tell(me, "bots", if part == "crew" then 2 else 1)
		task.wait(0.35)
	end
	local seeker = part == "fists" or part == "crew" or args.role == "Beast"
	tell(me, "role", if seeker then "Beast" else "Hider")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	Bots.stop()
	task.wait(0.5)
	local others = {}
	for _, actor in Round.activeHiders() do
		if not actor.player then
			table.insert(others, actor)
		end
	end
	local function clean()
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
	end

	if part == "fists" then
		for index, actor in others do
			putBot(actor, -30, 0, -14 - index * 4)
		end
		me.Character:SetAttribute("BeastWeapon", "Fist") -- a round starts on the Gun
		task.wait(0.5)
		local seen = tell(me, "fists", 1.5)
		check("two hands, one of each", seen.hands == 2 and seen.models == 1, `{seen.hands} {seen.models}`)
		check("they take turns", seen.turns >= 3, seen.turns)
		check("never both out", seen.both < 0.35, seen.both)
		check("clear of the middle", seen.nearest > 0.12, seen.nearest)
		check(
			"70 to 80 percent of the old size",
			seen.size / 0.4 > 0.7 and seen.size / 0.4 < 0.8,
			seen.size / 0.4
		)
		for _, weapon in { "Gun", "Scythe", "Flamethrower", "FlashStep", "Fist" } do
			me.Character:SetAttribute("BeastWeapon", weapon)
			task.wait(0.5)
			local now = tell(me, "fists", 0.2)
			check(
				`{weapon}: one picture, {if weapon == "Fist" then 2 else 0} loose fists`,
				now.models == 1 and now.hands == (if weapon == "Fist" then 2 else 0),
				`{now.models} {now.hands}`
			)
		end
		Round.tagMany({ key = myKey, player = me } :: any, others)
		waitFor(6, function()
			return phase() == "RoundEnd"
		end)
		task.wait(0.6)
		local after = tell(me, "fists", 0.1)
		check("nothing is left when the round ends", after.models == 0 and after.hands == 0, after.models)
		clean()
		return
	elseif part == "crew" then
		local bot, beast = others[1], Round.hunter()
		Taunt.begin(Round.activeHiders(), { [bot.key] = "ShoutSlap" }, {})
		put(me, -20, 0, -1)
		bot.model.HumanoidRootPart.Anchored = true
		putBot(others[2], -28, 0, -20)
		local function press(x, action)
			bot.model:PivotTo(CFrame.new(x, 3.05, -1) * CFrame.Angles(0, 1, 0))
			task.wait(0.3)
			Taunt.press(bot, action)
			task.wait(0.75)
		end
		press(-11, "Punch")
		check("too far: nothing", Round.beastHealth() == 10, Round.beastHealth())
		for count = 1, 5 do
			press(-16, "Punch")
			check(`ProBot punch {count}`, Round.beastHealth() == 10 - count, Round.beastHealth())
		end
		press(-16, "Punch")
		check("no sixth for a ProBot either", Round.beastHealth() == 5, Round.beastHealth())
		bot.model.HumanoidRootPart.Anchored = false
		Taunt.press(bot, "Scream")
		task.wait(3.8)
		check("its Scream runs as long", bot.model.Humanoid.WalkSpeed == 32, bot.model.Humanoid.WalkSpeed)
		task.wait(0.4)
		check("and no longer", bot.model.Humanoid.WalkSpeed == 16, bot.model.Humanoid.WalkSpeed)
		check("the Beast is still the Beast", beast == Round.hunter())
		clean()
		return
	end

	-- Everything below: an Angel in the house.
	local layout, beast = require(Services.MapService).layout, Round.hunter()
	if not seeker then
		putBot(beast, 0, 0, layout.seekerSpawn.z)
		for index, actor in others do
			putBot(actor, layout.seekerSpawn.x + index * 3, 0, layout.seekerSpawn.z - 5)
		end
		Taunt.begin(Round.activeHiders(), { [myKey] = "Angel" }, {})
		put(me, 6, 0, layout.seekerSpawn.z)
		task.wait(0.5)
		Taunt.press({ key = myKey, player = me } :: any, "Arm")
		task.wait(0.3)
		root(me).Anchored = false
		Round.tagMany(beast, { { key = myKey } })
		check(
			`{layout.variant}: an Angel`,
			waitFor(3, function()
				return state(me).flying
			end)
		)
	end
	if part == "look" then
		workspace:SetAttribute("Looking", true)
		while workspace:GetAttribute("Looking") and phase() == "HuntPhase" do
			task.wait(0.2)
		end
		clean()
		return
	end
	local home = me.Character:GetPivot()
	local function shells()
		local count = 0
		for _, item in CollectionService:GetTagged("Shell") do
			count += if item:IsDescendantOf(workspace)
					and item.CanCollide
					and item.Transparency == 0
				then 1
				else 0
		end
		return count
	end
	local whole = shells()
	local function tour(name)
		local seen = tell(me, "indoors", 9)
		check(`{name}: the body never leaves`, seen.body == 0, `{seen.body} of {seen.frames}, {seen.bodyAt}`)
		check(
			`{name}: nor does the camera`,
			seen.camera == 0,
			`{seen.camera} of {seen.frames}, {seen.cameraAt}`
		)
		check(`{name}: the outside is never faded`, seen.faded == 0, seen.faded)
		check(`{name}: it got about`, seen.top > 100 and seen.rooms >= 4, `{seen.top} {seen.rooms}`)
		check(`{name}: no shaking when still`, seen.shake < 0.05, seen.shake)
		check(
			`{name}: the server agrees`,
			FlightRules.inside(
				layout,
				root(me).Position.X,
				root(me).Position.Y,
				root(me).Position.Z,
				FlightRules.LATE
			)
		)
	end
	tour("whole house")
	for _, at in
		{ Vector3.new(400, 6, 0), Vector3.new(0, 90, 0), Vector3.new(0, -60, 0), Vector3.new(0, 5, 144) }
	do
		tell(me, "throwTo", at)
		task.wait(0.5)
		local now = root(me).Position
		check(
			`thrown to {at}: back inside`,
			FlightRules.inside(layout, now.X, now.Y, now.Z, FlightRules.LATE),
			now
		)
	end
	tell(me, "stall", 0.5)
	local now = root(me).Position
	check(
		"a frozen device comes back inside",
		FlightRules.inside(layout, now.X, now.Y, now.Z, FlightRules.LATE),
		now
	)
	local ids, known = {}, {}
	for _, box in layout.boxes do
		if box.group and not known[box.group] then
			known[box.group] = true
			table.insert(ids, box.group)
		end
	end
	local broken = Destruction.destroy(Round.context().roundId, ids, #ids, Vector3.new(0, 5, 0), "Flame")
	info(`{broken} pieces broken`)
	task.wait(1)
	tour("broken house")
	check("the outside still stands", shells() == whole and whole > 10, `{shells()} of {whole}`)
	-- Movement for everybody else is what it was.
	check("walking Hiders are not touched", others[1].model.Humanoid.WalkSpeed == 16)
	me.Character:PivotTo(home)
	Round.tagMany(beast, others)
	waitFor(20, function()
		return phase() == "WaitingForPlayers" or phase() == "Intermission"
	end)
	task.wait(1.5)
	check(
		"an ordinary body and camera in the lobby",
		not me.Character:GetAttribute("Angel")
			and not me.Character:GetAttribute("Gliding")
			and not state(me).flying
	)
	check("no wings left over", tell(me, "wings") == 0)
	clean()
end

-- V12, at the speeds the game ships. As a Hider: flash, guard, floors, move. As the Beast: phase, break, catch,
-- scythe, scan.
local function v12()
	local part = args.part
	local Bots = require(Services.BotService)
	local Map = require(Services.MapService)
	local Movement = require(Services.MovementService)
	local Taunt = require(Services.TauntService)
	local Fields = require(Services.FieldService)
	local Detection = require(Services.DetectionService)
	local Proximity = require(Services.ProximityService)
	local Zones = require(Services.ZoneService)
	local Spawn = require(Services.SpawnService)
	local Flash = require(Services.FlashStepService)
	local GeometryRules = require(ReplicatedStorage.Shared.GeometryRules)
	local asBeast = table.find({ "phase", "break", "catch", "scythe", "scan" }, part) ~= nil
	settings.IntermissionSeconds, settings.HideSeconds, settings.ResultsSeconds = 4, 3, 5
	settings.HuntSeconds, settings.WheelEvery = args.seconds or 150, 99
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1.5)
	local me = Players:GetPlayers()[1]
	local mine = require(Services.ActorService).ofPlayer(me)
	if asBeast then
		Profiles.testSetWins(me, 60, 200)
		task.wait(1)
		tell(me, "buy", "FlashStep")
		task.wait(1.5)
		local weapon = if part == "phase" then "FlashStep" elseif part == "scythe" then "Scythe" else "Gun"
		tell(me, "loadout", { "weapon", weapon })
		task.wait(0.4)
		tell(me, "loadout", { "ability", if part == "break" then "Wallbreaker" else "Scan" })
		task.wait(0.4)
	end
	for _ = 1, args.count or 4 do
		tell(me, "bots", 1)
		task.wait(0.35)
	end
	tell(me, "role", if asBeast then "Beast" else "Hider")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	Bots.stop()
	task.wait(0.4)
	local beast = Round.hunter()
	local mates = {}
	for _, actor in Round.activeHiders() do
		if actor ~= mine then
			table.insert(mates, actor)
		end
	end
	local function clock()
		return workspace:GetServerTimeNow()
	end
	local function out(actor)
		return Round.statusOf(actor) ~= "Active"
	end
	local function clean()
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
	end
	local function free(x, y, z, lookX, lookZ)
		put(me, x, y, z, lookX, lookZ)
		task.wait(0.45)
		root(me).Anchored = false
		task.wait(0.15)
	end
	local function away()
		for index, mate in mates do
			putBot(mate, 34 + index * 3, 0, -20)
		end
	end
	away()
	local layout = Map.layout
	-- Standing room on both sides of a piece of the house, along x or z.
	local function clearAt(x, y, z)
		local room = MapLayout.roomAt(layout, x, y + 1.5, z)
		if not room or room.sealed then
			return false
		end
		for _, item in workspace:GetPartBoundsInBox(CFrame.new(x, y + 3.2, z), Vector3.new(2.6, 5, 2.6)) do
			if item:GetAttribute("GeometryRole") then
				return false
			end
		end
		return true
	end
	-- Pieces of one role, each with a clear place before and behind it.
	local function crossings(role, most)
		local list, known = {}, {}
		for _, item in workspace.Mansion:GetDescendants() do
			local group = item:GetAttribute("BreakableGroupId") or item:GetFullName()
			if #list >= most then
				break
			elseif
				item:IsA("BasePart")
				and item:GetAttribute("GeometryRole") == role
				and not known[group]
			then
				local at, size = item.Position, item.Size
				local floor = if at.Y > 16 then 16 else 0
				local low = at.Y - size.Y / 2 - floor
				if low < 2 and at.Y + size.Y / 2 - floor > 1.2 then
					for _, axis in { Vector3.xAxis, Vector3.zAxis } do
						local out_ = (if axis.X > 0 then size.X else size.Z) / 2 + 3
						local a, b = at - axis * out_, at + axis * out_
						if out_ < 9 and clearAt(a.X, floor, a.Z) and clearAt(b.X, floor, b.Z) then
							known[group] = true
							table.insert(list, { a = a, b = b, floor = floor, name = `{role} {group}` })
							break
						end
					end
				end
			end
		end
		return list
	end

	if part == "flash" then
		local function kit()
			return Taunt.kitOf(mine.key, clock())
		end
		local function begin()
			Taunt.begin(Round.activeHiders(), { [mine.key] = "Flashbang" }, {})
			task.wait(0.4)
		end
		putBot(beast, 34, 0, -26)
		begin()
		free(-20, 0, -1, 30, -1)
		tell(me, "aimAt", Vector3.new(8, 0.2, -1))
		check("one button to begin with", state(me).buttons == "RoleA", state(me).buttons)
		tell(me, "key", "RoleB")
		task.wait(0.5)
		check("the other key does nothing before that", not kit().flashSpent)
		tell(me, "key", "RoleA")
		task.wait(1.2)
		local s = state(me)
		check("aiming alone throws nothing", not kit().flashSpent and #Fields.threats("Hider", clock()) == 0)
		check("a separate throw button", s.buttons == "RoleA RoleB", s.buttons)
		check("the guide is up", s.guide ~= nil and s.guide.kind == "Ring", s.guide and s.guide.kind)
		tell(me, "key", "RoleA")
		task.wait(0.4)
		check(
			"put away again, nothing spent",
			state(me).buttons == "RoleA" and state(me).guide == nil and not kit().flashSpent
		)
		for _, distance in { 8, 18, 28, 34 } do
			begin()
			free(-20, 0, -1, 30, -1)
			tell(me, "aimAt", Vector3.new(-20 + distance, 0.1, -1))
			task.wait(0.2)
			tell(me, "key", "RoleA")
			task.wait(0.3)
			local guide
			waitFor(3, function() -- the guide is drawn, and a locked screen draws rarely
				guide = state(me).guide
				return guide ~= nil and math.abs(guide.at.X + 20 - distance) < 3
			end)
			tell(me, "key", "RoleB")
			tell(me, "key", "RoleB")
			local landed = waitFor(2, function()
				return #Fields.threats("Hider", clock()) > 0
			end)
			local list = Fields.threats("Hider", clock())
			local at = if landed then list[1].at else Vector3.zero
			check(`{distance}: two presses throw one`, #list == 1 and kit().flashSpent, #list)
			check(
				`{distance}: it lies where the guide said`,
				guide ~= nil and (guide.at - at).Magnitude < 0.75,
				guide and string.format("%.2f off, %.1f studs away", (guide.at - at).Magnitude, at.X + 20)
			)
			check(
				`{distance}: two seconds from landing`,
				list[1] and list[1].dueAt - clock() > 1.6 and list[1].dueAt - clock() < 2.05
			)
			check(`{distance}: and I am still aiming nothing`, state(me).guide == nil)
			waitFor(3, function()
				return #Fields.threats("Hider", clock()) == 0
			end)
		end
		-- At a wall: it drops there and never comes out on the other side.
		local panel = findPanel()
		begin()
		local rooms = houseBox()
		free(rooms.x0 + 12, 0, -1, rooms.x0 - 20, -1)
		tell(me, "aimAt", Vector3.new(rooms.x0 - 6, 4, -1))
		task.wait(0.2)
		tell(me, "key", "RoleA")
		task.wait(0.5)
		tell(me, "key", "RoleB")
		waitFor(2, function()
			return #Fields.threats("Hider", clock()) > 0
		end)
		local list = Fields.threats("Hider", clock())
		check(
			"a wall stops it",
			panel ~= nil and list[1] ~= nil and list[1].at.X > rooms.x0 - 0.5 and list[1].at.Y < 1,
			list[1] and tostring(list[1].at)
		)
		-- Forged: a second throw, somebody else's session, nonsense for a direction.
		local revision, id = Round.participant(mine).revision, Round.context().roundId
		for index, payload in
			{
				{ aim = Vector3.new(1, 0, 0), session = kit().session },
				{ aim = Vector3.new(0 / 0, 0, 0), session = 1 },
				{ aim = "up", session = 1 },
			}
		do
			tell(me, "rawRole", { id, revision, 5000 + index, "Launch", payload })
		end
		tell(me, "rawRole", { id, revision, 5010, "Flash", false })
		task.wait(0.8)
		check("nothing forged is thrown", #Fields.threats("Hider", clock()) <= 1)
		tell(me, "aimAt", nil)
		-- A bot throws the same way.
		waitFor(3, function()
			return #Fields.threats("Hider", clock()) == 0
		end)
		Taunt.begin(Round.activeHiders(), { [mates[1].key] = "Flashbang" }, {})
		putBot(mates[1], -20, 0, -1)
		task.wait(0.5)
		Taunt.toss(mates[1], Vector3.new(0, 0, -1))
		waitFor(2, function()
			return #Fields.threats("Hider", clock()) > 0
		end)
		list = Fields.threats("Hider", clock())
		check(
			"a bot's lands where it meant",
			list[1] ~= nil and (list[1].at - Vector3.new(0, 0, -1)).Magnitude < 2,
			list[1] and tostring(list[1].at)
		)
	elseif part == "guard" then
		Taunt.begin(Round.activeHiders(), { [mine.key] = "SelfDestruct" }, {})
		local Weapons = require(Services.WeaponService)
		task.wait(0.4)
		free(0, 0, -1)
		putBot(beast, 6, 0, -1)
		task.wait(0.3)
		tell(me, "key", "RoleB")
		waitFor(1, function()
			return Fields.plantedUntil(mine.key) ~= nil
		end)
		check("safe from the moment it is taken", Taunt.verdict(mine.key, clock()) == "Protected")
		local revision = Round.participant(mine).revision
		local count = 0
		while Fields.plantedUntil(mine.key) and Fields.plantedUntil(mine.key) - clock() > 0.15 do
			Round.tagMany(beast, { mine })
			Round.drain(Round.context().roundId, { mine.key }, clock())
			tell(me, "rawRole", { Round.context().roundId, revision, 6000 + count, "Plant", false })
			count += 1
			task.wait(0.1)
		end
		check(`{count} hits of both kinds do nothing`, count > 20 and not out(mine), Round.statusOf(mine))
		check("the Beast has lost nothing yet", Round.beastHealth() == 10 and Weapons ~= nil)
		waitFor(1, function()
			return out(mine)
		end)
		task.wait(0.4)
		check(
			"one blast, and the planter dies of it",
			Round.beastHealth() == 5 and Round.participant(mine).cause == "SelfSacrifice",
			Round.beastHealth()
		)
		check(
			"nothing of it is left",
			Fields.plantedUntil(mine.key) == nil and not Taunt.isShielded(mine.key, clock())
		)
		check("a self-destruction is no catch: no effect", state(me).catches[1] == 0, state(me).catches[1])
		Round.tagMany(beast, { mates[1] })
		check("others can be caught as ever", out(mates[1]))
	elseif part == "floors" then
		check("the house with two floors", state(me).mapId == "LargerMedium", state(me).mapId)
		putBot(beast, -20, 0, -1)
		beast.model.HumanoidRootPart.Anchored = true
		local function tier(x, y, z)
			free(x, y, z)
			task.wait(0.5)
			return state(me).tier, Proximity.tierOf(mine)
		end
		local seen = {}
		for _, spec in { { "beside", -12, 0 }, { "right above", -20, 16 }, { "above and beside", -12, 16 } } do
			local mineTier, real = tier(spec[2], spec[3], -1)
			seen[spec[1]] = real
			info(spec[1], tostring(mineTier), tostring(real), tostring(Map.floorAt(root(me).Position)))
		end
		check("on the same floor it knows", seen.beside > 0, seen.beside)
		check("a floor above it does not", seen["right above"] == 0 and seen["above and beside"] == 0)
		check(
			"nor does the Beast hurry",
			math.abs(beast.model.Humanoid.WalkSpeed - settings.SeekerWalkSpeed) < 0.01,
			beast.model.Humanoid.WalkSpeed
		)
		tier(-12, 0, -1)
		check(
			"beside me it does",
			math.abs(beast.model.Humanoid.WalkSpeed - settings.SeekerWalkSpeed * 1.25) < 0.01,
			beast.model.Humanoid.WalkSpeed
		)
		local stair = layout.stairs[1]
		local mid = (stair.c0 + stair.c1) / 2
		local function on(share)
			local along = stair.from + (stair.to - stair.from) * share
			return if stair.axis == "z"
				then { mid, stair.y + 16 * share, along }
				else { along, stair.y + 16 * share, mid }
		end
		beast.model.HumanoidRootPart.Anchored = true
		for _, pair in { { 0.25, 0.6 }, { 0.4, 0.6 }, { 0.7, 0.3 } } do
			local a, b = on(pair[1]), on(pair[2])
			beast.model:PivotTo(CFrame.new(a[1], a[2] + 3.2, a[3]))
			put(me, b[1], b[2], b[3])
			task.wait(0.6)
			local from, to = beast.model.HumanoidRootPart.Position, root(me).Position
			check(
				`on the same staircase they meet: {pair[1]} and {pair[2]}`,
				Proximity.tierOf(mine) > 0,
				`tier {Proximity.tierOf(mine)}, {from} and {to}, joined {Map.connected(from, to)}`
			)
		end
		-- The Dead Zone asks the same question.
		Zones.begin({ mine }, 14)
		beast.model:PivotTo(CFrame.new(-20, 3.05, -1))
		put(me, -20, 16, -1)
		task.wait(2.4)
		local above = state(me).gauge
		check(
			"a Dead Zone does not reach upstairs",
			above == nil or above.left == above.of,
			above and above.left
		)
		beast.model.HumanoidRootPart.Anchored = false
	elseif part == "move" then
		local strip = Instance.new("Part")
		strip.Anchored, strip.Size, strip.Position = true, Vector3.new(600, 2, 60), Vector3.new(0, 300, 0)
		strip.Parent = workspace
		local function lap(name, speed)
			settings.HiderWalkSpeed = speed
			Movement.begin(mine.key, speed, false)
			put(me, -200, 301, 0, 0, 0)
			task.wait(0.5)
			root(me).Anchored = false
			task.wait(0.3)
			local run = tell(me, "travel", { Vector3.new(1, 0, 0), 4 })
			info(
				string.format(
					"%s: %.1f studs in %.2f s, 100 studs in %.2f s",
					name,
					run.studs,
					run.seconds,
					100 / (run.studs / run.seconds)
				)
			)
			return run.studs / run.seconds
		end
		local old, new = lap("a V11 Hider", 16), lap("a V12 Hider", 19.2)
		check("a fifth faster over the ground", math.abs(new / old - 1.2) < 0.03, new / old)
		local side = tell(me, "steer", { Vector3.new(0, 0, 1), 0.7 })
		check(
			"sideways as fast, and it stops at once",
			side.top > 18 and (side.rest - side.released).Magnitude < 3,
			(side.rest - side.released).Magnitude
		)
		local both = tell(me, "steer", { Vector3.new(-0.7071, 0, 0.7071), 0.7 })
		check("no faster on the slant", both.top < 20.5, both.top)
		local seen = tell(me, "joints", { false, 0.2 })
		check("the body is there to pose", seen ~= nil)
		Movement.slow(mine.key, "Test", 0.5, clock() + 0.6)
		task.wait(0.1)
		check("a slow counts from the new speed", math.abs(me.Character.Humanoid.WalkSpeed - 9.6) < 0.01)
		task.wait(0.8)
		check("and ends", math.abs(me.Character.Humanoid.WalkSpeed - 19.2) < 0.01)
		strip:Destroy()
		-- Up and down every staircase at the new speed.
		for _, stair in layout.stairs do
			local direction = if stair.to > stair.from then 1 else -1
			local mid = (stair.c0 + stair.c1) / 2
			local low, high = stair.from - 3 * direction, stair.to + 3 * direction
			local function at(along)
				return if stair.axis == "z" then { mid, along } else { along, mid }
			end
			local from, to = at(low), at(high)
			free(from[1], stair.y, from[2])
			local function go(goal, y)
				return waitFor(6, function()
					me.Character.Humanoid:MoveTo(Vector3.new(goal[1], root(me).Position.Y, goal[2]))
					local p = root(me).Position
					return math.abs(p.X - goal[1]) < 1.8
						and math.abs(p.Z - goal[2]) < 1.8
						and math.abs(p.Y - 3 - y) < 2
				end)
			end
			check(`{stair.id}: up`, go(to, stair.y + 16), tostring(root(me).Position))
			check(`{stair.id}: down`, go(from, stair.y), tostring(root(me).Position))
		end
	elseif part == "phase" then
		check("the weapon is Flash Step", state(me).weapon == "FlashStep", state(me).weapon)
		check(
			"half again as fast as the new walk",
			math.abs(me.Character.Humanoid.WalkSpeed - settings.SeekerWalkSpeed * 1.5) < 0.01,
			me.Character.Humanoid.WalkSpeed
		)
		local function cross(item)
			put(me, item.a.X, item.floor, item.a.Z, item.b.X, item.b.Z)
			task.wait(0.3)
			root(me).Anchored = false
			local lowest = root(me).Position.Y
			local ok = waitFor(2.2, function()
				me.Character.Humanoid:MoveTo(Vector3.new(item.b.X, root(me).Position.Y, item.b.Z))
				lowest = math.min(lowest, root(me).Position.Y)
				return ((root(me).Position - item.b) * Vector3.new(1, 0, 1)).Magnitude < 1.3
			end)
			return ok and lowest > item.floor + 1.5
		end
		for _, spec in { { "InnerWall", 8 }, { "Prop", 22 }, { "Support", 3 } } do
			local list, stuck = crossings(spec[1], spec[2]), {}
			for _, item in list do
				if not cross(item) then
					table.insert(stuck, item.name)
				end
			end
			check(
				`{#list} of {spec[1]}: walked straight through`,
				-- No pillar here has clear floor on both sides; tests/rules covers those.
				(#list > 0 or spec[1] == "Support") and #stuck == 0,
				table.concat(stuck, ", ")
			)
		end
		-- The outside, and the floor, hold.
		local box = houseBox()
		free(box.x0 + 5, 0, -1)
		tell(me, "steer", { Vector3.new(-1, 0, 0), 1.2 })
		check("the outside wall holds", root(me).Position.X > box.x0 - 0.5, root(me).Position.X)
		check("and so does the floor", root(me).Position.Y > 2, root(me).Position.Y)
		-- Both ways on a staircase.
		local stair = layout.stairs[1]
		local direction = if stair.to > stair.from then 1 else -1
		local mid = (stair.c0 + stair.c1) / 2
		local ends = { stair.from - 3 * direction, stair.to + 3 * direction }
		local function spot(along)
			return if stair.axis == "z" then Vector3.new(mid, 0, along) else Vector3.new(along, 0, mid)
		end
		local a, b = spot(ends[1]), spot(ends[2])
		free(a.X, stair.y, a.Z)
		for _, leg in { { b, stair.y + 16, "up" }, { a, stair.y, "down" } } do
			check(
				`stairs {leg[3]}`,
				waitFor(6, function()
					me.Character.Humanoid:MoveTo(Vector3.new(leg[1].X, root(me).Position.Y, leg[1].Z))
					local p = root(me).Position
					return ((p - leg[1]) * Vector3.new(1, 0, 1)).Magnitude < 2
						and math.abs(p.Y - 3 - leg[2]) < 2
				end),
				tostring(root(me).Position)
			)
		end
		-- It ends in the middle of a shelf: back to the last place that was clear, on the same floor.
		local item = crossings("Prop", 1)[1]
		put(me, item.a.X, item.floor, item.a.Z)
		task.wait(0.5)
		local safe = root(me).Position
		local middle = (item.a + item.b) / 2
		me.Character:PivotTo(CFrame.new(middle.X, item.floor + 3.05, middle.Z))
		task.wait(0.3)
		check("it is inside something", Flash.inWall(root(me).CFrame))
		Flash.clear()
		task.wait(0.2)
		root(me).Anchored = false
		check(
			"put back where it stood",
			(root(me).Position - safe).Magnitude < 3 and not Flash.inWall(root(me).CFrame),
			(root(me).Position - safe).Magnitude
		)
		check(
			"and solid again",
			me.Character.Torso.CollisionGroup ~= Spawn.PHASER,
			me.Character.Torso.CollisionGroup
		)
		check("nobody else ever was", mates[1].model.Torso.CollisionGroup ~= Spawn.PHASER)
	elseif part == "break" then
		local function solid()
			local count = 0
			for _, item in workspace.Mansion:GetDescendants() do
				local role = item:GetAttribute("GeometryRole")
				if role and not GeometryRules.breaks(role) and role ~= "Trim" then
					count += 1
				end
			end
			return count
		end
		local whole = solid()
		local s = state(me)
		check(
			"BREAK and no SCAN",
			string.find(s.buttons, "Ability") ~= nil and not string.find(s.buttons, "Scan"),
			s.buttons
		)
		tell(me, "rawScan")
		tell(me, "scan")
		task.wait(0.4)
		check(
			"an old scan request shows nobody",
			#Detection.revealed(clock()) == 0 and state(me).revealed == 0
		)
		task.wait(settings.WallbreakerFirstDelaySeconds)
		-- Right along the house, from one end to the other, through whatever is in the way.
		local box = houseBox()
		local z = -20
		local wall = 0
		local inWay = {}
		for _, item in
			workspace:GetPartBoundsInBox(
				CFrame.new((box.x0 + box.x1) / 2, 3, z),
				Vector3.new(box.x1 - box.x0 - 12, 3, 1.4)
			)
		do
			local id = item:GetAttribute("BreakableGroupId")
			if id and GeometryRules.breaks(item:GetAttribute("GeometryRole")) then
				inWay[id] = item.Position
			end
		end
		for _ in inWay do
			wall += 1
		end
		for index, mate in mates do
			putBot(mate, 0, 16, -4 - index * 3)
		end
		free(box.x0 + 5, 0, z, box.x1, z)
		tell(me, "ability")
		task.wait(0.2)
		check(
			"twice the new walk",
			math.abs(me.Character.Humanoid.WalkSpeed - settings.SeekerWalkSpeed * 2) < 0.01,
			me.Character.Humanoid.WalkSpeed
		)
		tell(me, "steer", { Vector3.new(1, 0, 0), 4.2 })
		local ended = root(me).Position.X
		local broken = Map.brokenGroups()
		local left, off = {}, {}
		for id, at in inWay do
			if at.X < ended - 3 and not table.find(broken, id) then
				table.insert(left, id)
			end
		end
		info(
			`{wall} pieces stood in the way; got to {math.floor(ended)} of {math.floor(box.x1)}; {#broken} broken`
		)
		check("it got through several", #broken >= 3 and ended > box.x0 + 45, ended)
		check("everything it passed through is gone", #left == 0, table.concat(left, " "))
		for _, id in broken do
			local near = false
			for _, piece in layout.boxes do
				if piece.group == id and math.abs(piece.z - z) - piece.sz / 2 < 4.5 and piece.y < 16 then
					near = true
				end
			end
			if not near then
				table.insert(off, id)
			end
		end
		check("nothing beside the path or upstairs", #off == 0, table.concat(off, " "))
		check(
			"floors, stairs, supports and the outside all stand",
			solid() == whole and whole > 50,
			`{solid()} of {whole}`
		)
		check("nobody upstairs fell", mates[1].model.HumanoidRootPart.Position.Y > 17)
		tell(me, "key", "RoleA")
		-- And the next house is whole.
		Round.tagMany(mine, mates)
		waitFor(20, function()
			return phase() == "HidePhase" or phase() == "WaitingForPlayers"
		end)
		task.wait(1)
		check("the next house is whole", #Map.brokenGroups() == 0 and solid() == whole, #Map.brokenGroups())
	elseif part == "catch" then
		-- One caught, one standing beside: only the first is seen, and only as a figure that stays put.
		put(me, -20, 0, -1, 30, -1)
		putBot(mates[1], -8, 0, -1)
		putBot(mates[2], -5, 0, -3)
		task.wait(1)
		check("nobody to be seen before", state(me).graves[1] == 0 and state(me).revealed == 0)
		local at = mates[1].model.HumanoidRootPart.Position
		Round.tagMany(mine, { mates[1] })
		Round.tagMany(mine, { mates[1] })
		Round.drain(Round.context().roundId, { mates[1].key }, clock())
		task.wait(0.25)
		local s = state(me)
		check(
			"one figure, in the dark world only",
			s.graves[1] == 1 and s.graves[2] == 0,
			`{s.graves[1]} {s.graves[2]}`
		)
		check("one effect for one catch", s.catches[1] == 1, s.catches[1])
		check(
			"where they stood",
			s.catches[2] and (s.catches[2].at - at).Magnitude < 1.5 and s.catches[2].skin == "Default",
			s.catches[2] and tostring(s.catches[2].at)
		)
		check("the one beside is not shown", s.revealed == 0 and s.markers == 0 and not out(mates[2]))
		task.wait(1.1)
		check("gone after a second", state(me).graves[1] == 0 and state(me).catches[3] == 0)
		Round.tagMany(mine, { mates[2], mates[3] })
		task.wait(0.2)
		check(
			"two at once, two effects",
			state(me).graves[1] == 2 and state(me).catches[1] == 3,
			state(me).catches[1]
		)
		Round.tagMany(mine, { mates[4] })
		waitFor(4, function()
			return phase() == "RoundEnd"
		end)
		waitFor(15, function()
			return phase() == "WaitingForPlayers" or phase() == "Intermission"
		end)
		task.wait(1)
		check("nothing is left for the next round", state(me).graves[1] == 0 and state(me).graves[2] == 0)
	elseif part == "scythe" then
		local s = state(me)
		check(
			"DASH ATTACK is there",
			string.find(s.buttons, "Fire") ~= nil and s.fire == "DASH\nATTACK",
			s.fire
		)
		check("holding the screen is not the Scythe's", s.trigger == false)
		free(-20, 0, -1, 30, -1)
		tell(me, "look", Vector3.new(1, 0, 0))
		local from = root(me).Position
		tell(me, "hold", 0.05)
		task.wait(0.8)
		local one = (root(me).Position - from).Magnitude
		check("one press, one dash", one > 15 and one < 25, one)
		task.wait(2)
		free(-20, 0, -1, 30, -1)
		from = root(me).Position
		local before = state(me).dashAt
		tell(me, "hold", 5)
		local far = (root(me).Position - from).Magnitude
		check("held for five seconds it is still one dash", far < 25 and state(me).dashAt > before, far)
		tell(me, "hold", 0.05)
		task.wait(0.8)
		check("and the next press is the next", (root(me).Position - from).Magnitude > far + 5)
	elseif part == "scan" then
		local s = state(me)
		check(
			"SCAN and no BREAK",
			string.find(s.buttons, "Scan") ~= nil and not string.find(s.buttons, "Ability"),
			s.buttons
		)
		tell(me, "rawAbility", "Wallbreaker")
		task.wait(0.4)
		check(
			"an old break request does nothing",
			me.Character.Humanoid.WalkSpeed < 27,
			me.Character.Humanoid.WalkSpeed
		)
		waitFor(settings.ScanCooldownSeconds + 2, function()
			return state(me).revealed > 0 or not tell(me, "scan") or #Detection.revealed(clock()) > 0
		end)
		task.wait(0.3)
		check("the scan works", state(me).revealed == alive(), state(me).revealed)
	end
	clean()
end

-- V13. smash: me as the Beast. armor, slash, caltrops, black: me as the Great Samurai. shop: both prices.
local function v13()
	local part = args.part
	local Bots = require(Services.BotService)
	local Taunt = require(Services.TauntService)
	local Samurai = require(Services.SamuraiService)
	local Movement = require(Services.MovementService)
	local Zones = require(Services.ZoneService)
	local Product = require(Services.ProductService)
	local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
	settings.IntermissionSeconds, settings.HideSeconds, settings.ResultsSeconds = 4, 3, 5
	settings.HuntSeconds, settings.WheelEvery = args.seconds or 150, 99
	check(
		"player loads",
		waitFor(40, function()
			local p = Players:GetPlayers()[1]
			return p and root(p) ~= nil and Profiles.isReady(p)
		end)
	)
	task.wait(1.5)
	local me = Players:GetPlayers()[1]
	local mine = require(Services.ActorService).ofPlayer(me)
	local function clean()
		local errors = faults(state(me).errors)
		check("client log is clean", #errors == 0, table.concat(errors, " | "))
	end
	local function own()
		local count = 0
		for _, copy in state(me).copies do
			count += if copy.item == "GreatSamurai" then 1 else 0
		end
		return count
	end

	if part == "shop" then
		Profiles.testSetWins(me, 60, 149)
		task.wait(1.2)
		tell(me, "loadout", { "taunt", "GreatSamurai" })
		tell(me, "buy", "GreatSamurai")
		task.wait(1.5)
		local s = state(me)
		check("refused at 149", s.trophies == 149 and own() == 0, s.trophies)
		check("cannot be worn unowned", s.loadout.taunt ~= "GreatSamurai", s.loadout.taunt)
		check("Robux is honest about not being set up", s.robux == "Pending", s.robux)
		Profiles.testSetWins(me, 60, 320)
		task.wait(1.2)
		for _ = 1, 3 do
			tell(me, "buy", "GreatSamurai")
		end
		task.wait(2.5)
		s = state(me)
		check("three presses buy one, for 150", s.trophies == 170 and own() == 1, s.trophies)
		tell(me, "loadout", { "taunt", "GreatSamurai" })
		task.wait(0.6)
		check("and it is worn", state(me).loadout.taunt == "GreatSamurai")
		-- Receipts, as Roblox would hand them over. No purchase is made.
		local receipt =
			{ PlayerId = me.UserId, ProductId = 4242, PurchaseId = "test-1", CurrencySpent = 1000 }
		local realProduct = settings.SamuraiProductId
		settings.SamuraiProductId = 0
		check("no product set up: never granted", Product.process(receipt).Name == "NotProcessedYet")
		settings.SamuraiProductId = 4242
		receipt.ProductId = 4243
		check("another product: never granted", Product.process(receipt).Name == "NotProcessedYet")
		receipt.ProductId = 4242
		check("the right one is", Product.process(receipt).Name == "PurchaseGranted")
		check("said twice, given once", Product.process(receipt).Name == "PurchaseGranted")
		task.wait(1)
		s = state(me)
		check("one more, no trophies spent", own() == 2 and s.trophies == 170, own())
		Profiles.testReload(me)
		task.wait(1.5)
		check("after coming back", own() == 2 and Product.process(receipt).Name == "PurchaseGranted")
		task.wait(0.6)
		check("still two", own() == 2, own())
		settings.SamuraiProductId = realProduct
		tell(me, "menu", "Challenges")
		task.wait(0.4)
		clean()
		return
	end

	local asBeast = part == "smash"
	if asBeast then
		Profiles.testSetWins(me, 60, 200)
		task.wait(1)
		tell(me, "buy", "DownwardSmash")
		task.wait(1.5)
		check("bought for 15", state(me).trophies == 185, state(me).trophies)
		tell(me, "loadout", { "weapon", "Gun" })
		task.wait(0.4)
		tell(me, "loadout", { "ability", "DownwardSmash" })
		task.wait(0.4)
	end
	for _ = 1, args.count or 4 do
		tell(me, "bots", 1)
		task.wait(0.35)
	end
	tell(me, "role", if asBeast then "Beast" else "Hider")
	check(
		"the hunt starts",
		waitFor(60, function()
			return phase() == "HuntPhase"
		end)
	)
	Bots.stop()
	task.wait(0.4)
	local beast = Round.hunter()
	local mates = {}
	for _, actor in Round.activeHiders() do
		if actor ~= mine then
			table.insert(mates, actor)
		end
	end
	local function clock()
		return workspace:GetServerTimeNow()
	end
	local function out(actor)
		return Round.statusOf(actor) ~= "Active"
	end
	local function free(x, y, z, lookX, lookZ)
		put(me, x, y, z, lookX, lookZ)
		task.wait(0.45)
		root(me).Anchored = false
		task.wait(0.15)
	end
	for index, mate in mates do
		putBot(mate, 34 + index * 3, 0, -20)
	end

	if part == "smash" then
		check("the house with two floors", state(me).mapId == "LargerMedium", state(me).mapId)
		check("SMASH and no SCAN", string.find(state(me).buttons, "Ability") ~= nil, state(me).buttons)
		tell(me, "ability")
		task.wait(0.3)
		check("not in the first ten seconds", state(me).smashes == 0 and not Movement.isGliding(mine.key))
		waitFor(12, function()
			return Round.context().now
				> Round.context().deadline - settings.HuntSeconds + settings.SmashFirstDelaySeconds
		end)
		local broken = state(me).broken
		free(-20, 16, -1, 0, -1)
		Taunt.begin(Round.activeHiders(), { [mates[1].key] = "GreatSamurai" }, {})
		putBot(mates[1], -16, 0, -1) -- a Samurai right under it
		putBot(mates[2], -20, 0, 3)
		putBot(mates[3], -16, 16, -1) -- upstairs
		task.wait(0.4)
		local high = root(me).Position.Y
		local began = clock()
		tell(me, "ability")
		tell(me, "ability")
		check(
			"it goes",
			waitFor(1, function()
				return Movement.isGliding(mine.key)
			end)
		)
		waitFor(3, function()
			return not Movement.isGliding(mine.key)
		end)
		local took = clock() - began
		task.wait(0.4)
		local at = root(me).Position
		info("smash", took, tostring(at))
		check("down one floor", high > 18 and at.Y < 5, at.Y)
		check("standing in the house", require(Services.MapService).floorAt(at) ~= nil)
		check("whoever is near below is caught", out(mates[2]))
		check("a Samurai's armour takes it once", not out(mates[1]) and not Samurai.view(mates[1].key).armor)
		check("upstairs is safe", not out(mates[3]))
		local s = state(me)
		check("drawn once, in the Beast's sight", s.smashes == 1 and s.vision, s.smashes)
		check("nothing broke", s.broken == broken, s.broken)
		tell(me, "ability")
		tell(me, "rawAbility", "DownwardSmash")
		tell(me, "rawAbility", "Wallbreaker")
		task.wait(1.2)
		check("not again before thirty seconds", state(me).smashes == 1)
		-- On the lowest floor it is a stomp on the spot, and a wall protects.
		putBot(mates[1], 34, 0, -20)
		waitFor(32, function()
			return clock() > began + settings.SmashCooldownSeconds + 0.3
		end)
		free(-20, 0, -1, 0, -1)
		local walled
		for x = -30, 30, 2 do
			for z = -26, 24, 2 do
				local spot = Vector3.new(x, 3, z)
				local far = (spot - root(me).Position) * Vector3.new(1, 0, 1)
				if not walled and far.Magnitude < 10.5 and far.Magnitude > 4 then
					local params = require(Services.ActorService).worldParams()
					local blocked = workspace:Raycast(root(me).Position, spot - root(me).Position, params)
						and workspace:Raycast(
							root(me).Position,
							spot + Vector3.new(0, 1.5, 0) - root(me).Position,
							params
						)
					local clear = #workspace:GetPartBoundsInBox(
						CFrame.new(spot + Vector3.new(0, 0.4, 0)),
						Vector3.new(3, 4.4, 3)
					) == 0
					if blocked and clear then
						walled = spot
					end
				end
			end
		end
		if walled then
			putBot(mates[3], walled.X, 0, walled.Z)
		end
		local from = root(me).Position
		-- Far outside the house there is nowhere to come down: refused, and it costs nothing.
		root(me).Anchored = true
		me.Character:PivotTo(CFrame.new(400, 20, 400))
		task.wait(0.4)
		tell(me, "ability")
		task.wait(0.5)
		check("nowhere to land: refused", state(me).smashes == 1 and not Movement.isGliding(mine.key))
		free(-20, 0, -1, 0, -1)
		putBot(mates[4], -16, 0, -1) -- one with a bomb running, right beside it
		local Fields = require(Services.FieldService)
		Fields.place(mates[4], function()
			return true
		end)
		check("a bomb is running", Fields.plantedUntil(mates[4].key) ~= nil)
		tell(me, "ability")
		waitFor(2, function()
			return state(me).smashes == 2
		end)
		task.wait(0.4)
		check("on the lowest floor too", state(me).smashes == 2 and (root(me).Position - from).Magnitude < 3)
		check(
			"whoever has a bomb running is safe until it goes",
			not out(mates[4]) and Fields.plantedUntil(mates[4].key) ~= nil,
			Round.statusOf(mates[4])
		)
		check("behind a wall is safe", walled ~= nil and not out(mates[3]), tostring(walled))
	elseif part == "armor" then
		Taunt.begin(
			Round.activeHiders(),
			{ [mine.key] = "GreatSamurai", [mates[1].key] = "GreatSamurai" },
			{}
		)
		putBot(beast, 34, 0, -26)
		free(-20, 0, -1, 0, -1)
		task.wait(0.6)
		local s = state(me)
		info("samurai", s.buttons, s.samurai[1], s.samurai[2])
		check("two in armour on my screen", s.samurai[1] == 2 and s.samurai[2] == 0, s.samurai[1])
		check("its buttons, and the sign", s.buttons == "Guard RoleA RoleB", s.buttons)
		Round.tagMany(beast, { mine }, "Shot:1")
		check("the first hit is stopped", not out(mine) and not Samurai.view(mine.key).armor)
		Round.tagMany(beast, { mine }, "Shot:1")
		check("the same shot again too", not out(mine))
		task.wait(0.5)
		s = state(me)
		check("cracked on my screen", s.samurai[2] == 1, s.samurai[2])
		check("it cost the Beast nothing", Round.beastHealth() == 10)
		Round.tagMany(beast, { mine }, "Shot:2")
		check("the next one is the end", out(mine))
		-- The Dead Zone is stopped once as well, and goes on.
		Round.drain(Round.context().roundId, { mates[1].key }, clock())
		check("the Dead Zone cracks it", not out(mates[1]) and not Samurai.view(mates[1].key).armor)
		Round.drain(Round.context().roundId, { mates[1].key }, clock())
		check("and then it doesn't", out(mates[1]) and Zones ~= nil)
	elseif part == "slash" then
		local function begin()
			Taunt.begin(Round.activeHiders(), { [mine.key] = "GreatSamurai" }, {})
			task.wait(0.3)
		end
		begin()
		putBot(beast, 34, 0, -26)
		free(-20, 0, -1, 20, -1)
		local from = root(me).Position
		tell(me, "key", "RoleB")
		task.wait(0.7)
		local gone = (root(me).Position - from).Magnitude
		check("charges ahead", gone > 11 and gone < 17, gone)
		check("a miss is used up", Samurai.view(mine.key).slash and Round.beastHealth() == 10)
		tell(me, "key", "RoleB")
		task.wait(0.6)
		check("once a round", (root(me).Position - from).Magnitude < gone + 1.5)
		begin()
		putBot(beast, -10, 0, -1)
		beast.model.HumanoidRootPart.Anchored = true
		free(-20, 0, -1, 20, -1)
		tell(me, "key", "RoleB")
		waitFor(1.5, function()
			return Round.beastHealth() < 10
		end)
		task.wait(0.5)
		check("a hit is 30%", Round.beastHealth() == 7, Round.beastHealth())
		check("practice is no quest", state(me).quest.progress == 0)
		-- Through a wall it neither goes nor hits.
		begin()
		local rooms = houseBox()
		beast.model:PivotTo(CFrame.new(rooms.x0 - 3, 3.2, -1))
		free(rooms.x0 + 3, 0, -1, rooms.x0 - 20, -1)
		tell(me, "key", "RoleB")
		task.wait(0.7)
		check(
			"a wall stops it",
			root(me).Position.X > rooms.x0 and Round.beastHealth() == 7,
			root(me).Position.X
		)
		-- Three more end the round for the Hiders.
		for _ = 1, 3 do
			if phase() == "HuntPhase" then
				begin()
				beast.model:PivotTo(CFrame.new(-14, 3.2, -1))
				free(-20, 0, -1, 20, -1)
				tell(me, "key", "RoleB")
				task.wait(0.8)
			end
		end
		check(
			"health at zero ends the round",
			waitFor(1, function()
				return phase() == "RoundEnd"
			end),
			Round.beastHealth()
		)
		check("for the Hiders", state(me).outcome == "HidersSurvive", state(me).outcome)
	elseif part == "look" then
		-- Nothing is checked: two Samurai, one cracked, and caltrops, held still to be looked at.
		Profiles.testChange(me, function(profile)
			profile.blackSword = { progress = 5, unlocked = true, rounds = {} }
			return profile
		end)
		Taunt.begin(
			Round.activeHiders(),
			{ [mine.key] = "GreatSamurai", [mates[1].key] = "GreatSamurai" },
			{}
		)
		putBot(beast, 34, 0, -26)
		putBot(mates[1], -16, 0, -1)
		free(-20, 0, -1, -20, 20)
		Round.tagMany(beast, { mates[1] }, "Shot:1")
		tell(me, "key", "RoleA")
		task.wait(args.hold or 60)
	elseif part == "caltrops" then
		Taunt.begin(Round.activeHiders(), { [mine.key] = "GreatSamurai" }, {})
		putBot(beast, 34, 0, -26)
		free(-20, 0, -1, 0, -1)
		tell(me, "key", "RoleA")
		task.wait(0.7)
		local traps = table.clone(Samurai.traps())
		check("three lie there", #traps == 3, #traps)
		check("and on my screen, in the light", state(me).hazards.count == 3 and not state(me).hazards.dark)
		for index, trap in traps do
			for other = index + 1, #traps do
				check(
					"apart",
					(trap.at - traps[other].at).Magnitude >= 2.9,
					(trap.at - traps[other].at).Magnitude
				)
			end
		end
		tell(me, "key", "RoleA")
		task.wait(0.4)
		check("once a round", #Samurai.traps() == 3)
		task.wait(0.4)
		check("they do nothing to a Hider", root(me).Position.Y > 0 and not out(mine))
		-- Another Hider, right on top of one.
		mates[1].model.HumanoidRootPart.Anchored = true
		mates[1].model:PivotTo(CFrame.new(traps[1].at + Vector3.new(0, 3.05, 0)))
		task.wait(0.5)
		check("nor to another one", #Samurai.traps() == 3 and Round.beastHealth() == 10 and not out(mates[1]))
		putBot(mates[1], 34, 0, -14)
		put(me, -20, 0, -20)
		local speed = beast.model.Humanoid.WalkSpeed
		beast.model.HumanoidRootPart.Anchored = true
		beast.model:PivotTo(CFrame.new(traps[1].at + Vector3.new(0, 3.05, 0)))
		task.wait(0.5)
		check("the first springs", #Samurai.traps() < 3)
		local sprung = 3 - #Samurai.traps()
		check("2% each", math.abs(Round.beastHealth() - (10 - 0.2 * sprung)) < 1e-6, Round.beastHealth())
		check(
			"a tenth slower",
			math.abs(beast.model.Humanoid.WalkSpeed - speed * 0.9) < 0.6,
			`{speed} to {beast.model.Humanoid.WalkSpeed}`
		)
		beast.model:PivotTo(CFrame.new(34, 3.05, -26))
		task.wait(3.3)
		check(
			"for three seconds",
			math.abs(beast.model.Humanoid.WalkSpeed - speed) < 0.6,
			beast.model.Humanoid.WalkSpeed
		)
		waitFor(18, function()
			return #Samurai.traps() == 0
		end)
		task.wait(0.5)
		check("gone after twenty seconds", #Samurai.traps() == 0 and state(me).hazards.count == 0)
	elseif part == "black" then
		local function begin()
			Taunt.begin(Round.activeHiders(), { [mine.key] = "GreatSamurai" }, {})
			task.wait(0.3)
		end
		local function ready()
			Round.tagMany(beast, { mine }, `Try:{clock()}`)
			tell(me, "key", "RoleB")
			task.wait(0.8)
			tell(me, "key", "RoleA")
			task.wait(0.5)
		end
		begin()
		putBot(beast, 34, 0, -26)
		beast.model.HumanoidRootPart.Anchored = true
		free(-20, 0, -1, -20, 20)
		check("no quest, no button", not string.find(state(me).buttons, "RoleC"), state(me).buttons)
		Profiles.testChange(me, function(profile)
			for index = 1, 5 do
				profile = ProfileRules.questPoint(profile, `old{index}`, index) or profile
			end
			return profile
		end)
		begin()
		task.wait(0.3)
		check("unlocked: a third button", string.find(state(me).buttons, "RoleC") ~= nil, state(me).buttons)
		tell(me, "key", "RoleC")
		task.wait(0.8)
		check("locked until all three", not Samurai.view(mine.key).black and Samurai.view(mine.key).met == 0)
		ready()
		check("all three: ready", Samurai.view(mine.key).ready, Samurai.view(mine.key).met)
		free(-20, 0, -1, 0, -1)
		beast.model:PivotTo(CFrame.new(-6, 3.05, -1))
		local speed = beast.model.Humanoid.WalkSpeed
		local health = Round.beastHealth()
		local revision = Round.participant(mine).revision
		tell(me, "rawRole", { Round.context().roundId, revision, 7000, "Black", { aim = "x" } })
		task.wait(0.4)
		check("nonsense for a direction does nothing", not Samurai.view(mine.key).black)
		tell(me, "rawRole", {
			Round.context().roundId,
			revision,
			7001,
			"Black",
			{ aim = (beast.model.HumanoidRootPart.Position - root(me).Position).Unit },
		})
		task.wait(1.2)
		check("used", Samurai.view(mine.key).black)
		check(
			"half as fast, no health lost",
			math.abs(beast.model.Humanoid.WalkSpeed / speed - 0.5) < 0.14 and Round.beastHealth() == health,
			`{speed} to {beast.model.Humanoid.WalkSpeed}`
		)
		task.wait(8)
		check(
			"still slow after nine seconds",
			beast.model.Humanoid.WalkSpeed < speed * 0.65,
			beast.model.Humanoid.WalkSpeed
		)
		task.wait(2)
		check("over after ten", beast.model.Humanoid.WalkSpeed > speed * 0.75, beast.model.Humanoid.WalkSpeed)
		-- The real button, and a wall.
		begin()
		beast.model:PivotTo(CFrame.new(34, 3.05, -26))
		free(-20, 0, -1, -20, 20)
		ready()
		local rooms = houseBox()
		free(rooms.x0 + 4, 0, -1, rooms.x0 - 20, -1)
		beast.model:PivotTo(CFrame.new(rooms.x0 - 6, 3.05, -1))
		tell(me, "aimAt", Vector3.new(rooms.x0 - 6, 3, -1))
		task.wait(0.4)
		local before = beast.model.Humanoid.WalkSpeed
		tell(me, "key", "RoleC")
		task.wait(1.2)
		check("the button works", Samurai.view(mine.key).black)
		check(
			"a wall stops the slash",
			beast.model.Humanoid.WalkSpeed > before * 0.9,
			beast.model.Humanoid.WalkSpeed
		)
		tell(me, "aimAt", nil)
	end
	clean()
end

-- Three people, a round that counts: a hit with a friend in the circle is one point, once, and it is saved. Then
-- the armour as the Beast and as others see it.
local function quest()
	local Samurai = require(Services.SamuraiService)
	local Actors = require(Services.ActorService)
	settings.IntermissionSeconds, settings.HideSeconds, settings.HuntSeconds, settings.WheelEvery =
		40, 3, 90, 99
	gather(3)
	check(
		"three load",
		waitFor(90, function()
			local list = Players:GetPlayers()
			for _, player in list do
				if not root(player) or not Profiles.isReady(player) then
					return false
				end
			end
			return #list == 3
		end)
	)
	task.wait(1)
	local people = Players:GetPlayers()
	table.sort(people, function(x, y)
		return x.UserId < y.UserId
	end)
	local warrior, friend, b = table.unpack(people)
	Settings.forcedSeeker = b.Name
	Profiles.testSetWins(warrior, 60, 200)
	task.wait(1)
	tell(warrior, "buy", "GreatSamurai")
	task.wait(2)
	tell(warrior, "loadout", { "taunt", "GreatSamurai" })
	task.wait(0.6)
	local s = state(warrior)
	check("bought and worn", s.trophies == 50 and s.loadout.taunt == "GreatSamurai", s.trophies)
	check(
		"the hunt starts",
		waitFor(150, function()
			return phase() == "HuntPhase"
		end)
	)
	task.wait(0.8)
	local mine = Actors.ofPlayer(warrior)
	check("a round that counts", Round.isQualifying())
	check("the role came with the round", Samurai.view(mine.key) ~= nil)
	put(b, -9, 0, -1, -20, -1)
	put(friend, -6, 0, 3)
	put(warrior, -20, 0, -1, 20, -1)
	task.wait(0.6)
	root(warrior).Anchored = false
	task.wait(0.4)
	check("a friend sees the armour", state(friend).samurai[1] == 1, state(friend).samurai[1])
	check("the Beast does not", state(b).samurai[1] == 0 and state(b).vision, state(b).samurai[1])
	tell(warrior, "key", "RoleA")
	task.wait(0.8)
	local dark = state(b).hazards
	check(
		"the Beast sees caltrops, in its own sight",
		dark.count == #Samurai.traps() and dark.dark,
		dark.count
	)
	tell(warrior, "key", "RoleB")
	check(
		"one point",
		waitFor(3, function()
			return state(warrior).quest.progress == 1
		end),
		state(warrior).quest.progress
	)
	check("saved", Profiles.testStored(warrior).blackSword.progress == 1)
	check("the friend gets none", state(friend).quest.progress == 0)
	check("the Beast lost 30%", Round.beastHealth() <= 7, Round.beastHealth())
	task.wait(0.5)
	info("Beast's words", state(b).feedback, state(b).notice)
	Round.tagMany(Round.hunter(), { mine }, "Shot:9")
	task.wait(0.3)
	check("BLOCKED", state(b).feedback == "BLOCKED", state(b).feedback)
	Round.tagMany(Round.hunter(), { mine }, "Shot:10")
	check("and then caught", Round.statusOf(mine) ~= "Active")
	for _, player in people do
		local errors = faults(state(player).errors)
		check(`{player.Name}: client log is clean`, #errors == 0, table.concat(errors, " | "))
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
			elseif args.mode == "taunts" then taunts
			elseif args.mode == "fields" then fields
			elseif args.mode == "zones" then zones
			elseif args.mode == "v8" then v8
			elseif args.mode == "v9" then v9
			elseif args.mode == "v10" then v10
			elseif args.mode == "v11" then v11
			elseif args.mode == "v12" then v12
			elseif args.mode == "v13" then v13
			elseif args.mode == "quest" then quest
			elseif args.mode == "keep" then keep
			elseif args.mode == "trade" then trade
			elseif args.mode == "crew" then crew
			elseif args.mode == "beside" then beside
			elseif args.mode == "wishes" then wishes
			elseif args.mode == "soak" then soak
			elseif args.mode == "trouble" then trouble
			else run,
		debug.traceback
	)
	if not ok then
		check("harness ran to the end", false, err)
	end
	finish()
end)
