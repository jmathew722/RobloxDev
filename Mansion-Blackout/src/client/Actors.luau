--!strict
-- Finds the body behind an actor key: a player's character, or a bot's model.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)

local Actors = {}

function Actors.character(key: string?): Model?
	if not key or key == "" then
		return nil
	end
	local id = ActorRules.userId(key)
	if id then
		local player = Players:GetPlayerByUserId(id)
		return if player then player.Character else nil
	end
	local bots = workspace:FindFirstChild("Bots")
	return bots and bots:FindFirstChild(key) :: Model? or nil
end

function Actors.root(key: string?): BasePart?
	local character = Actors.character(key)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Hits the building only. What a flame or a line stops at must never show that somebody stands there.
function Actors.worldParams(): RaycastParams
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	local bots = workspace:FindFirstChild("Bots")
	if bots then
		table.insert(ignore, bots)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	return params
end

return Actors
