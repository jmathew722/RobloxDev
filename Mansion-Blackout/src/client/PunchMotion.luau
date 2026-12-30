--!strict
-- The Fist's endless one-two, in one place: the Beast's own view and the body everybody else sees keep the
-- same time.
local PunchMotion = {}

PunchMotion.LOOP = 0.7 -- seconds for a left and a right

-- 0 pulled back, 1 fully thrown. `phase` runs from 0 to 1 once per loop.
function PunchMotion.thrust(phase: number): number
	local p = phase % 1
	return if p < 0.22 then math.sin(p / 0.22 * math.pi / 2) else math.max(0, 1 - (p - 0.22) / 0.34)
end

-- How far out this side's fist is now: side 1 is the right, -1 the left, half a loop apart.
function PunchMotion.reach(clock: number, side: number): number
	return PunchMotion.thrust(clock / PunchMotion.LOOP + (if side > 0 then 0 else 0.5))
end

return PunchMotion
