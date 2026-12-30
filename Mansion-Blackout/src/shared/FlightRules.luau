--!strict
-- Where and how fast an Angel may fly, and where its camera may be: inside the mansion, whatever its shape.
-- The rooms themselves are the map of it, so a new house needs nothing extra. The client flies by these
-- numbers and the server checks the same rooms. Plain numbers, so it runs offline.

local FlightRules = {}

-- Room to keep on every side: sideways, below and above the point.
export type Margin = { side: number, down: number, up: number }

local STORY = 16 -- floor to floor
-- The body from its middle: feet, head and halo, and the thickness of the roof.
FlightRules.BODY = { side = 2.5, down = 3, up = 4.1 } :: Margin
-- The camera: the thickness of an outer wall, and the corners of what it sees right in front of it.
FlightRules.CAMERA = { side = 1.1, down = 0.6, up = 1.8 } :: Margin
-- What the server lets pass: a body that is late, not one that has left.
FlightRules.LATE = { side = 0.8, down = 1.5, up = 2.6 } :: Margin

FlightRules.NORMAL, FlightRules.SLOW = "NORMAL", "SLOW"

local STEP = 0.75 -- no wall is thinner than this, so no step can jump one

-- Is all the space round this point inside the house? Rooms never overlap, so what each of them holds of it
-- adds up to the whole exactly when nothing sticks out.
function FlightRules.inside(layout: any, x: number, y: number, z: number, margin: Margin): boolean
	local x0, x1 = x - margin.side, x + margin.side
	local y0, y1 = y - margin.down, y + margin.up
	local z0, z1 = z - margin.side, z + margin.side
	local held = 0
	for _, room in layout.rooms do
		if not room.sealed then
			local sx = math.min(x1, room.x1) - math.max(x0, room.x0)
			local sy = math.min(y1, room.y + STORY) - math.max(y0, room.y)
			local sz = math.min(z1, room.z1) - math.max(z0, room.z0)
			if sx > 0 and sy > 0 and sz > 0 then
				held += sx * sy * sz
			end
		end
	end
	return held >= (x1 - x0) * (y1 - y0) * (z1 - z0) - 0.05 -- a hair, for rounding
end

-- How far a move really gets: along the wall where there is one, never through it, however long the move.
function FlightRules.travel(
	layout: any,
	x: number,
	y: number,
	z: number,
	dx: number,
	dy: number,
	dz: number,
	margin: Margin
): (number, number, number)
	local steps = math.max(1, math.ceil(math.max(math.abs(dx), math.abs(dy), math.abs(dz)) / STEP))
	local sx, sy, sz = dx / steps, dy / steps, dz / steps
	-- The last share of a step that still fits.
	local function part(px: number, py: number, pz: number): number
		if FlightRules.inside(layout, x + px, y + py, z + pz, margin) then
			return 1
		end
		local low, high = 0, 1
		for _ = 1, 6 do
			local middle = (low + high) / 2
			if FlightRules.inside(layout, x + px * middle, y + py * middle, z + pz * middle, margin) then
				low = middle
			else
				high = middle
			end
		end
		return low
	end
	for _ = 1, steps do
		if sx ~= 0 then
			x += sx * part(sx, 0, 0)
		end
		if sy ~= 0 then
			y += sy * part(0, sy, 0)
		end
		if sz ~= 0 then
			z += sz * part(0, 0, sz)
		end
	end
	return x, y, z
end

-- The share of the way from one point towards another before the space round it would leave the house. The
-- whole way in between is inside too, so nothing outside can come between a camera and what it looks at.
function FlightRules.view(
	layout: any,
	x: number,
	y: number,
	z: number,
	dx: number,
	dy: number,
	dz: number,
	margin: Margin
): number
	local length = math.sqrt(dx * dx + dy * dy + dz * dz)
	local steps = math.max(1, math.ceil(length / 0.5))
	local good = 0
	for step = 1, steps do
		local share = step / steps
		if not FlightRules.inside(layout, x + dx * share, y + dy * share, z + dz * share, margin) then
			local low, high = good, share
			for _ = 1, 5 do
				local middle = (low + high) / 2
				if FlightRules.inside(layout, x + dx * middle, y + dy * middle, z + dz * middle, margin) then
					low = middle
				else
					high = middle
				end
			end
			return low
		end
		good = share
	end
	return 1
end

-- The nearest place that is inside, looking up, down and round; nil if there is none close by.
function FlightRules.nearest(
	layout: any,
	x: number,
	y: number,
	z: number,
	margin: Margin
): (number?, number?, number?)
	if FlightRules.inside(layout, x, y, z, margin) then
		return x, y, z
	end
	local best, bx, by, bz = math.huge, nil :: number?, nil :: number?, nil :: number?
	for _, room in layout.rooms do
		if not room.sealed then
			-- Whatever this room alone can offer is always inside.
			local px = math.clamp(x, room.x0 + margin.side, room.x1 - margin.side)
			local py = math.clamp(y, room.y + margin.down, room.y + STORY - margin.up)
			local pz = math.clamp(z, room.z0 + margin.side, room.z1 - margin.side)
			local away = (px - x) ^ 2 + (py - y) ^ 2 + (pz - z) ^ 2
			if away < best then
				best, bx, by, bz = away, px, py, pz
			end
		end
	end
	return bx, by, bz
end

-- One tap, one change.
function FlightRules.toggle(mode: string): string
	return if mode == FlightRules.SLOW then FlightRules.NORMAL else FlightRules.SLOW
end

-- Speed after dt seconds of holding a direction. Letting go is zero at once: that is the brake.
function FlightRules.speed(
	config: any,
	current: number,
	pushing: boolean,
	precise: boolean,
	dt: number
): number
	if not pushing then
		return 0
	end
	local top = config.HiderWalkSpeed * config.AngelSpeed * (if precise then config.AngelPrecision else 1)
	return math.min(top, current + config.AngelAcceleration * math.max(dt, 0))
end

return FlightRules
