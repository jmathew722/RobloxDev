--!strict
-- Where in the house somebody stands: on which floor, on which staircase, or at the foot or head of one. It
-- reads the rooms and stairs the map was built from, never a height alone, so one floor above another is never
-- "near". A place the house does not know is near nothing. Plain numbers, so it runs offline.
local MapLayout = require("./MapLayout")

local FloorRules = {}

export type Place = {
	floor: string?, -- nil in the middle of a staircase, or outside the house
	stair: string?,
	landings: { string }, -- the staircases that begin or end right here
}

FloorRules.ROOT = 3 -- from the floor to the middle of a standing figure
FloorRules.STEP_IN = 4 -- this far up or down a staircase still counts as the floor it leaves
FloorRules.LANDING = 8 -- how far from its first or last step a landing reaches

-- How far (x, z) is from the edge where this staircase meets a floor.
local function fromEdge(stair: any, at: number, x: number, z: number): number
	local along, across = if stair.axis == "x" then x else z, if stair.axis == "x" then z else x
	local side = math.max(stair.c0 - across, 0, across - stair.c1)
	return math.sqrt((along - at) ^ 2 + side ^ 2)
end

-- (x, y, z) is the middle of a figure. `slack` widens every limit a little, for somebody already counted in, so
-- that a foot on the border does not flicker.
function FloorRules.place(layout: any, x: number, y: number, z: number, slack: number?): Place
	local more = slack or 0
	local feet = y - FloorRules.ROOT
	local place: Place = { floor = nil, stair = nil, landings = {} }
	for _, stair in layout.stairs do
		local rect = MapLayout.stairRect(stair)
		local rise = feet - stair.y
		if
			x >= rect.x0
			and x <= rect.x1
			and z >= rect.z0
			and z <= rect.z1
			and rise > -1.5
			and rise < MapLayout.STORY * 1.5
		then
			place.stair = stair.id
			if rise <= FloorRules.STEP_IN + more then
				place.floor = layout.byId[stair.lower].floor
			elseif rise >= MapLayout.STORY - FloorRules.STEP_IN - more then
				place.floor = layout.byId[stair.upper].floor
			end
			return place
		end
	end
	local room = MapLayout.roomAt(layout, x, y - 1.5, z)
	if not room then
		return place
	end
	place.floor = room.floor
	for _, stair in layout.stairs do
		local lower = stair.y == room.y
		if
			(lower or stair.y + MapLayout.STORY == room.y)
			and fromEdge(stair, if lower then stair.from else stair.to, x, z) <= FloorRules.LANDING + more
		then
			table.insert(place.landings, stair.id)
		end
	end
	return place
end

-- Can these two be in one circle? On the same floor, on the same staircase, or one on it and one at its end.
function FloorRules.connected(a: Place, b: Place): boolean
	return (a.floor ~= nil and a.floor == b.floor)
		or (a.stair ~= nil and (a.stair == b.stair or table.find(b.landings, a.stair) ~= nil))
		or (b.stair ~= nil and table.find(a.landings, b.stair) ~= nil)
end

return FloorRules
