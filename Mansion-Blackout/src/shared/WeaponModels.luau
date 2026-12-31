--!strict
-- The weapons as plain parts welded to a hand. Used on the Beast, in its own view and in the shop previews.
-- Each takes its metal and its accents from the skin that carries it; what it does, how far it reaches and
-- where its mouth is are the same for all of them.
local Materials = require(script.Parent.Visuals.Materials)

local WeaponModels = {}

local rgb = Color3.fromRGB
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local STEEL, BRASS, LEATHER = "mansion.metal.steel", "mansion.metal.brass", "skin.leather.charcoal"

-- body: the big dark pieces. blade: what is bright. trim: rings and rivets. accent: the light in it.
export type Theme = { body: Color3, blade: Color3, trim: Color3, accent: Color3, edge: string }
local THEMES: { [string]: Theme } = {
	Fire = {
		body = rgb(46, 38, 36),
		blade = rgb(92, 78, 74),
		trim = rgb(158, 104, 54),
		accent = rgb(255, 122, 36),
		edge = "skin.lava",
	},
	Ice = {
		body = rgb(40, 54, 78),
		blade = rgb(196, 220, 232),
		trim = rgb(150, 178, 198),
		accent = rgb(140, 218, 240),
		edge = "skin.ice",
	},
	Electric = {
		body = rgb(30, 30, 46),
		blade = rgb(120, 126, 160),
		trim = rgb(92, 98, 140),
		accent = rgb(150, 132, 255),
		edge = STEEL,
	},
	DarkLord = {
		body = rgb(30, 26, 34),
		blade = rgb(104, 98, 118),
		trim = rgb(122, 34, 54),
		accent = rgb(214, 34, 62),
		edge = STEEL,
	},
}
-- Without a skin of its own each weapon keeps the colours it has always had.
local PLAIN: { [string]: Theme } = {
	Scythe = {
		body = rgb(30, 28, 34),
		blade = rgb(232, 228, 218),
		trim = rgb(170, 134, 74),
		accent = rgb(190, 120, 255),
		edge = STEEL,
	},
	Flamethrower = {
		body = rgb(34, 32, 38),
		blade = rgb(180, 134, 70),
		trim = rgb(110, 114, 122),
		accent = rgb(255, 140, 50),
		edge = BRASS,
	},
	Gun = {
		body = rgb(52, 58, 84),
		blade = rgb(232, 228, 218),
		trim = rgb(170, 134, 74),
		accent = rgb(150, 200, 255),
		edge = STEEL,
	},
}

function WeaponModels.theme(weapon: string, skin: any): Theme
	return THEMES[skin] or PLAIN[weapon] or PLAIN.Gun
end

type Piece = (Vector3, CFrame, Color3, (Enum.Material | string)?, Enum.PartType?) -> Part

local function build(hand: BasePart, name: string): (Model, Piece)
	local model = Instance.new("Model")
	model.Name = name
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	if name == "Flamethrower" then
		grip *= CFrame.Angles(-math.pi / 2, 0, 0) -- runs along the arm, which is held out to use it
	end
	return model,
		function(size, offset, color, surface, shape)
			local part = Instance.new("Part")
			local key = if type(surface) == "string" then surface else nil
			if shape then
				part.Shape = shape
			end
			part.Size = size
			part.Color = color
			part.Material = if key
				then (Enum.Material :: any)[Materials.BASE[key]]
				else (surface :: Enum.Material?) or SMOOTH
			part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			part.CFrame = grip * offset
			Materials.apply(part, key, color)
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
			part.Parent = model
			return part
		end
end

local new, angles, rad = CFrame.new, CFrame.Angles, math.rad
-- A cylinder's own axis is x; these lie along the weapon.
local ALONG = angles(0, math.pi / 2, 0)

local function rod(
	piece: Piece,
	thick: number,
	long: number,
	z: number,
	y: number,
	color: Color3,
	surface: any
)
	return piece(
		Vector3.new(long, thick, thick),
		new(0, y, z) * ALONG,
		color,
		surface,
		Enum.PartType.Cylinder
	)
