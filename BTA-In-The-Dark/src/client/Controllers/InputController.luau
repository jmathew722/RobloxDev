--!strict
-- Seeker actions through the Input Action System. Enabled only while hunting.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ClientState = require(script.Parent.Parent.ClientState)

local InputController = {}

local context: InputContext
InputController.fire = nil :: InputAction?
InputController.scan = nil :: InputAction?

local function action(name: string, label: string, keys: { Enum.KeyCode }, button: GuiButton): InputAction
	local item = Instance.new("InputAction")
	item.Name = name
	item.DisplayName = label
	item.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = item
	end
	local touch = Instance.new("InputBinding")
	touch.Name = "Touch"
	touch.UIButton = button
	touch.Parent = item
	item.Parent = context
	return item
end

function InputController.init(
	fireButton: GuiButton,
	scanButton: GuiButton,
	onFire: () -> (),
	onScan: () -> ()
)
	context = Instance.new("InputContext")
	context.Name = "SeekerContext"
	context.Priority = 2000
	context.Enabled = false
	local fire = action("Fire", "Fire", { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 }, fireButton)
	local scan = action("Scan", "Scan", { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }, scanButton)
	context.Parent = ReplicatedStorage
	fire.Pressed:Connect(onFire)
	scan.Pressed:Connect(onScan)
	ClientState.onChange(function()
		context.Enabled = ClientState.isHunting()
	end)
end

return InputController
