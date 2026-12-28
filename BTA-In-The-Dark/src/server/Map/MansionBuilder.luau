--!strict
-- Turns MapLayout data into Parts. Runs once at server start.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local Palette = require(script.Parent.Palette)

local MansionBuilder = {}

local function material(name: string): Enum.Material
	return (Enum.Material :: any)[name]
end

function MansionBuilder.build(layout: MapLayout.Layout): Model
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

	for index, box in layout.boxes do
		local part = Instance.new("Part")
		part.Name = box.prefab or box.kind
		part.Anchored = true
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Size = Vector3.new(box.sx, box.sy, box.sz)
		part.CFrame = CFrame.new(box.x, box.y, box.z)
		part.Color = Palette[box.color]
		part.Material = material(box.material)
		if box.kind == "trim" then
			-- Decoration: never blocks movement or shots, and never appears to the Seeker.
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			if box.color == "moon" then
				part.Material = Enum.Material.Neon
				part.Transparency = 0.35
			end
		else
			part.CanTouch = false
			part:SetAttribute("ProxyKind", box.kind)
			CollectionService:AddTag(part, "VisionGeometry")
			CollectionService:AddTag(part, "VisionOccluder")
		end
		part.Parent = folderFor(box.room or "Walls")
		if index % 600 == 0 then
			task.wait()
		end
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
		lamp.Size = Vector3.new(1.4, 1.4, 1.4)
		lamp.Position = Vector3.new(spec.x, spec.y, spec.z)
		lamp.Color = Palette.lamp
		lamp.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Range = spec.range
		light.Brightness = 0.55
		light.Color = Color3.fromRGB(255, 206, 150)
		light.Shadows = false
		light.Parent = lamp
		lamp.Parent = folderFor(spec.room)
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

	mansion.Parent = workspace
	return mansion
end

return MansionBuilder
