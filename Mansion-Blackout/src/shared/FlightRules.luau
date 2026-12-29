--!strict
-- Where and how fast an Angel may fly. The client flies by these numbers and the server checks the same
-- box. Plain numbers, so it runs offline.

local FlightRules = {}

export type Box = { x0: number, x1: number, y0: number, y1: number, z0: number, z1: number }

local WALL, FLOOR, ABOVE = 2, 2.5, 15

-- The whole mansion with a little air above the top floor.
function FlightRules.bounds(layout: any): Box
	local box: Box = {
		x0 = math.huge,
		x1 = -math.huge,
		y0 = math.huge,
		y1 = -math.huge,
		z0 = math.huge,
		z1 = -math.huge,
	}
	for _, room in layout.rooms do
		if not room.sealed then
			box.x0, box.x1 = math.min(box.x0, room.x0 + WALL), math.max(box.x1, room.x1 - WALL)
			box.z0, box.z1 = math.min(box.z0, room.z0 + WALL), math.max(box.z1, room.z1 - WALL)
			box.y0, box.y1 = math.min(box.y0, room.y + FLOOR), math.max(box.y1, room.y + ABOVE)
		end
	end
	return box
end

function FlightRules.inside(box: Box, x: number, y: number, z: number, slack: number): boolean
	return x >= box.x0 - slack
		and x <= box.x1 + slack
		and y >= box.y0 - slack
		and y <= box.y1 + slack
		and z >= box.z0 - slack
		and z <= box.z1 + slack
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

-- One axis of velocity, cut so that the next step cannot leave the box, however long the frame was.
function FlightRules.limit(at: number, velocity: number, low: number, high: number, dt: number): number
	local step = math.max(dt, 1 / 240)
	return math.clamp(velocity, math.min(0, (low - at) / step), math.max(0, (high - at) / step))
end

return FlightRules
