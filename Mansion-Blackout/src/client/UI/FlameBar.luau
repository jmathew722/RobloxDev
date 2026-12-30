--!strict
-- The Flamethrower's one bar, at the bottom in the middle. It only tells; it is never a trigger and lets every
-- touch through to the screen behind it.
local Theme = require(script.Parent.Theme)

local FlameBar = {}

FlameBar.HEIGHT = 30
local COLORS: { [string]: Color3 } = {
	Charging = Theme.brass,
	Firing = Color3.fromRGB(255, 120, 40),
}

function FlameBar.build(gui: Instance)
	local frame = Theme.make("Frame", {
		Name = "FlameBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(280, FlameBar.HEIGHT),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Active = false,
		Visible = false,
		Parent = gui,
	}) :: Frame
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = frame })
	local edge = Theme.make("UIStroke", {
		Color = Theme.ivory,
		Transparency = 0.45,
		Thickness = 1.5,
		Parent = frame,
	}) :: UIStroke
	local fill = Theme.make("Frame", {
		Name = "Fill",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(0, 0, 1, -6),
		BorderSizePixel = 0,
		Active = false,
		Parent = frame,
	}) :: Frame
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = fill })
	local label = Theme.label(frame, "", 15, {
		Name = "Status",
		Size = UDim2.fromScale(1, 1),
		TextWrapped = false,
		TextStrokeTransparency = 0.35,
		ZIndex = 2,
	})
	return {
		frame = frame,
		fill = fill,
		label = label,
		show = function(look: { state: string, text: string, fill: number }?)
			frame.Visible = look ~= nil
			if look then
				fill.Visible = look.fill > 0.02
				fill.Size = UDim2.new(look.fill, -6 * look.fill, 1, -6)
				fill.BackgroundColor3 = COLORS[look.state] or Theme.brass
				label.Text = look.text
				label.TextColor3 = if look.state == "Spent" then Theme.brass else Theme.ivory
				edge.Color = if look.state == "Firing" then COLORS.Firing else Theme.ivory
			end
		end,
	}
end

return FlameBar
