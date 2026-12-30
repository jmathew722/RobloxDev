--!strict
-- Every piece of furniture as plain numbers, so the server, the Seeker's view and the offline tests agree.
--   outlined: solid, and the Seeker sees its outline
--   solid:    solid, but too small or too busy to outline
--   detail:   decoration. Never blocks anything and never appears to the Seeker, so it must sit on a solid.
-- Depth runs along z; a wall piece has its back at -z and faces +z. The footprint (w x d) decides placement.

export type Piece = {
	x: number,
	y: number, -- bottom
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: string,
	material: string,
	mode: string,
	shape: string?, -- nil = block, cylinder (upright), rollx, rollz, ball, leaf:<yaw>:<tilt>
}
export type Prefab = { w: number, d: number, wall: boolean, parts: { Piece } }

local Furniture: { [string]: Prefab } = {}

local pieces: { Piece } = {}
local function add(
	mode: string,
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: string,
	material: string,
	shape: string?
)
	table.insert(pieces, {
		x = x,
		y = y,
		z = z,
		sx = sx,
		sy = sy,
		sz = sz,
		color = color,
		material = material,
		mode = mode,
		shape = shape,
	})
end
local function outlined(
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: string,
	material: string,
	shape: string?
)
	add("outlined", x, y, z, sx, sy, sz, color, material, shape)
end
local function solid(
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: string,
	material: string,
	shape: string?
)
	add("solid", x, y, z, sx, sy, sz, color, material, shape)
end
local function detail(
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: string,
	material: string,
	shape: string?
)
	add("detail", x, y, z, sx, sy, sz, color, material, shape)
end
-- Upright round detail: x, bottom, z, diameter, height.
local function post(
	x: number,
	y: number,
	z: number,
	diameter: number,
	height: number,
	color: string,
	material: string
)
	detail(x, y, z, diameter, height, diameter, color, material, "cylinder")
end
local function knob(x: number, y: number, z: number, size: number, color: string)
	detail(x, y, z, size, size, size, color, "Metal", "ball")
end
-- Flat round detail facing the front: x, centre height, z of its back, diameter, thickness.
local function dial(
	x: number,
	y: number,
	z: number,
	diameter: number,
	thickness: number,
	color: string,
	material: string
)
	detail(x, y - diameter / 2, z + thickness / 2, diameter, diameter, thickness, color, material, "rollz")
end
-- A small landscape: sky, far hills, near ground and a low sun. side is which way it faces along z.
local function painting(x: number, y: number, z: number, w: number, h: number, side: number)
	detail(x, y, z, w, h, 0.04, "sky", "Plaster")
	detail(x, y + 0.01, z + side * 0.015, w - 0.02, h * 0.52, 0.04, "hills", "Plaster")
	detail(x, y + 0.02, z + side * 0.03, w - 0.04, h * 0.3, 0.04, "art", "Plaster")
	local sun = h * 0.16
	detail(x + w * 0.2, y + h * 0.6, z + side * 0.012, sun, sun, 0.04, "sun", "Plaster", "rollz")
end
local function legs(x: number, z: number, size: number, height: number, color: string)
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			post(a * x, 0, b * z, size, height, color, "Wood")
		end
	end
end
local function define(name: string, w: number, d: number, wall: boolean, build: () -> ())
	pieces = {}
	build()
	Furniture[name] = { w = w, d = d, wall = wall, parts = pieces }
end

-- Rows of books. The builder turns the colour "book" into a different binding for each block.
local function books(
	from: number,
	to: number,
	y: number,
	z: number,
	depth: number,
	room: number,
	seed: number
)
	local x, step = from, seed
	while x < to - 0.5 do
		step = (step * 37 + 11) % 101
		local width = math.min(0.4 + (step % 5) * 0.14, to - x)
		if step % 9 ~= 0 then -- the odd gap
			local height = room * (0.68 + (step % 4) * 0.08)
			detail(x + width / 2, y, z, width - 0.06, height, depth, "book", "Leather")
			if step % 4 == 1 then -- a gilt band across the spine
				detail(x + width / 2, y + height * 0.72, z, width - 0.1, 0.1, depth + 0.03, "brass", "Metal")
			end
		end
		x += width
	end
end

define("pillar", 3, 3, false, function()
	outlined(0, 0, 0, 2.6, 15, 2.6, "marble", "Marble", "cylinder")
	detail(0, 0, 0, 3, 0.8, 3, "marble", "Marble")
	post(0, 0.8, 0, 2.9, 0.4, "plaster", "Marble")
	post(0, 13.4, 0, 2.9, 0.4, "plaster", "Marble")
	detail(0, 13.8, 0, 3, 1.15, 3, "marble", "Marble")
end)

define("bookshelf", 7, 1.8, true, function()
	outlined(0, 0, -0.25, 7, 9.5, 1.3, "darkwood", "Wood")
	for _, x in { -3.3, 3.3 } do
		detail(x, 0, 0.65, 0.4, 9.5, 0.5, "darkwood", "Wood")
	end
	detail(0, 0, 0.6, 6.2, 0.6, 0.4, "wood", "Wood")
	for row = 1, 4 do
		local y = 0.6 + (row - 1) * 2.15
		detail(0, y + 1.95, 0.6, 6.2, 0.2, 0.4, "wood", "Wood")
		books(-3.05, 3.05, y, 0.56, 0.32, 1.9, row * 13)
	end
	detail(0, 9.5, 0.05, 7.3, 0.35, 2, "wood", "Wood")
	detail(0, 9.32, 0.78, 6.9, 0.12, 0.3, "brass", "Metal")
	for _, x in { -3.3, 3.3 } do
		detail(x, 0.01, 0.7, 0.5, 0.5, 0.53, "wood", "Wood")
		detail(x, 8.87, 0.7, 0.5, 0.3, 0.52, "wood", "Wood")
	end
end)

