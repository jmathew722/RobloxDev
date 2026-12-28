--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local MapValidator = require(ReplicatedStorage.Shared.MapValidator)
local MansionBuilder = require(script.Parent.Parent.Map.MansionBuilder)
local LobbyBuilder = require(script.Parent.Parent.Map.LobbyBuilder)

local MapService = {}
MapService.layout = MapLayout.build()

function MapService.init()
	LobbyBuilder.build()
	MansionBuilder.build(MapService.layout)
	if RunService:IsStudio() then
		for _, text in MapValidator.check(MapService.layout, MapLayout.stairRect).problems do
			warn("[MapValidator] " .. text)
		end
	end
end

function MapService.floorAt(position: Vector3): string?
	local room = MapLayout.roomAt(MapService.layout, position.X, position.Y, position.Z)
	return if room then room.floor else nil
end

return MapService
