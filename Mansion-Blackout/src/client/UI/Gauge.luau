--!strict
-- How many seconds in the Dead Zone a Hider has left: one mark each, and a bar for the second now running.
-- It hangs in the middle near the top, away from both thumbs.
local Theme = require(script.Parent.Theme)

local Gauge = {}

local MOST = 7
local RED, SAFE = Color3.fromRGB(214, 78, 88), Color3.fromRGB(255, 226, 150)

function Gauge.build(gui: Instance)
	local frame = Theme.make("Frame", {
		Name = "Gauge",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 104),
		Size = UDim2.fromOffset(MOST * 24 + 12, 40),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Visible = false,
		Parent = gui,
	}) :: Frame
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = frame })
	local pips: { Frame } = {}
	for index = 1, MOST do
		pips[index] = Theme.make("Frame", {
			Name = `Hit{index}`,
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(18, 14),
			BorderSizePixel = 0,
			Parent = frame,
		}) :: Frame
		Theme.make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = pips[index] })
	end
	local track = Theme.make("Frame", {
		Name = "Second",
		Position = UDim2.fromOffset(10, 27),
		Size = UDim2.new(1, -20, 0, 6),
		BackgroundColor3 = Theme.empty,
		BorderSizePixel = 0,
		Parent = frame,
	}) :: Frame
	local fill = Theme.make("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = RED,
		BorderSizePixel = 0,
		Parent = track,
	}) :: Frame
	return {
		frame = frame,
		show = function(look: { left: number, of: number, share: number, safe: boolean }?)
			frame.Visible = look ~= nil
			if not look then
				return
			end
			for index, pip in pips do
				pip.Visible = index <= look.of
				pip.Position = UDim2.new(0.5, (index - (look.of + 1) / 2) * 24, 0, 7)
				pip.BackgroundColor3 = if look.safe
					then SAFE
					elseif index <= look.left then RED
					else Theme.empty
			end
			fill.Size = UDim2.fromScale(if look.safe then 1 else look.share, 1)
			fill.BackgroundColor3 = if look.safe then SAFE else RED
		end,
	}
end

return Gauge