end

local function light(parent: Part, color: Color3, range: number, brightness: number?)
	local glow = Instance.new("PointLight")
	glow.Color = color
	glow.Range = range
	glow.Brightness = brightness or 1
	glow.Parent = parent
end

local function scythe(piece: Piece, t: Theme)
	-- The shaft, bound in leather where it is held, with a collar at each end of the binding and a foot.
	rod(piece, 0.28, 5.2, -1.2, 0, t.body, "mansion.wood.walnut")
	rod(piece, 0.34, 1.5, -0.2, 0, t.body:Lerp(Color3.new(), 0.3), LEATHER)
	for _, z in { 0.62, -1.02, -2.6 } do
		rod(piece, 0.4, 0.14, z, 0, t.trim, BRASS)
	end
	rod(piece, 0.36, 0.3, 1.36, 0, t.trim, STEEL)
	-- The head: a socket, a short counterweight behind and a stone set in it.
	piece(Vector3.new(0.5, 0.42, 0.62), new(0, 0, -3.8), t.trim, STEEL)
	piece(Vector3.new(0.5, 0.2, 0.34), new(-0.42, 0, -3.8) * angles(0, rad(14), 0), t.body, STEEL)
	-- The blade: five lengths along one curve, thick at the back with a bright ground edge.
	local x, z, turn = 0.2, -3.82, 0
	for index = 1, 5 do
		local wide, long = 0.72 - index * 0.11, 0.62
		turn += rad(7 + index * 1.6)
		local at = new(x, 0, z) * angles(0, -turn, 0) * new(long / 2, 0, 0)
		piece(Vector3.new(long + 0.08, 0.15 - index * 0.012, wide), at, t.blade, t.edge)
		piece(
			Vector3.new(long + 0.08, 0.05, 0.12),
			at * new(0, 0, wide / 2 + 0.03),
			t.blade:Lerp(Color3.new(1, 1, 1), 0.45),
			STEEL
		)
		piece(
			Vector3.new(long + 0.06, 0.17, 0.09),
			at * new(0, 0, -wide / 2),
			t.body:Lerp(t.trim, 0.35),
			STEEL
		)
		x += math.cos(turn) * long
		z += math.sin(turn) * long
	end
	-- Three barbs along the back of the blade's root, a line of light let into the shaft, and a hooked foot.
	for index = 0, 2 do
		piece(
			Vector3.new(0.34 - index * 0.06, 0.13, 0.16),
			new(-0.18 + index * 0.34, 0, -4.2 - index * 0.02) * angles(0, rad(52 - index * 8), 0),
			t.body:Lerp(t.trim, 0.45),
			STEEL
		)
	end
	for _, side in { -1, 1 } do
		piece(Vector3.new(0.05, 0.05, 1.3), new(side * 0.13, 0, -1.8), t.accent, NEON).Name = "Accent"
	end
	piece(Vector3.new(0.12, 0.16, 0.5), new(0.16, 0, 1.4) * angles(0, rad(40), 0), t.blade, t.edge)
	for index = 0, 3 do -- the binding, crossed
		rod(piece, 0.37, 0.05, 0.4 - index * 0.36, 0, t.trim:Lerp(t.body, 0.5), LEATHER)
	end
	local stone = piece(Vector3.new(0.24, 0.5, 0.24), new(0, 0, -3.8) * angles(0, rad(45), 0), t.accent, NEON)
	stone.Name = "Accent"
	light(stone, rgb(190, 120, 255), 9)
end