define("stacks", 11, 2, false, function()
	outlined(0, 0, 0, 11, 9.5, 1.1, "darkwood", "Wood")
	for _, side in { -1, 1 } do
		for _, x in { -5.3, 0, 5.3 } do
			detail(x, 0, side * 0.775, 0.4, 9.5, 0.45, "darkwood", "Wood")
		end
		for _, half in { -1, 1 } do
			local middle = half * 2.65
			detail(middle, 0, side * 0.725, 4.9, 0.6, 0.35, "wood", "Wood")
			for row = 1, 4 do
				local y = 0.6 + (row - 1) * 2.15
				detail(middle, y + 1.95, side * 0.725, 4.9, 0.2, 0.35, "wood", "Wood")
				books(
					middle - 2.4,
					middle + 2.4,
					y,
					side * 0.69,
					0.28,
					1.9,
					row * 17 + side * 5 + half * 3 + 20
				)
			end
		end
	end
	detail(0, 9.5, 0, 11.4, 0.4, 2.4, "wood", "Wood")
end)

define("wardrobe", 6.4, 4, true, function()
	solid(0, 0, -1.85, 5.8, 9, 0.3, "darkwood", "Wood")
	outlined(-3.05, 0, 0, 0.3, 9, 4, "darkwood", "Wood")
	outlined(3.05, 0, 0, 0.3, 9, 4, "darkwood", "Wood")
	outlined(0, 9, 0, 6.6, 0.4, 4.2, "wood", "Wood")
	outlined(-1.5, 0, 1.8, 2.8, 9, 0.3, "wood", "Wood")
	detail(0, 9.4, 0, 6.2, 0.3, 3.8, "darkwood", "Wood")
	for _, y in { 0.6, 5 } do
		detail(-1.5, y, 2, 2.2, 3.4, 0.1, "darkwood", "Wood")
		detail(-1.5, y + 0.3, 2.07, 1.6, 2.8, 0.06, "wood", "Wood")
	end
	knob(-0.4, 4.35, 2.05, 0.3, "brass")
	detail(-0.4, 4.2, 1.98, 0.2, 0.6, 0.06, "brass", "Metal")
	for _, y in { 1.2, 4.4, 7.6 } do -- hinges
		detail(-2.86, y, 1.98, 0.16, 0.42, 0.08, "brass", "Metal")
	end
	detail(0, 9.32, 1.98, 6.3, 0.12, 0.34, "wood", "Wood")
	detail(0, 7.9, 0, 5.8, 0.18, 0.18, "brass", "Metal", "rollx")
end)

define("nook", 9, 4.6, true, function()
	outlined(-1.6, 0, 2, 5.8, 11, 0.4, "curtain", "Carpet")
	outlined(0, 11, 2, 9, 0.6, 0.6, "brass", "Metal")
	solid(4.3, 0, 2, 0.4, 11, 0.5, "brass", "Metal", "cylinder")
	for fold = 0, 9 do
		local color = if fold % 2 == 0 then "curtain" else "curtain2"
		post(-4.2 + fold * 0.58, 0.05, 2.12, 0.6, 10.9, color, "Carpet")
	end
	for _, x in { -4.4, 4.4 } do
		knob(x, 10.85, 2, 0.88, "brass")
	end
end)

define("fireplace", 9, 2.4, true, function()
	outlined(0, 0, -0.1, 9, 6.5, 2.2, "stone", "Limestone")
	outlined(0, 6.5, 0.1, 9.6, 0.6, 2.8, "marble", "Marble")
	outlined(0, 7.1, -0.4, 6, 7.85, 1.6, "stone", "Limestone")
	for _, x in { -3.7, 3.7 } do
		detail(x, 0.25, 1.15, 1.2, 6.25, 0.3, "marble", "Marble")
		post(x, 7.1, 0.7, 0.5, 0.2, "brass", "Metal")
		post(x, 7.3, 0.7, 0.2, 1, "cream", "SmoothPlastic")
	end
	detail(0, 0, 1.25, 8.9, 0.25, 0.5, "marble", "Marble")
	detail(0, 0.25, 1.05, 4.6, 3.8, 0.1, "black", "SmoothPlastic")
	detail(0, 6.42, 1.3, 9.2, 0.1, 0.3, "brass", "Metal")
	for _, x in { -3.7, 3.7 } do -- fluting on the pilasters
		for step = -1, 1 do
			detail(x + step * 0.32, 0.9, 1.31, 0.12, 4.8, 0.04, "stone", "Marble")
		end
	end
	detail(0, 4.05, 1.15, 6.2, 0.6, 0.3, "marble", "Marble")
	detail(0, 0.5, 1.2, 3, 0.5, 0.5, "darkwood", "Wood", "rollx")
	detail(0.2, 0.85, 1.15, 2.4, 0.45, 0.45, "wood", "Wood", "rollx")
	detail(-0.2, 0.75, 1.28, 1.8, 0.3, 0.2, "ember", "Neon")
	for bar = -2, 2 do
		post(bar * 0.8, 0.25, 1.42, 0.12, 1.1, "steel", "Metal")
	end
	detail(0, 8.6, 0.5, 4.2, 4.2, 0.2, "brass", "Metal")
	painting(0, 9, 0.6, 3.4, 3.4, 1)
end)

local function tableLamp(x: number, y: number, z: number)
	post(x, y, z, 0.6, 0.15, "brass", "Metal")
	post(x, y + 0.15, z, 0.15, 0.7, "brass", "Metal")
	post(x, y + 0.85, z, 0.95, 0.65, "shade", "SmoothPlastic")
