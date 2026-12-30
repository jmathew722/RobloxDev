--!strict
-- Shooting on a touch screen, without a button: hold the right half of the screen to fire and drag the same
-- thumb to aim. The touch is only watched, never taken, so Roblox's own camera keeps turning with it and the
-- thumbstick keeps walking. Touches that land on a button belong to the button.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ClientState = require(script.Parent.Parent.ClientState)

local HoldFireController = {}

local HOLD = 0.12 -- shorter than this is a tap, or a flick to look around
local STILL = 14 -- pixels a tap may wander

-- The Scythe keeps its button: a dash on every look around would throw the Beast about.
local WEAPONS: { [string]: boolean } = { Gun = true, Flamethrower = true }

local touch: InputObject? = nil
local start = Vector3.zero
local since = 0
local firing = false

function HoldFireController.uses(weapon: string): boolean
	return WEAPONS[weapon] == true
end

function HoldFireController.init(press: () -> (), release: () -> (), tap: () -> ())
	local function drop()
		touch = nil
		if firing then
			firing = false
			release()
		end
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, taken: boolean)
		local camera = workspace.CurrentCamera
		if
			taken
			or touch
			or not camera
			or input.UserInputType ~= Enum.UserInputType.Touch
			or input.Position.X < camera.ViewportSize.X / 2
			or not ClientState.isHunting()
			or not HoldFireController.uses(ClientState.snapshot.loadout.weapon)
		then
			return
		end
		touch, start, since = input, input.Position, os.clock()
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input ~= touch then
			return
		end
		local tapped = not firing and (input.Position - start).Magnitude <= STILL
		drop()
		-- A tap is one shot. The Flamethrower has to charge, so a tap would do nothing for it.
		if tapped and ClientState.isHunting() and ClientState.snapshot.loadout.weapon == "Gun" then
			tap()
		end
	end)
	UserInputService.WindowFocusReleased:Connect(drop)
	RunService.Heartbeat:Connect(function()
		if touch and not ClientState.isHunting() then
			drop()
		elseif touch and not firing and os.clock() - since >= HOLD then
			firing = true
			press()
		end
	end)
end

return HoldFireController
