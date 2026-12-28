--!strict
-- Which room is a character in? Used where it decides who gets tagged, so doubt means "no room".

local RoomRules = {}

local WALL_HALF = 0.5
-- A root part sits about this far above the floor, from a crouched avatar up to a jump.
local ROOT_LOW, ROOT_HIGH = 0.5, 13

-- (x, y, z) is a root part position. Doorways and anywhere outside a room give nil.
function RoomRules.roomFor(layout: any, x: number, y: number, z: number): any
	for _, room in layout.rooms do
		if
			not room.sealed
			and y >= room.y + ROOT_LOW
			and y < room.y + ROOT_HIGH
			and x > room.x0 + WALL_HALF
			and x < room.x1 - WALL_HALF
			and z > room.z0 + WALL_HALF
			and z < room.z1 - WALL_HALF
		then
			return room
		end
	end
	return nil
end

-- Halls and stair halls are connectors: the room sweep cannot be cast there.
function RoomRules.sweepable(room: any): boolean
	return room ~= nil and not room.corridor
end

return RoomRules
