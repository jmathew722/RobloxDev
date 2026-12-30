--!strict
-- Config plus Studio-only test overrides (Workspace attributes named Test_<Key>).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)

local settings: { [string]: any } = table.clone(Config) :: any
local forcedSeeker: string? = nil -- a player name, or a bot key such as "B:1"
local forcedDraw: number? = nil -- what the wheel draws, 1 to 100
local forcedRare: number? = nil -- what every winner draws for the rare drop, 1 to 200
local forcedLoadout: any = nil -- what a bot Beast carries, for the Studio tests
local openPreview = false -- lets any tester use /dev

if RunService:IsStudio() and Config.AllowStudioOverrides then
	for name, value in workspace:GetAttributes() do
		local key = string.match(name, "^Test_(%a+)$")
		if key == "ForceSeeker" and type(value) == "string" and value ~= "" then
			forcedSeeker = value
		elseif key == "WheelDraw" and type(value) == "number" then
			forcedDraw = value
		elseif key == "RareDraw" and type(value) == "number" then
			forcedRare = value
		elseif key == "OpenPreview" then
			openPreview = value == true
		elseif key and type(value) == "number" and type(settings[key]) == "number" then
			warn(`[Settings] Studio test override: {key} = {value}`)
			settings[key] = value
		end
	end
end

return {
	values = settings,
	forcedSeeker = forcedSeeker,
	forcedDraw = forcedDraw,
	forcedRare = forcedRare,
	forcedLoadout = forcedLoadout,
	openPreview = openPreview,
}
