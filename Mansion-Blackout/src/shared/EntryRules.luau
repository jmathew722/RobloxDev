--!strict
-- Where a Hider came into the Beast's circle. The mark is made once and never follows anybody.
-- Plain numbers, so it runs offline.

local EntryRules = {}

-- (x, z) is Hider minus Beast at the start of a step and (vx, vz) how much that changed during it, so a
-- moving Beast counts as well as a moving Hider. Returns how far through the step (0 to 1) the edge was
-- crossed inwards, or nil. Someone already inside never "enters".
function EntryRules.enter(x: number, z: number, vx: number, vz: number, radius: number): number?
	local a = vx * vx + vz * vz
	local b = 2 * (x * vx + z * vz)
	local c = x * x + z * z - radius * radius
	if c < 0 or a < 1e-12 then
		return nil
	end
	local d = b * b - 4 * a * c
	if d <= 0 then
		return nil
	end
	local u = (-b - math.sqrt(d)) / (2 * a)
	return if u >= 0 and u <= 1 then u else nil
end

-- Which way to point, clockwise from straight ahead, for a level direction to the mark.
function EntryRules.bearing(
	dx: number,
	dz: number,
	forwardX: number,
	forwardZ: number,
	rightX: number,
	rightZ: number
): number
	return math.atan2(dx * rightX + dz * rightZ, dx * forwardX + dz * forwardZ)
end

return EntryRules
