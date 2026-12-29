--!strict
-- The two challenges and what they unlock for good:
--   King's Challenge   -> King's Foot: one extra trophy for every finished round started as a Hider.
--   Call of the Wild   -> Skull: every weapon's hit area is 10% wider.
-- The perks are never stored on their own: they follow from these two records.

local ChallengeRules = {}

export type WildState = "Idle" | "Active" | "Failed" | "Complete"
export type Decision = "Win" | "Loss" | "Quit"
-- attempt goes up with every start, so a late result from an old attempt cannot touch a new one.
export type Wild = { state: WildState, streak: number, attempt: number }
export type Challenges = { king: boolean, wild: Wild }

ChallengeRules.WINS = 3

function ChallengeRules.fresh(): Challenges
	return { king = false, wild = { state = "Idle", streak = 0, attempt = 0 } }
end

local function whole(value: any): number
	return if type(value) == "number"
			and value == value
			and value > 0
			and value < math.huge
		then math.floor(value)
		else 0
end

function ChallengeRules.read(stored: any): Challenges
	local result = ChallengeRules.fresh()
	if type(stored) ~= "table" then
		return result
	end
	result.king = stored.king == true
	local wild = stored.wild
	if type(wild) == "table" then
		local state = wild.state
		if state == "Active" or state == "Failed" or state == "Complete" then
			result.wild.state = state
		end
		result.wild.attempt = whole(wild.attempt)
		result.wild.streak = if state == "Complete"
			then ChallengeRules.WINS
			elseif state == "Active" then math.min(whole(wild.streak), ChallengeRules.WINS - 1)
			else 0
	end
	return result
end

function ChallengeRules.activate(challenges: Challenges): Challenges?
	local wild = challenges.wild
	if wild.state == "Active" or wild.state == "Complete" then
		return nil
	end
	local copy = table.clone(challenges)
	copy.wild = { state = "Active", streak = 0, attempt = wild.attempt + 1 }
	return copy
end

-- One finished round. Only the attempt that was running when the round locked can move.
function ChallengeRules.settle(challenges: Challenges, attempt: number, decision: Decision): Challenges
	local wild = challenges.wild
	if wild.state ~= "Active" or wild.attempt ~= attempt then
		return challenges
	end
	local copy = table.clone(challenges)
	if decision ~= "Win" then
		copy.wild = { state = "Failed", streak = 0, attempt = attempt }
	elseif wild.streak + 1 >= ChallengeRules.WINS then
		copy.wild = { state = "Complete", streak = ChallengeRules.WINS, attempt = attempt }
	else
		copy.wild = { state = "Active", streak = wild.streak + 1, attempt = attempt }
	end
	return copy
end

function ChallengeRules.hasSkull(challenges: Challenges): boolean
	return challenges.wild.state == "Complete"
end

return ChallengeRules
