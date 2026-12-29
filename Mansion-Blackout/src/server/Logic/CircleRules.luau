--!strict
-- The Freeze B Circle: one freeze per entry, then immunity, so nobody can be held in place for good.

local CircleRules = {}

export type Hold = { frozenUntil: number, immuneUntil: number }

-- Call when a Hider goes from outside to inside. Returns the new hold, or nil for no freeze.
function CircleRules.enter(
	previous: Hold?,
	now: number,
	freezeSeconds: number,
	immunitySeconds: number
): Hold?
	if previous and now < previous.immuneUntil then
		return nil
	end
	return { frozenUntil = now + freezeSeconds, immuneUntil = now + freezeSeconds + immunitySeconds }
end

return CircleRules
