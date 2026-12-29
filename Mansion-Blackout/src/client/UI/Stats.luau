--!strict
-- What drops down under Stats: three upgrades, five steps each. HUDController fills it in.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local Theme = require(script.Parent.Theme)

local Stats = {}

export type Row = { segments: { Frame }, level: TextLabel, button: TextButton }

local HELP: { [string]: string } = {
	speed = `Walk {Config.SpeedPerLevel * 100}% faster per point.`,
	visibility = `See the mansion {Config.VisionPerLevel} studs farther per point. Hiders stay hidden.`,
	hitbox = "Slightly more forgiving hits with every weapon.",
}

function Stats.build(gui: Instance)
	local panel = Theme.frame(gui, {
		Name = "StatsMenu",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(520, 270),
		BackgroundTransparency = 0.04,
		Active = true,
		Visible = false,
		ZIndex = 4,
	})
	local balance = Theme.label(panel, "", 15, {
		Name = "Balance",
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -24, 0, 40),
		TextColor3 = Theme.brass,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
	})
	local rows: { [string]: Row } = {}
	for index, kind in StatsRules.kinds do
		local y = 52 + (index - 1) * 58
		Theme.label(panel, StatsRules.titles[kind], 15, {
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.fromOffset(90, 22),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.GothamBold,
		})
		Theme.label(panel, HELP[kind], 12, {
			Position = UDim2.fromOffset(12, y + 22),
			Size = UDim2.fromOffset(370, 28),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = Theme.muted,
		})
		local segments: { Frame } = {}
		for step = 1, StatsRules.MAX do
			segments[step] = Theme.make("Frame", {
				Name = `Step{step}`,
				Position = UDim2.fromOffset(106 + (step - 1) * 42, y + 6),
				Size = UDim2.fromOffset(38, 10),
				BorderSizePixel = 0,
				BackgroundColor3 = Theme.empty,
				Parent = panel,
			}) :: Frame
		end
		local level = Theme.label(panel, "", 14, {
			Name = `{kind}Level`,
			Position = UDim2.fromOffset(320, y),
			Size = UDim2.fromOffset(62, 22),
			Font = Enum.Font.GothamBold,
		})
		local button = Theme.button(panel, "", {
			Name = `Upgrade_{kind}`,
			Position = UDim2.new(1, -128, 0, y + 1),
			Size = UDim2.fromOffset(118, 48),
			TextSize = 14,
		})
		rows[kind] = { segments = segments, level = level, button = button }
	end
	Theme.label(panel, "For the Beast only. Upgrades lock in when a round starts.", 12, {
		Position = UDim2.fromOffset(12, 232),
		Size = UDim2.new(1, -24, 0, 30),
		TextColor3 = Theme.muted,
	})
	return { panel = panel, balance = balance, rows = rows }
end

return Stats