end
local function vase(x: number, y: number, z: number)
	post(x, y, z, 0.6, 0.7, "blueglaze", "SmoothPlastic")
	post(x, y + 0.7, z, 0.35, 0.3, "blueglaze", "SmoothPlastic")
	for _, bloom in { { -0.2, 1, 0.1 }, { 0.2, 1.05, -0.1 }, { 0, 1.25, 0.05 } } do
		detail(x + bloom[1], y + bloom[2], z + bloom[3], 0.42, 0.42, 0.42, "bloom", "Carpet", "ball")
	end
end

define("dresser", 5.5, 2.2, true, function()
	outlined(0, 0.5, -0.05, 5.2, 3.5, 1.9, "wood", "Wood")
	solid(0, 4, 0, 5.5, 0.25, 2.2, "darkwood", "Wood")
	legs(2.35, 0.7, 0.4, 0.5, "darkwood")
	for row = 0, 2 do
		for _, x in { -1.27, 1.27 } do
			detail(x, 0.65 + row * 1.1, 0.95, 2.4, 1, 0.1, "darkwood", "Wood")
			knob(x - 0.5, 1.05 + row * 1.1, 1.02, 0.2, "brass")
			knob(x + 0.5, 1.05 + row * 1.1, 1.02, 0.2, "brass")
		end
	end
	detail(0, 3.94, 1.02, 5.3, 0.1, 0.1, "brass", "Metal")
	detail(0, 4.25, 0.1, 1.5, 0.03, 1.1, "linen", "Carpet")
	tableLamp(-1.8, 4.25, 0)
	vase(1.7, 4.25, 0)
end)

define("counter", 9, 2.6, true, function()
	outlined(0, 0, -0.15, 9, 3.3, 2.3, "cabinet", "Wood")
	outlined(0, 3.3, 0, 9, 0.35, 2.6, "marble", "Marble")
	detail(0, 0, 1.02, 8.9, 0.35, 0.04, "black", "SmoothPlastic")
	for index = 0, 3 do
		local x = -3.3 + index * 2.2
		detail(x, 0.5, 1.05, 2, 1.75, 0.1, "cabinet2", "Wood")
		detail(x, 2.4, 1.05, 2, 0.7, 0.1, "cabinet2", "Wood")
		detail(x, 2.7, 1.15, 0.8, 0.12, 0.12, "brass", "Metal", "rollx")
		knob(x + 0.75, 1.3, 1.05, 0.2, "brass")
	end
	detail(-1.8, 3.65, 0, 2.2, 0.05, 1.5, "steel", "Metal")
	detail(-1.8, 3.7, 0, 1.8, 0.03, 1.1, "black", "SmoothPlastic")
	post(-1.8, 3.65, -0.95, 0.16, 1, "steel", "Metal")
	detail(-1.8, 4.55, -0.65, 0.16, 0.16, 0.7, "steel", "Metal", "rollz")
	post(1.4, 3.65, -0.5, 0.6, 0.9, "clay", "Sandstone")
	post(2.2, 3.65, -0.5, 0.5, 0.7, "clay", "Sandstone")
	detail(3.4, 3.65, 0.1, 1.2, 0.12, 0.9, "wood", "Wood")
end)

define("fridge", 3.4, 3, true, function()
	outlined(0, 0, -0.15, 3.4, 8, 2.7, "steel", "Metal")
	detail(0, 0.35, 1.3, 3.2, 4.7, 0.2, "steel2", "Metal")
	detail(0, 5.2, 1.3, 3.2, 2.6, 0.2, "steel2", "Metal")
	post(-1.25, 2.6, 1.5, 0.16, 2, "black", "Metal")
	post(-1.25, 5.6, 1.5, 0.16, 1.4, "black", "Metal")
end)

define("rack", 8, 2.4, true, function()
	outlined(0, 0, -0.45, 8, 8.5, 1.5, "wood", "WoodPlanks")
	for _, x in { -3.8, 3.8 } do
		detail(x, 0, 0.75, 0.4, 8.5, 0.9, "darkwood", "Wood")
	end
	for _, y in { 0.4, 3, 5.6, 8.2 } do
		detail(0, y, 0.7, 7.2, 0.25, 0.8, "darkwood", "Wood")
	end
	for index, item in { { -2.6, 1.5 }, { -0.6, 1.2 }, { 1.8, 1.7 } } do
		detail(item[1], 0.65, 0.7, 1.5, item[2], 0.7, if index == 2 then "linen" else "crate", "WoodPlanks")
	end
	for index = 0, 5 do
		local color = if index % 3 == 0 then "clay" elseif index % 3 == 1 then "bottle" else "cream"
		post(-3 + index * 1.15, 3.25, 0.7, 0.65, 0.9 + (index % 2) * 0.5, color, "SmoothPlastic")
	end
	detail(-2, 5.85, 0.7, 2, 1.4, 0.7, "crate", "WoodPlanks")
	detail(1, 5.85, 0.7, 2.2, 0.5, 0.7, "linen", "Carpet")
	detail(1, 6.35, 0.7, 2, 0.5, 0.65, "fabric", "Carpet")
	post(3, 5.85, 0.7, 0.7, 1.3, "bottle", "Glass")
end)

