--!strict
-- How far a Hider's Dash goes: through one thing that could be broken, never through two and never through
-- anything that holds the house together. Plain numbers, so it runs offline.

local DashRules = {}

-- A stretch of the way, measured from the start, where a body would overlap something. Things with the same key
-- are one obstacle; hard ones are never crossed.
export type Span = { lo: number, hi: number, key: string, hard: boolean }
export type Rect = { x0: number, x1: number, z0: number, z1: number }

local MARGIN, SHORTEST = 0.1, 0.5
DashRules.HALF_WIDTH, DashRules.HALF_DEPTH = 0.9, 0.45 -- of the body, a touch less than it is

-- The distance to go, and the one stretch crossed on the way (nil when nothing is).
function DashRules.route(spans: { Span }, range: number): (number, Span?)
	local list: { Span } = {}
	local sorted = table.clone(spans)
	table.sort(sorted, function(a: Span, b: Span)
		return a.lo < b.lo
	end)
	for _, span in sorted do
		if span.hi < span.lo or span.lo <= 0 then
			return 0, nil
		end
		if span.lo <= range + MARGIN then
			local last = list[#list]
			if last and last.key == span.key and not span.hard and not last.hard and span.lo <= last.hi then
				last.hi = math.max(last.hi, span.hi)
			else
				table.insert(list, table.clone(span))
			end
		end
	end
	local first, second = list[1], list[2]
	if not first then
		return range, nil
	end
	local before = math.max(0, first.lo - MARGIN)
	if before < SHORTEST then
		before = 0
	end
	local finish = if second then math.min(range, second.lo - MARGIN) else range
	if first.hard or first.hi + MARGIN > finish or finish < SHORTEST then
		return before, nil
	end
	return finish, first
end

-- Where on the way (x, z) + t * (dx, dz) a body facing that way overlaps an upright box. Exact for the straight
-- walls and furniture of the house. nil when it never does.
function DashRules.overlap(x: number, z: number, dx: number, dz: number, rect: Rect): (number?, number?)
	local w, d = DashRules.HALF_WIDTH, DashRules.HALF_DEPTH
	local cx, cz = (rect.x0 + rect.x1) / 2 - x, (rect.z0 + rect.z1) / 2 - z
	local hx, hz = (rect.x1 - rect.x0) / 2, (rect.z1 - rect.z0) / 2
	local ax, az = math.abs(dx), math.abs(dz)
	-- Beside the lane altogether?
	if math.abs(cx * -dz + cz * dx) >= w + hx * az + hz * ax then
		return nil, nil
	end
	local along, reach = cx * dx + cz * dz, d + hx * ax + hz * az
	local lo: number = along - reach
	local hi: number = along + reach
	local axes: { { number } } = { { cx, dx, hx + w * az + d * ax }, { cz, dz, hz + w * ax + d * az } }
	for _, axis in axes do
		local centre, speed, half = axis[1], axis[2], axis[3]
		if math.abs(speed) < 1e-6 then
			if math.abs(centre) >= half then
				return nil, nil
			end
		else
			local a, b = (centre - half) / speed, (centre + half) / speed
			lo = math.max(lo, math.min(a, b))
			hi = math.min(hi, math.max(a, b))
		end
	end
	if lo >= hi then
		return nil, nil
	end
	return lo, hi
end

-- Somebody stopped halfway stands before the obstacle, not in it.
function DashRules.legal(at: number, crossed: Span?): number
	if crossed and at > crossed.lo - MARGIN and at < crossed.hi + MARGIN then
		return math.max(0, crossed.lo - MARGIN)
	end
	return at
end

return DashRules
