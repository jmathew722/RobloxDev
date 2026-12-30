-- Run with: lune run tests/map
local process = require("@lune/process")
local MapLayout = require("../src/shared/MapLayout")
local MapValidator = require("../src/shared/MapValidator")

local problems = {}
-- Everything that stands in anybody's way, or that the Beast sees outlined, added up. V11 only changed looks:
-- these are the V10 house's own numbers. A real map change has to change them here, on purpose.
local SOLID = {
	Compact = "133 608984310",
	Medium = "248 1280572270",
	LargerMedium = "568 1043294455",
}
local function solids(layout): string
	local count, sum = 0, 0
	local function mix(list)
		for _, value in list do
			sum = (sum * 31 + math.round(value * 1000)) % 2147483647
		end
	end
	for _, box in layout.boxes do
		if box.kind ~= "trim" then
			count += 1
			mix({ box.x, box.y, box.z, box.sx, box.sy, box.sz, #(box.group or ""), #(box.shape or "") })
		end
	end
	for _, edge in layout.edges do
		mix({ edge.x, edge.y, edge.z, edge.length })
	end
	for _, spot in layout.hiderSpawns do
		mix({ spot.x, spot.y, spot.z })
	end
	for _, light in layout.lights do
		mix({ light.x, light.y, light.z, light.range })
	end
	return `{count} {sum}`
end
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
	if solids(layout) ~= SOLID[id] then
		table.insert(problems, `{id}: solid parts, outlines, spawns or lamps have changed: {solids(layout)}`)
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
	-- What the Wallbreaker may remove. The outer shell, floors, stairs and the Beast's room never go.
	local byId = {}
	for _, room in layout.rooms do
		byId[room.id] = room
	end
	local groups, drawn = {}, {}
	for _, box in layout.boxes do
		if box.group then
			groups[box.group] = true
			if box.kind ~= "prop" and box.kind ~= "wall" and box.kind ~= "trim" then
				table.insert(problems, `{id}: a {box.kind} can be broken ({box.group})`)
			end
		end
	end
	for _, edge in layout.edges do
		if edge.group then
			drawn[edge.group] = true
			if not groups[edge.group] then
				table.insert(problems, `{id}: outline of {edge.group} has nothing behind it`)
			end
		end
	end
	for group in groups do
		if not drawn[group] then
			table.insert(problems, `{id}: {group} has no outline`)
		end
	end
	for _, panel in layout.panels do
		local a, b = byId[panel.a], byId[panel.b]
		if not a or not b or a == b or a.sealed or b.sealed then
			table.insert(problems, `{id}: {panel.id} does not divide two open rooms`)
		end
		local low, high = if panel.axis == "x" then z0 else x0, if panel.axis == "x" then z1 else x1
		if panel.line <= low + 1 or panel.line >= high - 1 then
			table.insert(problems, `{id}: {panel.id} is in the outer wall`)
		end
	end
	if #layout.panels == 0 then
		table.insert(problems, `{id}: nothing to break`)
	end
	sizes[id] = (x1 - x0) * (z1 - z0)
	local levels = 0
	for _ in floors do
		levels += 1
	end
	print(
		`{id}: {x1 - x0} x {z1 - z0} studs, {levels} floor(s), {rooms} rooms, {#layout.boxes} parts, {#layout.edges} outlines, {report.stats.skippedProps} props left out, {report.stats.walkableCells} walkable cells, {#layout.panels} breakable walls`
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
