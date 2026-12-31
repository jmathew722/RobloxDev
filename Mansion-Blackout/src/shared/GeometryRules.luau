--!strict
-- What each solid piece of the house is for, taken from how the map was made. Everything that treats pieces
-- differently asks here: who may walk through it, what may be smashed. Fire has its own, shorter list
-- (BurnRules). A piece nobody has thought about can be neither. Plain data, so it runs offline.

local GeometryRules = {}

export type Role =
	"Trim" -- decoration only
	| "Floor" -- floors, ceilings, roofs
	| "Stair"
	| "Rail" -- round the hole a staircase comes up through
	| "Barrier" -- outside walls, and the room the Beast waits in
	| "Support" -- inner walls beside a staircase and over a door, and pillars: they never fall
	| "InnerWall"
	| "Prop"

local EDGE = 1

local function besideSealed(layout: any, box: any): boolean
	for _, room in layout.rooms do
		if
			room.sealed
			and box.x + box.sx / 2 >= room.x0 - EDGE
			and box.x - box.sx / 2 <= room.x1 + EDGE
			and box.z + box.sz / 2 >= room.z0 - EDGE
			and box.z - box.sz / 2 <= room.z1 + EDGE
		then
			return true
		end
	end
	return false
end

function GeometryRules.role(layout: any, box: any): Role
	local kind, group = box.kind, box.group
	if kind == "trim" then
		return "Trim"
	elseif kind == "stair" then
		return "Stair"
	elseif kind == "rail" then
		return "Rail"
	elseif kind == "wall" then
		if group and string.match(group, "^W%d+$") then
			return "InnerWall"
		elseif box.shell or besideSealed(layout, box) then
			return "Barrier"
		end
		return "Support"
	elseif kind == "prop" then
		return if group and string.match(group, "^P%d+$") then "Prop" else "Support"
	end
	return "Floor"
end

-- What a Beast with Flash Step walks through: everything inside that is not there to stand on or to keep it in.
function GeometryRules.phases(role: Role): boolean
	return role == "InnerWall" or role == "Prop" or role == "Support"
end

-- What the Wallbreaker may smash.
function GeometryRules.breaks(role: Role): boolean
	return role == "InnerWall" or role == "Prop"
end

return GeometryRules