define("clock", 2.4, 1.8, true, function()
	outlined(0, 0, 0, 2.4, 2.2, 1.8, "darkwood", "Wood")
	outlined(0, 2.2, -0.1, 1.7, 4.6, 1.4, "wood", "Wood")
	outlined(0, 6.8, 0, 2.3, 2.4, 1.7, "darkwood", "Wood")
	detail(0, 9.2, 0, 2.6, 0.3, 1.9, "wood", "Wood")
	knob(0, 9.45, 0, 0.5, "brass")
	dial(0, 8, 0.85, 1.9, 0.08, "brass", "Metal")
	dial(0, 8, 0.93, 1.6, 0.05, "cream", "SmoothPlastic")
	detail(0, 8, 1, 0.1, 0.65, 0.04, "black", "Metal")
	detail(0.22, 7.95, 1.02, 0.45, 0.1, 0.04, "black", "Metal")
	detail(0, 2.7, 0.63, 1.1, 3.6, 0.06, "black", "SmoothPlastic")
	post(0, 3.7, 0.7, 0.08, 2.4, "brass", "Metal")
	dial(0, 3.5, 0.67, 0.7, 0.1, "brass", "Metal")
	detail(0, 0.4, 0.93, 1.7, 1.4, 0.06, "wood", "Wood")
	for _, x in { -1.02, 1.02 } do -- a slim column each side of the face
		post(x, 6.95, 0.86, 0.16, 2.1, "brass", "Metal")
	end
end)

define("desk", 7, 3.4, false, function()
	outlined(0, 3, 0, 7, 0.5, 3.4, "wood", "Wood")
	for _, x in { -2.8, 2.8 } do
		outlined(x, 0, 0, 1.3, 3, 2.9, "darkwood", "Wood")
		for row = 0, 2 do
			detail(x, 0.2 + row * 0.92, 1.5, 1.1, 0.82, 0.1, "wood", "Wood")
			knob(x, 0.52 + row * 0.92, 1.52, 0.18, "brass")
		end
	end
	for _, side in { -1, 1 } do -- a brass line let into the edge
		detail(0, 3.2, side * 1.7, 6.9, 0.08, 0.04, "brass", "Metal")
	end
	detail(0, 3.5, 0.4, 2.8, 0.03, 1.9, "darkwood", "Leather")
	detail(0, 3.51, 0.4, 2.6, 0.045, 1.7, "moss", "Carpet")
	detail(0.1, 3.55, 0.4, 1.1, 0.03, 1.3, "cream", "SmoothPlastic")
	tableLamp(-2.6, 3.5, -0.7)
	detail(2.5, 3.5, -0.5, 1.1, 0.25, 1.4, "book", "Leather")
	detail(2.45, 3.75, -0.5, 1, 0.22, 1.25, "book", "Leather")
	post(1.4, 3.5, -0.9, 0.35, 0.3, "black", "SmoothPlastic")
end)

define("table", 6, 4, false, function()
	outlined(0, 2.8, 0, 6, 0.4, 4, "wood", "Wood")
	outlined(0, 0, 0, 1.2, 2.8, 1.2, "darkwood", "Wood", "cylinder")
	post(0, 0, 0, 2.4, 0.35, "darkwood", "Wood")
	post(0, 2.45, 0, 2, 0.35, "darkwood", "Wood")
	detail(0, 3.2, 0, 5.9, 0.04, 1.4, "curtain", "Carpet")
	for _, side in { -1, 1 } do
		detail(0, 2.72, side * 1.9, 5.6, 0.12, 0.1, "darkwood", "Wood")
	end
	vase(0, 3.24, 0)
	for _, x in { -2, 2 } do
		post(x, 3.24, 0.1, 0.8, 0.08, "cream", "SmoothPlastic")
		post(x, 3.32, 0.1, 0.4, 0.35, "cream", "SmoothPlastic")
	end
end)

define("longtable", 16, 4.6, false, function()
	outlined(0, 3, 0, 16, 0.5, 4.6, "wood", "Wood")
	for _, x in { -5.5, 5.5 } do
		outlined(x, 0, 0, 1.2, 3, 2.8, "darkwood", "Wood")
		detail(x, 0, 0, 1.6, 0.4, 3.6, "darkwood", "Wood")
	end
	detail(0, 0.9, 0, 9.8, 0.5, 0.5, "darkwood", "Wood")
	detail(0, 3.5, 0, 15.9, 0.04, 1.3, "curtain", "Carpet")
	for _, x in { -4.5, 0, 4.5 } do
		post(x, 3.54, 0, 0.7, 0.15, "brass", "Metal")
		post(x, 3.69, 0, 0.16, 0.8, "brass", "Metal")
		detail(x, 4.35, 0, 1.3, 0.14, 0.14, "brass", "Metal", "rollx")
		for _, arm in { -0.58, 0, 0.58 } do
			post(x + arm, 4.49, 0, 0.18, 0.6, "cream", "SmoothPlastic")
		end
	end
	for seat = 0, 4 do
		for _, z in { -1.5, 1.5 } do
			post(-6 + seat * 3, 3.5, z, 1.1, 0.06, "cream", "SmoothPlastic")
			post(-5.1 + seat * 3, 3.5, z * 0.8, 0.3, 0.6, "bottle", "Glass")
		end
	end
end)

define("island", 9, 4, false, function()
	outlined(0, 0, 0, 8.4, 3.4, 3.4, "cabinet", "Wood")
	outlined(0, 3.4, 0, 9, 0.4, 4, "marble", "Marble")
	for _, side in { -1, 1 } do
		for index = 0, 2 do
			local x = -2.75 + index * 2.75
			detail(x, 0.4, side * 1.75, 2.5, 1.75, 0.1, "cabinet2", "Wood")
			detail(x, 2.3, side * 1.75, 2.5, 0.8, 0.1, "cabinet2", "Wood")
			detail(x, 2.65, side * 1.86, 0.9, 0.12, 0.12, "brass", "Metal", "rollx")
		end
	end
	detail(-2.4, 3.8, 0.2, 3, 0.04, 2, "cream", "SmoothPlastic")
	detail(-2.4, 3.84, -0.6, 2.8, 0.25, 0.25, "linen", "SmoothPlastic", "rollx")
	post(2.6, 3.8, 0, 1.4, 0.35, "clay", "Sandstone")
	for _, fruit in { { 2.4, 0.2 }, { 2.85, 0.1 }, { 2.6, -0.25 } } do
		detail(fruit[1], 4, fruit[2], 0.5, 0.5, 0.5, "bloom", "SmoothPlastic", "ball")
	end
end)

