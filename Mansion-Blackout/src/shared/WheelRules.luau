--!strict
-- The free wheel: how many wins a winner earns on every third completed round. The server draws; the
-- client only shows the result and these odds.

local WheelRules = {}

WheelRules.weights = { 60, 25, 9, 5, 1 } -- percent for 1x, 2x, 3x, 4x, 5x

-- draw is a whole number from 1 to 100.
function WheelRules.multiplier(draw: number): number
	local total = 0
	for multiplier, weight in WheelRules.weights do
		total += weight
		if draw <= total then
			return multiplier
		end
	end
	return 1
end

function WheelRules.isWheelRound(completed: number, every: number): boolean
	return completed > 0 and completed % every == 0
end

return WheelRules
