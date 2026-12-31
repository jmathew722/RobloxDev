--!strict
-- What each action button shows, and which of them are up: the Beast's, a role's, or an Angel's.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ChargeRules = require(ReplicatedStorage.Shared.ChargeRules)
local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.Parent.ClientState)
local ActionButton = require(script.Parent.Parent.UI.ActionButton)
local HUD = require(script.Parent.Parent.UI.HUD)
local Theme = require(script.Parent.Parent.UI.Theme)
local AbilityController = require(script.Parent.AbilityController)
local AngelController = require(script.Parent.AngelController)
local HoldFireController = require(script.Parent.HoldFireController)
local RoleController = require(script.Parent.RoleController)
local ScanController = require(script.Parent.ScanController)
local WeaponController = require(script.Parent.WeaponController)

local ActionsController = {}

-- keyboard, gamepad
local KEYS: { [string]: { string } } = {
	Fire = { "Click", "RT" },
	Sweep = { "E", "RB" },
	Scan = { "Q", "LB" },
	Ability = { "R", "Y" },
	RoleA = { "Q", "LB" },
	RoleB = { "E", "RB" },
	RoleC = { "R", "Y" },
	Guard = { "", "" }, -- a sign, never pressed
	Rise = { "Space", "A" },
	Sink = { "C", "B" },
	Slow = { "Shift", "LT" },
}
-- Touch: clear of the thumbstick (left) and the jump button (bottom right), which is bigger on tablets.
local PHONE: { [string]: { number } } = {
	Fire = { -210, -62 },
	Sweep = { -176, -164 },
	Scan = { -64, -200 },
	Ability = { -306, -62 }, -- beside Fire, clear of the crosshair
	RoleB = { -210, -62 },
	RoleA = { -176, -164 },
	RoleC = { -306, -62 },
	Guard = { -272, -164 },
	Rise = { -64, -200 },
	Sink = { -176, -164 },
	Slow = { -306, -62 },
}
local TABLET: { [string]: { number } } = {
	Fire = { -250, -90 },
	Sweep = { -240, -210 },
	Scan = { -110, -300 },
	Ability = { -360, -150 },
	RoleB = { -250, -90 },
	RoleA = { -240, -210 },
	RoleC = { -360, -90 },
	Guard = { -350, -210 },
	Rise = { -110, -300 },
	Sink = { -240, -210 },
	Slow = { -360, -90 },
}

-- Ready: a full pale ring. Waiting: the seconds left, and a grey ring filling up.
local function timed(text: string, readyAt: number, length: number): ActionButton.Look
	local left = readyAt - ClientState.now()
	if left <= 0 then
		return { text = text, key = "", ring = 1, ringColor = Theme.ivory, enabled = true }
	end
	return {
		text = if length < 1 then text else string.format(if left < 1 then "%.1f" else "%.0f", left),
		key = "",
		ring = math.clamp(1 - left / length, 0, 1),
		ringColor = Theme.muted,
		enabled = false,
	}
end

-- The Flamethrower has no button of its own: the bar at the bottom is its only gauge.
function ActionsController.flameLook(): ChargeRules.Look?
	local s, flame = ClientState.snapshot, WeaponController.flame
	if s.loadout.weapon ~= "Flamethrower" or not ClientState.isHunting() or ClientState.duel then
		return nil
	elseif not flame or flame.roundId ~= s.roundId then
		return ChargeRules.look(Config, nil, 0, 0, 0)
	end
	-- Ended by something else with the trigger still down: that pull is used up too.
	local state = if flame.state == "Ready" and WeaponController.holding then "Spent" else flame.state
	return ChargeRules.look(Config, state, flame.chargeEndsAt, flame.fireEndsAt, ClientState.now())
end

local function beastLooks(): { [string]: ActionButton.Look }
	local loadout = ClientState.snapshot.loadout
	local looks: { [string]: ActionButton.Look } = {}
	if loadout.weapon == "Gun" then
		looks.Fire = timed("FIRE", WeaponController.nextShotAt, Config.GunCooldownSeconds)
		looks.Fire.enabled = true
	elseif loadout.weapon == "Scythe" then
		looks.Fire = timed("DASH\nATTACK", WeaponController.nextDashAt, Config.DashCooldownSeconds)
		looks.Sweep = timed("SWEEP", WeaponController.nextSweepAt, Config.SweepCooldownSeconds)
	end
	if loadout.ability == "Scan" then
		looks.Scan = timed("SCAN", ScanController.nextScanAt, Config.ScanCooldownSeconds)
	elseif loadout.ability == "DownwardSmash" then
		looks.Ability = timed("SMASH", AbilityController.nextAt, Config.SmashCooldownSeconds)
	elseif loadout.ability == "Wallbreaker" then
		local left = AbilityController.activeUntil - ClientState.now()
		if left > 0 then
			looks.Ability = {
				text = if AbilityController.broken >= AbilityController.limit
					then "LIMIT"
					else string.format("%.1f", left),
				key = "",
				ring = math.clamp(left / Config.WallbreakerSeconds, 0, 1),
				ringColor = Theme.brass,
				enabled = true,
			}
		else
			looks.Ability = timed("BREAK", AbilityController.nextAt, Config.WallbreakerCooldownSeconds)
		end
	end
	return looks
