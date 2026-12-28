--!strict
-- Config plus Studio-only test overrides (Workspace attributes named Test_<Key>).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)

local settings: { [string]: any } = table.clone(Config) :: any
local forcedSeeker: string? = nil

if RunService:IsStudio() and Config.AllowStudioOverrides then
	for name, value in workspace:GetAttributes() do
		local key = string.match(name, "^Test_(%a+)$")
		if key == "ForceSeeker" and type(value) == "string" and value ~= "" then
			forcedSeeker = value
		elseif key and type(value) == "number" and type(settings[key]) == "number" then
			warn(`[Settings] Studio test override: {key} = {value}`)
			settings[key] = value
		end
	end
end

return { values = settings, forcedSeeker = forcedSeeker }
