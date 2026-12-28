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

function RoundRules.outcome(activeHiders: number, now: number, deadline: number): string?
	if activeHiders <= 0 then
		return "SeekerWins"
	end
	if RoundRules.isExpired(now, deadline) then
		return "HidersSurvive"
	end
	return nil
end

return RoundRules
