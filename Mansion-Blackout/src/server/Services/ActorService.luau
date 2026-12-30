--!strict
-- Everyone who can be in a round, as one kind of thing. A person has a `player`; a bot has a `model`.
-- Bots are never made to look like Player objects and never reach saves or purchases.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)

local ActorService = {}

export type Actor = { key: string, name: string, player: Player?, model: Model?, pro: boolean? }

local people: { [Player]: Actor } = {}
local bots: { [string]: Actor } = {}

function ActorService.ofPlayer(player: Player): Actor
	local known = people[player]
	if known then
		return known
	end
	local actor: Actor = {
		key = ActorRules.humanKey(player.UserId),
		name = player.DisplayName,
		player = player :: Player?,
		model = nil,
	}
	people[player] = actor
	return actor
end

function ActorService.addBot(slot: number, pro: boolean?): Actor
	local actor: Actor = {
		key = ActorRules.botKey(slot),
		name = if pro then `ProBot {slot}` else `Bot {slot}`,
		pro = pro == true,
	}
	bots[actor.key] = actor
	return actor
end

-- The robot in one person's King's Challenge. It is not a practice bot and never joins a round.
function ActorService.addRobot(userId: number): Actor
	local actor: Actor = { key = ActorRules.robotKey(userId), name = "Robot" }
	bots[actor.key] = actor
	return actor
end

function ActorService.removeBot(key: string)
	bots[key] = nil
end

function ActorService.get(key: string?): Actor?
	if not key then
		return nil
	end
	local id = ActorRules.userId(key)
	if id then
		local player = Players:GetPlayerByUserId(id)
		return if player then ActorService.ofPlayer(player) else nil
	end
	return bots[key]
end

function ActorService.character(actor: Actor): Model?
	return if actor.player then actor.player.Character else actor.model
end

function ActorService.humanoid(actor: Actor): Humanoid?
	local character = ActorService.character(actor)
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- The root part of a living figure in the world, or nil.
function ActorService.root(actor: Actor): BasePart?
	local character, humanoid = ActorService.character(actor), ActorService.humanoid(actor)
	if character and humanoid and humanoid.Health > 0 and character:IsDescendantOf(workspace) then
		return humanoid.RootPart
	end
	return nil
end

-- Hits the building only: no figure, and nothing worn by one, ever blocks or counts.
function ActorService.worldParams(): RaycastParams
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	for _, bot in bots do
		if bot.model then
			table.insert(ignore, bot.model)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	return params
end

Players.PlayerRemoving:Connect(function(player)
	task.defer(function()
		people[player] = nil
	end)
end)

return ActorService
