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
	field: boolean?, -- standing in a bomb or flash ring it can see
	near: number?, -- how often a faint heartbeat, or a loud one, makes it run (see BotSkill)
	close: number?,
}
export type BeastSenses = {
	revealed: boolean, -- a scan is showing Hiders right now
	memory: boolean, -- it remembers where one was
	near: boolean, -- "someone is near", nothing more
	field: boolean?, -- standing in a ring it can see
}

function BotRules.hider(senses: HiderSenses): string
	if senses.frozen then
		return "Wait"
	elseif senses.field then
		return "Clear"
	elseif senses.sees then
		return "Flee"
	elseif senses.tier >= 2 then
		return if senses.roll < (senses.close or 0.6) then "Flee" else "Wait"
	elseif senses.tier == 1 then
		return if senses.roll < (senses.near or 0.25) then "Flee" elseif senses.hidden then "Wait" else "Hide"
	elseif not senses.hidden then
		return "Hide"
	end
	return if senses.waited > senses.patience then "Move" else "Wait"
end

-- How good a hiding place looks. Higher is better. Plain facts a player could judge too.
export type CoverFacts = {
	walk: number, -- studs from here
	danger: number?, -- studs from where the Beast was last noticed
	away: number, -- -1 straight towards it, 1 straight away
	hidden: boolean, -- something solid stands between it and the danger
	exits: number, -- open ways out
	otherRoom: boolean,
	recent: boolean, -- was there a moment ago
}

function BotRules.cover(facts: CoverFacts): number
	local score = math.min(facts.exits, 3) * 4
	if facts.recent then
		score -= 30
	end
	if facts.danger then
		score += math.min(facts.danger, 60) + 25 * facts.away - facts.walk * 0.15
		score += (if facts.hidden then 22 else 0) + (if facts.otherRoom then 10 else 0)
	else
		-- Nobody about: somewhere new, but not a hike across the house.
		score -= math.abs(facts.walk - 28) * 0.4
	end
	return score
end

-- How long to stay in a hiding place before choosing another.
function BotRules.patience(roll: number): number
	return 3 + 4 * roll
end

-- Is this place in the ring, or close enough to its edge that a step would be? The margin keeps a bot that
-- has just got out from turning back at the line.
function BotRules.unsafe(dx: number, dz: number, radius: number, margin: number): boolean
	return dx * dx + dz * dz <= (radius + margin) ^ 2
end

function BotRules.beast(senses: BeastSenses): string
	if senses.field then
		return "Clear"
	elseif senses.revealed then
		return "Chase"
	elseif senses.memory then
		return "Recall"
	end
	return if senses.near then "Search" else "Patrol"
end

return BotRules