end

local function roleLooks(): { [string]: ActionButton.Look }
	local looks: { [string]: ActionButton.Look } = {}
	local now = ClientState.now()
	for _, item in RoleController.buttons() do
		local look = timed(item.text, item.readyAt, item.length)
		local active = item.activeUntil - now
		if active > 0 then
			look.text = if item.id == "Arm" or item.id == "Plant"
				then string.format("%.0f", math.ceil(active))
				else item.text
			look.ring, look.ringColor = math.clamp(active / item.activeLength, 0, 1), Theme.brass
			local inner = (item.innerUntil or 0) - now
			look.inner = if inner > 0 then inner / (item.innerLength or 1) else nil
		end
		look.enabled = look.enabled and item.enabled
		look.pips, look.pipsOf = item.pips, item.pipsOf
		looks[RoleController.slotOf(item.id)] = look
	end
	local armor = RoleController.armor()
	if armor ~= nil then
		looks.Guard = {
			text = if armor then "ARMOR" else "CRACKED",
			key = "",
			ring = if armor then 1 else 0,
			ringColor = Theme.brass,
			enabled = armor,
		}
	end
	local function plain(text: string, lit: boolean): ActionButton.Look
		return {
			text = text,
			key = "",
			ring = if lit then 1 else 0,
			ringColor = Theme.brass,
			enabled = true,
		}
	end
	if AngelController.isFlying() then
		looks.Rise = plain("UP", AngelController.up)
		looks.Sink = plain("DOWN", AngelController.down)
		local slow = AngelController.isSlow()
		looks.Slow = plain(if slow then "SLOW ON" else "SLOW", slow)
	end
	return looks
end

function ActionsController.draw(ui: any)
	local input = UserInputService.PreferredInput
	local touch, pad = input == Enum.PreferredInput.Touch, input == Enum.PreferredInput.Gamepad
	local hunting = ClientState.isHunting() and not ClientState.duel
	local looks = if hunting then beastLooks() else roleLooks()
	local holdFire = touch and hunting and HoldFireController.uses(ClientState.snapshot.loadout.weapon)
	if holdFire and ClientState.snapshot.loadout.weapon == "Gun" then
		looks.Fire = nil :: any -- the right half of the screen is the trigger
	end
	local size: Vector2, scale: number = ui.gui.AbsoluteSize, ui.scales[1].Scale
	local places = if math.min(size.X, size.Y) > 500 then TABLET else PHONE
	ui.flameBar.show(ActionsController.flameLook())
	local shown = 0
	for _, name in HUD.Actions do
		if looks[name] then
			shown += 1
		end
	end
	local index = 0
	for _, name in HUD.Actions do
		local action: ActionButton.Button, look = ui.actions[name], looks[name]
		if look then
			index += 1
			look.key = if touch then "" elseif pad then KEYS[name][2] else KEYS[name][1]
			if touch then
				-- The Flamethrower has no Fire button and no Sweep: Wallbreaker takes a free place there, clear of
				-- the bar at the bottom.
				local place =
					places[if ui.flameBar.frame.Visible and name == "Ability" then "Sweep" else name]
				action.place(UDim2.new(1, place[1], 1, place[2]))
			else
				action.place(UDim2.new(0.5, (index - (shown + 1) / 2) * 98 * scale, 1, -(50 * scale + 26)))
			end
			-- With a mouse these are only signs: a click on the screen is the attack.
			action.button.Interactable, action.button.Active = touch, touch
		end
		action.show(look)
	end

	-- Above the row of signs with a mouse or a gamepad; at the very bottom on a touch screen, between the thumbs.
	ui.flameBar.frame.Position = UDim2.new(0.5, 0, 1, if touch then -8 else -(100 * scale + 34))

	local aiming = not hunting and RoleController.isAiming()
	ui.crosshair.Visible = aiming
		or (
			hunting
			and ClientState.snapshot.loadout.weapon ~= "Fist"
			and ClientState.snapshot.loadout.weapon ~= "FlashStep"
		)
	ui.aimBar.Visible = aiming
	if aiming then
		ui.aimFill.Size = UDim2.fromScale(math.clamp(RoleController.reach / RoleController.range(), 0, 1), 1)
	end
end

return ActionsController
