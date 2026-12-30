--!strict
-- The one thing that stays in the lobby when everything else is hidden: a small eye, top right, in a screen
-- of its own. Drawn from frames. The plate is 30 points wide, the button around it 44.
local Theme = require(script.Parent.Theme)

return function(playerGui: Instance)
	local gui = Theme.make("ScreenGui", {
		Name = "LobbyEye",
		ResetOnSpawn = false,
		DisplayOrder = 13,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
		Parent = playerGui,
	}) :: ScreenGui
	local button = Theme.make("TextButton", {
		Name = "Hide interface",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 4), -- the plate inside is 12 from the edge
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		Parent = gui,
	}) :: TextButton
	local plate = Theme.make("Frame", {
		Name = "Plate",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Parent = button,
	}) :: Frame
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = plate })
	local rim = Theme.make("UIStroke", {
		Color = Theme.ivory,
		Transparency = 0.65,
		Thickness = 1,
		Parent = plate,
	}) :: UIStroke
	local lid = Theme.make("Frame", {
		Name = "Lid",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(18, 11),
		BackgroundTransparency = 1,
		Parent = plate,
	})
	Theme.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = lid })
	Theme.make("UIStroke", { Color = Theme.ivory, Thickness = 1.6, Parent = lid })
	local pupil = Theme.make("Frame", {
		Name = "Pupil",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.ivory,
		BorderSizePixel = 0,
		Parent = plate,
	})
	Theme.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = pupil })
	local slash = Theme.make("Frame", {
		Name = "Slash",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(24, 2),
		Rotation = -45,
		BackgroundColor3 = Theme.brass,
		BorderSizePixel = 0,
		Visible = false,
		Parent = plate,
	}) :: Frame
	local dot = Theme.make("Frame", {
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 2),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Color3.fromRGB(255, 120, 90),
		BorderSizePixel = 0,
		Visible = false,
		Parent = plate,
	}) :: Frame
	Theme.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })

	local function lit(on: boolean)
		rim.Transparency = if on then 0.1 else 0.65
	end
	button.MouseEnter:Connect(function()
		lit(true)
	end)
	button.MouseLeave:Connect(function()
		lit(false)
	end)
	button.SelectionGained:Connect(function()
		lit(true)
	end)
	button.SelectionLost:Connect(function()
		lit(false)
	end)
	return {
		gui = gui,
		button = button,
		dot = dot,
		-- hidden: what the button would bring back, or put away.
		show = function(hidden: boolean)
			button.Name = if hidden then "Show interface" else "Hide interface"
			slash.Visible = hidden
		end,
	}
end
