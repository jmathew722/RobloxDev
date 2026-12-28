-- Run with: lune run tests/map
local process = require("@lune/process")
local MapLayout = require("../src/shared/MapLayout")
local MapValidator = require("../src/shared/MapValidator")

local started = os.clock()
local layout = MapLayout.build()
print(string.format("built in %.0f ms", (os.clock() - started) * 1000))
local report = MapValidator.check(layout, MapLayout.stairRect)
for _, text in MapValidator.checkFurniture(MapLayout.furniture) do table.insert(report.problems, text) end
for key, value in report.stats do
	if type(value) == "table" then
		local parts = {}
		for k, v in value do table.insert(parts, `{k}={v}`) end
		table.sort(parts)
		print(key, table.concat(parts, " "))
	else
		print(key, value)
	end
end
local kinds = {}
for _, box in layout.boxes do kinds[box.kind] = (kinds[box.kind] or 0) + 1 end
for kind, count in kinds do print("  " .. kind, count) end
for _, text in report.problems do print("PROBLEM " .. text) end
print(`map: {#report.problems} problems`)
if #report.problems > 0 or report.stats.areas < 26 then process.exit(1) end
