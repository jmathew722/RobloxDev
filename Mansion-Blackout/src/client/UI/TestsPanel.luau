--!strict
-- For the game's developers only: try a challenge from anywhere, without it counting. AdminRunController
-- fills it in; the server checks who is asking every time.
local Theme = require(script.Parent.Theme)

return function(gui: Instance)
	local panel = Theme.frame(gui, {
		Name = "TestsMenu",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(440, 262),
		BackgroundTransparency = 0.04,
		Active = true,
		Visible = false,
		ZIndex = 6,
	})
	local state = Theme.label(panel, "", 13, {
		Name = "State",
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -24, 0, 66),
	})
	local function row(y: number, names: { string }): { [string]: TextButton }
		local buttons = {}
		local each = 420 / #names
		for index, name in names do
			buttons[name] = Theme.button(panel, name, {
				Name = name,
				Position = UDim2.fromOffset(10 + (index - 1) * each, y),
				Size = UDim2.fromOffset(each - 4, 42),
				TextSize = 13,
			})
		end
		return buttons
	end
	return {
		panel = panel,
		state = state,
		challenges = row(76, { "King", "Wild" }),
		modes = row(122, { "Qualifying", "Practice" }),
		rounds = row(168, { "Win", "Loss", "Quit" }),
		commands = row(214, { "Start", "Restart", "End" }),
	}
end
