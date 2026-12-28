-- Writes docs/MAP_LAYOUT.md from the layout data. Run with: lune run tests/manifest
local fs = require("@lune/fs")
local MapLayout = require("../src/shared/MapLayout")
local out = {
	"# Mansion map",
	"",
	"Generated from `src/shared/MapLayout.luau` by `lune run tests/manifest`. Edit the data, not this file.",
	"",
	"240 x 180 studs, three floors, 16 studs floor to floor. x runs west to east, z runs back to front.",
	"",
	"To change a map, edit its tables in `src/shared/MapVariants.luau`, then run `lune run tests/map`. The Parts and the Seeker's outlines both come from that data.",
	"",
}
for _, variant in { "Compact", "Medium", "LargerMedium" } do
	local layout = MapLayout.build(variant)
	table.insert(out, `## {variant} ({MapLayout.variants[variant].players} players)\n`)
	for _, floor in { "Ground", "Upper" } do
		local any = false
		for _, room in layout.rooms do
			any = any or (room.floor == floor and not room.sealed)
		end
		if not any then
			continue
		end
		table.insert(out, `### {floor}\n\n| Room | x | z | Connects to |\n|---|---|---|---|`)
		for _, room in layout.rooms do
			if room.floor == floor then
				local seen, links = {}, {}
				for _, door in layout.doors do
					local other = if door.a == room.id
						then door.b
						elseif door.b == room.id then door.a
						else nil
					if other and not seen[other] then
						seen[other] = true
						table.insert(links, layout.byId[other].name)
					end
				end
				for _, stair in layout.stairs do
					local other = if stair.lower == room.id
						then stair.upper
						elseif stair.upper == room.id then stair.lower
						else nil
					if other then
						table.insert(
							links,
							`{layout.byId[other].name} ({if stair.lower == room.id
								then "stairs up"
								else "stairs down"})`
						)
					end
				end
				table.insert(
					out,
					`| {room.name} | {room.x0} to {room.x1} | {room.z0} to {room.z1} | {if room.sealed
						then "nothing: the Hunter waits here"
						else table.concat(links, ", ")} |`
				)
			end
		end
		table.insert(out, "")
	end
end
fs.writeFile("docs/MAP_LAYOUT.md", table.concat(out, "\n"))
