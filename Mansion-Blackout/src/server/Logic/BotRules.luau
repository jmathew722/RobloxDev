--!strict
-- What a bot decides, given only what a player in its place could notice. BotBrain gathers the senses
-- and carries the decision out.

local BotRules = {}

export type HiderSenses = {
	frozen: boolean,
	sees: boolean, -- the Beast is in plain sight
	tier: number, -- its own heartbeat: 0 none, 1 near, 2 close
	hidden: boolean, -- standing at its hiding place
	waited: number, -- seconds since it got there
	patience: number, -- how long it stays before changing place
	roll: number, -- 0 to 1, fresh each time the danger changes
}
export type BeastSenses = {
	revealed: boolean, -- a scan is showing Hiders right now
	memory: boolean, -- it remembers where one was
	near: boolean, -- "someone is near", nothing more
}

function BotRules.hider(senses: HiderSenses): string
	if senses.frozen then
		return "Wait"
	elseif senses.sees then
		return "Flee"
	elseif senses.tier >= 2 then
		return if senses.roll < 0.6 then "Flee" else "Wait"
	elseif senses.tier == 1 then
		return if senses.roll < 0.25 then "Flee" elseif senses.hidden then "Wait" else "Hide"
	elseif not senses.hidden then
		return "Hide"
	end
	return if senses.waited > senses.patience then "Move" else "Wait"
end

function BotRules.beast(senses: BeastSenses): string
	if senses.revealed then
		return "Chase"
	elseif senses.memory then
		return "Recall"
	end
	return if senses.near then "Search" else "Patrol"
end

return BotRules
