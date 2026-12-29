--!strict
-- The one way a wall or piece of furniture is destroyed, whatever did it. MapService knows which pieces
-- may go (never an outside wall, floor, staircase or the lobby) and each can only go once.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)

local DestructionService = {}

-- Breaks as many of the listed pieces as `limit` allows and tells every client. Returns how many went.
function DestructionService.destroy(
	roundId: string,
	ids: { string },
	limit: number,
	at: Vector3,
	cause: string
): number
	local gone = {}
	for _, id in ids do
		if #gone >= limit then
			break
		end
		if MapService.breakGroup(id) then
			table.insert(gone, id)
		end
	end
	if #gone > 0 then
		for _, player in Players:GetPlayers() do
			NetworkService.send(
				NetNames.DestructionDelta,
				player,
				{ roundId = roundId, groups = gone, at = at, cause = cause }
			)
		end
	end
	return #gone
end

return DestructionService
