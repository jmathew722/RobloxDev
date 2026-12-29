--!strict
-- The free rare drop. Every winner of a qualifying round gets one draw from 1 to 200, made once by the
-- server. It is never sold, never repeated and never changed by anything a player does or owns.

local RewardRules = {}

RewardRules.DRAWS = 200
RewardRules.ODDS_VERSION = 1

export type Candidate = "Trophies" | "Ice" | "Electric"

function RewardRules.candidate(draw: number): Candidate
	assert(draw % 1 == 0 and draw >= 1 and draw <= RewardRules.DRAWS, "bad draw")
	if draw <= 2 then
		return "Ice" -- 1%
	elseif draw == 3 then
		return "Electric" -- 0.5%
	end
	return "Trophies"
end

RewardRules.chances = { Ice = "1%", Electric = "0.5%" } :: { [string]: string }

return RewardRules
