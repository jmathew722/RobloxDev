--!strict
-- Turns a MapLayout variant into Parts. Built in one go so a round cannot change under it.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoxShape = require(ReplicatedStorage.Shared.BoxShape)
local BurnRules = require(ReplicatedStorage.Shared.BurnRules)
local GeometryRules = require(ReplicatedStorage.Shared.GeometryRules)
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local Materials = require(ReplicatedStorage.Shared.Visuals.Materials)
local Palette = require(script.Parent.Palette)

local MansionBuilder = {}

local function material(name: string): Enum.Material
	return (Enum.Material :: any)[name]
end

-- A light polish on lacquer, brass and glazed china.
local SHEEN: { [string]: number } = {
	black = 0.06,
	brass = 0.12,
	copper = 0.1,
	steel2 = 0.1,
	marble = 0.04,
	blueglaze = 0.08,
	water = 0.15,
	moon = 0.1,
}

-- Lamp fittings, drawn around the bulb: colour, diameter, height, offset from the bulb's centre.
local FITTING = {
	{ "brass", 1.6, 0.15, 1.02 }, -- ceiling plate
	{ "brass", 0.2, 0.7, 0.75 }, -- rod
	{ "brass", 1.1, 0.25, 0.45 }, -- cap
}

-- Also returns the parts of every breakable group.
function MansionBuilder.build(layout: MapLayout.Layout): (Model, { [string]: { BasePart } })
	local groups: { [string]: { BasePart } } = {}
	local mansion = Instance.new("Model")
	mansion.Name = "Mansion"
	local folders: { [string]: Folder } = {}
	local function folderFor(id: string): Folder
		local folder = folders[id]
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = id
			folder.Parent = mansion
			folders[id] = folder
			local room = layout.byId[id]
			if room then
				folder:SetAttribute("RoomId", id)
				folder:SetAttribute("DisplayName", room.name)
				folder:SetAttribute("FloorId", room.floor)
				CollectionService:AddTag(folder, "RoomVolume")
			end
		end
		return folder
	end

	for _, box in layout.boxes do
		local part = Instance.new("Part")
		part.Name = box.prefab or box.kind
		part.Anchored = true
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		BoxShape(part, box)
		part.Color = Palette[box.color]
		part.Material = material(box.material)
		Materials.apply(part, (Materials.surface(box.material, box.color)), Palette[box.color])
		if box.material == "Glass" and box.color ~= "moon" then
			part.Transparency = 0.25
		end
		part.Reflectance = SHEEN[box.color] or 0
		if box.shape and string.sub(box.shape, 1, 4) == "leaf" then
			CollectionService:AddTag(part, "Foliage") -- AmbientController lets these drift
		elseif box.prefab == "nook" and box.kind == "trim" and box.material == "Carpet" then
			CollectionService:AddTag(part, "Drape")
		end
		if box.kind == "trim" then
			-- Decoration: never blocks movement or shots, and never appears to the Seeker.
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
		else
			part.CanTouch = false
			part:SetAttribute("ProxyKind", box.kind)
			local role = GeometryRules.role(layout, box)
			part:SetAttribute("GeometryRole", role)
			if GeometryRules.phases(role) then
				part.CollisionGroup = "InnerWalls" -- what a Beast with Flash Step passes through
			end
			CollectionService:AddTag(part, "VisionGeometry")
			CollectionService:AddTag(part, "VisionOccluder")
		end
		if box.shell then
			CollectionService:AddTag(part, "Shell") -- an Angel's camera never sees through these
		end
		if box.group then
			part:SetAttribute("BreakableGroupId", box.group)
			if BurnRules.allowed(box.prefab, box.group) then
				CollectionService:AddTag(part, BurnRules.TAG)
			end
			groups[box.group] = groups[box.group] or {}
			table.insert(groups[box.group], part)
		end
		part.Parent = folderFor(box.room or "Walls")
	end

	for _, spec in layout.lights do
		local lamp = Instance.new("Part")
		lamp.Name = "Lamp"
		lamp.Shape = Enum.PartType.Ball
		lamp.Anchored = true
		lamp.CanCollide = false
		lamp.CanQuery = false
		lamp.CanTouch = false
		lamp.CastShadow = false
		lamp.Size = Vector3.new(1.1, 1.1, 1.1)
		lamp.Position = Vector3.new(spec.x, spec.y, spec.z)
		lamp.Color = Palette[spec.tone or "lamp"]
		lamp.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Range = spec.range
		light.Brightness = 1.3
		light.Color = if spec.tone then Palette[spec.tone] else Color3.fromRGB(255, 220, 178)
		light.Shadows = false
		light.Parent = lamp
		lamp.Parent = folderFor(spec.room)
		for _, fit in FITTING do
			local part = Instance.new("Part")
			part.Name = "LampFitting"
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Metal
			part.Color = Palette[fit[1] :: string]
			Materials.apply(part, "mansion.metal.brass", part.Color)
			BoxShape(part, {
				x = spec.x,
				y = spec.y + (fit[4] :: number),
				z = spec.z,
				sx = fit[2],
				sy = fit[3],
				sz = fit[2],
				shape = "cylinder",
			})
			part.Parent = folderFor(spec.room)
		end
	end

	local function marker(spot: MapLayout.Spot, tag: string)
		local part = Instance.new("Part")
		part.Name = tag
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(4, 1, 4)
		part.Position = Vector3.new(spot.x, spot.y + 0.5, spot.z)
		part:SetAttribute("RoomId", spot.room)
		part:SetAttribute("Wing", spot.wing)
		CollectionService:AddTag(part, tag)
		part.Parent = folderFor("Spawns")
	end
	for _, spot in layout.hiderSpawns do
		marker(spot, "HiderSpawn")
	end
	marker(layout.seekerSpawn, "SeekerSpawn")
	marker(layout.holdingSpawn, "SeekerHolding")

	mansion:SetAttribute("Variant", layout.variant)
	mansion:SetAttribute("Pieces", #mansion:GetDescendants()) -- lets a client tell when it has all of it
	mansion.Parent = workspace
	return mansion, groups
end

return MansionBuilder
