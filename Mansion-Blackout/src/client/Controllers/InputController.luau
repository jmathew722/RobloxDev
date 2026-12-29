--!strict
-- Beast and spectator controls through the Input Action System.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ClientState = require(script.Parent.Parent.ClientState)

local InputController = {}

export type Handlers = {
	attack: () -> (), -- repeats while held
	release: () -> (),
	sweep: () -> (),
	scan: () -> (),
	ability: () -> (),
	toggleHud: () -> (),
	spectate: (step: number) -> (),
}

local function context(name: string): InputContext
	local item = Instance.new("InputContext")
	item.Name = name
	item.Priority = 2000
	item.Enabled = false
	item.Parent = ReplicatedStorage
	return item
end

local function action(
	parent: InputContext,
	name: string,
	keys: { Enum.KeyCode },
	button: GuiButton?
): InputAction
	local item = Instance.new("InputAction")
	item.Name = name
	item.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = item
	end
	if button then
		local touch = Instance.new("InputBinding")
		touch.Name = "Touch"
		touch.UIButton = button
		touch.Parent = item
	end
	item.Parent = parent
	return item
end

function InputController.init(
	buttons: { fire: GuiButton, scan: GuiButton, sweep: GuiButton, ability: GuiButton },
	handlers: Handlers
)
	local hunter = context("HunterContext")
	local attack =
		action(hunter, "Attack", { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 }, buttons.fire)
	local sweep = action(hunter, "Sweep", { Enum.KeyCode.E, Enum.KeyCode.ButtonR1 }, buttons.sweep)
	local scan = action(hunter, "Scan", { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }, buttons.scan)

	local ability = action(hunter, "Ability", { Enum.KeyCode.R, Enum.KeyCode.ButtonY }, buttons.ability)
	ability.Pressed:Connect(handlers.ability)

	local always = context("HudContext")
	always.Enabled = true
	action(always, "ToggleHud", { Enum.KeyCode.H, Enum.KeyCode.DPadUp }).Pressed:Connect(handlers.toggleHud)

	-- Holding the attack repeats it; it stops on release, lost focus, or the end of the hunt.
	local holding = false
	attack.Pressed:Connect(function()
		holding = true
		handlers.attack()
	end)
	local function letGo()
		if holding then
			holding = false
			handlers.release()
		end
	end
	attack.Released:Connect(letGo)
	sweep.Pressed:Connect(handlers.sweep)
	scan.Pressed:Connect(handlers.scan)
	UserInputService.WindowFocusReleased:Connect(letGo)
	RunService.Heartbeat:Connect(function()
		if holding then
			if ClientState.isHunting() then
				handlers.attack()
			else
				letGo()
			end
		end
	end)

	local watching = context("SpectatorContext")
	for _, spec in
		{
			{ "Previous", -1, { Enum.KeyCode.Left, Enum.KeyCode.DPadLeft } },
			{ "Next", 1, { Enum.KeyCode.Right, Enum.KeyCode.DPadRight } },
			{ "Leave", 2, { Enum.KeyCode.Backspace, Enum.KeyCode.ButtonB } },
		}
	do
		action(watching, spec[1] :: string, spec[3] :: { Enum.KeyCode }).Pressed:Connect(function()
			handlers.spectate(spec[2] :: number)
		end)
	end

	ClientState.onChange(function()
		hunter.Enabled = ClientState.isHunting()
		watching.Enabled = ClientState.spectating ~= nil
		if not hunter.Enabled then
			letGo()
		end
	end)
end

return InputController
