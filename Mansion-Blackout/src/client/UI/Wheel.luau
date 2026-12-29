--!strict
-- The free wheel after every third round. The server has already drawn; this only turns the picture to
-- that answer. The real odds are always written beside it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local WheelRules = require(ReplicatedStorage.Shared.WheelRules)
local Theme = require(script.Parent.Theme)

local Wheel = {}

-- What is painted round the rim. The picture is not to scale; the odds are the printed ones.
local RIM = { 1, 2, 1, 3, 1, 2, 1, 1, 4, 1, 2, 1, 3, 1, 1, 2, 1, 5, 1, 2 }
local COLORS = {
	Color3.fromRGB(178, 174, 166),
	Color3.fromRGB(132, 158, 204),
	Color3.fromRGB(120, 190, 140),
	Color3.fromRGB(202, 164, 96),
	Color3.fromRGB(225, 110, 90),
}

function Wheel.build(gui: Instance)
	local panel = Theme.make("TextButton", {
		Name = "Wheel",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(480, 250),
		BackgroundColor3 = Theme.panel,
		BackgroundTransparency = 0.03,
		Visible = false,
		ZIndex = 6,
		Parent = gui,
	}) :: TextButton
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = panel })
	local dial = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(125, 128),
		Size = UDim2.fromOffset(210, 210),
		BackgroundColor3 = Theme.ink,
		Parent = panel,
	}) :: Frame
	Theme.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dial })
	Theme.make("UIStroke", { Color = Theme.brass, Thickness = 3, Parent = dial })
	for index, multiplier in RIM do
		local angle = (index - 1) / #RIM * 2 * math.pi
		Theme.label(dial, tostring(multiplier), 18, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + math.sin(angle) * 0.41, 0.5 - math.cos(angle) * 0.41),
			Size = UDim2.fromOffset(26, 26),
			Rotation = math.deg(angle),
			TextColor3 = COLORS[multiplier],
			Font = Enum.Font.GothamBold,
		})
	end
	Theme.label(panel, "v", 24, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(125, 2),
		Size = UDim2.fromOffset(30, 24),
		TextColor3 = Theme.brass,
		Font = Enum.Font.GothamBold,
	})
	local title = Theme.label(panel, "", 22, {
		Name = "Title",
		Position = UDim2.fromOffset(245, 14),
		Size = UDim2.fromOffset(225, 54),
		Font = Theme.title,
	})
	local odds = {}
	for multiplier, weight in WheelRules.weights do
		table.insert(odds, `{multiplier}× {weight}%`)
	end
	Theme.label(panel, `Odds: {table.concat(odds, ", ")}`, 13, {
		Name = "Odds",
		Position = UDim2.fromOffset(245, 72),
		Size = UDim2.fromOffset(225, 40),
		TextColor3 = Theme.muted,
	})
	local result = Theme.label(panel, "", 17, {
		Name = "Result",
		Position = UDim2.fromOffset(245, 118),
		Size = UDim2.fromOffset(225, 84),
	})
	Theme.label(panel, "Tap to skip", 12, {
		Position = UDim2.fromOffset(245, 218),
		Size = UDim2.fromOffset(225, 20),
		TextColor3 = Theme.muted,
	})

	local spinning: RBXScriptConnection? = nil
	local self = { panel = panel, dial = dial, title = title, result = result }

	function self.hide()
		if spinning then
			spinning:Disconnect()
			spinning = nil
		end
		panel.Visible = false
	end

	-- Turns to `multiplier`, then shows the text and calls `done`.
	function self.spin(multiplier: number, text: string, instant: boolean, done: () -> ())
		self.hide()
		local places = {}
		for index, value in RIM do
			if value == multiplier then
				table.insert(places, index)
			end
		end
		local index = places[math.random(#places)]
		local final = -(index - 1) / #RIM * 360 - 360 * 4
		title.Text, result.Text = "BONUS WHEEL", ""
		panel.Visible = true
		local began = os.clock()
		local finished = false
		local skip: RBXScriptConnection
		local function finish()
			if finished then
				return
			end
			finished = true
			skip:Disconnect()
			if spinning then
				spinning:Disconnect()
				spinning = nil
			end
			dial.Rotation = final
			title.Text = `ROUND MULTIPLIER: {multiplier}×`
			title.TextColor3 = COLORS[multiplier]
			result.Text = text
			done()
		end
		title.TextColor3 = Theme.ivory
		skip = panel.Activated:Connect(finish)
		if instant then
			finish()
			return
		end
		spinning = RunService.RenderStepped:Connect(function()
			local t = (os.clock() - began) / Config.WheelSpinSeconds
			if t >= 1 then
				finish()
			else
				dial.Rotation = final * (1 - (1 - t) ^ 3)
			end
		end)
	end

	return self
end

return Wheel
