--!strict
-- Keys for everyone in a round. Humans are "H:<userId>", bots are "B:<slot>": a bot never has a user id.
-- "K:<userId>" is the robot in that person's own King's Challenge.

local ActorRules = {}

function ActorRules.humanKey(userId: number): string
	return `H:{userId}`
end

function ActorRules.botKey(slot: number): string
	return `B:{slot}`
end

function ActorRules.robotKey(userId: number): string
	return `K:{userId}`
end

function ActorRules.userId(key: string): number?
	local id = string.match(key, "^H:(%-?%d+)$")
	return if id then tonumber(id) else nil
end

function ActorRules.isHuman(key: string): boolean
	return string.sub(key, 1, 2) == "H:"
end

-- People come first: queued bots only fill what is left.
function ActorRules.trimBots(bots: number, humans: number, max: number): number
	return math.clamp(bots, 0, math.max(0, max - humans))
end

function ActorRules.canAddBot(phase: string, bots: number, humans: number, max: number): boolean
	return (phase == "WaitingForPlayers" or phase == "Intermission") and humans >= 1 and humans + bots < max
end

return ActorRules
