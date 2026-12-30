--!strict
local Theme = {
	ink = Color3.fromRGB(16, 17, 22),
	panel = Color3.fromRGB(26, 28, 35),
	empty = Color3.fromRGB(66, 69, 80), -- an unfilled step
	ivory = Color3.fromRGB(240, 234, 220),
	muted = Color3.fromRGB(178, 174, 166),
	brass = Color3.fromRGB(202, 164, 96),
	ice = Color3.fromRGB(150, 220, 240),
	electric = Color3.fromRGB(150, 160, 255),
	blue = Color3.fromRGB(132, 158, 204),
	title = Enum.Font.Bodoni,
	body = Enum.Font.GothamMedium,
	reducedFlashes = false,
	softFlash = false, -- a Flashbang whites out in grey instead
}

function Theme.make(class: string, properties: { [string]: any }): Instance
	local item = Instance.new(class :: any) :: any
	local parent = properties.Parent
	for key, value in properties do
		if key ~= "Parent" then
			item[key] = value
		end
	end
	item.Parent = parent
	return item
end

function Theme.label(parent: Instance, text: string, size: number, extra: { [string]: any }?): TextLabel
	local item = Theme.make("TextLabel", {
		BackgroundTransparency = 1,
		Font = Theme.body,
		Text = text,
		TextSize = size,
		TextColor3 = Theme.ivory,
		TextWrapped = true,
		Parent = parent,
	}) :: any
	for key, value in extra or {} do
		item[key] = value
	end
	return item
end

function Theme.frame(parent: Instance, extra: { [string]: any }): Frame
	local item = Theme.make("Frame", {
		BackgroundColor3 = Theme.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Parent = parent,
	}) :: any
	for key, value in extra do
		item[key] = value
	end
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = item })
	Theme.make("UIStroke", { Color = Theme.ivory, Transparency = 0.72, Thickness = 1, Parent = item })
	return item
end

function Theme.button(parent: Instance, text: string, extra: { [string]: any }): TextButton
	local item = Theme.make("TextButton", {
		BackgroundColor3 = Theme.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Font = Theme.body,
		Text = text,
		TextSize = 16,
		TextColor3 = Theme.ivory,
		Parent = parent,
	}) :: any
	for key, value in extra do
		item[key] = value
	end
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = item })
	Theme.make("UIStroke", {
		Color = Theme.ivory,
		Transparency = 0.5,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = item,
	})
	return item
end

return Theme
