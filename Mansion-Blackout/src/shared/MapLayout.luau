--!strict
-- The mansion as data. The server builds real Parts from it and the Seeker's client builds the
-- black-and-white view from it, so collision and outlines cannot drift apart.
-- Plain numbers only (no Vector3), deterministic, and free of Roblox services: tests run it offline.
-- Units are studs. x runs west to east, z runs back (-) to front (+), y is up.

local Furniture = require("./Furniture")

local MapLayout = {}
MapLayout.furniture = Furniture

MapLayout.STORY = 16 -- floor to floor
MapLayout.CEILING = 15 -- clear height inside a room
MapLayout.WALL = 1
MapLayout.DOOR_HEIGHT = 9
MapLayout.LOBBY = { x = 600, y = 0, z = 0 }

export type Room = {
	id: string,
	name: string,
	floor: string,
	y: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	wing: string,
	theme: string,
	corridor: boolean,
	sealed: boolean,
	props: string,
}
export type Box = {
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	kind: string, -- slab | wall | stair | prop | rail | trim (trim is decoration only)
	color: string,
	material: string,
	room: string?,
	outlined: boolean,
	prefab: string?,
	shape: string?, -- nil = block; see BoxShape
	group: string?, -- what the Wallbreaker removes together; nil can never be broken
	shell: boolean?, -- outer wall, roof or ground: what keeps the inside in
}
-- yaw turns an "x" edge around the vertical; only the short segments of round outlines use it.
-- An edge with a group goes when the group is broken. A jamb is the raw end of a wall beside a hole: it
-- shows while exactly one of its two groups is broken.
export type Edge = {
	x: number,
	y: number,
	z: number,
	length: number,
	axis: string,
	room: string,
	yaw: number?,
	group: string?,
	jamb: { string }?,
}
-- A breakable stretch of wall between rooms a and b. Broken, it works like a doorway.
export type Panel = {
	id: string,
	floor: string,
	axis: string,
	line: number,
	lo: number,
	hi: number,
	y: number,
	a: string,
	b: string,
}
-- A place to stand beside tall furniture.
export type Cover = { x: number, y: number, z: number, room: string, group: string? }
export type Door = {
	a: string,
	b: string,
	axis: string,
	at: number,
	line: number,
	width: number,
	height: number,
	y: number,
}
export type Stair = {
	id: string,
	lower: string,
	upper: string,
	axis: string,
	from: number, -- coordinate of the bottom end
	to: number, -- coordinate of the top end
	c0: number, -- cross-axis range
	c1: number,
	y: number, -- floor height at the bottom
}
export type Spot = { x: number, y: number, z: number, room: string, wing: string }
export type Light = { x: number, y: number, z: number, range: number, room: string, tone: string? }
export type Layout = {
	variant: string,
	rooms: { Room },
	byId: { [string]: Room },
	doors: { Door },
	stairs: { Stair },
	boxes: { Box },
	edges: { Edge },
	lights: { Light },
	hiderSpawns: { Spot },
	seekerSpawn: Spot,
	holdingSpawn: Spot,
	panels: { Panel },
	cover: { Cover },
	skippedProps: number,
}

local FLOOR_Y: { [string]: number } = { Basement = -16, Ground = 0, Upper = 16 }

local Variants = require("./MapVariants")
MapLayout.variants = Variants

local STEPS = 16
local PANEL = 6 -- about how wide one breakable wall panel is
local STAIR_MARGIN = 2 -- walls this close to a staircase hold it up and never break
local PROTECTED_PROPS: { [string]: boolean } = { pillar = true }

-- What each kind of room is floored with.
local FLOORS: { [string]: string } = {
	wood = "WoodPlanks",
	blue = "WoodPlanks",
	red = "Carpet",
	stone = "CeramicTiles",
	hall = "WoodPlanks",
	cellar = "Cobblestone",
}

-- Upholstery follows the room: blue by default, green among the books, pale in tiled rooms.
local CLOTH: { [string]: { [string]: string } } = {
	wood = { fabric = "moss", fabric2 = "moss2" },
	stone = { fabric = "linen", fabric2 = "linen2" },
}

type Rect = { x0: number, x1: number, z0: number, z1: number }

local function overlaps(a: Rect, b: Rect, gap: number): boolean
	return a.x0 < b.x1 + gap and b.x0 < a.x1 + gap and a.z0 < b.z1 + gap and b.z0 < a.z1 + gap
end

local function stairRect(stair: Stair): Rect
	local low, high = math.min(stair.from, stair.to), math.max(stair.from, stair.to)
	if stair.axis == "x" then
		return { x0 = low, x1 = high, z0 = stair.c0, z1 = stair.c1 }
	end
	return { x0 = stair.c0, x1 = stair.c1, z0 = low, z1 = high }
end
MapLayout.stairRect = stairRect

-- Splits a rectangle around one hole.
local function subtract(rect: Rect, hole: Rect): { Rect }
	if not overlaps(rect, hole, 0) then
		return { rect }
	end
	local out: { Rect } = {}
	local function push(x0: number, x1: number, z0: number, z1: number)
		if x1 - x0 > 0.01 and z1 - z0 > 0.01 then
			table.insert(out, { x0 = x0, x1 = x1, z0 = z0, z1 = z1 })
		end
	end
	local zLow, zHigh = math.max(rect.z0, hole.z0), math.min(rect.z1, hole.z1)
	push(rect.x0, rect.x1, rect.z0, zLow)
	push(rect.x0, rect.x1, zHigh, rect.z1)
	push(rect.x0, math.max(rect.x0, hole.x0), zLow, zHigh)
	push(math.min(rect.x1, hole.x1), rect.x1, zLow, zHigh)
	return out
end

-- Small seeded generator so every client and the server place props identically.
local function newRandom(seed: number): () -> number
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function()
		state = (state * 16807) % 2147483647
		return (state - 1) / 2147483646
	end
end

local cache: { [string]: Layout } = {}

