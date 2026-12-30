--!strict
-- What drops down under Trade: who is here, or the table with both offers one under the other, or how it
-- ended. TradeController fills it in.
local Preview = require(script.Parent.Preview)
local Theme = require(script.Parent.Theme)

local TradePanel = {}

export type Tile = { frame: TextButton, name: TextLabel, mark: TextLabel, item: string, set: (string?) -> () }

local WIDTH, HEIGHT = 600, 276

-- One thing on the table: its picture, its whole name and what sort of thing it is.
local function tile(parent: Instance, name: string, at: UDim2, size: UDim2): Tile
	local frame = Theme.button(parent, "", {
		Name = name,
		Position = at,
		Size = size,
		BackgroundColor3 = Theme.ink,
		AutoButtonColor = false,
	})
	local picture = Theme.make("Frame", {
		Name = "Picture",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(0, 46, 1, -4),
		BackgroundTransparency = 1,
		Parent = frame,
	}) :: Frame
	local title = Theme.label(frame, "", 11, {
		Name = "Title",
		Position = UDim2.fromOffset(50, 3),
		Size = UDim2.new(1, -53, 0.62, -3),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
	})
	local mark = Theme.label(frame, "", 10, {
		Name = "Mark",
		Position = UDim2.new(0, 50, 0.62, 0),
		Size = UDim2.new(1, -53, 0.38, -3),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.muted,
	})
	local self: any = { frame = frame, name = title, mark = mark, item = "" }
	-- The picture is only drawn again when there is something else to show.
	function self.set(kind: string?, item: string?)
		if self.item == (item or "") then
			return
		end
		self.item = item or ""
		picture:ClearAllChildren()
		if kind and item then
			task.spawn(Preview, picture, kind, item, true)
		end
	end
	return self
end

