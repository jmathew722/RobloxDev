--!strict
-- Keeps exactly one mansion in the world: the variant for the current round's roster.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local MapValidator = require(ReplicatedStorage.Shared.MapValidator)
local RoomRules = require(ReplicatedStorage.Shared.RoomRules)
local MansionBuilder = require(script.Parent.Parent.Map.MansionBuilder)
local LobbyBuilder = require(script.Parent.Parent.Map.LobbyBuilder)

local MapService = {}
MapService.layout = MapLayout.build("Compact")

local current: Model? = nil

-- Builds the variant (or reuses it). False means it failed its checks and the round must not start.
function MapService.load(variant: string): boolean
	if current and current:GetAttribute("Variant") == variant then
		return true
	end
	local ok, result = pcall(function()
		local layout = MapLayout.build(variant)
		MapService.clear()
		current = MansionBuilder.build(layout)
		MapService.layout = layout
		return layout
	end)
	if not ok then
		warn(`[MapService] could not build {variant}: {result}`)
		MapService.clear()
		return false
	end
	if RunService:IsStudio() then
		local problems = MapValidator.check(result, MapLayout.stairRect).problems
		for _, text in problems do
			warn(`[MapValidator] {variant}: {text}`)
		end
		return #problems == 0
	end
	return true
end

function MapService.clear()
	if current then
		current:Destroy()
		current = nil
	end
end

function MapService.init()
	LobbyBuilder.build()
end

function MapService.roomAt(position: Vector3): any
	return RoomRules.roomFor(MapService.layout, position.X, position.Y, position.Z)
end

function MapService.floorAt(position: Vector3): string?
	local room = MapLayout.roomAt(MapService.layout, position.X, position.Y - 1.5, position.Z)
	return if room then room.floor else nil
end

return MapService
