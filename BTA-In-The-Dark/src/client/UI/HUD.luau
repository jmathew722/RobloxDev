--!strict
-- Builds the screen elements. HUDController decides what they say.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(script.Parent.Theme)

local HUD = {}

function HUD.build(playerGui: Instance)
	local gui = Theme.make("ScreenGui", {
		Name = "HUD",
		ResetOnSpawn = false,
		DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	}) :: ScreenGui

	-- Top centre: timer and Hiders left.
	local top = Theme.frame(gui, {
		Name = "Top",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(200, 66),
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

	-- Seeker: crosshair and feedback.
	local crosshair = Theme.make("Frame", {
		Name = "Crosshair",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		Parent = gui,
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
	local feedback = Theme.label(gui, "", 20, {
		Name = "Feedback",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, 30),
		Size = UDim2.fromOffset(260, 26),
		TextStrokeTransparency = 0.4,
	})

	local function meter(parent: Instance, name: string, x: number)
		local box = Theme.frame(
			parent,
			{ Name = name, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(150, 50) }
		)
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
		return { label = label, fill = fill }
	end
	local meters = Theme.make("Frame", {
		Name = "Meters",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(310, 50),
		BackgroundTransparency = 1,
		Parent = gui,
	}) :: Frame
	local shot = meter(meters, "Shot", 0)
	local scan = meter(meters, "Scan", 160)

	-- Touch: placed clear of the thumbstick (left) and jump button (bottom right).
	local function round(name: string, text: string, x: number, y: number): TextButton
		local item = Theme.button(gui, text, {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, x, 1, y),
			Size = UDim2.fromOffset(84, 84),
			TextSize = 17,
		})
		local corner = item:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(1, 0)
		end
		return item
	end
	local fireButton = round("FireButton", "FIRE", -210, -62)
	local scanButton = round("ScanButton", "SCAN", -64, -200)

	-- Lobby.
	local lobby = Theme.frame(gui, {
		Name = "Lobby",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(330, 148),
	})
	Theme.label(
		lobby,
		Config.GameName,
		32,
		{ Font = Theme.title, Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 8) }
	)
	local lobbyStatus = Theme.label(
		lobby,
		"",
		17,
		{ Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 50), TextColor3 = Theme.brass }
	)
	local pips = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 82),
		Size = UDim2.fromOffset(130, 10),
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
	local options = Theme.button(lobby, "Options", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.fromOffset(170, 32),
		TextSize = 14,
	})

	local settings = Theme.frame(gui, {
		Name = "Options",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 164),
		Size = UDim2.fromOffset(330, 202),
		Visible = false,
	})
	local settingButtons: { [string]: TextButton } = {}
	for index, name in { "Sound", "Lines", "Flashes", "Size" } do
		settingButtons[name] = Theme.button(settings, name, {
			Position = UDim2.fromOffset(10, 10 + (index - 1) * 46),
			Size = UDim2.new(1, -20, 0, 40),
			TextSize = 15,
		})
	end

	-- Role reveal, eliminated and results share one centred card.
	local card = Theme.frame(gui, {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.new(0.9, 0, 0, 170),
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 5,
	})
	Theme.make("UISizeConstraint", { MaxSize = Vector2.new(480, 170), Parent = card })
	local cardTitle = Theme.label(
		card,
		"",
		34,
		{ Font = Theme.title, Size = UDim2.new(1, -20, 0, 44), Position = UDim2.fromOffset(10, 14) }
	)
	local cardBody = Theme.label(card, "", 16, {
		Size = UDim2.new(1, -36, 1, -72),
		Position = UDim2.fromOffset(18, 60),
		TextColor3 = Theme.ivory,
		TextYAlignment = Enum.TextYAlignment.Top,
	})

	-- Scale everything together on small screens.
	local scales: { UIScale } = {}
	for _, item in { top, meters, lobby, settings, card, fireButton, scanButton } :: { Instance } do
		table.insert(scales, Theme.make("UIScale", { Parent = item }) :: UIScale)
	end

	return {
		gui = gui,
		top = top,
		timer = timer,
		count = count,
		notice = notice,
		crosshair = crosshair,
		feedback = feedback,
		meters = meters,
		shot = shot,
		scan = scan,
		fireButton = fireButton,
		scanButton = scanButton,
		lobby = lobby,
		lobbyStatus = lobbyStatus,
		pips = pipList,
		options = options,
		settings = settings,
		settingButtons = settingButtons,
		card = card,
		cardTitle = cardTitle,
		cardBody = cardBody,
		scales = scales,
	}
end

return HUD
