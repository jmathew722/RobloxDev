--!strict
-- Builds the screen elements. HUDController decides what they say.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(script.Parent.Theme)

local HUD = {}

-- The tallest panel. The HUD scale keeps it on screen.
HUD.LobbyHeight = 254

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

	-- A soft red edge for a Hider inside the Hunter's circle.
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

	local top = Theme.frame(gui, {
		Name = "Top",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(220, 66),
	})
	local timer = Theme.label(
		top,
		"0:00",
		32,
		{ Font = Theme.title, Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 4) }
	)
	local count = Theme.label(
		top,
		"",
		14,
		{ Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 42), TextColor3 = Theme.muted }
	)

	local notice = Theme.label(gui, "", 18, {
		Name = "Notice",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 84),
		Size = UDim2.new(0.9, 0, 0, 26),
		TextStrokeTransparency = 0.5,
	})
	local alert = Theme.label(gui, "", 22, {
		Name = "Alert",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 114),
		Size = UDim2.new(0.9, 0, 0, 28),
		Font = Enum.Font.GothamBold,
		TextStrokeTransparency = 0.3,
	})

	-- Hunter: crosshair and feedback.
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

	local function meter(parent: Instance, name: string)
		local box = Theme.frame(parent, { Name = name, Size = UDim2.fromOffset(150, 50) })
		local label = Theme.label(box, "", 14, {
			Size = UDim2.new(1, -16, 0, 26),
			Position = UDim2.fromOffset(8, 6),
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		local track = Theme.make("Frame", {
			Position = UDim2.new(0, 8, 1, -14),
			Size = UDim2.new(1, -16, 0, 4),
			BackgroundColor3 = Theme.ink,
			BorderSizePixel = 0,
			Parent = box,
		})
		local fill = Theme.make("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Theme.ivory,
			BorderSizePixel = 0,
			Parent = track,
		}) :: Frame
		return { box = box, label = label, fill = fill }
	end
	local meters = Theme.make("Frame", {
		Name = "Meters",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(470, 50),
		BackgroundTransparency = 1,
		Parent = gui,
	}) :: Frame
	Theme.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = meters,
	})
	local attack = meter(meters, "Attack")
	local sweep = meter(meters, "Sweep")
	local scan = meter(meters, "Scan")
	attack.box.LayoutOrder, sweep.box.LayoutOrder, scan.box.LayoutOrder = 1, 2, 3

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

	-- Lobby: status, wins, weapon choice, spectating and options.
	local lobby = Theme.frame(gui, {
		Name = "Lobby",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(340, HUD.LobbyHeight),
	})
	Theme.label(
		lobby,
		Config.GameName,
		28,
		{ Font = Theme.title, Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 8) }
	)
	local lobbyStatus = Theme.label(
		lobby,
		"",
		16,
		{ Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 44), TextColor3 = Theme.brass }
	)
	local pips = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 72),
		Size = UDim2.fromOffset(150, 10),
		BackgroundTransparency = 1,
		Parent = lobby,
	})
	Theme.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		Parent = pips,
	})
	local pipList: { Frame } = {}
	for index = 1, Config.MaxPlayers do
		local pip = Theme.make("Frame", {
			Size = UDim2.fromOffset(18, 10),
			BackgroundColor3 = Theme.brass,
			BorderSizePixel = 0,
			Parent = pips,
		}) :: Frame
		Theme.make("UIStroke", { Color = Theme.ivory, Transparency = 0.4, Parent = pip })
		pipList[index] = pip
	end
	local wins = Theme.label(
		lobby,
		"",
		14,
		{ Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 90), TextColor3 = Theme.muted }
	)
	local function weapon(name: string, x: number): TextButton
		return Theme.button(lobby, "", {
			Name = name,
			Position = UDim2.fromOffset(x, 114),
			Size = UDim2.fromOffset(155, 80),
			TextSize = 13,
			TextWrapped = true,
		})
	end
	local gun, scythe = weapon("Gun", 10), weapon("Scythe", 175)
	local function small(name: string, text: string, x: number): TextButton
		return Theme.button(lobby, text, {
			Name = name,
			Position = UDim2.fromOffset(x, 202),
			Size = UDim2.fromOffset(155, 44),
			TextSize = 14,
		})
	end
	local spectate, options = small("Spectate", "Spectate", 10), small("Options", "Options", 175)

	local settings = Theme.frame(gui, {
		Name = "Options",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(340, HUD.LobbyHeight),
		Visible = false,
		ZIndex = 3,
	})
	local settingButtons: { [string]: TextButton } = {}
	for index, name in { "Sound", "Lines", "Flashes", "Size" } do
		settingButtons[name] = Theme.button(settings, name, {
			Position = UDim2.fromOffset(10, 6 + (index - 1) * 49),
			Size = UDim2.new(1, -20, 0, 44),
			TextSize = 15,
		})
	end
	local back = Theme.button(settings, "Back", {
		Name = "Back",
		Position = UDim2.fromOffset(10, 6 + 4 * 49),
		Size = UDim2.new(1, -20, 0, 44),
		TextSize = 15,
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

	-- Role reveal, eliminated and results share one centred card.
	local card = Theme.frame(gui, {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.new(0.9, 0, 0, 210),
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 5,
	})
	Theme.make("UISizeConstraint", { MaxSize = Vector2.new(500, 210), Parent = card })
	local cardTitle = Theme.label(
		card,
		"",
		34,
		{ Font = Theme.title, Size = UDim2.new(1, -20, 0, 44), Position = UDim2.fromOffset(10, 12) }
	)
	local cardBody = Theme.label(card, "", 16, {
		Size = UDim2.new(1, -36, 1, -68),
		Position = UDim2.fromOffset(18, 58),
		TextYAlignment = Enum.TextYAlignment.Top,
	})

	-- Scale everything together on small screens.
	local scales: { UIScale } = {}
	for _, item in
		{ top, meters, lobby, settings, watch, card, fireButton, scanButton, sweepButton } :: { Instance }
	do
		table.insert(scales, Theme.make("UIScale", { Parent = item }) :: UIScale)
	end

	return {
		gui = gui,
		back = back,
		dangerStroke = dangerStroke,
		top = top,
		timer = timer,
		count = count,
		notice = notice,
		alert = alert,
		crosshair = crosshair,
		feedback = feedback,
		meters = meters,
		attack = attack,
		sweep = sweep,
		scan = scan,
		fireButton = fireButton,
		scanButton = scanButton,
		sweepButton = sweepButton,
		lobby = lobby,
		lobbyStatus = lobbyStatus,
		pips = pipList,
		wins = wins,
		gun = gun,
		scythe = scythe,
		spectate = spectate,
		options = options,
		settings = settings,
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
