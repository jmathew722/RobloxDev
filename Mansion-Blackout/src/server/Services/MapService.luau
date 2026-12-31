--!strict
-- Keeps exactly one mansion in the world: the variant for the current round's roster.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local FloorRules = require(ReplicatedStorage.Shared.FloorRules)
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local MapValidator = require(ReplicatedStorage.Shared.MapValidator)
local RoomRules = require(ReplicatedStorage.Shared.RoomRules)
local MansionBuilder = require(script.Parent.Parent.Map.MansionBuilder)
local LobbyBuilder = require(script.Parent.Parent.Map.LobbyBuilder)

local MapService = {}
MapService.layout = MapLayout.build("Compact")

local current: Model? = nil
local groups: { [string]: { BasePart } } = {}
local broken: { [string]: { { part: BasePart, parent: Instance } } } = {}

-- Puts back everything the Wallbreaker removed, exactly as it was.
function MapService.restore()
	for _, pieces in broken do
		for _, piece in pieces do
			piece.part.Parent = piece.parent
		end
	end
	broken = {}
end

-- Removes one panel or piece of furniture for the rest of the round. False if it cannot be broken.
function MapService.breakGroup(id: any): boolean
	if type(id) ~= "string" or not groups[id] or broken[id] then
		return false
	end
	local pieces = {}
	for _, part in groups[id] do
		if part.Parent then
			table.insert(pieces, { part = part, parent = part.Parent :: Instance })
			part.Parent = nil
		end
	end
	broken[id] = pieces
	return true
end

function MapService.partsOf(id: string): { BasePart }
	return groups[id] or {}
end

function MapService.isBroken(id: string?): boolean
	return id ~= nil and broken[id] ~= nil
end

function MapService.brokenCount(): number
	local count = 0
	for _ in broken do
		count += 1
	end
	return count
end

function MapService.brokenGroups(): { string }
	local list = {}
	for id in broken do
		table.insert(list, id)
	end
	table.sort(list)
	return list
end

-- Builds the variant, or reuses it with everything put back. False means it failed its checks and the round must not start.
function MapService.load(variant: string): boolean
	MapService.restore()
	if current and current:GetAttribute("Variant") == variant then
		return true
	end
	local ok, result = pcall(function()
		local layout = MapLayout.build(variant)
		MapService.clear()
		current, groups = MansionBuilder.build(layout)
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
	for _, pieces in broken do
		for _, piece in pieces do
			piece.part:Destroy()
		end
	end
	broken, groups = {}, {}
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

-- Are these two places on one floor, or on one staircase and its landing? `slack` is for a pair that already
-- counted. A place the house does not know never is.
function MapService.connected(a: Vector3, b: Vector3, slack: number?): boolean
	local layout = MapService.layout
	return FloorRules.connected(
		FloorRules.place(layout, a.X, a.Y, a.Z, slack),
		FloorRules.place(layout, b.X, b.Y, b.Z, slack)
	)
end

return MapService