local function upholstered(
	width: number,
	arm: number,
	seats: number,
	backTop: number,
	color: string,
	light: string,
	cloth: string
)
	local inner = width - arm * 2
	outlined(0, 0.4, 0, width - 0.1, 1.1, 3.2, color, cloth)
	outlined(0, 1.5, -1.1, inner + 0.3, backTop - 1.5, 0.9, color, cloth)
	for _, side in { -1, 1 } do
		local x = side * (width - arm) / 2
		outlined(x, 1.5, 0, arm, 0.8, 3.2, color, cloth)
		detail(x, 2, 0, arm + 0.15, arm + 0.15, 3.3, color, cloth, "rollz")
		detail(x, 2.15, 1.67, arm - 0.2, arm - 0.2, 0.04, "brass", "Metal", "rollz")
	end
	local size = inner / seats
	for seat = 1, seats do
		local x = -inner / 2 + size * (seat - 0.5)
		detail(x, 1.5, 0.45, size - 0.08, 0.55, 2.3, light, cloth)
		detail(x, 2.1, -0.45, size - 0.12, backTop - 2.5, 0.5, light, cloth)
	end
	detail(0, backTop - 0.25, -1.1, inner + 0.3, 0.6, 0.6, color, cloth, "rollx")
	-- A row of buttons in the back, and a line of brass nails along the front.
	for index = 1, seats * 2 do
		local x = -inner / 2 + inner / (seats * 2) * (index - 0.5)
		detail(x, backTop - 0.95, -0.24, 0.13, 0.13, 0.13, "brass", "Metal", "ball")
	end
	detail(0, 0.46, 1.6, width - 0.3, 0.07, 0.05, "brass", "Metal")
	legs(width / 2 - 0.4, 1.3, 0.4, 0.4, "darkwood")
end
define("sofa", 8, 3.4, false, function()
	upholstered(8, 0.8, 3, 4.6, "fabric", "fabric2", "Carpet")
	detail(-2.6, 2.1, -0.05, 1.1, 1.1, 0.35, "curtain", "Carpet")
end)
define("armchair", 3.8, 3.4, false, function()
	upholstered(3.8, 0.75, 1, 5, "curtain", "curtain2", "Leather")
end)

define("screen", 7, 0.5, false, function()
	outlined(0, 0.3, 0, 7, 7.2, 0.3, "fabric", "Carpet")
	for _, x in { -3.4, -1.13, 1.13, 3.4 } do
		detail(x, 0, 0, 0.22, 7.7, 0.5, "darkwood", "Wood")
	end
	for panel = -1, 1 do
		local x = panel * 2.265
		for _, y in { 0.3, 2.3, 7.3 } do
			detail(x, y, 0, 2.04, 0.22, 0.42, "darkwood", "Wood")
		end
		for _, side in { -1, 1 } do
			detail(x, 3.1, side * 0.17, 1.4, 3.6, 0.04, "fabric2", "Carpet")
			detail(x, 4.4, side * 0.2, 0.9, 0.9, 0.04, "brass", "Metal", "rollz")
		end
	end
end)

define("partition", 14, 1, false, function()
	outlined(0, 0, 0, 14, 10.5, 0.8, "plaster", "Plaster")
	outlined(0, 3.7, 0, 6, 4.4, 1.1, "brass", "Metal")
	detail(0, 10.5, 0, 14.3, 0.4, 1.2, "darkwood", "Wood")
	for _, side in { -1, 1 } do
		detail(0, 0, side * 0.45, 13.9, 1.2, 0.1, "darkwood", "Wood")
		painting(0, 4.1, side * 0.57, 5.2, 3.6, side)
		for _, x in { -5, 5 } do
			detail(x, 4, side * 0.45, 2.4, 3.4, 0.1, "darkwood", "Wood")
			painting(x, 4.3, side * 0.52, 1.8, 2.8, side)
		end
	end
end)

local function crate(x: number, y: number, z: number, sx: number, sy: number, sz: number)
	outlined(x, y, z, sx, sy, sz, "crate", "WoodPlanks")
	local t, out = 0.5, 0.08
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			local px, pz = x + a * (sx / 2 - t / 2 + out), z + b * (sz / 2 - t / 2 + out)
			detail(px, y + 0.01, pz, t, sy + 0.05, t, "wood", "Wood")
		end
		for _, level in { y + 0.02, y + sy - t - 0.02 } do
			detail(x, level, z + a * (sz / 2 + out / 2 - 0.01), sx - t * 2 + 0.16, t, out, "wood", "Wood")
			detail(x + a * (sx / 2 + out / 2 - 0.01), level, z, out, t, sz - t * 2 + 0.16, "wood", "Wood")
		end
	end
end
define("crates", 5.5, 5, false, function()
	crate(-0.3, 0, 0, 4.7, 4.6, 4.8)
	crate(0.2, 4.6, -0.3, 3.5, 3.4, 3.5)
end)

define("barrels", 4, 4, false, function()
	outlined(0, 0, 0, 3.7, 5.6, 3.7, "crate", "Wood", "cylinder")
	post(0, 1.6, 0, 3.95, 2.4, "crate", "Wood")
	for _, hoop in { { 0.4, 3.8 }, { 1.5, 4.03 }, { 3.8, 4.03 }, { 4.9, 3.8 } } do
		post(0, hoop[1], 0, hoop[2], 0.3, "steel", "Metal")
	end
	post(0, 5.6, 0, 3.3, 0.06, "darkwood", "WoodPlanks")
	post(0.8, 5.66, 0, 0.4, 0.1, "wood", "Wood")
	detail(0, 1.05, 1.95, 0.3, 0.3, 0.5, "brass", "Metal", "rollz")
end)

