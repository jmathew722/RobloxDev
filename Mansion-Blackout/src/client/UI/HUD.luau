--!strict
-- Builds the screen elements. HUDController decides what they say.
local ActionButton = require(script.Parent.ActionButton)
local AdminDialog = require(script.Parent.AdminDialog)
local Challenges = require(script.Parent.Challenges)
local EyeButton = require(script.Parent.EyeButton)
local FlameBar = require(script.Parent.FlameBar)
local Gauge = require(script.Parent.Gauge)
local Stats = require(script.Parent.Stats)
local Store = require(script.Parent.Store)
local TestsPanel = require(script.Parent.TestsPanel)
local Theme = require(script.Parent.Theme)
local TradePanel = require(script.Parent.TradePanel)
local Wheel = require(script.Parent.Wheel)

local HUD = {}

HUD.BarHeight = 44
HUD.StatusSize = Vector2.new(620, 26)
HUD.StoreSize = Vector2.new(600, 276) -- the largest thing that drops down
-- The lobby's menus, how wide each one's button is, and how wide on a small screen, where it goes without its
-- arrow. "Tests" is there for the game's developers only.
HUD.Menus = {
	{ "Loadout", 90, 74 },
	{ "Shop", 72, 54 },
	{ "Trade", 88, 74 },
	{ "Taunt Roles", 114, 90 },
	{ "Challenges", 110, 86 },
	{ "Stats", 72, 52 },
	{ "Bots", 76, 60 },
	{ "Spectate", 96, 74 },
	{ "Options", 90, 68 },
	{ "Tests", 76, 54 },
} :: { { any } }
-- Every button a round can put on screen. HUDController decides which, InputController what they do.
HUD.Actions =
	{ "Fire", "Sweep", "Scan", "Ability", "Guard", "RoleA", "RoleB", "RoleC", "Rise", "Sink", "Slow" }

