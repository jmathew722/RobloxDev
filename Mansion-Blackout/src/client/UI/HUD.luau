--!strict
-- Builds the screen elements. HUDController decides what they say.
local AdminDialog = require(script.Parent.AdminDialog)
local Stats = require(script.Parent.Stats)
local Store = require(script.Parent.Store)
local Theme = require(script.Parent.Theme)
local Wheel = require(script.Parent.Wheel)

local HUD = {}

HUD.BarSize = Vector2.new(538, 44)
HUD.StatusHeight = 26
HUD.StoreSize = Vector2.new(600, 276) -- the largest thing that drops down
HUD.DockHeight = 34
HUD.Menus = { "Loadout", "Shop", "Stats", "Bots", "Spectate", "Options" }

function HUD.build(playerGui: Instance)
	local gui = Theme.make("ScreenGui", {
		Name = "HUD",
		ResetOnSpawn = false,
		DisplayOrder = 10,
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

	-- The dock: one slim strip at the top with everything there is to know during a round.
	local top = Theme.frame(gui, {
		Name = "Dock",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(0, HUD.DockHeight),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.25,
	})
	Theme.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
		Parent = top,
	})
	Theme.make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = top })
	local order = 0
	local function chip(name: string, textSize: number, color: Color3?): TextLabel
		order += 1
		return Theme.label(top, "", textSize, {
			Name = name,
			LayoutOrder = order,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			TextWrapped = false,
			TextColor3 = color or Theme.ivory,
			Font = Enum.Font.GothamBold,
		})
	end
	local timer = chip("Timer", 20)
	local count = chip("Hiders", 13, Theme.muted)
	-- A chip with a thin bar that fills as the thing recharges.
	local function meter(name: string)
		local label = chip(name, 13)
		local fill = Theme.make("Frame", {
			Name = "Fill",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -3),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = Theme.ivory,
			BorderSizePixel = 0,
			Parent = label,
		}) :: Frame
		return { box = label, label = label, fill = fill }
	end
	local attack, sweep, scan, ability = meter("Attack"), meter("Sweep"), meter("Scan"), meter("Ability")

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

	-- Touch: placed clear of the thumbstick (left) and jump button (bottom right).
	local function round(name: string, text: string, x: number, y: number): TextButton
		local item = Theme.button(gui, text, {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, x, 1, y),
			Size = UDim2.fromOffset(84, 84),
			TextSize = 17,
			Visible = false,
		})
		local corner = item:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(1, 0)
		end
		return item
	end
	local fireButton = round("FireButton", "FIRE", -210, -62)
	local scanButton = round("ScanButton", "SCAN", -64, -200)
	local sweepButton = round("SweepButton", "SWEEP", -176, -164)
	local abilityButton = round("AbilityButton", "BREAK", -290, -150)

	-- The Flamethrower's tank. It stays on screen even with the rest of the UI hidden.
	local energy = Theme.frame(gui, {
		Name = "Energy",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(300, 40),
		Visible = false,
	})
	local energyText = Theme.label(energy, "", 13, {
		Name = "Text",
		Position = UDim2.fromOffset(6, 2),
		Size = UDim2.new(1, -12, 0, 20),
		Font = Enum.Font.GothamBold,
	})
	local track = Theme.make("Frame", {
		Name = "Track",
		Position = UDim2.new(0, 8, 1, -14),
		Size = UDim2.new(1, -16, 0, 8),
		BackgroundColor3 = Theme.ink,
		BorderSizePixel = 0,
		Parent = energy,
	}) :: Frame
	local energyFill = Theme.make("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.brass,
		BorderSizePixel = 0,
		Parent = track,
	}) :: Frame

	-- Lobby: one row of menus. Each opens its own panel straight underneath, one at a time.
	local bar = Theme.make("Frame", {
		Name = "MenuBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(HUD.BarSize.X, HUD.BarSize.Y),
		BackgroundTransparency = 1,
		Parent = gui,
	}) :: Frame
	local menuButtons: { [string]: TextButton } = {}
	for index, name in HUD.Menus do
		menuButtons[name] = Theme.button(bar, name, {
			Name = name,
			Position = UDim2.fromOffset((index - 1) * 90, 0),
			Size = UDim2.fromOffset(87, 44),
			TextSize = 13,
			Font = Enum.Font.GothamBold,
		})
	end
	-- One line of status, out of the way while a menu is open.
	local status = Theme.label(gui, "", 14, {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(HUD.BarSize.X - 4, HUD.StatusHeight),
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

	local bots = drop("Bots", 340, 196)
	local botsText = Theme.label(bots, "", 14, {
		Name = "People",
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 54),
	})
	local addBot = Theme.button(bots, "+  Add a bot", {
		Name = "AddBot",
		Position = UDim2.fromOffset(10, 68),
		Size = UDim2.fromOffset(156, 48),
	})
	local removeBot = Theme.button(bots, "-  Remove a bot", {
		Name = "RemoveBot",
		Position = UDim2.fromOffset(174, 68),
		Size = UDim2.fromOffset(156, 48),
	})
	-- Only for one person with at least one bot: which side to play.
	local roleButton = Theme.button(bots, "", {
		Name = "Role",
		Position = UDim2.fromOffset(10, 130),
		Size = UDim2.new(1, -20, 0, 48),
		TextSize = 14,
	})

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

	local settings = drop("Options", 340, 212)
	local settingButtons: { [string]: TextButton } = {}
	for index, name in { "Sound", "Lines", "Flashes", "Size" } do
		settingButtons[name] = Theme.button(settings, name, {
			Name = name,
			Position = UDim2.fromOffset(10, 9 + (index - 1) * 50),
			Size = UDim2.new(1, -20, 0, 44),
			TextSize = 15,
		})
	end

	-- Always on screen, and always in the same corner.
	local hide = Theme.button(gui, "Hide UI", {
		Name = "HideUI",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 4),
		Size = UDim2.fromOffset(66, 46),
		TextSize = 13,
		BackgroundTransparency = 0.35,
	})
	-- During a round the only menu is this one: your role, your loadout and the rules, on request.
	local info = Theme.button(gui, "Info", {
		Name = "Info",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(66, 46),
		TextSize = 13,
		BackgroundTransparency = 0.35,
		Visible = false,
	})
	local infoPanel = drop("Info", 300, 236)
	infoPanel.AnchorPoint = Vector2.new(1, 0)
	local infoText = Theme.label(infoPanel, "", 14, {
		Name = "Text",
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 1, -16),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	})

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

	local store = Store.build(gui, HUD.StoreSize)
	local wheel = Wheel.build(gui)
	local stats = Stats.build(gui)
	local admin = AdminDialog(gui, 32)

	-- Scale everything together on small screens.
	local scales: { UIScale } = {}
	for _, item in
		{
			top,
			bar,
			status,
			bots,
			spectate,
			settings,
			info,
			infoPanel,
			watch,
			card,
			hide,
			store.panel,
			stats.panel,
			admin.panel,
			energy,
			wheel.panel,
			fireButton,
			scanButton,
			sweepButton,
			abilityButton,
		} :: { Instance }
	do
		table.insert(scales, Theme.make("UIScale", { Parent = item }) :: UIScale)
	end

	return {
		gui = gui,
		dangerStroke = dangerStroke,
		top = top,
		timer = timer,
		count = count,
		notice = notice,
		alert = alert,
		crosshair = crosshair,
		feedback = feedback,
		attack = attack,
		sweep = sweep,
		scan = scan,
		ability = ability,
		fireButton = fireButton,
		scanButton = scanButton,
		sweepButton = sweepButton,
		abilityButton = abilityButton,
		bar = bar,
		menuButtons = menuButtons,
		-- Loadout and Shop share the store panel, which shows a different shelf for each.
		menus = {
			Loadout = store.panel,
			Shop = store.panel,
			Stats = stats.panel,
			Bots = bots,
			Spectate = spectate,
			Options = settings,
			Info = infoPanel,
		} :: { [string]: Frame },
		status = status,
		botsText = botsText,
		addBot = addBot,
		removeBot = removeBot,
		roleButton = roleButton,
		spectateText = spectateText,
		watchButton = watchButton,
		info = info,
		infoText = infoText,
		hide = hide,
		store = store,
		stats = stats,
		admin = admin,
		energy = energy,
		energyText = energyText,
		energyFill = energyFill,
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
