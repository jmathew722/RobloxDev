-- Run with: lune run tests/map
local process = require("@lune/process")
local MapLayout = require("../src/shared/MapLayout")
local MapValidator = require("../src/shared/MapValidator")

local problems = {}
for _, text in MapValidator.checkFurniture(MapLayout.furniture) do
	table.insert(problems, text)
end
local sizes = {}
for _, id in { "Compact", "Medium", "LargerMedium" } do
	local layout = MapLayout.build(id)
	local report = MapValidator.check(layout, MapLayout.stairRect)
	for _, text in report.problems do
		table.insert(problems, `{id}: {text}`)
	end
	local x0, x1, z0, z1, rooms, floors = math.huge, -math.huge, math.huge, -math.huge, 0, {}
	for _, room in layout.rooms do
		if not room.sealed then
			x0, x1 = math.min(x0, room.x0), math.max(x1, room.x1)
			z0, z1 = math.min(z0, room.z0), math.max(z1, room.z1)
			floors[room.floor] = true
			if not room.corridor then
				rooms += 1
			end
		end
	end
	local players = MapLayout.variants[id].players
	if #layout.hiderSpawns < players - 1 then
		table.insert(problems, `{id}: too few Hider spawns`)
	end
	sizes[id] = (x1 - x0) * (z1 - z0)
	local levels = 0
	for _ in floors do
		levels += 1
	end
	print(
		`{id}: {x1 - x0} x {z1 - z0} studs, {levels} floor(s), {rooms} rooms, {#layout.boxes} parts, {#layout.edges} outlines, {report.stats.skippedProps} props left out, {report.stats.walkableCells} walkable cells`
	)
end
if not (sizes.Compact < sizes.Medium and sizes.Medium < sizes.LargerMedium) then
	table.insert(problems, "variants are not ordered by size")
end
for _, text in problems do
	print("PROBLEM " .. text)
end
print(`map: {#problems} problems`)
if #problems > 0 then
	process.exit(1)
end
