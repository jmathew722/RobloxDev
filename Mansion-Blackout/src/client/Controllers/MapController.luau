--!strict
-- Tells the server when the whole house has arrived on this device, so it can let the player move.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local MapController = {}

local function complete(variant: string): boolean
	for _, item in workspace:GetChildren() do
		if item.Name == "Mansion" and item:GetAttribute("Variant") == variant then
			local pieces = item:GetAttribute("Pieces")
			return type(pieces) == "number" and #item:GetDescendants() >= pieces
		end
	end
	return false
end

function MapController.init()
	local told = ""
	ClientState.onChange(function(s)
		if s.phase ~= "HidePhase" or s.status ~= "Active" or s.roundId == told then
			return
		end
		told = s.roundId
		task.spawn(function()
			while ClientState.snapshot.roundId == s.roundId do
				if complete(s.mapId) then
					remote(NetNames.RequestMapReady):FireServer(s.roundId)
					return
				end
				task.wait(0.1)
			end
		end)
	end)
end

return MapController