define("boiler", 6, 6, false, function()
	solid(0, 0, 0, 5.9, 0.7, 5.9, "stone", "Limestone")
	outlined(0, 0.7, 0, 5.6, 9.1, 5.6, "steel", "Metal", "cylinder")
	outlined(0, 9.8, 0, 2, 5.15, 2, "steel", "Metal", "cylinder")
	post(0, 9.8, 0, 4.4, 0.5, "steel2", "Metal")
	for _, y in { 1.4, 4.7, 8.6 } do
		post(0, y, 0, 5.8, 0.35, "copper", "Metal")
	end
	dial(0, 3.1, 2.6, 2, 0.3, "black", "Metal")
	detail(0, 2.95, 2.92, 1.1, 0.3, 0.06, "ember", "Neon")
	dial(-0.8, 7, 2.6, 0.9, 0.15, "brass", "Metal")
	dial(-0.8, 7, 2.75, 0.7, 0.04, "cream", "SmoothPlastic")
	dial(0.8, 7, 2.6, 0.9, 0.15, "brass", "Metal")
	dial(0.8, 7, 2.75, 0.7, 0.04, "cream", "SmoothPlastic")
	for _, x in { -2.6, 2.6 } do
		post(x, 0.7, 1.3, 0.4, 7.6, "copper", "Metal")
	end
end)

define("plant", 2.8, 2.8, false, function()
	outlined(0, 0, 0, 2.1, 1.7, 2.1, "clay", "Sandstone", "cylinder")
	post(0, 1.7, 0, 2.4, 0.3, "clay", "Sandstone")
	post(0, 1.9, 0, 2.05, 0.13, "trunk", "Sandstone")
	post(0, 0, 0, 2.3, 0.16, "clay", "Sandstone")
	outlined(0, 2, 0, 2.2, 4.8, 2.2, "leaf", "Grass", "cylinder")
	for index, y in { 2, 3.2, 4.4 } do
		local color = if index % 2 == 0 then "leaf2" else "leaf"
		detail(0, y, 0, 2.75, 2.75, 2.75, color, "Grass", "ball")
	end
	for index = 0, 5 do
		local angle = index * 2.4
		local x, z = math.cos(angle) * 0.85, math.sin(angle) * 0.85
		detail(x, 2.3 + index * 0.72, z, 1.3, 1.3, 1.3, "leaf2", "Grass", "ball")
	end
	-- Long leaves, hanging outwards all the way round.
	for index = 0, 8 do
		local yaw = index * 40
		local out = 0.62 + (index % 3) * 0.06
		local x, z = math.sin(math.rad(yaw)) * out, math.cos(math.rad(yaw)) * out
		local color = if index % 2 == 0 then "leaf" else "leaf2"
		detail(
			x,
			2.7 + (index % 3) * 1.5,
			z,
			0.5,
			0.1,
			1.5,
			color,
			"Carpet",
			`leaf:{yaw}:{24 + (index % 3) * 8}`
		)
	end
end)

define("hedge", 9, 2.4, false, function()
	outlined(0, 0, 0, 9, 1.2, 2.4, "clay", "Brick")
	outlined(0, 1.2, 0, 8.7, 6.3, 2, "leaf", "Grass")
	detail(0, 0.95, 0, 9.2, 0.3, 2.6, "stone", "Limestone")
	for index = 0, 7 do
		local x = -3.8 + index * 1.08
		local color = if index % 2 == 0 then "leaf2" else "leaf"
		detail(x, 6.7, 0, 1.6, 1.6, 1.6, color, "Grass", "ball")
		for _, side in { -1, 1 } do
			local y = 1.6 + ((index * 5 + side + 1) % 7) * 0.65
			detail(x, y, side * 0.5, 1.5, 1.5, 1.5, "leaf2", "Grass", "ball")
		end
	end
end)

define("statue", 3, 3, false, function()
	outlined(0, 0, 0, 2.7, 2.4, 2.7, "marble", "Marble")
	detail(0, 0, 0, 3, 0.45, 3, "plaster", "Marble")
	detail(0, 2.4, 0, 3, 0.25, 3, "plaster", "Marble")
	outlined(0, 2.4, 0, 1.6, 3.1, 1.6, "stone", "Marble", "cylinder")
	outlined(0, 5.5, 0, 1.8, 1.5, 1.1, "stone", "Marble")
	outlined(0, 7, 0, 0.8, 1.2, 0.8, "stone", "Marble", "cylinder")
	post(0, 2.65, 0, 1.95, 0.9, "stone", "Marble")
	detail(0, 7.15, 0, 1.2, 1.2, 1.2, "stone", "Marble", "ball")
	detail(0, 6.35, 0, 2.3, 0.75, 0.75, "stone", "Marble", "rollx")
	for _, x in { -1, 1 } do
		post(x, 4.6, 0.05, 0.5, 2.1, "stone", "Marble")
	end
	detail(0, 1, 1.38, 1.4, 0.7, 0.06, "brass", "Metal")
end)

define("mannequin", 2.2, 2.2, false, function()
	outlined(0, 0, 0, 0.35, 2.4, 0.35, "brass", "Metal", "cylinder")
	post(0, 0, 0, 1.9, 0.2, "darkwood", "Wood")
	outlined(0, 2.4, 0, 1.6, 2.7, 1.1, "linen", "Carpet")
	detail(0, 4.35, 0, 2.1, 1, 1, "linen", "Carpet", "rollx")
	solid(0, 5.1, 0, 0.45, 0.7, 0.45, "darkwood", "Wood", "cylinder")
	knob(0, 5.7, 0, 0.6, "brass")
	post(0, 1.6, 0, 1.9, 1, "curtain", "Carpet")
	detail(0, 3.3, 0, 1.7, 0.35, 1.2, "brass", "Carpet")
end)

