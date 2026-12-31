--!strict
-- Shooting on a touch screen, without a button: hold the right half of the screen to attack and drag the
-- same thumb to aim. The touch is only watched, never taken, so Roblox's own camera keeps turning with it and the
-- thumbstick keeps walking. Touches that land on a button belong to the button. HoldRules has the rules.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Shared.Config)
local HoldRules = require(ReplicatedStorage.Shared.HoldRules)
local ClientState = require(script.Parent.Parent.ClientState)

local HoldFireController = {}

-- The Fist and Flash Step have nothing to hold, and the Scythe's dash has a button of its own.
local WEAPONS: { [string]: boolean } = { Gun = true, Flamethrower = true }

local hold = HoldRules.new()
local weapon = ""

function HoldFireController.uses(name: string): boolean
	return WEAPONS[name] == true
end

-- For the Studio tests.
function HoldFireController.state(): HoldRules.Hold
	return hold
end

local function allowed(): boolean
	return ClientState.isHunting()
		and not ClientState.duel
		and WEAPONS[ClientState.snapshot.loadout.weapon] == true
		and UserInputService:GetFocusedTextBox() == nil
		and not GuiService.MenuIsOpen
end

function HoldFireController.init(press: () -> (), release: () -> ())
	local function finish(finger: InputObject?)
		if HoldRules.finish(hold, finger) then
			release()
		end
	end
	local function stop()
		finish(nil)
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, taken: boolean)
		local camera = workspace.CurrentCamera
		if input.UserInputType == Enum.UserInputType.Touch and camera then
			weapon = ClientState.snapshot.loadout.weapon
			HoldRules.begin(
				hold,
				input,
				input.Position.X,
				camera.ViewportSize.X,
				taken,
				allowed(),
				os.clock()
			)
		end
	end)
	-- Whatever it was lifted over, and also when the system took the touch away.
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch then
			finish(input)
		end
	end)
	UserInputService.WindowFocusReleased:Connect(stop)
	UserInputService.TextBoxFocused:Connect(stop)
	GuiService.MenuOpened:Connect(stop)
	-- Turning the device, or a new camera, moves the line between the halves.
	local sized: RBXScriptConnection? = nil
	local function watch()
		stop()
		if sized then
			sized:Disconnect()
		end
		local camera = workspace.CurrentCamera
		sized = if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(stop) else nil
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watch)
	watch()
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			stop()
		end
	end)
	RunService.Heartbeat:Connect(function()
		local finger = hold.owner
		if finger == nil then
			return
		end
		local ended = finger.UserInputState == Enum.UserInputState.End
			or finger.UserInputState == Enum.UserInputState.Cancel
		if ended or not allowed() or weapon ~= ClientState.snapshot.loadout.weapon then
			stop()
		elseif HoldRules.step(hold, os.clock(), Config.HoldFireSeconds) then
			press()
		end
	end)
end

return HoldFireController
