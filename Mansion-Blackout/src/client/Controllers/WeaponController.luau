--!strict
-- Sends the Beast's attacks and predicts their cooldowns. The server decides what they hit.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local WeaponController = {}

local HOLD_EVERY = 0.12 -- how often a held flame trigger repeats itself, with the newest aim

WeaponController.nextShotAt = 0
WeaponController.nextDashAt = 0
WeaponController.nextSweepAt = 0
WeaponController.flame = nil :: Types.FlameState? -- what the server last said
WeaponController.holding = false -- the flame trigger
WeaponController.onResult = nil :: ((Types.AttackFeedback) -> ())?

local press = 0
local toldAt = 0

local function send(attack: string, aim: Vector3?)
	remote(NetNames.RequestAttack):FireServer(ClientState.snapshot.roundId, attack, aim or false)
end

local function trigger(held: boolean)
	local camera = workspace.CurrentCamera
	toldAt = os.clock()
	remote(NetNames.RequestTrigger):FireServer(
		ClientState.snapshot.roundId,
		press,
		held,
		if camera then camera.CFrame.LookVector else false
	)
end

-- The main attack: a shot, a dash, or the flame's trigger. Safe to call every frame while held.
function WeaponController.request()
	local camera = workspace.CurrentCamera
	if not camera or not ClientState.isHunting() then
		return
	end
	local weapon = ClientState.snapshot.loadout.weapon
	if weapon == "Fist" then
		return -- nothing to press: touching a Hider is enough
	elseif weapon == "Flamethrower" then
		if not WeaponController.holding then
			WeaponController.holding = true
			press += 1
			trigger(true)
		elseif os.clock() - toldAt >= HOLD_EVERY then
			trigger(true)
		end
	elseif weapon == "Scythe" then
		if ClientState.now() >= WeaponController.nextDashAt then
			WeaponController.nextDashAt = ClientState.now() + 0.5 -- the server's answer sets the real time
			send("Dash")
		end
	elseif ClientState.now() >= WeaponController.nextShotAt then
		-- Counted from when it was due, so a held trigger keeps an even three a second at any frame rate.
		local due = math.max(WeaponController.nextShotAt, ClientState.now() - 0.05)
		WeaponController.nextShotAt = due + Config.GunCooldownSeconds
		send("Fire", camera.CFrame.LookVector)
	end
end

-- The attack was let go, or the window, role or round took it away.
function WeaponController.release()
	if WeaponController.holding then
		WeaponController.holding = false
		trigger(false)
	end
end

function WeaponController.sweep()
	if
		ClientState.isHunting()
		and ClientState.snapshot.loadout.weapon == "Scythe"
		and ClientState.now() >= WeaponController.nextSweepAt
	then
		WeaponController.nextSweepAt = ClientState.now() + 0.5 -- the server's answer sets the real time
		send("RoomSweep")
	end
end

function WeaponController.init()
	remote(NetNames.AttackFeedback).OnClientEvent:Connect(function(feedback: Types.AttackFeedback)
		if feedback.roundId ~= ClientState.snapshot.roundId then
			return
		end
		-- The gun keeps its own steady count; an answer still on its way must not pull it back.
		-- Nor push it on by the time the shot took to arrive: that would slow a held trigger by the network's
		-- delay on every shot. Only a count that is really wrong is replaced.
		if feedback.nextShotAt - WeaponController.nextShotAt > Config.GunCooldownSeconds then
			WeaponController.nextShotAt = feedback.nextShotAt
		end
		WeaponController.nextDashAt = feedback.nextDashAt
		WeaponController.nextSweepAt = feedback.nextSweepAt
		if WeaponController.onResult then
			WeaponController.onResult(feedback)
		end
	end)
	remote(NetNames.FlameState).OnClientEvent:Connect(function(state: Types.FlameState)
		WeaponController.flame = state
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			WeaponController.nextShotAt, WeaponController.nextDashAt = 0, 0
			WeaponController.flame, WeaponController.holding = nil, false
		end
		if new.phase == "HuntPhase" and old.phase ~= "HuntPhase" then
			WeaponController.nextSweepAt = ClientState.now() + Config.SweepFirstDelaySeconds
		end
	end)
end

return WeaponController
