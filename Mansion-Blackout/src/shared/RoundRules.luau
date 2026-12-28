--!strict
-- Pure round predicates. No Roblox services, so the offline tests can run them.

local RoundRules = {}

function RoundRules.canStart(readyCount: number, minPlayers: number): boolean
	return readyCount >= minPlayers
end

-- The deadline itself counts as "time is up", so a shot exactly at the deadline is late.
function RoundRules.isExpired(now: number, deadline: number): boolean
	return now >= deadline
end

-- "SeekerWins" needs every locked Hider tagged by the Hunter; forfeits never count towards it.
function RoundRules.outcome(
	active: number,
	tags: number,
	total: number,
	now: number,
	deadline: number
): string?
	if total > 0 and tags >= total then
		return "SeekerWins"
	end
	if active <= 0 then
		return "NoContest"
	end
	if RoundRules.isExpired(now, deadline) then
		return "HidersSurvive"
	end
	return nil
end

-- Which map a locked roster (Hunter included) plays on.
function RoundRules.variantFor(rosterSize: number): string
	if rosterSize <= 3 then
		return "Compact"
	elseif rosterSize == 4 then
		return "Medium"
	end
	return "LargerMedium"
end

return RoundRules