define("bench", 7, 2, true, function()
	outlined(0, 1.3, 0, 7, 0.35, 2, "wood", "Wood")
	for _, x in { -2.7, 2.7 } do
		outlined(x, 0, 0, 0.6, 1.3, 1.6, "darkwood", "Wood")
	end
	detail(0, 0.5, 0, 4.8, 0.3, 0.3, "darkwood", "Wood")
	detail(0, 1.65, 0, 6.6, 0.3, 1.8, "curtain", "Carpet")
	for _, x in { -2, 0, 2 } do
		detail(x, 1.88, 0, 0.16, 0.16, 0.16, "brass", "Metal", "ball")
	end
end)

define("pew", 10, 2.2, false, function()
	outlined(0, 1.4, 0.3, 9.4, 0.3, 1.5, "wood", "Wood")
	outlined(0, 0, -0.75, 9.4, 4.7, 0.5, "darkwood", "Wood")
	for _, x in { -4.85, 4.85 } do
		solid(x, 0, 0, 0.3, 3.3, 2.2, "darkwood", "Wood")
		detail(x, 3.3, 0, 0.45, 0.45, 2.2, "wood", "Wood", "rollz")
	end
	detail(0, 4.7, -0.75, 9.6, 0.25, 0.7, "wood", "Wood")
	detail(0, 1.7, 0.3, 9.2, 0.2, 1.3, "curtain", "Carpet")
	for index = -1, 1 do
		detail(index * 3, 2.3, -0.47, 2.6, 1.9, 0.06, "wood", "Wood")
	end
end)

define("billiard", 10, 5.4, false, function()
	outlined(0, 2.1, 0, 10, 1.1, 5.4, "darkwood", "Wood")
	for _, x in { -4, 4 } do
		for _, z in { -1.9, 1.9 } do
			outlined(x, 0, z, 0.9, 2.1, 0.9, "wood", "Wood")
		end
	end
	detail(0, 3.2, 0, 9.2, 0.06, 4.6, "felt", "Carpet")
	for _, side in { -1, 1 } do
		detail(0, 3.2, side * 2.5, 10, 0.3, 0.4, "wood", "Wood")
		detail(side * 4.8, 3.2, 0, 0.4, 0.3, 4.6, "wood", "Wood")
		for _, x in { -4.55, 0, 4.55 } do
			post(x, 3.24, side * 2.2, 0.55, 0.05, "black", "SmoothPlastic")
		end
	end
	for index, ball in { { 2, 0 }, { 2.35, 0.2 }, { 2.35, -0.2 }, { 2.7, 0.4 }, { 2.7, 0 }, { 2.7, -0.4 } } do
		local color = if index % 3 == 0 then "bloom" elseif index % 3 == 1 then "curtain" else "fabric"
		detail(ball[1], 3.26, ball[2], 0.32, 0.32, 0.32, color, "SmoothPlastic", "ball")
	end
	detail(-2.2, 3.26, 0, 0.32, 0.32, 0.32, "cream", "SmoothPlastic", "ball")
	detail(-1, 3.26, 1.2, 5, 0.14, 0.14, "crate", "Wood", "rollx")
end)

define("piano", 6.4, 6, false, function()
	outlined(0, 2.3, -0.4, 6.4, 1.7, 5.2, "black", "SmoothPlastic")
	outlined(0, 2.3, 2.6, 6.4, 0.7, 0.8, "black", "SmoothPlastic")
	outlined(-0.6, 4, -1, 5, 3.6, 0.3, "black", "SmoothPlastic")
	for _, leg in { { -2.6, 2.2 }, { 2.6, 2.2 }, { 0, -2.3 } } do
		outlined(leg[1], 0, leg[2], 0.8, 2.3, 0.8, "black", "SmoothPlastic")
	end
	detail(0, 3, 2.6, 5.6, 0.1, 0.7, "cream", "SmoothPlastic")
	for index = 0, 11 do
		if index % 7 ~= 2 and index % 7 ~= 6 then
			detail(-2.55 + index * 0.46, 3.1, 2.45, 0.2, 0.08, 0.4, "black", "SmoothPlastic")
		end
	end
	detail(0, 4, 1.3, 2.4, 1.2, 0.1, "darkwood", "Wood")
	detail(0, 4.1, 1.37, 1.5, 1, 0.04, "cream", "SmoothPlastic")
	detail(0, 4, -0.2, 5.2, 0.06, 1, "brass", "Metal")
	detail(0, 0.5, 2, 1.2, 0.2, 0.3, "brass", "Metal")
	post(0, 0.6, 2, 0.25, 1.7, "black", "SmoothPlastic")
end)

