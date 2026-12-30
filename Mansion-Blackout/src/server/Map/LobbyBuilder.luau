--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local MapLayout = require(Shared.MapLayout)
local Config = require(Shared.Config)
local AdminRoomBuilder = require(script.Parent.AdminRoomBuilder)
local AdminRules = require(script.Parent.Parent.Logic.AdminRules)
local Materials = require(game:GetService("ReplicatedStorage").Shared.Visuals.Materials)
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
		Materials.apply(item, (Materials.surface(material.Name, color)), Palette[color])
		item.TopSurface = Enum.SurfaceType.Smooth
		item.BottomSurface = Enum.SurfaceType.Smooth
		item.Parent = lobby
		return item
	end

	part("Floor", Vector3.new(64, 1, 64), Vector3.new(0, -0.5, 0), "floor_wood", Enum.Material.WoodPlanks)
	part("Roof", Vector3.new(66, 1, 66), Vector3.new(0, 18.5, 0), "roof", Enum.Material.Slate)
	for _, side in { -1, 1 } do
		part(
			"Wall",
			Vector3.new(66, 18, 1),
			Vector3.new(0, 9, side * 32.5),
			"lobby_wall",
			Enum.Material.Plaster
		)
		if side < 0 then -- the east wall has the Admin Room's doorway in it
			part(
				"Wall",
				Vector3.new(1, 18, 64),
				Vector3.new(side * 32.5, 9, 0),
				"lobby_wall",
				Enum.Material.Plaster
			)
			part(
				"Panel",
				Vector3.new(0.3, 4, 64),
				Vector3.new(side * 31.85, 2, 0),
				"walnut",
				Enum.Material.Wood
			)
		end
		part("Panel", Vector3.new(64, 4, 0.3), Vector3.new(0, 2, side * 31.85), "walnut", Enum.Material.Wood)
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

	-- Everything from here to the sign is only to look at: nothing to bump into, shoot or cast a shadow.
	local function dress(size: Vector3, offset: Vector3, color: string, material: Enum.Material): Part
		local item = part("Trim", size, offset, color, material)
		item.CanCollide, item.CanQuery, item.CanTouch, item.CastShadow = false, false, false, false
		return item
	end
	local wood, metal, fabric = Enum.Material.Wood, Enum.Material.Metal, Enum.Material.Fabric
	-- Slate where people arrive, and a woven runner from there to the board.
	dress(Vector3.new(26, 0.06, 18), Vector3.new(0, 0.03, 20), "slate", Enum.Material.Slate)
	dress(Vector3.new(26.8, 0.04, 18.8), Vector3.new(0, 0.02, 20), "walnut2", wood)
	dress(Vector3.new(12, 0.1, 54), Vector3.new(0, 0.05, -1), "teal", fabric)
	for _, side in { -1, 1 } do
		dress(Vector3.new(0.5, 0.12, 54), Vector3.new(side * 5.2, 0.06, -1), "teal2", fabric)
		dress(Vector3.new(0.14, 0.12, 54), Vector3.new(side * 4.6, 0.06, -1), "brass", fabric)
	end
	for index = -4, 4 do
		local weave =
			dress(Vector3.new(2.6, 0.12, 2.6), Vector3.new(0, 0.06, -1 + index * 5.8), "teal2", fabric)
		weave.CFrame *= CFrame.Angles(0, math.pi / 4, 0)
	end
	-- Wainscot: upright stiles between two rails, with a brass line along the top one. `along` is the wall.
	local function wainscot(from: number, to: number, place: (number) -> Vector3, turned: boolean)
		local function strip(
			at: number,
			y: number,
			length: number,
			tall: number,
			thick: number,
			color: string,
			material
		)
			local size = if turned then Vector3.new(thick, tall, length) else Vector3.new(length, tall, thick)
			dress(size, place(at) + Vector3.new(0, y, 0), color, material)
		end
		local length, middle = to - from, (from + to) / 2
		strip(middle, 0.4, length, 0.8, 0.5, "walnut2", wood)
		strip(middle, 3.8, length, 0.5, 0.5, "walnut2", wood)
		strip(middle, 4.1, length, 0.12, 0.62, "brass", metal)
		local count = math.max(1, math.round(length / 4))
		for index = 0, count do
			strip(from + 0.25 + (length - 0.5) * index / count, 2.2, 0.5, 2.8, 0.44, "walnut2", wood)
		end
	end
	for _, side in { -1, 1 } do
		wainscot(-31.6, 31.6, function(at)
			return Vector3.new(at, 0, side * 31.7)
		end, false)
	end
	wainscot(-31.6, 31.6, function(at)
		return Vector3.new(-31.7, 0, at)
	end, true)
	local gate = AdminRules.gate
	for _, span in { { -31.6, gate.z - gate.half }, { gate.z + gate.half, 31.6 } } do
		wainscot(span[1], span[2], function(at)
			return Vector3.new(31.7, 0, at)
		end, true)
	end
	-- Night outside: tall windows on the west and south walls, the only cool light in here.
	local function window(at: Vector3, turned: boolean)
		local function pane(
			x: number,
			y: number,
			wide: number,
			tall: number,
			thick: number,
			color: string,
			material
		)
			local size = if turned then Vector3.new(thick, tall, wide) else Vector3.new(wide, tall, thick)
			local off = if turned then Vector3.new(0, y, x) else Vector3.new(x, y, 0)
			return dress(size, at + off, color, material)
		end
		local glass = pane(0, 0, 5, 9, 0.12, "moon", Enum.Material.Glass)
		local cool = Instance.new("SurfaceLight")
		cool.Face = if turned then Enum.NormalId.Right else Enum.NormalId.Front
		cool.Range, cool.Brightness, cool.Angle = 18, 0.6, 100
		cool.Color = Color3.fromRGB(128, 160, 220)
		cool.Parent = glass
		for _, side in { -1, 1 } do
			pane(side * 2.6, 0, 0.4, 9.8, 0.4, "walnut2", wood)
			pane(0, side * 4.7, 5.6, 0.4, 0.4, "walnut2", wood)
			pane(side * 0.85, 0, 0.16, 9, 0.3, "walnut2", wood)
			pane(0, side * 1.5, 5, 0.16, 0.3, "walnut2", wood)
		end
	end
	for _, z in { -18, 0, 18 } do
		window(Vector3.new(-31.9, 10, z), true)
	end
	for _, x in { -11, 11 } do
		window(Vector3.new(x, 10, 31.9), false)
	end
	-- Beams, and brass round the foot and head of each pillar.
	for _, z in { -18, 18 } do
		dress(Vector3.new(64, 1.1, 1.4), Vector3.new(0, 17.4, z), "walnut2", wood)
		for _, x in { -18, 18 } do
			dress(Vector3.new(3.5, 0.9, 3.5), Vector3.new(x, 0.45, z), "slate", Enum.Material.Slate)
			dress(Vector3.new(3.2, 0.2, 3.2), Vector3.new(x, 1, z), "brass", metal)
			dress(Vector3.new(3.2, 0.2, 3.2), Vector3.new(x, 16.6, z), "brass", metal)
		end
	end
	for _, x in { -18, 18 } do
		dress(Vector3.new(1.4, 1.1, 64), Vector3.new(x, 17.4, 0), "walnut2", wood)
	end
	for _, side in { -1, 1 } do
		for _, x in { -9, 9 } do
			dress(Vector3.new(0.18, 3.4, 0.18), Vector3.new(x, 16.3, side * 9), "brass", metal)
		end
		dress(Vector3.new(0.3, 11.8, 0.6), Vector3.new(side * 17.2, 9.5, -31.6), "brass", metal)
		dress(Vector3.new(34.7, 0.3, 0.6), Vector3.new(0, 9.5 + side * 5.75, -31.6), "brass", metal)
	end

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
