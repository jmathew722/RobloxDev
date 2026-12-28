--!strict
-- Pure checks for a fire request. Aim arrives as plain numbers so this runs offline.

local WeaponRules = {}

local LENGTH_TOLERANCE = 0.05

local function finite(n: number): boolean
	return n == n and n > -math.huge and n < math.huge
end

-- Returns a normalized direction, or nil if the vector is not close to unit length.
function WeaponRules.normalizeAim(x: number, y: number, z: number): (number?, number?, number?)
	if not (finite(x) and finite(y) and finite(z)) then
		return nil, nil, nil
	end
	local length = math.sqrt(x * x + y * y + z * z)
	if not finite(length) or math.abs(length - 1) > LENGTH_TOLERANCE then
		return nil, nil, nil
	end
	return x / length, y / length, z / length
end

function WeaponRules.canFire(now: number, nextShotAt: number, deadline: number): boolean
	return now >= nextShotAt and now < deadline
end

return WeaponRules