define("bed", 7, 9, true, function()
	outlined(0, 0.5, 0, 6.8, 1, 8.8, "darkwood", "Wood")
	outlined(0, 1.5, 0.05, 6.4, 1.1, 8, "cream", "Carpet")
	outlined(0, 0, -4.2, 7.4, 6.4, 0.5, "darkwood", "Wood")
	outlined(0, 0, 4.25, 7.2, 3.2, 0.4, "darkwood", "Wood")
	for _, x in { -3.5, 3.5 } do
		post(x, 0, -4.15, 0.7, 7.1, "wood", "Wood")
		knob(x, 6.95, -4.15, 0.7, "brass")
		post(x, 0, 4.2, 0.65, 3.6, "wood", "Wood")
		knob(x, 3.45, 4.2, 0.65, "brass")
	end
	detail(0, 1.55, 1.35, 6.6, 1.2, 5.35, "fabric", "Carpet")
	detail(0, 1.6, -1.65, 6.66, 1.24, 0.7, "fabric2", "Carpet")
	detail(0, 1.62, -1.25, 6.68, 1.24, 0.1, "linen2", "Carpet")
	detail(0, 6.4, -4.2, 7.1, 0.25, 0.62, "wood", "Wood")
	for _, x in { -1.6, 1.6 } do
		detail(x, 2.6, -3, 2.7, 0.6, 1.5, "linen", "Carpet")
		detail(x, 2.75, -2.7, 2.1, 0.55, 1.1, "fabric2", "Carpet")
		detail(x, 2.6, -3.93, 2.7, 3, 0.06, "wood", "Wood")
		detail(x, 3, -3.9, 2.1, 2.2, 0.06, "darkwood", "Wood")
	end
end)

define("bathtub", 8, 4, true, function()
	outlined(0, 0.4, 0, 7.8, 2.2, 3.8, "marble", "Marble")
	detail(0, 2.6, 0, 6.8, 0.06, 2.8, "water", "Glass")
	for _, side in { -1, 1 } do
		detail(0, 2.6, side * 1.7, 8, 0.3, 0.5, "cream", "Marble")
		detail(side * 3.7, 2.6, 0, 0.6, 0.3, 2.9, "cream", "Marble")
		for _, z in { -1.4, 1.4 } do
			knob(side * 3.2, 0, z, 0.7, "brass")
		end
	end
	post(0, 2.9, -1.7, 0.25, 1.1, "brass", "Metal")
	detail(0, 3.8, -1.2, 0.22, 0.22, 1.1, "brass", "Metal", "rollz")
	for _, x in { -0.6, 0.6 } do
		knob(x, 2.85, -1.7, 0.35, "brass")
	end
	detail(2.4, 2.9, 1.7, 1.2, 0.12, 0.7, "fabric2", "Carpet")
end)

define("washer", 3.6, 3.4, true, function()
	outlined(0, 0, -0.1, 3.5, 4.2, 3.1, "cream", "Metal")
	detail(0, 4.2, 0, 3.6, 0.2, 3.35, "steel2", "Metal")
	detail(0, 3.4, 1.5, 3.3, 0.7, 0.1, "steel", "Metal")
	dial(0, 1.9, 1.45, 2.4, 0.15, "steel", "Metal")
	dial(0, 1.9, 1.6, 1.8, 0.05, "bottle", "Glass")
	for _, x in { -1.2, -0.6 } do
		dial(x, 3.75, 1.55, 0.35, 0.12, "black", "SmoothPlastic")
	end
	detail(0.8, 3.6, 1.57, 1, 0.3, 0.05, "black", "SmoothPlastic")
end)

define("workbench", 9, 3.4, true, function()
	outlined(0, 3, 0, 9, 0.6, 3.4, "wood", "WoodPlanks")
	for _, x in { -3.8, 3.8 } do
		outlined(x, 0, 0, 1, 3, 3, "darkwood", "Wood")
	end
	outlined(0, 3.6, -1.5, 9, 4, 0.4, "darkwood", "Wood")
	detail(0, 0.7, -0.2, 6.6, 0.25, 2.4, "wood", "WoodPlanks")
	detail(-1.6, 0.95, -0.2, 1.7, 1.2, 1.5, "crate", "WoodPlanks")
	post(1.4, 0.95, -0.2, 1.1, 1.3, "steel", "Metal")
	detail(3, 3.6, 0.9, 1, 0.7, 1, "steel", "Metal")
	detail(3, 3.85, 1.35, 0.2, 0.2, 0.6, "steel2", "Metal", "rollz")
	-- Tools on the board: hammer, saw, spanners.
	post(-3.2, 4.6, -1.22, 0.18, 1.7, "crate", "Wood")
	detail(-3.2, 6.2, -1.2, 0.9, 0.4, 0.2, "steel", "Metal")
	detail(-1.2, 5.4, -1.25, 1.8, 0.7, 0.08, "steel2", "Metal")
	detail(-0.1, 5.3, -1.22, 0.5, 0.9, 0.16, "crate", "Wood")
	for index = 0, 3 do
		post(1.1 + index * 0.5, 5 + index * 0.15, -1.25, 0.16, 1.5 - index * 0.15, "steel", "Metal")
	end
	detail(-2, 3.6, 0.4, 2.2, 0.3, 0.7, "crate", "Wood")
	post(0.4, 3.6, -0.6, 0.6, 0.8, "bottle", "Glass")
	post(1.2, 3.6, -0.7, 0.5, 0.6, "clay", "Sandstone")
end)

define("trunk", 4.6, 2.8, false, function()
	outlined(0, 0, 0, 4.4, 1.8, 2.5, "trunk", "Wood")
	outlined(0, 1.8, 0, 4.6, 0.9, 2.7, "darkwood", "Wood")
	for _, x in { -1.4, 1.4 } do
		detail(x, 0, 0, 0.4, 1.78, 2.62, "darkwood", "Wood")
		detail(x, 1.8, 0, 0.4, 0.96, 2.8, "brass", "Metal")
	end
	detail(0, 1.35, 1.32, 0.6, 0.75, 0.14, "brass", "Metal")
	for _, x in { -2.15, 2.15 } do -- corners
		for _, z in { -1.22, 1.22 } do
			detail(x, 0.02, z, 0.36, 0.36, 0.36, "brass", "Metal")
		end
	end
	for _, side in { -1, 1 } do
		detail(side * 2.24, 0.9, 0, 0.16, 0.2, 0.9, "brass", "Metal")
	end
end)

return Furniture
