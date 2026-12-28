--!strict
-- Pure checks and hit geometry for the gun and the Scythe. Plain numbers only, so it runs offline.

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

function WeaponRules.ready(now: number, readyAt: number, deadline: number): boolean
	return now >= readyAt and now < deadline
end

-- Distance along a ray to an axis-aligned box centred on the origin (the caller works in the box's own
-- space). Returns 0 when the ray starts inside, or nil when it misses or the box is behind.
function WeaponRules.rayBox(
	ox: number,
	oy: number,
	oz: number,
	dx: number,
	dy: number,
	dz: number,
	hx: number,
	hy: number,
	hz: number
): number?
	local near, far = -math.huge, math.huge
	for _, axis in { { ox, dx, hx }, { oy, dy, hy }, { oz, dz, hz } } do
		local o, d, h = axis[1], axis[2], axis[3]
		if math.abs(d) < 1e-9 then
			if math.abs(o) > h then
				return nil
			end
		else
			local a, b = (-h - o) / d, (h - o) / d
			near = math.max(near, math.min(a, b))
			far = math.min(far, math.max(a, b))
		end
	end
	if near > far or far < 0 then
		return nil
	end
	return math.max(near, 0)
end

-- Half extents of the forgiving target volume around a torso, capped so it never grows huge.
function WeaponRules.hitHalfExtents(inflation: number, maxRadius: number): (number, number, number)
	return math.min(1 + inflation, maxRadius), 2.6 + inflation, math.min(0.6 + inflation, maxRadius)
end

-- How far a body sample lies from the aim line (ray direction must be unit length).
function WeaponRules.lateral(px: number, py: number, pz: number, dx: number, dy: number, dz: number): number
	local along = math.max(0, px * dx + py * dy + pz * dz)
	local x, y, z = px - dx * along, py - dy * along, pz - dz * along
	return math.sqrt(x * x + y * y + z * z)
end

-- Is a target inside the Scythe's forward arc? (fx, fz) is the Hunter's facing, (tx, ty, tz) the offset.
function WeaponRules.inArc(
	fx: number,
	fz: number,
	tx: number,
	ty: number,
	tz: number,
	range: number,
	arcDegrees: number
): boolean
	local facing, flat = math.sqrt(fx * fx + fz * fz), math.sqrt(tx * tx + tz * tz)
	if math.abs(ty) > 5 or flat > range or facing < 1e-6 then
		return false
	end
	if flat < 0.5 then
		return true
	end
	local cosine = (fx * tx + fz * tz) / (facing * flat)
	return cosine >= math.cos(math.rad(arcDegrees / 2)) - 1e-9
end

return WeaponRules
