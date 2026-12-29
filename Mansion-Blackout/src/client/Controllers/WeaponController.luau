--!strict
-- Sends the Hunter's attacks and predicts their cooldowns. The server decides what they hit.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local WeaponController = {}
WeaponController.nextShotAt = 0
WeaponController.nextMeleeAt = 0
WeaponController.nextSweepAt = 0
WeaponController.onResult = nil :: ((Types.AttackFeedback) -> ())?

local function send(attack: string, aim: Vector3?)
	remote(NetNames.RequestAttack):FireServer(ClientState.snapshot.roundId, attack, aim or false)
end

-- The main attack: a shot, or a slash with the Scythe. Safe to call every frame while held.
function WeaponController.request()
	local camera = workspace.CurrentCamera
	if not camera or not ClientState.isHunting() then
		return
	end
	local weapon = ClientState.snapshot.loadout.weapon
	if weapon == "Fist" then
		return -- nothing to press: touching a Hider is enough
	elseif weapon == "Scythe" then
		if ClientState.now() >= WeaponController.nextMeleeAt then
			WeaponController.nextMeleeAt = ClientState.now() + Config.MeleeCooldownSeconds
			send("Melee")
		end
	elseif ClientState.now() >= WeaponController.nextShotAt then
		WeaponController.nextShotAt = ClientState.now() + Config.GunCooldownSeconds
		send("Fire", camera.CFrame.LookVector)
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
		WeaponController.nextShotAt = feedback.nextShotAt
		WeaponController.nextMeleeAt = feedback.nextMeleeAt
		WeaponController.nextSweepAt = feedback.nextSweepAt
		if WeaponController.onResult then
			WeaponController.onResult(feedback)
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			WeaponController.nextShotAt, WeaponController.nextMeleeAt = 0, 0
		end
		if new.phase == "HuntPhase" and old.phase ~= "HuntPhase" then
			WeaponController.nextSweepAt = ClientState.now() + Config.SweepFirstDelaySeconds
		end
	end)
end

return WeaponController
