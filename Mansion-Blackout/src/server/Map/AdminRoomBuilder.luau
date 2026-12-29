--!strict
-- The room joined to the lobby's east side: a glowing barrier, a pedestal with one big button, and a
-- smaller switch to turn the preview off. Lobby scenery only: never part of the mansion, so nothing in a
-- round can reach or break it.
local AdminRules = require(script.Parent.Parent.Logic.AdminRules)

local AdminRoomBuilder = {}

export type MakePart = (
	name: string,
	size: Vector3,
	offset: Vector3,
	color: string,
	material: Enum.Material
) -> Part

local function sign(part: Part, face: Enum.NormalId, text: string, size: number, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextSize = size
	label.TextWrapped = true
	label.TextColor3 = color
	label.Parent = gui
end

local function prompt(part: Part, name: string, action: string, object: string)
	local item = Instance.new("ProximityPrompt")
	item.Name = name
	item.ActionText = action
	item.ObjectText = object
	item.MaxActivationDistance = 9
	item.RequiresLineOfSight = false
	item.Parent = part
end

function AdminRoomBuilder.build(make: MakePart)
	local gate, room = AdminRules.gate, AdminRules.room
	local plaster, wood, slate = Enum.Material.Plaster, Enum.Material.Wood, Enum.Material.Slate
	local glow = Color3.fromRGB(150, 120, 230)
	local ivory = Color3.fromRGB(240, 234, 220)
	local width, depth = room.x1 - room.x0, room.z1 - room.z0
	local cx, cz = (room.x0 + room.x1) / 2, (room.z0 + room.z1) / 2

	-- The lobby's east wall and its wood panel, with a doorway left open.
	local z0, z1 = gate.z - gate.half, gate.z + gate.half
	for _, span in { { -32, z0 }, { z1, 32 } } do
		local length, middle = span[2] - span[1], (span[1] + span[2]) / 2
		make("Wall", Vector3.new(1, 18, length), Vector3.new(32.5, 9, middle), "wall_Ground", plaster)
		make("Panel", Vector3.new(0.3, 4, length), Vector3.new(31.85, 2, middle), "panel_wood", wood)
	end
	make(
		"Wall",
		Vector3.new(1, 18 - gate.height, gate.half * 2),
		Vector3.new(32.5, (18 + gate.height) / 2, gate.z),
		"wall_Ground",
		plaster
	)
	local title = make(
		"AdminSign",
		Vector3.new(0.3, 2.2, 9),
		Vector3.new(31.8, gate.height + 1.8, gate.z),
		"black",
		wood
	)
	sign(title, Enum.NormalId.Left, "ADMIN ROOM", 56, ivory)

	make("AdminFloor", Vector3.new(width, 1, depth), Vector3.new(cx, -0.5, cz), "floor_wood", wood)
	make("AdminRoof", Vector3.new(width, 1, depth), Vector3.new(cx, room.height + 0.5, cz), "roof", slate)
	for _, side in { room.z0 - 0.5, room.z1 + 0.5 } do
		make(
			"AdminWall",
			Vector3.new(width, room.height, 1),
			Vector3.new(cx, room.height / 2, side),
			"wall_Ground",
			plaster
		)
	end
	local far = make(
		"AdminWall",
		Vector3.new(1, room.height, depth),
		Vector3.new(room.x1 + 0.5, room.height / 2, cz),
		"wall_Ground",
		plaster
	)
	far.Name = "AdminFarWall"
	local board =
		make("AdminBoard", Vector3.new(0.3, 5, 16), Vector3.new(room.x1 - 0.2, 8, cz), "black", wood)
	sign(
		board,
		Enum.NormalId.Left,
		"MAX EVERYTHING\nDeveloper preview • Practice • no saved rewards",
		40,
		ivory
	)

	local barrier = make(
		"AdminBarrier",
		Vector3.new(0.8, gate.height, gate.half * 2),
		Vector3.new(gate.x, gate.height / 2, gate.z),
		"black",
		Enum.Material.ForceField
	)
	barrier.Color = glow
	barrier.Transparency = 0.1
	barrier.CastShadow = false
	-- ForceField alone is hard to see from some angles; this makes the barrier plain.
	local veil = make(
		"AdminVeil",
		Vector3.new(0.2, gate.height, gate.half * 2),
		Vector3.new(gate.x, gate.height / 2, gate.z),
		"black",
		Enum.Material.Neon
	)
	veil.Color = glow
	veil.Transparency = 0.55
	veil.CanCollide = false
	veil.CastShadow = false

	make("AdminPedestal", Vector3.new(4, 3, 4), Vector3.new(cx, 1.5, cz), "marble", Enum.Material.Marble)
	local button =
		make("MaxButton", Vector3.new(2.6, 0.6, 2.6), Vector3.new(cx, 3.3, cz), "black", Enum.Material.Neon)
	button.Color = Color3.fromRGB(202, 164, 96)
	prompt(button, "MaxPrompt", "MAX EVERYTHING", "Developer preview")
	local light = Instance.new("PointLight")
	light.Range = 26
	light.Brightness = 1
	light.Color = Color3.fromRGB(255, 220, 170)
	light.Parent = button

	make("AdminPost", Vector3.new(1.6, 3, 1.6), Vector3.new(cx, 1.5, cz + 9), "wood", wood)
	local off =
		make("OffButton", Vector3.new(1, 0.5, 1), Vector3.new(cx, 3.25, cz + 9), "black", Enum.Material.Neon)
	off.Color = Color3.fromRGB(150, 70, 70)
	prompt(off, "OffPrompt", "Disable preview", "Back to your own save")
end

return AdminRoomBuilder
