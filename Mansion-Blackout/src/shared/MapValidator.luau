--!strict
-- Geometric checks on a layout. Walks a half-avatar-wide grid over each floor the way a player would.
-- This does not replace walking the map in Studio.

local MapValidator = {}

local RADIUS = 1.05 -- half the width of a standing avatar's colliding body
local OVERHANG = 0.351 -- how far a cornice or handle may stick out
local BODY_LOW, BODY_HIGH = 1.2, 5 -- anything lower can be stepped over

export type Report = { problems: { string }, stats: { [string]: any } }

-- Checks every piece of furniture on its own. Decoration must stay on the footprint, must not look like
-- cover that a shot would pass through, and no two faces may share a plane (they would flicker; undersides near the floor are never seen).
function MapValidator.checkFurniture(furniture: any): { string }
	local problems: { string } = {}
	local AXES = { { "x", "sx" }, { "y", "sy" }, { "z", "sz" } }
	local function range(part: any, axis: { string }): (number, number)
		local low = if axis[1] == "y" then part.y else part[axis[1]] - part[axis[2]] / 2
		return low, low + part[axis[2]]
	end
	local function shared(a: any, b: any, axis: { string }): number
		local a0, a1 = range(a, axis)
		local b0, b1 = range(b, axis)
		return math.min(a1, b1) - math.max(a0, b0)
	end
	for name, prefab in furniture do
		for i, part in prefab.parts do
			if
				math.abs(part.x) + part.sx / 2 > prefab.w / 2 + OVERHANG
				or math.abs(part.z) + part.sz / 2 > prefab.d / 2 + OVERHANG
				or part.y < 0
				or part.y + part.sy > 15
			then
				table.insert(problems, `{name} part {i} leaves its footprint`)
			end
			if part.mode == "detail" then
				-- How far the decoration sticks out past the nearest solid, on its best side.
				local best = math.huge
				for _, other in prefab.parts do
					if other.mode ~= "detail" then
						local worst = 0
						for _, axis in AXES do
							local a0, a1 = range(part, axis)
							local b0, b1 = range(other, axis)
							worst = math.max(worst, b0 - a0, a1 - b1)
						end
						best = math.min(best, worst)
					end
				end
				local wide = math.max(part.sx, part.sz)
				if part.sy >= 1.8 and wide >= 1.8 and best > 0.7 then
					table.insert(problems, `{name} part {i} looks like cover but is not solid`)
				end
			end
			for j = i + 1, #prefab.parts do
				local other = prefab.parts[j]
				if part.shape or other.shape then
					continue
				end
				for k, axis in AXES do
					local u, v = AXES[k % 3 + 1], AXES[(k + 1) % 3 + 1]
					if shared(part, other, u) > 0.02 and shared(part, other, v) > 0.02 then
						local a0, a1 = range(part, axis)
						local b0, b1 = range(other, axis)
						if
							math.abs(a0 - b0) < 0.009 and not (axis[1] == "y" and a0 < 3)
							or math.abs(a1 - b1) < 0.009
						then
							table.insert(problems, `{name} parts {i} and {j} share a face on {axis[1]}`)
						end
					end
				end
			end
		end
	end
	return problems
end

