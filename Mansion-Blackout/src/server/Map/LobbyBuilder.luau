--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local MapLayout = require(Shared.MapLayout)
local Config = require(Shared.Config)
local AdminRoomBuilder = require(script.Parent.AdminRoomBuilder)
local Palette = require(script.Parent.Palette)

local LobbyBuilder = {}

local RULES = [[3 to 5 players. One is the Beast. Everyone else hides. Short of people? Add bots to practise.

BEAST: you see only white outlines in the dark. Tag every Hider before time runs out. Scan every 10 seconds to reveal them.

HIDERS: you have 10 seconds to hide, then 3 minutes to survive. Stay out of the Beast's circle. Taunt Roles let you scream, turn into an Angel, or change sides.

WINS UNLOCK, FREE: Scythe 3, Freeze B Circle 5, Wallbreaker 7, Fist 10. Each win also pays a trophy: spend them on Taunt Roles, Beast stats and the Flamethrower. Every third round spins the wheel for more. Rounds with bots are practice and save nothing.]]

function LobbyBuilder.build(): Model
	local lobby = Instance.new("Model")
	lobby.Name = "Lobby"
	local origin = Vector3.new(MapLayout.LOBBY.x, MapLayout.LOBBY.y, MapLayout.LOBBY.z)

	local function part(
		name: string,
		size: Vector3,
		offset: Vector3,
		color: string,
		material: Enum.Material
	): Part
		local item = Instance.new("Part")
		item.Name = name
		item.Anchored = true
		item.Size = size
		item.Position = origin + offset
		item.Color = Palette[color]
		item.Material = material
		item.TopSurface = Enum.SurfaceType.Smooth
		item.BottomSurface = Enum.SurfaceType.Smooth
		item.Parent = lobby
		return item
	end

	part("Floor", Vector3.new(64, 1, 64), Vector3.new(0, -0.5, 0), "floor_wood", Enum.Material.WoodPlanks)
	part("Rug", Vector3.new(28, 0.1, 28), Vector3.new(0, 0.05, 0), "curtain", Enum.Material.Fabric)
	part("Roof", Vector3.new(66, 1, 66), Vector3.new(0, 18.5, 0), "roof", Enum.Material.Slate)
	for _, side in { -1, 1 } do
		part(
			"Wall",
			Vector3.new(66, 18, 1),
			Vector3.new(0, 9, side * 32.5),
			"wall_Ground",
			Enum.Material.Plaster
		)
		if side < 0 then -- the east wall has the Admin Room's doorway in it
			part(
				"Wall",
				Vector3.new(1, 18, 64),
				Vector3.new(side * 32.5, 9, 0),
				"wall_Ground",
				Enum.Material.Plaster
			)
			part(
				"Panel",
				Vector3.new(0.3, 4, 64),
				Vector3.new(side * 31.85, 2, 0),
				"panel_wood",
				Enum.Material.Wood
			)
		end
		part(
			"Panel",
			Vector3.new(64, 4, 0.3),
			Vector3.new(0, 2, side * 31.85),
			"panel_wood",
			Enum.Material.Wood
		)
		for _, z in { -18, 0, 18 } do
			part(
				"Bench",
				Vector3.new(2.4, 1.8, 9),
				Vector3.new(side * 28, 0.9, z),
				"wood",
				Enum.Material.Wood
			)
		end
		for _, x in { -18, 18 } do
			part(
				"Pillar",
				Vector3.new(3, 18, 3),
				Vector3.new(x, 9, side * 18),
				"marble",
				Enum.Material.Marble
			)
			local lamp = part(
				"Lamp",
				Vector3.new(1.6, 1.6, 1.6),
				Vector3.new(x * 0.5, 14, side * 9),
				"lamp",
				Enum.Material.Neon
			)
			lamp.Shape = Enum.PartType.Ball
			lamp.CanCollide = false
			local light = Instance.new("PointLight")
			light.Range = 36
			light.Brightness = 0.7
			light.Color = Color3.fromRGB(255, 206, 150)
			light.Parent = lamp
		end
	end

	AdminRoomBuilder.build(part)

	-- Sign on the wall players face when they arrive (spawns look toward -z).
	local board =
		part("Board", Vector3.new(34, 11, 0.4), Vector3.new(0, 9.5, -31.6), "black", Enum.Material.Wood)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = board
	local function label(text: string, position: UDim2, size: UDim2, textSize: number, font: Enum.Font)
		local item = Instance.new("TextLabel")
		item.BackgroundTransparency = 1
		item.Position = position
		item.Size = size
		item.Font = font
		item.Text = text
		item.TextSize = textSize
		item.TextWrapped = true
		item.TextColor3 = Color3.fromRGB(240, 234, 220)
		item.Parent = gui
	end
	label(Config.GameName, UDim2.fromScale(0.04, 0.04), UDim2.fromScale(0.92, 0.26), 96, Enum.Font.Bodoni)
	label(RULES, UDim2.fromScale(0.06, 0.32), UDim2.fromScale(0.88, 0.64), 25, Enum.Font.GothamMedium)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(20, 0.2, 20)
	spawn.Position = origin + Vector3.new(0, 0.12, 6)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
	CollectionService:AddTag(spawn, "LobbySpawn")
	spawn.Parent = lobby

	lobby.Parent = workspace
	return lobby
end

return LobbyBuilder