function HUD.build(playerGui: Instance)
	local gui = Theme.make("ScreenGui", {
		Name = "HUD",
		ResetOnSpawn = false,
		DisplayOrder = 12, -- the round's buttons stay up over a Flashbang (11)
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	}) :: ScreenGui

	-- Anything that must line up with the middle of the screen. The main HUD is inset below the top
	-- bar and away from notches, which would put the crosshair below where shots really go.
	local centre = Theme.make("ScreenGui", {
		Name = "HUDCentre",
		ResetOnSpawn = false,
		DisplayOrder = 9,
		ScreenInsets = Enum.ScreenInsets.None,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	}) :: ScreenGui

	-- A soft red edge for a Hider inside the Beast's circle.
	local danger = Theme.make("Frame", {
		Name = "Danger",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.new(1, -28, 1, -28),
		BackgroundTransparency = 1,
		Parent = centre,
	}) :: Frame
	local dangerStroke = Theme.make("UIStroke", {
		Color = Color3.fromRGB(190, 40, 60),
		Thickness = 14,
		Transparency = 1,
		Parent = danger,
	}) :: UIStroke

	local notice = Theme.label(gui, "", 17, {
		Name = "Notice",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 44),
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.2,
		Visible = false,
		ZIndex = 7,
	})
	Theme.make("UISizeConstraint", { MaxSize = Vector2.new(560, 80), Parent = notice })
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = notice })
	Theme.make("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 5),
		PaddingBottom = UDim.new(0, 5),
		Parent = notice,
	})
	local alert = Theme.label(gui, "", 22, {
		Name = "Alert",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 72),
		Size = UDim2.new(0.9, 0, 0, 28),
		Font = Enum.Font.GothamBold,
		TextStrokeTransparency = 0.3,
	})

	local gauge = Gauge.build(gui)
	local flameBar = FlameBar.build(gui)

	-- Beast: crosshair and feedback.
	local crosshair = Theme.make("Frame", {
		Name = "Crosshair",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		Parent = centre,
	}) :: Frame
	for _, spec in { { 0.5, 0, 2, 8 }, { 0.5, 1, 2, 8 }, { 0, 0.5, 8, 2 }, { 1, 0.5, 8, 2 } } do
		Theme.make("Frame", {
			AnchorPoint = Vector2.new(spec[1], spec[2]),
			Position = UDim2.fromScale(spec[1], spec[2]),
			Size = UDim2.fromOffset(spec[3], spec[4]),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = crosshair,
		})
	end
	local feedback = Theme.label(centre, "", 20, {
		Name = "Feedback",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, 30),
		Size = UDim2.fromOffset(280, 26),
		TextStrokeTransparency = 0.4,
	})

	-- What a syringe in the hand can reach: a short bar under the crosshair, only while aiming.
	local aimBar = Theme.make("Frame", {
		Name = "Aim",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, 20),
		Size = UDim2.fromOffset(90, 5),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Visible = false,
		Parent = centre,
	}) :: Frame
	local aimFill = Theme.make("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(120, 255, 170),
		BorderSizePixel = 0,
		Parent = aimBar,
	}) :: Frame

	local actions: { [string]: ActionButton.Button } = {}
	for _, name in HUD.Actions do
		actions[name] = ActionButton.new(gui, `{name}Button`)
	end

	-- Lobby: one row of menus. Each opens its own panel straight underneath, one at a time.
	local bar = Theme.make("Frame", {
		Name = "MenuBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(100, HUD.BarHeight),
		BackgroundTransparency = 1,
		Parent = gui,
	}) :: Frame
	local menuButtons: { [string]: TextButton } = {}
	for _, spec in HUD.Menus do
		menuButtons[spec[1]] = Theme.button(bar, spec[1], {
			Name = spec[1],
			Size = UDim2.fromOffset(spec[2] - 3, 44),
			TextSize = 13,
			Font = Enum.Font.GothamBold,
		})
	end
	-- Lines the menus up and returns how wide the row came out.
	local function layBar(small: boolean): number
		local across = 0
		for _, spec in HUD.Menus do
			local button = menuButtons[spec[1]]
			if button.Visible then
				local width = if small then spec[3] else spec[2]
				button.Position = UDim2.fromOffset(across, 0)
				button.Size = UDim2.fromOffset(width - 3, 44)
				across += width
			end
		end
		bar.Size = UDim2.fromOffset(across - 3, HUD.BarHeight)
		return across - 3
	end
	menuButtons.Tests.Visible = false
	-- The same menu for a developer who is in a round or watching one, where there is no row.
	local testsButton = Theme.button(gui, "Tests", {
		Name = "TestsButton",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 52),
		Size = UDim2.fromOffset(64, 44),
		TextSize = 13,
		BackgroundTransparency = 0.35,
		Visible = false,
	})
	-- One line of status, out of the way while a menu is open.
	local status = Theme.label(gui, "", 14, {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(HUD.StatusSize.X, HUD.StatusSize.Y),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.35,
		TextColor3 = Theme.brass,
		Font = Enum.Font.GothamBold,
	})
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = status })

	local function drop(name: string, width: number, height: number): Frame
		return Theme.frame(gui, {
			Name = `{name}Menu`,
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(width, height),
			BackgroundTransparency = 0.04,
			Active = true,
			Visible = false,
			ZIndex = 4,
		})
	end

	local bots = drop("Bots", 340, 226)
	local botsText = Theme.label(bots, "", 14, {
		Name = "People",
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 54),
	})
	local addBot = Theme.button(bots, "+ Bot", {
		Name = "AddBot",
		Position = UDim2.fromOffset(10, 68),
		Size = UDim2.fromOffset(102, 48),
	})
	local addPro = Theme.button(bots, "+ ProBot", {
		Name = "AddProBot",
		Position = UDim2.fromOffset(119, 68),
		Size = UDim2.fromOffset(102, 48),
		TextColor3 = Theme.brass,
	})
	local removeBot = Theme.button(bots, "- Remove", {
		Name = "RemoveBot",
		Position = UDim2.fromOffset(228, 68),
		Size = UDim2.fromOffset(102, 48),
	})
	-- With at least one bot, anybody may say which side they want.
	local roleText = Theme.label(bots, "", 13, {
		Name = "RoleText",
		Position = UDim2.fromOffset(10, 120),
		Size = UDim2.new(1, -20, 0, 34),
		TextColor3 = Theme.brass,
	})
	local roleButtons: { [string]: TextButton } = {}
	for index, spec: { string } in
		{ { "Beast", "Play as\nSeeker" }, { "Hider", "Play as\nHider" }, { "Auto", "Auto" } }
	do
		roleButtons[spec[1]] = Theme.button(bots, spec[2], {
			Name = `Role_{spec[1]}`,
			Position = UDim2.fromOffset(10 + (index - 1) * 109, 160),
			Size = UDim2.fromOffset(102, 54),
			TextSize = 14,
		})
	end

	local spectate = drop("Spectate", 340, 124)
	local spectateText = Theme.label(spectate, "", 14, {
		Name = "Info",
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 48),
	})
	local watchButton = Theme.button(spectate, "Watch the round", {
		Name = "WatchRound",
		Position = UDim2.fromOffset(10, 64),
		Size = UDim2.new(1, -20, 0, 48),
	})

	-- Two columns: six rows ran off the bottom of a phone.
	local settings = drop("Options", 500, 162)
	local settingButtons: { [string]: TextButton } = {}
	for index, name in { "Sound", "Graphics", "Lines", "Flashes", "Soft", "Size" } do
		settingButtons[name] = Theme.button(settings, name, {
			Name = name,
			Position = UDim2.fromOffset(10 + (index - 1) % 2 * 243, 9 + (index - 1) // 2 * 50),
			Size = UDim2.fromOffset(237, 44),
			TextSize = 15,
		})
	end

	-- Watching someone: previous, name, next, leave.
	local watch = Theme.frame(gui, {
		Name = "Watch",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(340, 88),
		Visible = false,
	})
	local watching =
		Theme.label(watch, "", 15, { Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 6) })
	local function nav(name: string, text: string, x: number, width: number): TextButton
		return Theme.button(watch, text, {
			Name = name,
			Position = UDim2.fromOffset(x, 42),
			Size = UDim2.fromOffset(width, 38),
			TextSize = 14,
		})
	end
	local previous, nextButton, leave =
		nav("Previous", "< Previous", 8, 105),
		nav("Next", "Next >", 119, 105),
		nav("Leave", "Back to lobby", 230, 102)

	-- Role reveal, eliminated and results share one small card, only as tall as its text.
	local card = Theme.frame(gui, {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(400, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.1,
		Visible = false,
		ZIndex = 5,
	})
	Theme.make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = card,
	})
	Theme.make("UIPadding", {
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 12),
		Parent = card,
	})
	local cardTitle =
		Theme.label(card, "", 26, { Font = Theme.title, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 1 })
	local cardBody = Theme.label(card, "", 15, {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
	})

	-- King's Challenge: how it ended, and what next.
	local duel = Theme.frame(gui, {
		Name = "Duel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(380, 190),
		BackgroundTransparency = 0.06,
		Active = true,
		Visible = false,
		ZIndex = 6,
	})
	local duelTitle = Theme.label(duel, "", 28, {
		Name = "Title",
		Font = Theme.title,
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 36),
	})
	local duelBody = Theme.label(duel, "", 15, {
		Name = "Body",
		Position = UDim2.fromOffset(16, 46),
		Size = UDim2.new(1, -32, 0, 76),
	})
	local duelRetry = Theme.button(duel, "Retry", {
		Name = "Retry",
		Position = UDim2.new(0, 12, 1, -60),
		Size = UDim2.new(0.5, -18, 0, 48),
	})
	local duelReturn = Theme.button(duel, "Back to lobby", {
		Name = "Return",
		Position = UDim2.new(0.5, 6, 1, -60),
		Size = UDim2.new(0.5, -18, 0, 48),
	})
	-- The last word on a duel already running: a way out, small and out of the way.
	local duelLeave = Theme.button(gui, "Leave duel", {
		Name = "LeaveDuel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 4),
		Size = UDim2.fromOffset(92, 44),
		TextSize = 13,
		BackgroundTransparency = 0.35,
		Visible = false,
	})

	local store = Store.build(gui, HUD.StoreSize)
	local challenges = Challenges.build(gui)
	local trade = TradePanel.build(gui)
	local tests = TestsPanel(gui)
	local eye = EyeButton(playerGui)
	local wheel = Wheel.build(gui)
	local stats = Stats.build(gui)
	local admin = AdminDialog(gui, 32)

	-- Scale everything together on small screens.
	local scales: { UIScale } = {}
	for _, item in
		{
			bar,
			status,
			bots,
			spectate,
			settings,
			watch,
			card,
			duel,
			duelLeave,
			challenges.panel,
			trade.panel,
			trade.invite,
			tests.panel,
			testsButton,
			store.panel,
			stats.panel,
			admin.panel,
			wheel.panel,
		} :: { Instance }
	do
		table.insert(scales, Theme.make("UIScale", { Parent = item }) :: UIScale)
	end
	table.insert(scales, Theme.make("UIScale", { Parent = gauge.frame }) :: UIScale)
	table.insert(scales, Theme.make("UIScale", { Parent = flameBar.frame }) :: UIScale)
	for _, action in actions do
		table.insert(scales, Theme.make("UIScale", { Parent = action.button }) :: UIScale)
	end

	return {
		gui = gui,
		dangerStroke = dangerStroke,
		notice = notice,
		alert = alert,
		gauge = gauge,
		flameBar = flameBar,
		crosshair = crosshair,
		feedback = feedback,
		aimBar = aimBar,
		aimFill = aimFill,
		actions = actions,
		duel = duel,
		duelTitle = duelTitle,
		duelBody = duelBody,
		duelRetry = duelRetry,
		duelReturn = duelReturn,
		duelLeave = duelLeave,
		bar = bar,
		menuButtons = menuButtons,
		layBar = layBar,
		testsButton = testsButton,
		trade = trade,
		tests = tests,
		eye = eye,
		-- Loadout, Shop and Taunt Roles share the store panel, which shows a different shelf for each.
		menus = {
			Loadout = store.panel,
			Shop = store.panel,
			["Taunt Roles"] = store.panel,
			Trade = trade.panel,
			Tests = tests.panel,
			Challenges = challenges.panel,
			Stats = stats.panel,
			Bots = bots,
			Spectate = spectate,
			Options = settings,
		} :: { [string]: Frame },
		status = status,
		botsText = botsText,
		addBot = addBot,
		addPro = addPro,
		removeBot = removeBot,
		roleText = roleText,
		roleButtons = roleButtons,
		challenges = challenges,
		spectateText = spectateText,
		watchButton = watchButton,
		store = store,
		stats = stats,
		admin = admin,
		wheel = wheel,
		settingButtons = settingButtons,
		watch = watch,
		watching = watching,
		previous = previous,
		next = nextButton,
		leave = leave,
		card = card,
		cardTitle = cardTitle,
		cardBody = cardBody,
		scales = scales,
	}
end

return HUD
