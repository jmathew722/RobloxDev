--!strict
-- One round button for one action: its name, its key, a ring that empties and fills with time, and small
-- dots for things that are counted. The only thing on screen during a round.
local Theme = require(script.Parent.Theme)

local ActionButton = {}

export type Look = {
	text: string,
	key: string, -- "" on touch
	ring: number, -- 0 to 1
	ringColor: Color3,
	inner: number?, -- a second ring inside the first
	pips: number?,
	pipsOf: number?,
	enabled: boolean,
}
export type Button = {
	button: TextButton,
	show: (Look?) -> (),
	place: (UDim2) -> (),
}

ActionButton.SIZE = 84
local MOST_PIPS = 3

-- A ring drawn from two halves, each cut by a gradient, so it can show any part of a circle.
local function ring(parent: Instance, inset: number, thickness: number): (number, Color3) -> ()
	local holder = Theme.make("Frame", {
		Name = "Ring",
		Position = UDim2.fromOffset(inset, inset),
		Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
		BackgroundTransparency = 1,
		Parent = parent,
	}) :: Frame
	local halves = {}
	for index = 0, 1 do
		local clip = Theme.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(if index == 0 then 0.75 else 0.25, if index == 0 then 4 else -4, 0.5, 0),
			Size = UDim2.new(0.5, 8, 1, 16),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = holder,
		}) :: Frame
		local circle = Theme.make("Frame", {
			AnchorPoint = Vector2.new(if index == 0 then 0 else 1, 0.5),
			-- The clip's inner edge is the middle of the circle.
			Position = UDim2.fromScale(if index == 0 then 0 else 1, 0.5),
			BackgroundTransparency = 1,
			Parent = clip,
		}) :: Frame
		Theme.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = circle })
		local stroke = Theme.make("UIStroke", { Thickness = thickness, Parent = circle }) :: UIStroke
		local gradient = Theme.make("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.499, 0),
				NumberSequenceKeypoint.new(0.5, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = stroke,
		}) :: UIGradient
		halves[index] = { circle = circle, stroke = stroke, gradient = gradient }
	end
	local size = ActionButton.SIZE - inset * 2
	for index = 0, 1 do
		local circle = halves[index].circle
		circle.Size = UDim2.fromOffset(size, size)
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
	end
	return function(full: number, color: Color3)
		holder.Visible = full > 0.001
		for index = 0, 1 do
			local part = math.clamp(full * 2 - index, 0, 1)
			local half = halves[index]
			half.circle.Visible = part > 0.001
			half.stroke.Color = color
			-- Turned by how much of this half shows; clockwise from the top.
			half.gradient.Rotation = index * 180 + part * 180
		end
	end
end

function ActionButton.new(parent: Instance, name: string): Button
	local button = Theme.button(parent, "", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(ActionButton.SIZE, ActionButton.SIZE),
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		BackgroundTransparency = 0.35,
		Visible = false,
	})
	local corner = button:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(1, 0)
	local edge = button:FindFirstChildOfClass("UIStroke") :: UIStroke
	edge.Transparency = 0.8
	local outer, inner = ring(button, 3, 4), ring(button, 11, 3)
	local key = Theme.label(button, "", 13, {
		Name = "Key",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 3),
		Size = UDim2.fromOffset(110, 16),
		TextStrokeTransparency = 0.4,
		Font = Enum.Font.GothamBold,
	})
	local dots: { Frame } = {}
	for index = 1, MOST_PIPS do
		dots[index] = Theme.make("Frame", {
			Name = `Pip{index}`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, (index - 2) * 12, 0.5, 17),
			Size = UDim2.fromOffset(8, 8),
			BorderSizePixel = 0,
			Visible = false,
			Parent = button,
		}) :: Frame
		Theme.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dots[index] })
	end
	return {
		button = button,
		place = function(at: UDim2)
			button.Position = at
		end,
		show = function(look: Look?)
			button.Visible = look ~= nil
			if not look then
				return
			end
			button.Text = look.text
			button.TextTransparency = if look.enabled then 0 else 0.45
			key.Text = look.key
			outer(look.ring, look.ringColor)
			inner(look.inner or 0, Color3.fromRGB(255, 120, 110))
			for index, dot in dots do
				dot.Visible = look.pipsOf ~= nil and index <= look.pipsOf
				dot.BackgroundColor3 = if index <= (look.pips or 0) then Theme.brass else Theme.empty
			end
		end,
	}
end

return ActionButton
