--!strict
-- Asks for the Beast's special ability and remembers what the server said about it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local AbilityController = {}
AbilityController.activeUntil = 0
AbilityController.nextAt = 0
AbilityController.broken = 0
AbilityController.limit = 0

function AbilityController.request()
	local id = ClientState.snapshot.loadout.ability
	if
		ClientState.isHunting()
		and (id == "Wallbreaker" or id == "DownwardSmash")
		and ClientState.now() >= AbilityController.nextAt
	then
		remote(NetNames.RequestAbility):FireServer(ClientState.snapshot.roundId, id)
	end
end

function AbilityController.init()
	remote(NetNames.AbilityState).OnClientEvent:Connect(function(state: Types.AbilityState)
		if state.roundId == ClientState.snapshot.roundId then
			AbilityController.activeUntil = state.activeUntil
			AbilityController.nextAt = state.nextAt
			AbilityController.broken = state.broken
			AbilityController.limit = state.limit
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or new.phase == "RoundEnd" then
			AbilityController.activeUntil, AbilityController.nextAt, AbilityController.broken = 0, 0, 0
		end
	end)
end

return AbilityController
