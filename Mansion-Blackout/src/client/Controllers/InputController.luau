--!strict
-- Every control in a round, through the Input Action System: the Beast's, a role's, an Angel's wings and
-- the spectator's. Keys, sticks and on-screen buttons all press the same action, so nothing fires twice.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ClientState = require(script.Parent.Parent.ClientState)
local AngelController = require(script.Parent.AngelController)
local HoldFireController = require(script.Parent.HoldFireController)
local RoleController = require(script.Parent.RoleController)

local InputController = {}

export type Handlers = {
	attack: (again: boolean?) -> (), -- repeats while held; true for every time after the first
	release: () -> (),
	sweep: () -> (),
	scan: () -> (),
	ability: () -> (),
	spectate: (step: number) -> (),
}

local FRESH = 0.2 -- a new set of controls ignores whatever was already held down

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

local function typing(): boolean
	return UserInputService:GetFocusedTextBox() ~= nil or GuiService.MenuIsOpen
end

-- The controls of a Taunt Role, the Mini Beast, the Angel and the duel. They are put away and taken out
-- again whenever the role changes.
local function roles(buttons: { [string]: GuiButton })
	local role, wings = context("RoleContext"), context("AngelContext")
	local since = 0
	local key = ""
	local function press(id: string?)
		if id and not typing() and os.clock() - since > FRESH then
			RoleController.press(id)
		end
	end
	-- "A" is the scream, the aim or the caltrops; "C" the Black Slash; "B" whatever else this role does.
	local function find(slot: string): string?
		for _, button in RoleController.buttons() do
			if RoleController.slotOf(button.id) == slot then
				return button.id
			end
		end
		return nil
	end
	action(role, "RoleA", { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }, buttons.RoleA).Pressed:Connect(function()
		press(find("RoleA"))
	end)
	action(role, "RoleB", { Enum.KeyCode.E, Enum.KeyCode.ButtonR1 }, buttons.RoleB).Pressed:Connect(function()
		press(find("RoleB"))
	end)
	action(role, "RoleC", { Enum.KeyCode.R, Enum.KeyCode.ButtonY }, buttons.RoleC).Pressed:Connect(function()
		press(find("RoleC"))
	end)
	-- The mouse does only what a mouse is for: hitting and throwing.
	local click = action(role, "RoleClick", { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 })
	click.Pressed:Connect(function()
		local id = find("RoleB")
		if id == "Punch" or id == "Throw" then
			press(id)
		end
	end)
	action(role, "Cancel", { Enum.KeyCode.X, Enum.KeyCode.ButtonB }).Pressed:Connect(function()
		if not typing() then
			RoleController.cancel()
		end
	end)

	for name, spec in
		{
			Rise = { "up", { Enum.KeyCode.Space, Enum.KeyCode.ButtonA } },
			Sink = { "down", { Enum.KeyCode.C, Enum.KeyCode.ButtonB } },
		} :: { [string]: { any } }
	do
		local held = action(wings, name, spec[2], buttons[name])
		held.Pressed:Connect(function()
			(AngelController :: any)[spec[1]] = not typing()
		end)
		held.Released:Connect(function()
			(AngelController :: any)[spec[1]] = false
		end)
	end

	-- A tap, not a hold: only the press counts, so letting go or keeping a finger on it changes nothing.
	action(wings, "Slow", { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2 }, buttons.Slow).Pressed:Connect(
		function()
			if not typing() then
				AngelController.toggleSlow()
			end
		end
	)

	local function drop()
		RoleController.cancel()
		AngelController.up, AngelController.down = false, false
	end
	UserInputService.WindowFocusReleased:Connect(drop)
	UserInputService.TextBoxFocused:Connect(drop)
	GuiService.MenuOpened:Connect(drop)
	RunService.Heartbeat:Connect(function()
		local now = RoleController.key()
		if now ~= key then
			key, since = now, os.clock()
			role.Enabled = false
			task.defer(function()
				role.Enabled = key ~= ""
			end)
		end
		wings.Enabled = AngelController.isFlying()
	end)
end

function InputController.init(buttons: { [string]: GuiButton }, handlers: Handlers)
	local hunter = context("HunterContext")
	local attack =
		action(hunter, "Attack", { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 }, buttons.Fire)
	local sweep = action(hunter, "Sweep", { Enum.KeyCode.E, Enum.KeyCode.ButtonR1 }, buttons.Sweep)
	local scan = action(hunter, "Scan", { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }, buttons.Scan)
	local ability = action(hunter, "Ability", { Enum.KeyCode.R, Enum.KeyCode.ButtonY }, buttons.Ability)
	local function unlessTyping(handler: () -> ()): () -> ()
		return function()
			if not typing() then
				handler()
			end
		end
	end
	ability.Pressed:Connect(unlessTyping(handlers.ability))
	roles(buttons)

	-- Holding the attack repeats it; it stops on release, lost focus, or the end of the hunt.
	-- A thumb on the screen and a button are two ways to hold the one trigger: letting go of either leaves
	-- the other, and both together still fire once.
	local held: { [string]: boolean } = {}
	local function hold(source: string)
		if not next(held) then
			handlers.attack()
		end
		held[source] = true
	end
	local function letGo(source: string?)
		if not next(held) then
			return
		elseif source then
			held[source] = nil
		else
			held = {}
		end
		if not next(held) then
			handlers.release()
		end
	end
	attack.Pressed:Connect(function()
		if not typing() then
			hold("Button")
		end
	end)
	attack.Released:Connect(function()
		letGo("Button")
	end)
	HoldFireController.init(function()
		hold("Screen")
	end, function()
		letGo("Screen")
	end)
	sweep.Pressed:Connect(unlessTyping(handlers.sweep))
	scan.Pressed:Connect(unlessTyping(handlers.scan))
	local function drop()
		letGo()
	end
	UserInputService.WindowFocusReleased:Connect(drop)
	UserInputService.TextBoxFocused:Connect(drop)
	GuiService.MenuOpened:Connect(drop)
	RunService.Heartbeat:Connect(function()
		if next(held) then
			if ClientState.isHunting() then
				handlers.attack(true)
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
