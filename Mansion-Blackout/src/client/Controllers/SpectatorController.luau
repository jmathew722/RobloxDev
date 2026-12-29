--!strict
-- Asks the server who may be watched and records the answer. CameraController moves the camera.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local SpectatorController = {}

-- step: 0 start (or keep), 1 next, -1 previous, 2 stop
function SpectatorController.request(step: number)
	remote(NetNames.RequestSpectate):FireServer(ClientState.snapshot.roundId, step)
end

function SpectatorController.init()
	remote(NetNames.SpectatorState).OnClientEvent:Connect(function(state: Types.Spectating)
		if state.roundId ~= ClientState.snapshot.roundId then
			return
		end
		ClientState.setSpectating(if state.targetKey then state else nil)
	end)
	-- A tagged Hider starts watching by themselves after a moment.
	remote(NetNames.EliminationNotice).OnClientEvent:Connect(function(notice)
		if notice.status == "Eliminated" then
			task.delay(3, function()
				if notice.roundId == ClientState.snapshot.roundId then
					SpectatorController.request(0)
				end
			end)
		end
	end)
	ClientState.onChange(function(new, old)
		if
			ClientState.spectating
			and (new.roundId ~= old.roundId or new.status == "Active" or new.phase == "RoundEnd")
		then
			ClientState.setSpectating(nil)
		end
	end)
end

return SpectatorController