function MapLayout.build(variantId: string?): Layout
	local variantName = variantId or "Compact"
	local cached = cache[variantName]
	if cached then
		return cached
	end
	local variant = (Variants :: any)[variantName]
	assert(variant, `unknown map variant {variantName}`)
	local ROOMS: { { any } } = variant.rooms
	local DOORS: { { any } } = variant.doors
	local STAIRS: { Stair } = variant.stairs
	local STORY, CEILING, WALL = MapLayout.STORY, MapLayout.CEILING, MapLayout.WALL
	local rooms: { Room } = {}
	local byId: { [string]: Room } = {}
	local boxes: { Box } = {}
	local edges: { Edge } = {}

	for index, spec in ROOMS do
		local room: Room = {
			id = spec[1],
			name = spec[2],
			floor = spec[3],
			y = FLOOR_Y[spec[3]],
			x0 = spec[4],
			x1 = spec[5],
			z0 = spec[6],
			z1 = spec[7],
			wing = spec[8],
			theme = spec[9],
			corridor = spec[9] == "hall",
			sealed = spec[1] == "holding",
			props = spec[10],
		}
		rooms[index] = room
		byId[room.id] = room
	end

	local group: string? = nil -- stamped on everything made while it is set
	local jamb: { string }? = nil
	local function box(
		x: number,
		y: number,
		z: number,
		sx: number,
		sy: number,
		sz: number,
		kind: string,
		color: string,
		material: string,
		room: string?,
		outlined: boolean?,
		prefab: string?,
		shape: string?
	)
		table.insert(boxes, {
			x = x,
			y = y,
			z = z,
			sx = sx,
			sy = sy,
			sz = sz,
			kind = kind,
			color = color,
			material = material,
			room = room,
			outlined = outlined == true,
			prefab = prefab,
			shape = shape,
			group = group,
		})
	end
	-- An outline segment from lo to hi along one axis; long ones are split so distance fading is local.
	local function line(axis: string, lo: number, hi: number, u: number, v: number, room: string)
		local span = hi - lo
		if span < 0.05 then
			return
		end
		local pieces = math.ceil(span / 12)
		local size = span / pieces
		for piece = 1, pieces do
			local mid = lo + size * (piece - 0.5)
			local x, y, z
			if axis == "x" then
				x, y, z = mid, u, v
			elseif axis == "y" then
				x, y, z = u, mid, v
			else
				x, y, z = u, v, mid
			end
			table.insert(
				edges,
				{ x = x, y = y, z = z, length = size, axis = axis, room = room, group = group, jamb = jamb }
			)
		end
	end
	local function outline(x: number, y: number, z: number, sx: number, sy: number, sz: number, room: string)
		local hx, hy, hz = sx / 2, sy / 2, sz / 2
		for _, a in { -1, 1 } do
			for _, b in { -1, 1 } do
				line("x", x - hx, x + hx, y + a * hy, z + b * hz, room)
				line("y", y - hy, y + hy, x + a * hx, z + b * hz, room)
				line("z", z - hz, z + hz, x + a * hx, y + b * hy, room)
			end
		end
	end

	-- An upright cylinder: an eight-sided ring at each end and four uprights.
	local function outlineRound(x: number, y: number, z: number, diameter: number, sy: number, room: string)
		local radius = diameter / 2 * 1.09 -- just outside the surface, or the solid would hide the lines
		local step = math.pi / 4
		local flat, side = radius * math.cos(step / 2), 2 * radius * math.sin(step / 2)
		for index = 0, 7 do
			local angle = index * step
			for _, end_ in { -1, 1 } do
				table.insert(edges, {
					x = x + math.cos(angle) * flat,
					y = y + end_ * sy / 2,
					z = z + math.sin(angle) * flat,
					length = side,
					axis = "x",
					room = room,
					yaw = math.atan2(-math.cos(angle), -math.sin(angle)),
					group = group,
				})
			end
			if index % 2 == 0 then
				local corner = angle + step / 2
				line(
					"y",
					y - sy / 2,
					y + sy / 2,
					x + math.cos(corner) * radius,
					z + math.sin(corner) * radius,
					room
				)
			end
		end
	end

	-- Doors: find the wall two rooms share.
	local doors: { Door } = {}
	for _, spec in DOORS do
		local a, b = byId[spec[1]], byId[spec[2]]
		assert(a and b and a.floor == b.floor, `bad door {spec[1]} - {spec[2]}`)
		local axis: string, coordinate: number, lo: number, hi: number = "z", 0, 0, 0
		if a.x1 == b.x0 or a.x0 == b.x1 then
			axis, coordinate = "z", if a.x1 == b.x0 then a.x1 else a.x0
			lo = math.max(a.z0, b.z0)
			hi = math.min(a.z1, b.z1)
		elseif a.z1 == b.z0 or a.z0 == b.z1 then
			axis, coordinate = "x", if a.z1 == b.z0 then a.z1 else a.z0
			lo = math.max(a.x0, b.x0)
			hi = math.min(a.x1, b.x1)
		else
			error(`rooms {a.id} and {b.id} do not touch`)
		end
		local width: number = spec[4] or 6
		local at: number = spec[3] or (lo + hi) / 2
		assert(
			at - width / 2 >= lo + 1 and at + width / 2 <= hi - 1,
			`door {a.id} - {b.id} leaves the shared wall`
		)
		table.insert(doors, {
			a = a.id,
			b = b.id,
			axis = axis,
			at = at,
			line = coordinate,
			width = width,
			height = MapLayout.DOOR_HEIGHT,
			y = a.y,
		})
	end

	-- Floors, ceilings and roofs, with stair openings cut out.
	local function slab(room: Room, area: Rect, top: number, color: string, material: string)
		local pieces: { Rect } = { area }
		for _, stair in STAIRS do
			if stair.y + STORY == top then
				local nextPieces: { Rect } = {}
				for _, piece in pieces do
					for _, part in subtract(piece, stairRect(stair)) do
						table.insert(nextPieces, part)
					end
				end
				pieces = nextPieces
			end
		end
		for _, p in pieces do
			local x, z, sx, sz = (p.x0 + p.x1) / 2, (p.z0 + p.z1) / 2, p.x1 - p.x0, p.z1 - p.z0
			box(x, top - 0.5, z, sx, 1, sz, "slab", color, material, room.id)
			-- Plaster on the underside, for the room below.
			if top > 0 then
				box(x, top - 1.05, z, sx, 0.1, sz, "trim", "ceiling", "Plaster", room.id)
			end
		end
	end
	for _, room in rooms do
		local area: Rect = { x0 = room.x0, x1 = room.x1, z0 = room.z0, z1 = room.z1 }
		slab(room, area, room.y, "floor_" .. room.theme, FLOORS[room.theme])
		if room.floor == "Upper" or room.sealed then
			slab(room, area, room.y + STORY, "roof", "Slate")
		else
			-- Roof whatever part of a ground room has no upper room above it.
			local open: { Rect } = { area }
			for _, other in rooms do
				if other.floor == "Upper" then
					local nextOpen: { Rect } = {}
					for _, piece in open do
						for _, part in subtract(piece, other) do
							table.insert(nextOpen, part)
						end
					end
					open = nextOpen
				end
			end
			for _, piece in open do
				slab(room, piece, room.y + STORY, "roof", "Slate")
			end
		end
	end
	-- Walls: merge every room side into runs, then cut the door openings.
	local runs: { [string]: { floor: string, axis: string, line: number, spans: { { number } } } } = {}
	local order: { string } = {}
	local panels: { Panel } = {}
	local panelsOn: { [string]: { Panel } } = {} -- by run key, in order
	local function roomBeside(floor: string, axis: string, along: number, across: number): Room?
		local x, z = if axis == "x" then along else across, if axis == "x" then across else along
		for _, room in rooms do
			if room.floor == floor and x > room.x0 and x < room.x1 and z > room.z0 and z < room.z1 then
				return room
			end
		end
		return nil
	end
	-- The two rooms a stretch of wall separates, or nil if it must stay: outside walls, the sealed room
	-- and anything beside a staircase.
	local function separates(
		floor: string,
		axis: string,
		coordinate: number,
		lo: number,
		hi: number
	): (Room?, Room?)
		local middle = (lo + hi) / 2
		local a = roomBeside(floor, axis, middle, coordinate - 1.5)
		local b = roomBeside(floor, axis, middle, coordinate + 1.5)
		if not a or not b or a.sealed or b.sealed then
			return nil, nil
		end
		local strip: Rect = if axis == "x"
			then { x0 = lo, x1 = hi, z0 = coordinate, z1 = coordinate }
			else { x0 = coordinate, x1 = coordinate, z0 = lo, z1 = hi }
		local y = FLOOR_Y[floor]
		for _, stair in STAIRS do
			if (stair.y == y or stair.y + STORY == y) and overlaps(strip, stairRect(stair), STAIR_MARGIN) then
				return nil, nil
			end
		end
		return a, b
	end
	local function addSide(room: Room, axis: string, coordinate: number, lo: number, hi: number)
		local key = `{room.floor}|{axis}|{coordinate}`
		if not runs[key] then
			runs[key] = { floor = room.floor, axis = axis, line = coordinate, spans = {} }
			table.insert(order, key)
		end
		table.insert(runs[key].spans, { lo, hi })
	end
	for _, room in rooms do
		addSide(room, "x", room.z0, room.x0, room.x1)
		addSide(room, "x", room.z1, room.x0, room.x1)
		addSide(room, "z", room.x0, room.z0, room.z1)
		addSide(room, "z", room.x1, room.z0, room.z1)
	end
	for _, key in order do
		local run = runs[key]
		table.sort(run.spans, function(p: { number }, q: { number })
			return p[1] < q[1]
		end)
		local merged: { { number } } = {}
		for _, span in run.spans do
			local last = merged[#merged]
			if last and span[1] <= last[2] then
				last[2] = math.max(last[2], span[2])
			else
				table.insert(merged, { span[1], span[2] })
			end
		end
		local y = FLOOR_Y[run.floor]
		local cuts: { Door } = {}
		for _, door in doors do
			if door.y == y and door.axis == run.axis and door.line == run.line then
				table.insert(cuts, door)
			end
		end
		table.sort(cuts, function(p: Door, q: Door)
			return p.at < q.at
		end)
		local function wall(lo: number, hi: number, bottom: number, top: number)
			if hi - lo < 0.05 then
				return
			end
			local mid, middle = (lo + hi) / 2, y + (bottom + top) / 2
			local color, material =
				"wall_" .. run.floor, if run.floor == "Basement" then "Brick" else "Plaster"
			if run.axis == "x" then
				box(mid, middle, run.line, hi - lo, top - bottom, WALL, "wall", color, material)
			else
				box(run.line, middle, mid, WALL, top - bottom, hi - lo, "wall", color, material)
			end
		end
		-- Fills one solid stretch: breakable panels where it divides two rooms, plain wall elsewhere.
		panelsOn[key] = {}
		local function stretch(lo: number, hi: number, from: number, to: number)
			local cutsAt = { from, to }
			for _, room in rooms do
				if room.floor == run.floor then
					local near, far = room.z0, room.z1
					local ends = { room.x0, room.x1 }
					if run.axis == "z" then
						near, far, ends = room.x0, room.x1, { room.z0, room.z1 }
					end
					if near == run.line or far == run.line then
						for _, at in ends do
							if at > from + 0.05 and at < to - 0.05 and not table.find(cutsAt, at) then
								table.insert(cutsAt, at)
							end
						end
					end
				end
			end
			table.sort(cutsAt)
			for index = 1, #cutsAt - 1 do
				local c0, c1 = cutsAt[index], cutsAt[index + 1]
				local first, last = index == 1, index == #cutsAt - 1
				local a, b = separates(run.floor, run.axis, run.line, c0, c1)
				if not a or not b then
					wall(if first then lo else c0, if last then hi else c1, 0, CEILING)
					continue
				end
				local count = math.max(1, math.floor((c1 - c0) / PANEL + 0.5))
				for piece = 1, count do
					local p0, p1 = c0 + (c1 - c0) * (piece - 1) / count, c0 + (c1 - c0) * piece / count
					local panel: Panel = {
						id = `W{#panels + 1}`,
						floor = run.floor,
						axis = run.axis,
						line = run.line,
						lo = p0,
						hi = p1,
						y = y,
						a = a.id,
						b = b.id,
					}
					table.insert(panels, panel)
					table.insert(panelsOn[key], panel)
					group = panel.id
					wall(
						if first and piece == 1 then lo else p0,
						if last and piece == count then hi else p1,
						0,
						CEILING
					)
					group = nil
				end
			end
		end
		for _, span in merged do
			local cursor = span[1] - WALL / 2
			for _, door in cuts do
				local lo, hi = door.at - door.width / 2, door.at + door.width / 2
				if lo > span[1] and hi < span[2] then
					stretch(cursor, lo, math.max(cursor, span[1]), lo)
					wall(lo, hi, door.height, CEILING)
					cursor = hi
				end
			end
			stretch(cursor, span[2] + WALL / 2, math.max(cursor, span[1]), span[2])
		end
	end

	-- The shell: every wall with nothing behind it, every roof, and the ground.
	for _, item in boxes do
		if item.kind == "slab" then
			item.shell = item.color == "roof" or item.y < 0
		elseif item.kind == "wall" and not item.group then
			local along, floor = item.sx > item.sz, if item.y > STORY then "Upper" else "Ground"
			local dx, dz = if along then 0 else 1.5, if along then 1.5 else 0
			item.shell = false
			for _, side in { -1, 1 } do
				local held = false
				for _, room in rooms do
					local x, z = item.x + dx * side, item.z + dz * side
					if
						room.floor == floor
						and x > room.x0
						and x < room.x1
						and z > room.z0
						and z < room.z1
					then
						held = true
					end
				end
				item.shell = item.shell or not held
			end
		end
	end

	-- Room outlines (floor line, ceiling line, corners), wainscot and door frames.
	local INSET = WALL / 2 + 0.04
	for _, room in rooms do
		local bottom, top = room.y + 0.05, room.y + CEILING - 0.05
		for _, side in
			{
				{ axis = "x", line = room.z0, dir = 1, lo = room.x0, hi = room.x1 },
				{ axis = "x", line = room.z1, dir = -1, lo = room.x0, hi = room.x1 },
				{ axis = "z", line = room.x0, dir = 1, lo = room.z0, hi = room.z1 },
				{ axis = "z", line = room.x1, dir = -1, lo = room.z0, hi = room.z1 },
			}
		do
			local face = side.line + side.dir * INSET
			local lo, hi = side.lo + INSET, side.hi - INSET
			local function level(y: number, from: number, to: number)
				if side.axis == "x" then
					line("x", from, to, y, face, room.id)
				else
					line("z", from, to, face, y, room.id)
				end
			end
			-- Decoration on this wall: along, height, distance out, length, tall, thick.
			local function fix(
				along: number,
				y: number,
				out: number,
				length: number,
				tall: number,
				thick: number,
				color: string,
				material: string
			)
				local at = side.line + side.dir * (WALL / 2 + out)
				if side.axis == "x" then
					box(along, y, at, length, tall, thick, "trim", color, material, room.id)
				else
					box(at, y, along, thick, tall, length, "trim", color, material, room.id)
				end
			end
			local mine: { Panel } = {}
			for _, panel in panelsOn[`{room.floor}|{side.axis}|{side.line}`] do
				if panel.hi > side.lo and panel.lo < side.hi then
					table.insert(mine, panel)
				end
			end
			local function panelEnding(at: number, which: string): string?
				for _, panel in mine do
					if math.abs((panel :: any)[which] - at) < 0.01 then
						return panel.id
					end
				end
				return nil
			end
			-- Runs fn over from..to, split so that whatever sits on a panel goes with it.
			local function perPanel(from: number, to: number, fn: (number, number) -> ())
				local cursor = from
				for _, panel in mine do
					local a, b = math.max(panel.lo, cursor), math.min(panel.hi, to)
					if b - a > 0.01 then
						if a - cursor > 0.01 then
							fn(cursor, a)
						end
						group = panel.id
						fn(a, b)
						group = nil
						cursor = b
					end
				end
				if to - cursor > 0.01 then
					fn(cursor, to)
				end
			end
			local function upright(at: number, y0: number, y1: number)
				if side.axis == "x" then
					line("y", y0, y1, at, face, room.id)
				else
					line("y", y0, y1, face, at, room.id)
				end
			end
			perPanel(lo, hi, function(from, to)
				level(top, from, to)
				if not room.sealed then
					-- A moulding where the wall meets the ceiling.
					fix(
						(from + to) / 2,
						room.y + CEILING - 0.31,
						0.15,
						to - from,
						0.46,
						0.3,
						"darkwood",
						"Wood"
					)
				end
			end)
			local openings: { Door } = {}
			for _, door in doors do
				if
					door.axis == side.axis
					and door.line == side.line
					and (door.a == room.id or door.b == room.id)
				then
					table.insert(openings, door)
				end
			end
			table.sort(openings, function(p: Door, q: Door)
				return p.at < q.at
			end)
			local cursor = lo
			local function skirting(from: number, to: number)
				level(bottom, from, to)
				if to - from > 0.1 and not room.sealed then
					local middle, length = (from + to) / 2, to - from
					fix(middle, room.y + 1.9, 0.1, length, 3.8, 0.2, "panel_" .. room.theme, "Wood")
					fix(middle, room.y + 3.85, 0.12, length, 0.25, 0.24, "darkwood", "Wood")
					fix(middle, room.y + 0.3, 0.115, length, 0.6, 0.23, "darkwood", "Wood")
					-- Corridors are panelled: low raised fields between stiles, never as tall as a door.
					if room.corridor and length > 2.4 then
						local fields = math.max(1, math.floor(length / 4))
						for index = 1, fields do
							local at = from + length * (index - 0.5) / fields
							fix(at, room.y + 2.15, 0.13, length / fields - 0.9, 2.3, 0.26, "smoke", "Wood")
						end
					elseif (room.theme == "wood" or room.theme == "red") and length > 3.4 then
						local fields = math.max(1, math.floor(length / 6))
						for index = 1, fields do
							local at = from + length * (index - 0.5) / fields
							fix(
								at,
								room.y + 2.15,
								0.125,
								length / fields - 1.1,
								2.2,
								0.25,
								if room.theme == "wood" then "walnut2" else "panel_red2",
								"Wood"
							)
						end
					end
				end
			end
			local function baseboard(from: number, to: number)
				perPanel(from, to, skirting)
			end
			-- The raw wall ends that appear when a panel is gone.
			for _, panel in mine do
				for _, spec in { { panel.lo, "hi" }, { panel.hi, "lo" } } do
					local at, facing = spec[1] :: number, spec[2] :: string
					local neighbour = panelEnding(at, facing)
					local bottomEnd = room.y
					for _, door in openings do
						if math.abs(math.abs(door.at - at) - door.width / 2) < 0.01 then
							bottomEnd = room.y + door.height
						end
					end
					if not neighbour then
						jamb = { panel.id }
						upright(at, bottomEnd, top)
					elseif facing == "lo" then -- shared by two panels: draw it once
						jamb = { panel.id, neighbour }
						upright(at, bottomEnd, top)
					end
					jamb = nil
				end
			end
			for _, door in openings do
				local a, b = door.at - door.width / 2, door.at + door.width / 2
				baseboard(cursor, a)
				cursor = b
				local before, after = panelEnding(a, "hi"), panelEnding(b, "lo")
				for index, edge in { a, b } do
					group = if index == 1 then before else after
					upright(edge, room.y, room.y + door.height)
				end
				group = nil
				level(room.y + door.height, a, b)
				for index, edge in { a - 0.35, b + 0.35 } do
					group = if index == 1 then before else after
					fix(edge, room.y + door.height / 2, 0.15, 0.7, door.height, 0.3, "darkwood", "Wood")
					if not room.sealed then
						fix(edge, room.y + door.height + 0.35, 0.21, 0.86, 0.86, 0.42, "walnut", "Wood")
					end
				end
				group = nil
				fix(
					door.at,
					room.y + door.height + 0.35,
					0.17,
					door.width + 1.8,
					0.7,
					0.34,
					"darkwood",
					"Wood"
				)
			end
			baseboard(cursor, hi)
			-- Tall moonlit windows on walls that face outside.
			if room.floor ~= "Basement" and not room.corridor and not room.sealed then
				local outside = side.line - side.dir * 2
				local middle = (side.lo + side.hi) / 2
				local exterior = true
				for _, other in rooms do
					if other.floor == room.floor then
						local x, z =
							if side.axis == "x" then middle else outside,
							if side.axis == "x" then outside else middle
						if x > other.x0 and x < other.x1 and z > other.z0 and z < other.z1 then
							exterior = false
						end
					end
				end
				if exterior then
					local count = math.floor((side.hi - side.lo) / 13)
					for index = 1, count do
						local at = side.lo + (side.hi - side.lo) * (index - 0.5) / count
						local y = room.y + 9
						fix(at, y, 0.06, 4, 8, 0.12, "moon", "Glass")
						for _, offset in { -2, 2 } do
							fix(at + offset, y, 0.15, 0.4, 8.4, 0.3, "wood", "Wood")
							fix(at, y + offset * 2, 0.16, 4.4, 0.4, 0.32, "wood", "Wood")
						end
						fix(at, y, 0.1, 0.16, 8, 0.2, "wood", "Wood")
						for _, offset in { -1.35, 1.35 } do
							fix(at, y + offset, 0.09, 4, 0.16, 0.18, "wood", "Wood")
						end
					end
				end
			end
		end
		for _, x in { room.x0 + INSET, room.x1 - INSET } do
			for _, z in { room.z0 + INSET, room.z1 - INSET } do
				line("y", bottom, top, x, z, room.id)
			end
		end
	end

	-- Worn boards under every doorway, and seams that run the long way of each corridor.
	for _, door in doors do
		if not byId[door.a].sealed and not byId[door.b].sealed then
			local along, across = door.width - 0.1, WALL + 0.5
			local x, z =
				if door.axis == "x" then door.at else door.line,
				if door.axis == "x" then door.line else door.at
			local sx, sz =
				if door.axis == "x" then along else across, if door.axis == "x" then across else along
			box(x, door.y + 0.02, z, sx, 0.04, sz, "trim", "worn", "Wood", door.a)
		end
	end
	for _, room in rooms do
		if room.corridor then
			local wide, long = room.z1 - room.z0, room.x1 - room.x0
			local alongX = long >= wide
			if not alongX then
				wide, long = long, wide
			end
			local x, z = (room.x0 + room.x1) / 2, (room.z0 + room.z1) / 2
			local area = { x0 = room.x0, x1 = room.x1, z0 = room.z0, z1 = room.z1 }
			local open = true -- no seam across a stairwell
			for _, stair in STAIRS do
				if stair.y == room.y or stair.y + STORY == room.y then
					open = open and not overlaps(area, stairRect(stair), 0)
				end
			end
			for _, side in if open then { -1, 1 } else {} do
				local off = side * (wide / 2 - 1.6)
				if alongX then
					box(
						x,
						room.y + 0.015,
						z + off,
						long - 1.4,
						0.03,
						0.35,
						"trim",
						"darkwood",
						"Wood",
						room.id
					)
				else
					box(
						x + off,
						room.y + 0.015,
						z,
						0.35,
						0.03,
						long - 1.4,
						"trim",
						"darkwood",
						"Wood",
						room.id
					)
				end
			end
		end
	end

	-- Laid floors, a rug, and beams under the ceiling. All of it is part of the house: flat, never in the
	-- way, and nothing that can be broken or burnt.
	for _, room in rooms do
		if room.corridor or room.sealed then
			continue
		end
		local w, d = room.x1 - room.x0, room.z1 - room.z0
		local cx, cz = (room.x0 + room.x1) / 2, (room.z0 + room.z1) / 2
		local function clearOf(x: number, z: number, sx: number, sz: number, above: boolean): boolean
			for _, stair in STAIRS do
				local level = if above then stair.y else stair.y + STORY
				if
					(level == room.y or stair.y == room.y)
					and overlaps(
						{ x0 = x - sx / 2, x1 = x + sx / 2, z0 = z - sz / 2, z1 = z + sz / 2 },
						stairRect(stair),
						0.6
					)
				then
					return false
				end
			end
			return true
		end
		local function lay(
			x: number,
			z: number,
			sx: number,
			sz: number,
			thick: number,
			color: string,
			material: string
		)
			if clearOf(x, z, sx, sz, false) then
				box(x, room.y + thick / 2, z, sx, thick, sz, "trim", color, material, room.id)
			end
		end
		local band, bandMaterial = "darkwood", "Wood"
		if room.theme == "red" then
			band, bandMaterial = "curtain2", "Carpet"
		elseif room.theme == "stone" then
			band, bandMaterial = "slate", "CeramicTiles"
		end
		for _, side in { -1, 1 } do
			lay(cx, cz + side * (d / 2 - 1.7), w - 3, 0.4, 0.03, band, bandMaterial)
			lay(cx + side * (w / 2 - 1.7), cz, 0.4, d - 3.8, 0.03, band, bandMaterial)
		end
		if room.theme == "stone" then
			-- Every other slab is a darker one.
			local cell = 5
			local nx, nz = math.floor((w - 5) / cell), math.floor((d - 5) / cell)
			for ix = 1, nx do
				for iz = 1, nz do
					if (ix + iz) % 2 == 0 then
						lay(
							cx + (ix - (nx + 1) / 2) * cell,
							cz + (iz - (nz + 1) / 2) * cell,
							cell - 0.08,
							cell - 0.08,
							0.024,
							"tile_dark",
							"CeramicTiles"
						)
					end
				end
			end
		elseif room.theme ~= "red" then
			-- A woven rug: border, field, and a lighter line between them.
			local rw, rd = math.min(w * 0.56, 22), math.min(d * 0.56, 22)
			local field = if room.theme == "blue" then "rug_blue" else "rug_green"
			lay(cx, cz, rw, rd, 0.04, "rug_edge", "Carpet")
			lay(cx, cz, rw - 1.2, rd - 1.2, 0.055, "rug_line", "Carpet")
			lay(cx, cz, rw - 1.6, rd - 1.6, 0.07, field, "Carpet")
		end
		if room.theme == "wood" or room.theme == "blue" then
			local alongX = w >= d
			local long, wide = math.max(w, d), math.min(w, d)
			local count = math.floor(long / 9)
			for index = 1, count do
				local off = (index - 0.5 - count / 2) * long / count
				local x, z = if alongX then cx + off else cx, if alongX then cz else cz + off
				local sx, sz = if alongX then 0.7 else wide - 1, if alongX then wide - 1 else 0.7
				-- Never through a lamp.
				local lamps = math.max(1, math.floor(long / 26 + 0.5))
				for lamp = 1, lamps do
					if math.abs(off - (long * (lamp - 0.5) / lamps - long / 2)) < 1.4 then
						sx = 0
					end
				end
				if sx > 0 and clearOf(x, z, sx, sz, true) then
					box(x, room.y + CEILING - 0.36, z, sx, 0.56, sz, "trim", "darkwood", "Wood", room.id)
				end
			end
		end
	end

	-- What each wing is known by. Flat against a wall, behind the furniture, and gone with its panel.
	for _, room in rooms do
		if room.id == "library" or room.id == "study" then
			local made = 0
			for _, panel in panels do
				local mine = panel.a == room.id or panel.b == room.id
				local clear = panel.hi - panel.lo > 5.2
				local at = (panel.lo + panel.hi) / 2
				for _, door in doors do
					if
						door.axis == panel.axis
						and door.line == panel.line
						and math.abs(door.at - at) < (door.width + panel.hi - panel.lo) / 2 + 0.4
					then
						clear = false
					end
				end
				if mine and clear and panel.y == room.y and made < 4 then
					made += 1
					local inside = if panel.axis == "x"
						then (room.z0 + room.z1) / 2
						else (room.x0 + room.x1) / 2
					local dir = if inside > panel.line then 1 else -1
					group = panel.id
					local function flat(
						along: number,
						y: number,
						out: number,
						length: number,
						tall: number,
						thick: number,
						color: string,
						round: boolean?
					)
						local line_ = panel.line + dir * (WALL / 2 + out)
						local shape = if round then (if panel.axis == "x" then "rollz" else "rollx") else nil
						if panel.axis == "x" then
							box(
								along,
								room.y + y,
								line_,
								length,
								tall,
								thick,
								"trim",
								color,
								"Wood",
								room.id,
								false,
								nil,
								shape
							)
						else
							box(
								line_,
								room.y + y,
								along,
								thick,
								tall,
								length,
								"trim",
								color,
								"Wood",
								room.id,
								false,
								nil,
								shape
							)
						end
					end
					-- An arched bookcase: a round head on a tall case, three shelves of books.
					flat(at, 9.2, 0.1, 4.8, 4.8, 0.2, "darkwood", true)
					flat(at, 6.6, 0.1, 4.8, 5.2, 0.2, "darkwood")
					flat(at, 9.2, 0.13, 4.1, 4.1, 0.26, "black", true)
					flat(at, 6.65, 0.13, 4.1, 5.1, 0.26, "black")
					for shelf = 0, 3 do
						local y = 4.3 + shelf * 1.65
						flat(at, y, 0.2, 4.2, 0.14, 0.4, "wood")
						if shelf < 3 then
							for book = 0, 4 do
								local tall = 1 + ((book * 3 + shelf) % 4) * 0.12
								flat(
									at - 1.6 + book * 0.8,
									y + 0.07 + tall / 2,
									0.17,
									0.72,
									tall,
									0.34,
									`book{(book * 3 + shelf + made) % 8 + 1}`
								)
							end
						end
					end
					group = nil
				end
			end
		end
	end

	-- Stairs: solid steps, plus railings around the opening above.
	for _, stair in STAIRS do
		local run = (stair.to - stair.from) / STEPS
		local width, centre = stair.c1 - stair.c0, (stair.c0 + stair.c1) / 2
		local rise = STORY / STEPS
		for step = 1, STEPS do
			local near = stair.from + run * (step - 1)
			local middle = near + run / 2
			local height = rise * step
			if stair.axis == "x" then
				box(
					middle,
					stair.y + height / 2,
					centre,
					math.abs(run),
					height,
					width,
					"stair",
					"wood",
					"WoodPlanks",
					stair.lower
				)
				line("z", stair.c0, stair.c1, near, stair.y + height, stair.lower)
			else
				box(
					centre,
					stair.y + height / 2,
					middle,
					width,
					height,
					math.abs(run),
					"stair",
					"wood",
					"WoodPlanks",
					stair.lower
				)
				line("x", stair.c0, stair.c1, stair.y + height, near, stair.lower)
			end
			-- A lighter, worn edge on every step. It lies in the tread, so there is no lip to catch a foot.
			local nose = near + (if run > 0 then 0.16 else -0.16)
			local top = stair.y + height
			local edgeColor = if step == 1 or step == STEPS then "landing" else "worn"
			if stair.axis == "x" then
				box(
					nose,
					top - 0.04,
					centre,
					0.36,
					0.12,
					width - 0.02,
					"trim",
					edgeColor,
					"Wood",
					stair.lower
				)
			else
				box(
					centre,
					top - 0.04,
					nose,
					width - 0.02,
					0.12,
					0.36,
					"trim",
					edgeColor,
					"Wood",
					stair.lower
				)
			end
			for _, side in { stair.c0, stair.c1 } do
				local lo, hi = math.min(near, near + run), math.max(near, near + run)
				if stair.axis == "x" then
					line("x", lo, hi, stair.y + height, side, stair.lower)
					line("y", stair.y + height - rise, stair.y + height, near, side, stair.lower)
				else
					line("z", lo, hi, side, stair.y + height, stair.lower)
					line("y", stair.y + height - rise, stair.y + height, side, near, stair.lower)
				end
			end
		end
		local hole, floorY = stairRect(stair), stair.y + STORY
		local function rail(x0: number, x1: number, z0: number, z1: number)
			local x, z, sx, sz = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
			box(x, floorY + 1.9, z, sx, 3.8, sz, "rail", "darkwood", "Wood", stair.upper)
			outline(x, floorY + 1.9, z, sx, 3.8, sz, stair.upper)
			-- Brushed metal along the top, and posts at the ends.
			box(x, floorY + 3.86, z, sx + 0.16, 0.14, sz + 0.16, "trim", "steel2", "Metal", stair.upper)
			for _, end_ in { -1, 1 } do
				local px = if sx > sz then x + end_ * (sx / 2 - 0.25) else x
				local pz = if sx > sz then z else z + end_ * (sz / 2 - 0.25)
				box(px, floorY + 2.05, pz, 0.66, 4.1, 0.66, "trim", "steel", "Metal", stair.upper)
			end
		end
		local T = 0.5
		if stair.axis == "x" then
			rail(hole.x0 - T, hole.x1, hole.z0 - T, hole.z0)
			rail(hole.x0 - T, hole.x1, hole.z1, hole.z1 + T)
			if stair.from < stair.to then
				rail(hole.x0 - T, hole.x0, hole.z0, hole.z1)
			else
				rail(hole.x1, hole.x1 + T, hole.z0, hole.z1)
			end
		else
			rail(hole.x0 - T, hole.x0, hole.z0, hole.z1)
			rail(hole.x1, hole.x1 + T, hole.z0, hole.z1)
			if stair.from < stair.to then
				rail(hole.x0 - T, hole.x1 + T, hole.z0 - T, hole.z0)
			else
				rail(hole.x0 - T, hole.x1 + T, hole.z1, hole.z1 + T)
			end
		end
	end

	-- Keep-clear areas: door approaches, stairs, spawn points.
	local clear: { [string]: { Rect } } = {}
	for _, room in rooms do
		clear[room.id] = {}
	end
	for _, door in doors do
		for _, id in { door.a, door.b } do
			local half, depth = door.width / 2 + 1, 4.5
			if door.axis == "x" then
				table.insert(clear[id], {
					x0 = door.at - half,
					x1 = door.at + half,
					z0 = door.line - depth,
					z1 = door.line + depth,
				})
			else
				table.insert(clear[id], {
					x0 = door.line - depth,
					x1 = door.line + depth,
					z0 = door.at - half,
					z1 = door.at + half,
				})
			end
		end
	end
	for _, stair in STAIRS do
		local rect = stairRect(stair)
		local margin = 7
		for _, id in { stair.lower, stair.upper } do
			if stair.axis == "x" then
				table.insert(
					clear[id],
					{ x0 = rect.x0 - margin, x1 = rect.x1 + margin, z0 = rect.z0, z1 = rect.z1 }
				)
			else
				table.insert(
					clear[id],
					{ x0 = rect.x0, x1 = rect.x1, z0 = rect.z0 - margin, z1 = rect.z1 + margin }
				)
			end
		end
	end
	local function spot(id: string): Spot
		local room = byId[id]
		return {
			x = (room.x0 + room.x1) / 2,
			y = room.y,
			z = (room.z0 + room.z1) / 2,
			room = id,
			wing = room.wing,
		}
	end
	local hiderSpawns: { Spot } = {}
	for _, id in variant.hiderRooms :: { string } do
		local s = spot(id)
		table.insert(hiderSpawns, s)
		table.insert(clear[id], { x0 = s.x - 2.5, x1 = s.x + 2.5, z0 = s.z - 2.5, z1 = s.z + 2.5 })
	end
	local seekerSpawn, holdingSpawn = spot(variant.seekerRoom), spot("holding")
	table.insert(
		clear[variant.seekerRoom],
		{ x0 = seekerSpawn.x - 3, x1 = seekerSpawn.x + 3, z0 = seekerSpawn.z - 3, z1 = seekerSpawn.z + 3 }
	)

	-- Props. GAP keeps every walkway wide enough that an avatar cannot get wedged.
	local GAP = 3.4
	local skipped, props = 0, 0
	local cover: { Cover } = {}
	for roomIndex, room in rooms do
		local random = newRandom(7919 * roomIndex + 104729)
		local placed: { Rect } = {}
		local groupOf: { [Rect]: string } = {} -- the number of each piece that can be broken
		local function fits(rect: Rect): boolean
			for _, area in clear[room.id] do
				if overlaps(rect, area, 0) then
					return false
				end
			end
			for _, other in placed do
				if overlaps(rect, other, GAP) then
					return false
				end
			end
			return true
		end
		local function place(name: string, x: number, z: number, turn: number)
			local prefab = Furniture[name]
			local quarter = turn % 2 == 1
			local w, d = if quarter then prefab.d else prefab.w, if quarter then prefab.w else prefab.d
			local rect = { x0 = x - w / 2, x1 = x + w / 2, z0 = z - d / 2, z1 = z + d / 2 }
			if not fits(rect) then
				return false
			end
			props += 1
			group = if PROTECTED_PROPS[name] then nil else `P{props}`
			table.insert(placed, rect)
			if group then
				groupOf[rect] = group
			end
			local cloth = CLOTH[room.theme]
			for index, part in prefab.parts do
				local px, pz = part.x, part.z
				-- turn 0 faces +z, 1 faces +x, 2 faces -z, 3 faces -x
				local ox, oz
				if turn == 0 then
					ox, oz = px, pz
				elseif turn == 1 then
					ox, oz = pz, -px
				elseif turn == 2 then
					ox, oz = -px, -pz
				else
					ox, oz = -pz, px
				end
				local sx, sz = if quarter then part.sz else part.sx, if quarter then part.sx else part.sz
				local leaf, tilt = string.match(part.shape or "", "^leaf:(-?%d+):(-?%d+)$")
				if leaf then -- a leaf turns with the plant, at whatever angle it hangs
					sx, sz = part.sx, part.sz
				end
				local cy = room.y + part.y + part.sy / 2
				local color = part.color :: string
				local shape = part.shape
				if leaf then
					shape = `leaf:{tonumber(leaf) :: number + turn * 90}:{tilt}`
				end
				if color == "book" then
					color = `book{(index * 7 + props * 3) % 8 + 1}`
				elseif color == "art" then
					color = `art{(index * 7 + props * 3) % 5 + 1}`
				elseif cloth and cloth[color] then
					color = cloth[color]
				end
				if quarter and shape == "rollx" then
					shape = "rollz"
				elseif quarter and shape == "rollz" then
					shape = "rollx"
				end
				local kind = if part.mode == "detail" then "trim" else "prop"
				local lined = part.mode == "outlined"
				box(
					x + ox,
					cy,
					z + oz,
					sx,
					part.sy,
					sz,
					kind,
					color,
					part.material,
					room.id,
					lined,
					name,
					shape
				)
				if lined and shape == "cylinder" then
					outlineRound(x + ox, cy, z + oz, sx, part.sy, room.id)
				elseif lined then
					outline(x + ox, cy, z + oz, sx, part.sy, sz, room.id)
				end
			end
			group = nil
			return true
		end
		local cx, cz = (room.x0 + room.x1) / 2, (room.z0 + room.z1) / 2
		for token in string.gmatch(room.props, "%S+") do
			local fixed, fx, fz = string.match(token, "^@(%a+):(-?%d+):(-?%d+)$")
			if fixed then
				assert(
					place(fixed, cx + tonumber(fx) :: number, cz + tonumber(fz) :: number, 0),
					`fixed prop blocked in {room.id}: {token}`
				)
				continue
			end
			local name, countText = string.match(token, "^(%a+)%*?(%d*)$")
			assert(name and Furniture[name], `unknown prop {token}`)
			local prefab = Furniture[name]
			for _ = 1, tonumber(countText) or 1 do
				local done = false
				for _ = 1, 120 do
					local turn = math.floor(random() * 4)
					local quarter = turn % 2 == 1
					local w, d =
						if quarter then prefab.d else prefab.w, if quarter then prefab.w else prefab.d
					-- Free-standing props stay a walkway's width off the wall, leaving cover behind them.
					local margin = if prefab.wall then WALL / 2 + 0.25 else WALL / 2 + GAP + 0.2
					local x0, x1 = room.x0 + margin + w / 2, room.x1 - margin - w / 2
					local z0, z1 = room.z0 + margin + d / 2, room.z1 - margin - d / 2
					if x1 < x0 or z1 < z0 then
						continue
					end
					local x, z = x0 + (x1 - x0) * random(), z0 + (z1 - z0) * random()
					if prefab.wall then
						if turn == 0 then
							z = z0
						elseif turn == 1 then
							x = x0
						elseif turn == 2 then
							z = z1
						else
							x = x1
						end
						-- Wall props also need a walkway, not a sliver, between their end and a corner.
						if quarter then
							z = math.clamp(z, math.min(z0 + GAP, z1), math.max(z1 - GAP, z0))
						else
							x = math.clamp(x, math.min(x0 + GAP, x1), math.max(x1 - GAP, x0))
						end
					end
					x, z = math.floor(x * 4 + 0.5) / 4, math.floor(z * 4 + 0.5) / 4
					if place(name :: string, x, z, turn) then
						done = true
						break
					end
				end
				if not done then
					skipped += 1
				end
			end
		end
		-- Standing room beside each piece, for bots to hide in and search.
		if not room.sealed then
			for _, rect in placed do
				local x, z = (rect.x0 + rect.x1) / 2, (rect.z0 + rect.z1) / 2
				for _, at in
					{ { rect.x0 - 2, z }, { rect.x1 + 2, z }, { x, rect.z0 - 2 }, { x, rect.z1 + 2 } }
				do
					local spotRect =
						{ x0 = at[1] - 1.4, x1 = at[1] + 1.4, z0 = at[2] - 1.4, z1 = at[2] + 1.4 }
					local free = spotRect.x0 > room.x0 + 0.6
						and spotRect.x1 < room.x1 - 0.6
						and spotRect.z0 > room.z0 + 0.6
						and spotRect.z1 < room.z1 - 0.6
					for _, other in placed do
						free = free and not overlaps(spotRect, other, 0)
					end
					for _, stair in STAIRS do
						if stair.lower == room.id or stair.upper == room.id then
							free = free and not overlaps(spotRect, stairRect(stair), 1)
						end
					end
					if free then
						table.insert(
							cover,
							{ x = at[1], y = room.y, z = at[2], room = room.id, group = groupOf[rect] }
						)
					end
				end
			end
		end
	end

	-- Warm ceiling lamps on a grid.
	local lights: { Light } = {}
	-- The service stair glows amber on both floors.
	local toneOf: { [string]: string } = {}
	for _, stair in STAIRS do
		if stair.id == "back" then
			toneOf[stair.lower], toneOf[stair.upper] = "amber", "amber"
		end
	end
	for _, room in rooms do
		local w, d = room.x1 - room.x0, room.z1 - room.z0
		local nx, nz = math.max(1, math.floor(w / 26 + 0.5)), math.max(1, math.floor(d / 26 + 0.5))
		for ix = 1, nx do
			for iz = 1, nz do
				local x, z = room.x0 + w * (ix - 0.5) / nx, room.z0 + d * (iz - 0.5) / nz
				local overHole = false
				for _, stair in STAIRS do
					if
						stair.y == room.y
						and overlaps({ x0 = x, x1 = x, z0 = z, z1 = z }, stairRect(stair), 1.5)
					then
						overHole = true
					end
				end
				if not overHole then
					table.insert(lights, {
						x = x,
						y = room.y + CEILING - 1.2,
						z = z,
						range = 30,
						room = room.id,
						tone = toneOf[room.id],
					})
				end
			end
		end
	end

	local layout: Layout = {
		variant = variantName,
		rooms = rooms,
		byId = byId,
		doors = doors,
		stairs = STAIRS,
		boxes = boxes,
		edges = edges,
		lights = lights,
		hiderSpawns = hiderSpawns,
		seekerSpawn = seekerSpawn,
		holdingSpawn = holdingSpawn,
		panels = panels,
		cover = cover,
		skippedProps = skipped,
	}
	cache[variantName] = layout
	return layout
end

-- Which room contains a point (nil if none). A small tolerance covers doorways.
function MapLayout.roomAt(layout: Layout, x: number, y: number, z: number): Room?
	for _, room in layout.rooms do
		if
			y >= room.y - 1.5
			and y < room.y + MapLayout.STORY - 1.5
			and x >= room.x0
			and x <= room.x1
			and z >= room.z0
			and z <= room.z1
		then
			return room
		end
	end
	return nil
end

return MapLayout
