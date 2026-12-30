--!strict
-- The training hall for the King's Challenge: 56 by 44 studs, far from the mansion and the lobby. A plinth
-- blocks the line between the two starts; two routes lead round it and staggered pillars break up both.
local Materials = require(game:GetService("ReplicatedStorage").Shared.Visuals.Materials)
local Palette = require(script.Parent.Palette)

local DuelBuilder = {}

DuelBuilder.WIDTH, DuelBuilder.DEPTH = 56, 44
DuelBuilder.PLAYER = Vector3.new(-23, 0, 0)
DuelBuilder.ROBOT = Vector3.new(23, 0, 0)
-- Where the robot walks when it has seen nobody. Every one of them can be reached by a punch.
DuelBuilder.PATROL = {
	Vector3.new(20, 0, -16),
	Vector3.new(0, 0, -17),
	Vector3.new(-18, 0, -14),
	Vector3.new(-18, 0, 14),
	Vector3.new(0, 0, 17),
	Vector3.new(20, 0, 16),
}

-- Slots are 200 studs apart in empty space.
function DuelBuilder.originOf(slot: number): Vector3
	return Vector3.new(-1000, 0, slot * 200)
end

function DuelBuilder.build(slot: number): Model
	local origin = DuelBuilder.originOf(slot)
	local model = Instance.new("Model")
	model.Name = `Duel{slot}`
	local function part(
		name: string,
		size: Vector3,
		at: Vector3,
		color: string,
		material: Enum.Material
	): Part
		local item = Instance.new("Part")
		item.Name = name
		item.Anchored = true
		item.Size = size
		item.Position = origin + at
		item.Color = Palette[color]
		item.Material = material
		Materials.apply(item, (Materials.surface(material.Name, color)), Palette[color])
		item.TopSurface = Enum.SurfaceType.Smooth
		item.BottomSurface = Enum.SurfaceType.Smooth
		item.Parent = model
		return item
	end
	local w, d = DuelBuilder.WIDTH, DuelBuilder.DEPTH
	part(
		"Floor",
		Vector3.new(w + 2, 1, d + 2),
		Vector3.new(0, -0.5, 0),
		"floor_wood",
		Enum.Material.WoodPlanks
	)
	part("Rug", Vector3.new(w - 14, 0.1, 6), Vector3.new(0, 0.05, 17), "curtain", Enum.Material.Fabric)
	part("Rug", Vector3.new(w - 14, 0.1, 6), Vector3.new(0, 0.05, -17), "curtain", Enum.Material.Fabric)
	part("Roof", Vector3.new(w + 2, 1, d + 2), Vector3.new(0, 16.5, 0), "roof", Enum.Material.Slate)
	for _, side in { -1, 1 } do
		part(
			"Wall",
			Vector3.new(w + 2, 16, 1),
			Vector3.new(0, 8, side * (d / 2 + 0.5)),
			"wall_Ground",
			Enum.Material.Plaster
		)
		part(
			"Wall",
			Vector3.new(1, 16, d),
			Vector3.new(side * (w / 2 + 0.5), 8, 0),
			"wall_Ground",
			Enum.Material.Plaster
		)
	end
	-- The plinth, and a short flank on each side of it.
	part("Plinth", Vector3.new(12, 9, 12), Vector3.new(0, 4.5, 0), "roof", Enum.Material.Slate)
	part("Crown", Vector3.new(13, 0.8, 13), Vector3.new(0, 9.4, 0), "curtain", Enum.Material.Fabric)
	part("Flank", Vector3.new(2, 8, 9), Vector3.new(-13, 4, 6), "wall_Ground", Enum.Material.Plaster)
	part("Flank", Vector3.new(2, 8, 9), Vector3.new(13, 4, -6), "wall_Ground", Enum.Material.Plaster)
	for _, at in
		{
			Vector3.new(-13, 0, -11),
			Vector3.new(-4, 0, -13),
			Vector3.new(7, 0, -19),
			Vector3.new(13, 0, 11),
			Vector3.new(4, 0, 13),
			Vector3.new(-7, 0, 19),
		}
	do
		part("Pillar", Vector3.new(3, 16, 3), at + Vector3.new(0, 8, 0), "roof", Enum.Material.Slate)
	end
	for _, at in
		{ Vector3.new(-18, 12, 0), Vector3.new(18, 12, 0), Vector3.new(0, 12, 15), Vector3.new(0, 12, -15) }
	do
		local lamp = part("Lamp", Vector3.new(1.4, 1.4, 1.4), at, "curtain", Enum.Material.Neon)
		lamp.Color = Color3.fromRGB(255, 214, 150)
		lamp.CanCollide = false
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color = 34, 1.6, Color3.fromRGB(255, 214, 150)
		light.Parent = lamp
	end
	model.Parent = workspace
	return model
end

return DuelBuilder
