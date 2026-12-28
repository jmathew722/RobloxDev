--!strict
-- Is a Hider inside the Hunter's circle? Hysteresis stops the alert flickering at the edge.

local ProximityRules = {}

export type Config = {
	ProximityRadius: number,
	ProximityCloseRadius: number,
	ProximityExitMargin: number,
	ProximityVertical: number,
}

-- tier 0 = not near, 1 = near, 2 = close. (dx, dy, dz) is Hider minus Hunter.
function ProximityRules.tier(config: Config, previous: number, dx: number, dy: number, dz: number): number
	if math.abs(dy) > config.ProximityVertical then
		return 0 -- another floor
	end
	local flat = math.sqrt(dx * dx + dz * dz)
	local limit = config.ProximityRadius + if previous > 0 then config.ProximityExitMargin else 0
	if flat > limit then
		return 0
	end
	local close = config.ProximityCloseRadius + if previous == 2 then config.ProximityExitMargin else 0
	return if flat <= close then 2 else 1
end

return ProximityRules
