--!strict
-- The question at the Admin Room's barrier. It asks for the game code only, never an account password.
local Theme = require(script.Parent.Theme)

return function(gui: Instance, maxLength: number)
	local panel = Theme.frame(gui, {
		Name = "AdminDialog",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 60),
		Size = UDim2.fromOffset(340, 190),
		BackgroundTransparency = 0.04,
		Active = true,
		Visible = false,
		ZIndex = 8,
	})
	Theme.label(panel, "Admin Room", 22, {
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -24, 0, 28),
		Font = Theme.title,
	})
	local message = Theme.label(panel, "", 13, {
		Name = "Message",
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -24, 0, 32),
		TextColor3 = Theme.muted,
	})
	local box = Theme.make("TextBox", {
		Name = "Code",
		Position = UDim2.fromOffset(12, 74),
		Size = UDim2.new(1, -24, 0, 44),
		BackgroundColor3 = Theme.ink,
		BorderSizePixel = 0,
		Font = Theme.body,
		Text = "",
		TextSize = 17,
		TextColor3 = Theme.ivory,
		PlaceholderText = "Enter game code",
		PlaceholderColor3 = Theme.muted,
		ClearTextOnFocus = false,
		Parent = panel,
	}) :: TextBox
	Theme.make("UIStroke", {
		Color = Theme.ivory,
		Transparency = 0.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = box,
	})
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if #box.Text > maxLength then
			box.Text = string.sub(box.Text, 1, maxLength)
		end
	end)
	local submit = Theme.button(panel, "Submit", {
		Name = "Submit",
		Position = UDim2.fromOffset(12, 130),
		Size = UDim2.new(0.5, -16, 0, 48),
	})
	local cancel = Theme.button(panel, "Cancel", {
		Name = "Cancel",
		Position = UDim2.new(0.5, 4, 0, 130),
		Size = UDim2.new(0.5, -16, 0, 48),
	})
	return { panel = panel, message = message, box = box, submit = submit, cancel = cancel }
end