local function flamethrower(piece: Piece, t: Theme)
	local dark = t.body:Lerp(Color3.new(), 0.25)
	-- Barrel, a perforated shroud over it, and three bands that glow.
	rod(piece, 0.62, 2.4, -0.9, 0, t.body, STEEL)
	for index = 0, 3 do
		local a = rad(45 + index * 90)
		piece(
			Vector3.new(0.12, 0.12, 1.7),
			new(math.cos(a) * 0.37, math.sin(a) * 0.37, -1),
			t.trim:Lerp(t.body, 0.35),
			STEEL
		)
	end
	for index = 0, 2 do
		rod(piece, 0.8, 0.1, -0.4 - index * 0.55, 0, t.accent, NEON).Name = "Accent"
		rod(piece, 0.88, 0.08, -0.52 - index * 0.55, 0, t.trim, STEEL)
	end
	-- The two fuel bottles above the grip, strapped, with a gauge and a pipe forward.
	for _, side in { -1, 1 } do
		local at = new(side * 0.27, 0.42, 0.42) * ALONG
		piece(Vector3.new(1.05, 0.5, 0.5), at, t.blade, t.edge, Enum.PartType.Cylinder)
		piece(Vector3.new(0.1, 0.54, 0.54), at * new(0.28, 0, 0), dark, LEATHER, Enum.PartType.Cylinder)
		piece(Vector3.new(0.1, 0.54, 0.54), at * new(-0.28, 0, 0), dark, LEATHER, Enum.PartType.Cylinder)
		piece(Vector3.new(0.13, 0.2, 0.2), new(side * 0.27, 0.42, -0.16), t.trim, BRASS)
	end
	rod(piece, 0.14, 1.5, -0.86, 0.42, t.trim, BRASS)
	piece(Vector3.new(0.5, 0.34, 1), new(0, 0.05, 0.5), dark, STEEL)
	piece(Vector3.new(0.3, 0.3, 0.1), new(0, 0.42, 1), t.blade, BRASS)
	piece(Vector3.new(0.18, 0.18, 0.12), new(0, 0.42, 1.03), t.accent, NEON).Name = "Accent"
	-- Handles: one to hold, one to steady.
	piece(Vector3.new(0.26, 0.62, 0.3), new(0, -0.4, 0.42) * angles(rad(-14), 0, 0), dark, LEATHER)
	piece(Vector3.new(0.24, 0.42, 0.28), new(0, -0.42, -1.05), dark, LEATHER)
	-- The mouth: two rings opening, then the burner itself.
	rod(piece, 0.86, 0.26, -2.06, 0, t.trim, STEEL)
	rod(piece, 1.08, 0.3, -2.3, 0, t.blade, t.edge)
	-- Four teeth round the mouth, a pilot light under it, a ribbed hose from the bottles and a carry bar.
	for index = 0, 3 do
		local a = rad(index * 90)
		piece(
			Vector3.new(0.14, 0.14, 0.42),
			new(math.cos(a) * 0.52, math.sin(a) * 0.52, -2.56)
				* angles(-math.sin(a) * 0.3, math.cos(a) * 0.3, 0),
			t.trim,
			STEEL
		)
	end
	rod(piece, 0.13, 0.7, -2.2, -0.62, t.trim, BRASS)
	piece(Vector3.new(0.16, 0.16, 0.16), new(0, -0.62, -2.62), t.accent, NEON, Enum.PartType.Ball).Name =
		"Accent"
	for index = 0, 5 do
		local s = index / 5
		piece(
			Vector3.new(0.2, 0.24, 0.24),
			new(0.44 + math.sin(s * math.pi) * 0.14, 0.3 - s * 0.42, 0.1 - s * 0.95) * angles(0, rad(70), 0),
			if index % 2 == 0 then dark else t.trim,
			if index % 2 == 0 then LEATHER else STEEL,
			Enum.PartType.Cylinder
		)
	end
	rod(piece, 0.14, 0.9, -1.35, 0.74, dark, LEATHER)
	for _, z in { -0.95, -1.75 } do
		piece(Vector3.new(0.1, 0.4, 0.1), new(0, 0.56, z), t.trim, STEEL)
	end
	local nozzle = rod(piece, 0.7, 0.2, -2.5, 0, t.accent, NEON)
	nozzle.Name = "Nozzle"
	light(nozzle, rgb(255, 140, 50), 9)
end