function TradePanel.build(gui: Instance)
	local panel = Theme.frame(gui, {
		Name = "TradeMenu",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
		BackgroundTransparency = 0.04,
		Active = true,
		Visible = false,
		ZIndex = 4,
	})

	-- Who is here.
	local roster = Theme.make("Frame", {
		Name = "Roster",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = panel,
	}) :: Frame
	local info = Theme.label(roster, "", 13, {
		Name = "Info",
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.fromOffset(410, 44),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local open = Theme.button(roster, "", {
		Name = "Open",
		Position = UDim2.fromOffset(430, 6),
		Size = UDim2.fromOffset(162, 44),
		TextSize = 13,
	})
	local rows: { any } = {}
	for index = 1, 4 do -- a server holds five
		local row = Theme.frame(roster, {
			Name = `Person{index}`,
			Position = UDim2.fromOffset(8, 56 + (index - 1) * 54),
			Size = UDim2.fromOffset(584, 50),
			BackgroundColor3 = Theme.ink,
			Visible = false,
		})
		local face = Theme.make("ImageLabel", {
			Name = "Face",
			Position = UDim2.fromOffset(6, 4),
			Size = UDim2.fromOffset(42, 42),
			BackgroundColor3 = Theme.panel,
			BorderSizePixel = 0,
			Parent = row,
		}) :: ImageLabel
		local name = Theme.label(row, "", 15, {
			Name = "Who",
			Position = UDim2.fromOffset(58, 3),
			Size = UDim2.fromOffset(330, 44),
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		local ask = Theme.button(row, "Ask to trade", {
			Name = "Ask",
			Position = UDim2.fromOffset(420, 3),
			Size = UDim2.fromOffset(158, 44),
			TextSize = 14,
		})
		rows[index] = { frame = row, face = face, name = name, ask = ask, userId = 0 }
	end

	-- The table.
	local board = Theme.make("Frame", {
		Name = "Table",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = panel,
	}) :: Frame
	local title = Theme.label(board, "", 14, {
		Name = "Title",
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.fromOffset(440, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
	})
	local clock = Theme.label(board, "", 13, {
		Name = "Clock",
		Position = UDim2.fromOffset(456, 4),
		Size = UDim2.fromOffset(134, 22),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Theme.brass,
	})
	local offers: { [string]: { any } } = {}
	local labels: { [string]: TextLabel } = {}
	for index, spec: { string } in { { "give", "You give" }, { "get", "You receive" } } do
		local y = 28 + (index - 1) * 56
		labels[spec[1]] = Theme.label(board, spec[2], 13, {
			Name = `Label_{spec[1]}`,
			Position = UDim2.fromOffset(8, y),
			Size = UDim2.fromOffset(80, 52),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Theme.brass,
			Font = Enum.Font.GothamBold,
		})
		offers[spec[1]] = {}
		for place = 1, 4 do
			offers[spec[1]][place] = tile(
				board,
				`{spec[1]}{place}`,
				UDim2.fromOffset(92 + (place - 1) * 126, y),
				UDim2.fromOffset(122, 52)
			)
		end
	end
	local shelf = Theme.make("ScrollingFrame", {
		Name = "Mine",
		Position = UDim2.fromOffset(8, 142),
		Size = UDim2.fromOffset(584, 78),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Theme.brass,
		Parent = board,
	}) :: ScrollingFrame
	local review = Theme.label(board, "", 13, {
		Name = "Review",
		Position = UDim2.fromOffset(12, 142),
		Size = UDim2.fromOffset(576, 78),
		Visible = false,
	})
	local cancel = Theme.button(board, "Cancel trade", {
		Name = "Cancel",
		Position = UDim2.fromOffset(8, 226),
		Size = UDim2.fromOffset(140, 44),
		TextSize = 14,
	})
	local state = Theme.label(board, "", 12, {
		Name = "State",
		Position = UDim2.fromOffset(154, 226),
		Size = UDim2.fromOffset(146, 44),
		TextColor3 = Theme.muted,
	})
	local unlock = Theme.button(board, "Change offer", {
		Name = "Unlock",
		Position = UDim2.fromOffset(304, 226),
		Size = UDim2.fromOffset(130, 44),
		TextSize = 14,
	})
	local main = Theme.button(board, "", {
		Name = "Main",
		Position = UDim2.fromOffset(442, 226),
		Size = UDim2.fromOffset(150, 44),
		TextSize = 14,
	})

	-- How it ended.
	local receipt = Theme.make("Frame", {
		Name = "Receipt",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = panel,
	}) :: Frame
	local result = Theme.label(receipt, "", 22, {
		Name = "Result",
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -24, 0, 32),
		Font = Theme.title,
	})
	local lines = Theme.label(receipt, "", 14, {
		Name = "Lines",
		Position = UDim2.fromOffset(24, 48),
		Size = UDim2.new(1, -48, 0, 160),
	})
	local done = Theme.button(receipt, "OK", {
		Name = "Done",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 218),
		Size = UDim2.fromOffset(170, 48),
	})

	-- Somebody asks: small, and never in the way of anything already open.
	local invite = Theme.frame(gui, {
		Name = "TradeInvite",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(360, 106),
		BackgroundTransparency = 0.04,
		Active = true,
		Visible = false,
		ZIndex = 7,
	})
	local inviteText = Theme.label(invite, "", 14, {
		Name = "Text",
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.new(1, -20, 0, 48),
	})
	local accept = Theme.button(invite, "Open trade", {
		Name = "Accept",
		Position = UDim2.new(0.5, 4, 1, -52),
		Size = UDim2.new(0.5, -12, 0, 46),
	})
	local decline = Theme.button(invite, "No thanks", {
		Name = "Decline",
		Position = UDim2.new(0, 8, 1, -52),
		Size = UDim2.new(0.5, -12, 0, 46),
	})

	return {
		panel = panel,
		roster = roster,
		info = info,
		open = open,
		rows = rows,
		board = board,
		title = title,
		clock = clock,
		offers = offers,
		labels = labels,
		shelf = shelf,
		review = review,
		cancel = cancel,
		state = state,
		unlock = unlock,
		main = main,
		receipt = receipt,
		result = result,
		lines = lines,
		done = done,
		invite = invite,
		inviteText = inviteText,
		accept = accept,
		decline = decline,
		tile = tile,
	}
end

return TradePanel