function MapValidator.check(layout: any, stairRect: (any) -> any): Report
	local problems: { string } = {}
	local stats: { [string]: any } = {}
	local function problem(text: string)
		table.insert(problems, text)
	end

	-- Rooms must not overlap.
	local areas = 0
	for i, a in layout.rooms do
		if not a.sealed then
			areas += 1
		end
		for j = i + 1, #layout.rooms do
			local b = layout.rooms[j]
			if a.floor == b.floor and a.x0 < b.x1 and b.x0 < a.x1 and a.z0 < b.z1 and b.z0 < a.z1 then
				problem(`rooms overlap: {a.id} and {b.id}`)
			end
		end
	end
	stats.areas = areas

	-- Loops per floor: independent cycles in the door graph.
	for _, floor in { "Basement", "Ground", "Upper" } do
		local nodes, links, seen = 0, 0, {}
		for _, room in layout.rooms do
			if room.floor == floor and not room.sealed then
				nodes += 1
			end
		end
		for _, door in layout.doors do
			local key = `{door.a}|{door.b}`
			if layout.byId[door.a].floor == floor and not seen[key] then
				seen[key] = true
				links += 1
			end
		end
		if nodes == 0 then
			continue
		end
		stats["loops" .. floor] = links - nodes + 1
		if links - nodes + 1 < 2 then
			problem(`{floor} has fewer than two circulation loops`)
		end
	end

	-- Occupancy grid at one-stud spacing, flood filled across floors through the stairs.
	local blocked: { [string]: { [number]: boolean } } = { Basement = {}, Ground = {}, Upper = {} }
	local floorY: { [string]: number } = { Basement = -16, Ground = 0, Upper = 16 }
	local X0, Z0, NX, NZ = -121, -91, 243, 183
	local function index(x: number, z: number): number
		return (z - Z0) * NX + (x - X0)
	end
	for floor, y in floorY do
		local grid = blocked[floor]
		for _, box in layout.boxes do
			if box.kind ~= "trim" and box.kind ~= "slab" then
				local low, high = box.y - box.sy / 2, box.y + box.sy / 2
				if high > y + BODY_LOW and low < y + BODY_HIGH then
					for x = math.max(X0, math.ceil(box.x - box.sx / 2 - RADIUS + 0.01)), math.min(X0 + NX - 1, math.floor(box.x + box.sx / 2 + RADIUS - 0.01)) do
						for z = math.max(Z0, math.ceil(box.z - box.sz / 2 - RADIUS + 0.01)), math.min(Z0 + NZ - 1, math.floor(box.z + box.sz / 2 + RADIUS - 0.01)) do
							grid[index(x, z)] = true
						end
					end
				end
			end
		end
	end
	-- Stair openings are not walkable floor on the level above.
	for _, stair in layout.stairs do
		local rect = stairRect(stair)
		local upper = layout.byId[stair.upper].floor
		for x = math.ceil(rect.x0), math.floor(rect.x1) do
			for z = math.ceil(rect.z0), math.floor(rect.z1) do
				blocked[upper][index(x, z)] = true
			end
		end
	end

	local reached: { [string]: { [number]: boolean } } = { Basement = {}, Ground = {}, Upper = {} }
	local queue: { any } = {}
	local function visit(floor: string, x: number, z: number)
		if x < X0 or z < Z0 or x >= X0 + NX or z >= Z0 + NZ then
			problem(`the {floor} floor is open to the outside near {x}, {z}`)
			return
		end
		local i = index(x, z)
		if not blocked[floor][i] and not reached[floor][i] then
			reached[floor][i] = true
			table.insert(queue, { floor, x, z })
		end
	end
	local links: { any } = {}
	for _, stair in layout.stairs do
		local middle = math.floor((stair.c0 + stair.c1) / 2)
		local direction = if stair.to > stair.from then 1 else -1
		local bottom, top = stair.from - 3 * direction, stair.to + 3 * direction
		local a = if stair.axis == "x" then { bottom, middle } else { middle, bottom }
		local b = if stair.axis == "x" then { top, middle } else { middle, top }
		table.insert(
			links,
			{ layout.byId[stair.lower].floor, a, layout.byId[stair.upper].floor, b, stair.id, false }
		)
	end
	local start = layout.seekerSpawn
	visit("Ground", math.floor(start.x), math.floor(start.z))
	local head = 1
	while true do
		while head <= #queue do
			local cell = queue[head]
			head += 1
			visit(cell[1], cell[2] + 1, cell[3])
			visit(cell[1], cell[2] - 1, cell[3])
			visit(cell[1], cell[2], cell[3] + 1)
			visit(cell[1], cell[2], cell[3] - 1)
		end
		local grew = false
		for _, link in links do
			local lower = reached[link[1]][index(link[2][1], link[2][2])]
			local upper = reached[link[3]][index(link[4][1], link[4][2])]
			if lower ~= upper then
				grew = true
				link[6] = true
				if lower then
					visit(link[3], link[4][1], link[4][2])
				else
					visit(link[1], link[2][1], link[2][2])
				end
			end
		end
		if not grew then
			break
		end
	end
	stats.walkableCells = #queue

	for _, link in links do
		if
			not (
				reached[link[1]][index(link[2][1], link[2][2])]
				and reached[link[3]][index(link[4][1], link[4][2])]
			)
		then
			problem(`stair {link[5]} cannot be used end to end`)
		end
	end
	for _, door in layout.doors do
		local floor = layout.byId[door.a].floor
		local x, z =
			if door.axis == "x" then door.at else door.line, if door.axis == "x" then door.line else door.at
		if not reached[floor][index(math.floor(x), math.floor(z))] then
			problem(`door {door.a} - {door.b} is unreachable`)
		end
	end
	for _, spawn in layout.hiderSpawns do
		if not reached[layout.byId[spawn.room].floor][index(math.floor(spawn.x), math.floor(spawn.z))] then
			problem(`spawn in {spawn.room} is blocked`)
		end
	end
	local pockets = 0
	for _, room in layout.rooms do
		if not room.sealed then
			local free, open = 0, 0
			for x = math.ceil(room.x0 + 2), math.floor(room.x1 - 2) do
				for z = math.ceil(room.z0 + 2), math.floor(room.z1 - 2) do
					local i = index(x, z)
					if not blocked[room.floor][i] then
						free += 1
						if reached[room.floor][i] then
							open += 1
						end
					end
				end
			end
			pockets += free - open
			if open == 0 then
				problem(`room {room.id} is unreachable`)
			end
		end
	end
	stats.enclosedPocketCells = pockets

	-- Cover: props tall enough to hide a standing avatar, per wing.
	local cover: { [string]: number } = {}
	for _, box in layout.boxes do
		if box.kind == "prop" and box.sy >= 6 and math.max(box.sx, box.sz) >= 2.5 then
			local wing = layout.byId[box.room].wing
			cover[wing] = (cover[wing] or 0) + 1
		end
	end
	stats.cover = cover
	for _, room in layout.rooms do
		if not room.sealed and (cover[room.wing] or 0) < 2 then
			problem(`wing {room.wing} has too little cover`)
			cover[room.wing] = 2
		end
	end
	stats.boxes, stats.edges, stats.lights, stats.skippedProps =
		#layout.boxes, #layout.edges, #layout.lights, layout.skippedProps
	return { problems = problems, stats = stats }
end

return MapValidator