local function gun(piece: Piece, t: Theme)
	piece(Vector3.new(0.5, 0.56, 1.7), new(0, 0.02, -0.6), t.blade, STEEL)
	piece(Vector3.new(0.6, 0.2, 1.3), new(0, 0.32, -0.62), t.body, STEEL)
	piece(Vector3.new(0.3, 0.12, 1), new(0, 0.47, -0.55), t.trim, BRASS)
	for index = 0, 2 do -- cooling slots down each side
		piece(
			Vector3.new(0.54, 0.1, 0.16),
			new(0, 0.06, -0.3 - index * 0.32),
			t.body:Lerp(Color3.new(), 0.4),
			SMOOTH
		)
	end
	piece(Vector3.new(0.54, 0.05, 1.1), new(0, -0.14, -0.62), t.accent, NEON).Name = "Accent"
	piece(Vector3.new(0.34, 0.5, 0.36), new(0, -0.34, 0.1) * angles(rad(-12), 0, 0), t.body, LEATHER)
	piece(Vector3.new(0.12, 0.1, 0.5), new(0, -0.32, -0.36), t.trim, STEEL)
	rod(piece, 0.5, 0.5, -1.62, 0.04, t.body, STEEL)
	rod(piece, 0.62, 0.12, -1.76, 0.04, t.trim, BRASS)
	piece(Vector3.new(0.1, 0.16, 0.1), new(0, 0.58, -1.05), t.trim, STEEL)
	-- What makes it a light gun: four cells in a row on each side, a glass chamber on top with the light in it,
	-- a wide lens at the front and two short fins at the back.
	for index = 0, 3 do
		for _, side in { -1, 1 } do
			piece(
				Vector3.new(0.05, 0.13, 0.12),
				new(side * 0.265, 0.17, -0.2 - index * 0.2),
				t.accent:Lerp(t.body, index * 0.2),
				NEON
			).Name =
				"Accent"
		end
	end
	piece(Vector3.new(0.62, 0.22, 0.22), new(0, 0.6, -0.42) * ALONG, t.accent, NEON, Enum.PartType.Cylinder).Name =
		"Accent"
	piece(
		Vector3.new(0.74, 0.3, 0.3),
		new(0, 0.6, -0.42) * ALONG,
		t.blade,
		Enum.Material.Glass,
		Enum.PartType.Cylinder
	).Transparency =
		0.6
	for _, z in { -0.82, -0.02 } do
		rod(piece, 0.36, 0.09, z, 0.6, t.trim, BRASS)
	end
	rod(piece, 0.74, 0.1, -1.94, 0.04, t.body, STEEL)
	rod(piece, 0.8, 0.05, -1.99, 0.04, t.trim, BRASS)
	for _, side in { -1, 1 } do
		piece(
			Vector3.new(0.07, 0.42, 0.5),
			new(side * 0.24, 0.26, 0.34) * angles(rad(24), 0, side * rad(-14)),
			t.body,
			STEEL
		)
	end
	piece(Vector3.new(0.36, 0.08, 0.38), new(0, -0.6, 0.15) * angles(rad(-12), 0, 0), t.trim, BRASS)
	local tip = rod(piece, 0.46, 0.36, -2, 0.04, t.accent, NEON)
	light(tip, rgb(150, 200, 255), 10, 1.5)
end

-- nil for the Fist and Flash Step: bare hands need no model. `skin` is only needed for a hand that is not on
-- a dressed Beast.
function WeaponModels.build(hand: BasePart, weapon: string, skin: any?): Model?
	if weapon == "Fist" or weapon == "FlashStep" then
		return nil
	end
	local outfit = hand.Parent and hand.Parent:FindFirstChild("Outfit")
	local worn = skin or (outfit and outfit:GetAttribute("Skin"))
	local model, piece = build(hand, if weapon == "Gun" then "TagBlaster" else weapon)
	local theme = WeaponModels.theme(weapon, worn)
	if weapon == "Scythe" then
		scythe(piece, theme)
	elseif weapon == "Flamethrower" then
		flamethrower(piece, theme)
	else
		gun(piece, theme)
	end
	return model
end

return WeaponModels
