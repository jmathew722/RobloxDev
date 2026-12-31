--!strict
-- What drops down under Challenges: two cards, and a third for whoever has had the Great Samurai. HUDController fills them in.
local Theme = require(script.Parent.Theme)

local Challenges = {}

export type Card = { frame: Frame, state: TextLabel, button: TextButton, checks: { TextLabel } }

function Challenges.build(gui: Instance)
	local panel = Theme.frame(gui, {
		Name = "ChallengesMenu",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(600, 276),
		BackgroundTransparency = 0.04,
		Active = true,
		Visible = false,
		ZIndex = 4,
	})
	local slide = Theme.make("ScrollingFrame", {
		Name = "Cards",
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.fromOffset(600, 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ScrollBarImageColor3 = Theme.brass,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = panel,
	}) :: ScrollingFrame
	local function card(
		name: string,
		x: number,
		title: string,
		body: string,
		reward: string,
		boxes: number
	): Card
		local frame = Theme.frame(slide, {
			Name = name,
			Position = UDim2.fromOffset(x, 8),
			Size = UDim2.fromOffset(288, 260),
			BackgroundColor3 = Theme.ink,
		})
		Theme.label(frame, title, 22, {
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.new(1, -24, 0, 28),
			Font = Theme.title,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		Theme.label(frame, body, 13, {
			Position = UDim2.fromOffset(12, 36),
			Size = UDim2.new(1, -24, 0, 66),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
		Theme.label(frame, reward, 13, {
			Position = UDim2.fromOffset(12, 102),
			Size = UDim2.new(1, -24, 0, 36),
			TextColor3 = Theme.brass,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Font = Enum.Font.GothamBold,
		})
		local checks: { TextLabel } = {}
		for index = 1, boxes do
			local box = Theme.frame(frame, {
				Name = `Check{index}`,
				Position = UDim2.fromOffset(12 + (index - 1) * 42, 142),
				Size = UDim2.fromOffset(34, 34),
			})
			checks[index] = Theme.label(box, "", 22, {
				Size = UDim2.fromScale(1, 1),
				TextColor3 = Theme.brass,
				Font = Enum.Font.GothamBold,
			})
		end
		local state = Theme.label(frame, "", 13, {
			Name = "State",
			Position = UDim2.fromOffset(12 + boxes * 42 + 6, 140),
			Size = UDim2.new(1, -(30 + boxes * 42), 0, 40),
			TextColor3 = Theme.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		local button = Theme.button(frame, "", {
			Name = "Action",
			Position = UDim2.new(0, 10, 1, -58),
			Size = UDim2.new(1, -20, 0, 48),
			TextSize = 15,
		})
		return { frame = frame, state = state, button = button, checks = checks }
	end
	return {
		panel = panel,
		slide = slide,
		sword = card(
			"Sword",
			600,
			"Black Sword Quest",
			"As the Great Samurai, hit the Beast with your Charging Slash while you and another living player are both inside its circle. One a round. Rounds with bots don't count.",
			"The black katana, yours for good: BLACK SLASH slows the Beast by half for 10 seconds.",
			5
		),
		king = card(
			"King",
			8,
			"King's Challenge",
			"Solo duel. Punches only. Land ten on the robot Beast before it tags you or 3 minutes run out. Hide from its shots, then strike while it recovers.",
			"King's Foot: +1 trophy for every finished round you start as a Hider and stay in, win or lose.",
			1
		),
		wild = card(
			"Wild",
			304,
			"Call of the Wild",
			"Activate it, then win your next three rounds in a row, on either side. One loss or leaving a round fails it. Rounds with bots don't count.",
			"Skull: the hit area of every weapon is 10% wider.",
			3
		),
	}
end

return Challenges
