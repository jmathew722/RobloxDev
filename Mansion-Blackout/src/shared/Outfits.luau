--!strict
-- What everyone wears. Hiders and people in the lobby are all the same blocky figure; the Beast has
-- five costumes. Costumes are looks only: every piece is massless, never collides, never blocks a ray,
-- so no skin changes how anyone moves or gets hit. All of it is made from plain parts.

local Materials = require(script.Parent.Visuals.Materials)

local Outfits = {}

local rgb = Color3.fromRGB
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

-- `surface` is a key of Materials. A piece that hangs is held by a Weld, which a client may move a little.
export type Piece = {
	limb: string,
	size: Vector3,
	at: CFrame,
	color: Color3,
	material: Enum.Material,
	surface: string?,
	hangs: boolean,
	exact: boolean?, -- already the size and in the place it should be
}

Outfits.noob = { skin = rgb(244, 212, 71), torso = rgb(39, 85, 188), legs = rgb(70, 160, 69) }

type Look = {
	head: Color3,
	body: Color3,
	limb: Color3,
	cloth: Color3,
	metal: Color3, -- the plates
	accent: Color3, -- the light that names the skin
	edge: Color3,
	eyes: Color3,
	glow: boolean,
	particles: ColorSequence?,
}

local LOOKS: { [string]: Look } = {
	Default = {
		head = rgb(24, 25, 30),
		body = rgb(38, 39, 46),
		limb = rgb(30, 31, 37),
		cloth = rgb(52, 53, 62),
		metal = rgb(74, 77, 88),
		accent = rgb(232, 234, 238),
		edge = rgb(176, 182, 194),
		eyes = rgb(232, 240, 246),
		glow = false,
	},
	Fire = {
		head = rgb(24, 17, 16),
		body = rgb(44, 31, 28),
		limb = rgb(36, 26, 24),
		cloth = rgb(66, 34, 26),
		metal = rgb(56, 48, 48),
		accent = rgb(255, 122, 36),
		edge = rgb(150, 98, 52),
		eyes = rgb(255, 176, 72),
		glow = true,
		particles = ColorSequence.new(rgb(255, 170, 60), rgb(150, 30, 10)),
	},
	Ice = {
		head = rgb(16, 24, 42),
		body = rgb(28, 42, 68),
		limb = rgb(24, 35, 57),
		cloth = rgb(62, 82, 110),
		metal = rgb(168, 194, 212),
		accent = rgb(140, 218, 240),
		edge = rgb(214, 238, 248),
		eyes = rgb(196, 246, 255),
		glow = true,
		particles = ColorSequence.new(rgb(225, 245, 255), rgb(120, 190, 220)),
	},
	Electric = {
		head = rgb(18, 18, 34),
		body = rgb(32, 32, 56),
		limb = rgb(26, 26, 46),
		cloth = rgb(62, 48, 104),
		metal = rgb(52, 58, 92),
		accent = rgb(150, 132, 255),
		edge = rgb(108, 116, 170),
		eyes = rgb(206, 200, 255),
		glow = true,
		particles = ColorSequence.new(rgb(190, 205, 255), rgb(120, 80, 230)),
	},
	DarkLord = {
		head = rgb(14, 12, 16),
		body = rgb(26, 20, 27),
		limb = rgb(21, 17, 23),
		cloth = rgb(34, 24, 32),
		metal = rgb(42, 40, 50),
		accent = rgb(214, 34, 62),
		edge = rgb(112, 20, 44),
		eyes = rgb(255, 74, 84),
		glow = true,
	},
}

-- The Beast looks about an eighth bigger than a Hider. Only the costume is: the limbs inside it, which are what
-- moves, collides and is measured, stay the size of everybody's, and are not drawn. Every piece grows away from
-- the joint or the floor its limb turns on, so a hand is still where a weapon is held and a boot on the ground.
Outfits.GROWN = 1.12
type Fit = { pivot: Vector3, lift: number, tall: number }
local FITS: { [string]: Fit } = {
	Head = { pivot = Vector3.new(0, -0.6, 0), lift = 0.42, tall = 1.12 },
	Torso = { pivot = Vector3.new(0, -1, 0), lift = 0, tall = 1.2 },
	["Left Arm"] = { pivot = Vector3.new(0.5, 0.5, 0), lift = 0.2, tall = 1.12 },
	["Right Arm"] = { pivot = Vector3.new(-0.5, 0.5, 0), lift = 0.2, tall = 1.12 },
	["Left Leg"] = { pivot = Vector3.new(0.5, -1, 0), lift = 0, tall = 1.12 },
	["Right Leg"] = { pivot = Vector3.new(-0.5, -1, 0), lift = 0, tall = 1.12 },
}
local function fitted(limb: string, at: CFrame): CFrame
	local fit = FITS[limb]
	local from = at.Position - fit.pivot
	local spread = Vector3.new(from.X * Outfits.GROWN, from.Y * fit.tall + fit.lift, from.Z * Outfits.GROWN)
	return CFrame.new(fit.pivot + spread) * at.Rotation
end
-- What stands in for each limb: size, and where its middle is.
local SHELLS: { [string]: { Vector3 } } = {
	Head = { Vector3.new(1.32, 1.34, 1.3), Vector3.new(0, 0.42, 0) },
	Torso = { Vector3.new(2.2, 2.4, 1.1), Vector3.new(0, 0.2, 0) },
	["Left Arm"] = { Vector3.new(1.1, 2.22, 1.1), Vector3.new(-0.06, 0.13, 0) },
	["Right Arm"] = { Vector3.new(1.1, 2.22, 1.1), Vector3.new(0.06, 0.13, 0) },
	["Left Leg"] = { Vector3.new(1.08, 2, 1.08), Vector3.new(-0.04, 0, 0) },
	["Right Leg"] = { Vector3.new(1.08, 2, 1.08), Vector3.new(0.04, 0, 0) },
}

local METAL, FABRIC, LEATHER = "mansion.metal.steel", "skin.cloth.wool", "skin.leather.charcoal"
local LAVA, ICE = "skin.lava", "skin.ice"
type Surface = Enum.Material | string
local angles = CFrame.Angles

local function pieces(skin: string, look: Look): { Piece }
	local list: { Piece } = {}
	local shine: Surface = if look.glow then NEON else METAL
	local function add(
		limb: string,
		size: Vector3,
		at: CFrame,
		color: Color3,
		surface: Surface?,
		hangs: boolean?
	)
		local key = if type(surface) == "string" then surface else nil
		table.insert(list, {
			limb = limb,
			size = size,
			at = at,
			color = color,
			material = if key
				then (Enum.Material :: any)[Materials.BASE[key]]
				else (surface :: Enum.Material?) or SMOOTH,
			surface = key,
			hangs = hangs == true,
		})
	end
	-- The body itself, in the place of the hidden one.
	for limb, color in
		{
			Head = look.head,
			Torso = look.body,
			["Left Arm"] = look.limb,
			["Right Arm"] = look.limb,
			["Left Leg"] = look.limb,
			["Right Leg"] = look.limb,
		} :: { [string]: Color3 }
	do
		local shell = SHELLS[limb]
		table.insert(list, {
			limb = limb,
			size = shell[1],
			at = CFrame.new(shell[2]),
			color = color,
			material = SMOOTH,
			surface = nil,
			hangs = false,
			exact = true,
		})
	end
	local dark = look.head:Lerp(Color3.new(), 0.45)

	-- What every Beast wears, so that all of them are the Beast from across a room and from behind: a hood
	-- split over the brow, a visor set deep in it, plates down the shoulders, a mantle and a broken ring.
	add("Head", Vector3.new(1.1, 0.95, 0.12), CFrame.new(0, -0.02, -0.56), dark)
	add("Head", Vector3.new(1.5, 0.3, 1.45), CFrame.new(0, 0.62, 0.08), look.cloth, FABRIC)
	add("Head", Vector3.new(1.5, 1.35, 0.28), CFrame.new(0, 0, 0.72), look.cloth, FABRIC)
	add("Head", Vector3.new(0.9, 0.5, 0.5), CFrame.new(0, 0.45, 0.85) * angles(0.6, 0, 0), look.cloth, FABRIC)
	for _, side in { -1, 1 } do
		add("Head", Vector3.new(0.2, 1.35, 1.4), CFrame.new(side * 0.72, 0, 0.05), look.cloth, FABRIC)
		-- The split: each half of the hood falls to its own side.
		add(
			"Head",
			Vector3.new(0.86, 0.18, 0.62),
			CFrame.new(side * 0.42, 0.62, -0.5) * angles(math.rad(-20), 0, -side * math.rad(20)),
			look.cloth,
			FABRIC
		)
		if skin ~= "Electric" then -- that one has a visor instead
			add(
				"Head",
				Vector3.new(0.36, 0.09, 0.06),
				CFrame.new(side * 0.26, 0.1, -0.64) * angles(0, 0, side * math.rad(14)),
				look.eyes,
				NEON
			)
		end
		-- Layered collar, split at the throat.
		add(
			"Torso",
			Vector3.new(0.62, 0.8, 0.16),
			CFrame.new(side * 0.5, 1.08, -0.58) * angles(0, 0, -side * math.rad(24)),
			look.cloth,
			FABRIC
		)
		add(
			"Torso",
			Vector3.new(0.07, 0.8, 0.1),
			CFrame.new(side * 0.24, 1.04, -0.67) * angles(0, 0, -side * math.rad(24)),
			look.edge,
			METAL
		)
		local arm = if side < 0 then "Left Arm" else "Right Arm"
		for index = 0, 2 do
			add(
				arm,
				Vector3.new(1.4 - index * 0.1, 0.24, 1.36 - index * 0.08),
				CFrame.new(side * (0.1 + index * 0.03), 0.98 - index * 0.25, 0)
					* angles(0, 0, -side * math.rad(12)),
				look.metal:Lerp(look.head, index * 0.28),
				METAL
			)
		end
		add(arm, Vector3.new(1.1, 0.14, 1.1), CFrame.new(0, -0.5, 0), look.edge, METAL)
	end
	-- The cloak: a wide back, two torn tails over it and a bound hem.
	add("Torso", Vector3.new(1.9, 2.5, 0.14), CFrame.new(0, -0.25, 0.62), look.cloth, FABRIC, true)
	add(
		"Torso",
		Vector3.new(0.9, 1.4, 0.12),
		CFrame.new(-0.44, -1.3, 0.68) * angles(math.rad(-6), 0, math.rad(5)),
		look.cloth,
		FABRIC,
		true
	)
	add(
		"Torso",
		Vector3.new(0.8, 1.1, 0.12),
		CFrame.new(0.5, -1.15, 0.66) * angles(math.rad(-6), 0, math.rad(-6)),
		look.cloth:Lerp(look.head, 0.35),
		FABRIC,
		true
	)
	add("Torso", Vector3.new(2.08, 0.22, 1.08), CFrame.new(0, -0.85, 0), look.edge, METAL)
	for index = 1, 6 do
		local angle = math.rad(index * 60)
		add(
			"Torso",
			Vector3.new(0.36, 0.1, 0.08),
			CFrame.new(math.cos(angle) * 0.36, 0.25 + math.sin(angle) * 0.36, -0.54)
				* angles(0, 0, angle + math.pi / 2),
			look.accent,
			shine
		)
	end
	-- What is under the cloak: a fitted leather coat with a seam and lapels, a belt with a buckle and a pouch,
	-- greaves, bound boots and gauntlets. Close to the body, so the outline of a Beast stays what it was.
	local coat = look.body:Lerp(look.cloth, 0.3)
	add("Torso", Vector3.new(2.05, 1.62, 1.03), CFrame.new(0, 0.14, 0), coat, LEATHER)
	add("Torso", Vector3.new(0.05, 1.5, 0.05), CFrame.new(0, 0.12, -0.52), look.edge:Lerp(coat, 0.45), METAL)
	add("Torso", Vector3.new(0.42, 0.3, 0.1), CFrame.new(0, -0.85, -0.56), look.metal, METAL)
	add("Torso", Vector3.new(0.2, 0.12, 0.05), CFrame.new(0, -0.85, -0.63), look.accent, shine)
	add("Torso", Vector3.new(0.34, 0.4, 0.2), CFrame.new(0.72, -0.98, -0.56), dark, LEATHER)
	for _, side in { -1, 1 } do
		add(
			"Torso",
			Vector3.new(0.34, 1.1, 0.07),
			CFrame.new(side * 0.6, 0.34, -0.53) * angles(0, 0, side * math.rad(9)),
			look.cloth,
			LEATHER
		)
		add("Head", Vector3.new(0.06, 1.2, 0.1), CFrame.new(side * 0.66, -0.02, -0.68), look.edge, METAL)
		local arm = if side < 0 then "Left Arm" else "Right Arm"
		local leg = if side < 0 then "Left Leg" else "Right Leg"
		-- Gauntlet: two overlapping plates on the outside of the forearm and a ridge over the knuckles.
		for index = 0, 1 do
			add(
				arm,
				Vector3.new(0.14, 0.42, 0.86 - index * 0.12),
				CFrame.new(side * 0.54, -0.26 - index * 0.36, 0) * angles(0, 0, side * math.rad(5)),
				look.metal:Lerp(look.head, index * 0.25),
				METAL
			)
		end
		add(arm, Vector3.new(1.04, 0.34, 1.04), CFrame.new(0, -0.8, 0), dark, LEATHER)
		add(arm, Vector3.new(0.8, 0.12, 0.14), CFrame.new(0, -0.9, -0.52), look.edge, METAL)
		-- Greave with a knee cop, then the boot.
		add(leg, Vector3.new(0.62, 0.74, 0.12), CFrame.new(0, -0.28, -0.54), look.metal, METAL)
		add(
			leg,
			Vector3.new(0.4, 0.4, 0.12),
			CFrame.new(0, 0.16, -0.57) * angles(0, 0, math.rad(45)),
			look.metal:Lerp(look.edge, 0.3),
			METAL
		)
		add(leg, Vector3.new(1.05, 0.3, 1.05), CFrame.new(0, -0.6, 0), dark, LEATHER)
		add(leg, Vector3.new(1.06, 0.14, 1.12), CFrame.new(0, -0.94, -0.02), dark:Lerp(Color3.new(), 0.4))
		add(leg, Vector3.new(1.07, 0.06, 1.07), CFrame.new(0, -0.44, 0), look.edge:Lerp(dark, 0.3), METAL)

		-- Shoulders that make it a Beast in the dark: a raised blade of plate over each, edged, and a rib under it.
		add(
			arm,
			Vector3.new(0.2, 0.62, 1.3),
			CFrame.new(side * 0.52, 1.22, 0.02) * angles(0, 0, -side * math.rad(28)),
			look.metal,
			METAL
		)
		add(
			arm,
			Vector3.new(0.08, 0.1, 1.34),
			CFrame.new(side * 0.68, 1.5, 0.02) * angles(0, 0, -side * math.rad(28)),
			look.edge,
			METAL
		)
		add(arm, Vector3.new(0.9, 0.09, 1.16), CFrame.new(side * 0.05, 0.12, 0), look.cloth, FABRIC)
		add(arm, Vector3.new(1.09, 0.05, 1.09), CFrame.new(0, 0.02, 0), look.edge:Lerp(dark, 0.4), METAL)
		-- The hand: four fingers curled round nothing, a plate on each, and a thumb across them.
		for finger = 0, 3 do
			local z = -0.36 + finger * 0.24
			add(
				arm,
				Vector3.new(0.3, 0.3, 0.21),
				CFrame.new(-side * 0.42, -0.98, z) * angles(0, 0, side * math.rad(12)),
				dark:Lerp(look.limb, 0.6),
				LEATHER
			)
			add(
				arm,
				Vector3.new(0.13, 0.16, 0.17),
				CFrame.new(side * 0.5, -0.88, z) * angles(0, 0, side * math.rad(18)),
				look.metal:Lerp(look.edge, 0.35),
				METAL
			)
		end
		add(
			arm,
			Vector3.new(0.24, 0.42, 0.24),
			CFrame.new(-side * 0.3, -0.86, -0.52) * angles(math.rad(24), 0, side * math.rad(20)),
			dark:Lerp(look.limb, 0.6),
			LEATHER
		)
		-- Stitching down the coat and a worn, brighter edge where its plates rub.
		for stitch = 0, 3 do
			add(
				"Torso",
				Vector3.new(0.16, 0.035, 0.05),
				CFrame.new(side * 0.12, 0.62 - stitch * 0.32, -0.535) * angles(0, 0, side * math.rad(18)),
				look.edge:Lerp(coat, 0.35),
				FABRIC
			)
		end
		add(leg, Vector3.new(0.05, 0.7, 0.05), CFrame.new(side * 0.2, -0.28, -0.61), look.edge, METAL)
	end

	if skin == "Default" then
		-- Canvas and dark metal: a riveted brow, a jaw guard, straps, one silver clasp.
		add("Head", Vector3.new(1.18, 0.2, 0.14), CFrame.new(0, 0.36, -0.64), look.metal, METAL)
		for _, x in { -0.45, -0.15, 0.15, 0.45 } do
			add("Head", Vector3.new(0.08, 0.08, 0.06), CFrame.new(x, 0.36, -0.73), look.edge, METAL)
		end
		for _, side in { -1, 1 } do
			add(
				"Head",
				Vector3.new(0.6, 0.3, 0.16),
				CFrame.new(side * 0.28, -0.46, -0.64) * angles(0, side * 0.25, side * math.rad(28)),
				look.metal,
				METAL
			)
			add(
				"Torso",
				Vector3.new(0.18, 0.95, 1.1),
				CFrame.new(side * 0.8, 1.16, 0.12) * angles(0, 0, -side * math.rad(16)),
				look.cloth,
				FABRIC
			)
		end
		for index, y in { 0.62, 0.02, -0.42 } do
			add(
				"Torso",
				Vector3.new(2.06, 0.13, 1.06),
				CFrame.new(0, y, 0) * angles(0, 0, math.rad(if index == 2 then -9 else 7)),
				look.head,
				LEATHER
			)
		end
		add(
			"Torso",
			Vector3.new(0.34, 0.34, 0.12),
			CFrame.new(0, 0.86, -0.66) * angles(0, 0, math.rad(45)),
			look.accent,
			METAL
		)
	elseif skin == "Fire" then
		-- A furnace crest in two halves, vents in the shoulders, a grate over the chest, a burnt hem.
		for _, side in { -1, 1 } do
			for index = 0, 2 do
				add(
					"Head",
					Vector3.new(0.16, 0.95 - index * 0.2, 0.42),
					CFrame.new(side * (0.16 + index * 0.02), 1.12 - index * 0.14, -0.35 + index * 0.45)
						* angles(math.rad(-14 + index * 14), 0, -side * math.rad(10)),
					look.metal,
					LAVA
				)
				add(
					"Head",
					Vector3.new(0.06, 0.6 - index * 0.14, 0.1),
					CFrame.new(side * 0.06, 1.05 - index * 0.14, -0.35 + index * 0.45),
					look.accent,
					NEON
				)
			end
			local arm = if side < 0 then "Left Arm" else "Right Arm"
			for index = -1, 1 do
				add(
					arm,
					Vector3.new(0.1, 0.42, 1.44),
					CFrame.new(side * 0.1 + index * 0.32, 1.14, 0) * angles(0, 0, -side * math.rad(20)),
					look.edge,
					METAL
				)
			end
			add(arm, Vector3.new(0.9, 0.08, 1.3), CFrame.new(side * 0.1, 1.1, 0), look.accent, NEON)
		end
		for index = -2, 2 do
			add(
				"Torso",
				Vector3.new(0.09, 0.95, 0.1),
				CFrame.new(index * 0.22, 0.25, -0.62),
				look.edge,
				METAL
			)
		end
		for _, spec in
			{
				{ "Left Leg", 0.3, 25 },
				{ "Left Leg", -0.4, -20 },
				{ "Right Leg", 0.1, -25 },
				{ "Right Leg", -0.6, 20 },
				{ "Torso", -0.55, 12 },
			} :: { { any } }
		do
			add(
				spec[1],
				Vector3.new(0.52, 0.05, 0.06),
				CFrame.new(0, spec[2], -0.51) * angles(0, 0, math.rad(spec[3])),
				look.accent,
				NEON
			)
		end
		-- Obsidian: plates that never quite meet, with the fire showing between them.
		for _, side in { -1, 1 } do
			local limb = if side < 0 then "Left Leg" else "Right Leg"
			add(
				"Torso",
				Vector3.new(0.52, 0.56, 0.14),
				CFrame.new(side * 0.72, 0.62, -0.57) * angles(0, 0, side * math.rad(-12)),
				look.metal,
				LAVA
			)
			add(
				"Torso",
				Vector3.new(0.44, 0.62, 0.14),
				CFrame.new(side * 0.76, -0.12, -0.57) * angles(0, 0, side * math.rad(10)),
				look.metal,
				LAVA
			)
			add(
				"Torso",
				Vector3.new(0.42, 0.05, 0.08),
				CFrame.new(side * 0.74, 0.27, -0.55),
				look.accent,
				NEON
			)
			add(limb, Vector3.new(0.5, 0.36, 0.1), CFrame.new(0, 0.66, -0.54), look.metal, LAVA)
			add(
				"Torso",
				Vector3.new(0.5, 1.1, 0.1),
				CFrame.new(side * 0.5, 0.35, 0.72) * angles(0, 0, side * math.rad(8)),
				look.metal,
				LAVA
			)
		end
		add("Torso", Vector3.new(0.06, 1.2, 0.08), CFrame.new(0, 0.35, 0.72), look.accent, NEON)
		for index = -2, 2 do
			add(
				"Torso",
				Vector3.new(0.3, 0.45, 0.1),
				CFrame.new(index * 0.38, -1.75 - (index % 2) * 0.2, 0.74) * angles(0, 0, math.rad(45)),
				rgb(20, 14, 13)
			)
		end
	elseif skin == "Ice" then
		-- Shards of three heights leaning one way, cut cheeks, a frozen collar, a ridge down the back.
		for _, spec in { { -0.45, 0.7, -14 }, { -0.08, 1.35, -4 }, { 0.32, 0.95, 9 }, { 0.6, 0.5, 20 } } do
			add(
				"Head",
				Vector3.new(0.26, spec[2], 0.26),
				CFrame.new(spec[1], 0.7 + spec[2] / 2, 0.1)
					* angles(0, math.rad(45), 0)
					* angles(0, 0, -math.rad(spec[3])),
				look.accent,
				ICE
			)
		end
		for _, side in { -1, 1 } do
			add(
				"Head",
				Vector3.new(0.34, 0.62, 0.14),
				CFrame.new(side * 0.52, -0.24, -0.6) * angles(0, side * 0.5, side * math.rad(18)),
				look.metal,
				ICE
			)
			-- Facets: the breastplate is four flat faces turned a little from each other.
			for index = 0, 1 do
				add(
					"Torso",
					Vector3.new(0.62, 0.66, 0.14),
					CFrame.new(side * 0.6, 0.5 - index * 0.62, -0.55)
						* angles(math.rad(if index == 0 then 9 else -9), side * math.rad(-12), 0),
					look.metal:Lerp(look.accent, index * 0.35),
					ICE
				)
			end
			local limb = if side < 0 then "Left Leg" else "Right Leg"
			add(
				limb,
				Vector3.new(0.5, 0.6, 0.14),
				CFrame.new(side * 0.1, 0.6, -0.53) * angles(math.rad(6), side * math.rad(-10), 0),
				look.metal,
				ICE
			)
			-- Icicles under the pauldrons.
			for index = -1, 1 do
				add(
					if side < 0 then "Left Arm" else "Right Arm",
					Vector3.new(0.12, 0.36 - math.abs(index) * 0.1, 0.12),
					CFrame.new(side * 0.62, 0.32, index * 0.34) * angles(0, math.rad(45), 0),
					look.edge,
					ICE
				)
			end
			add(
				"Torso",
				Vector3.new(0.2, 1.15, 0.7),
				CFrame.new(side * 0.95, 1.3, 0.05) * angles(0, 0, -side * math.rad(26)),
				look.accent,
				ICE
			)
			local arm = if side < 0 then "Left Arm" else "Right Arm"
			local tall = if side < 0 then 0.55 else 0.95
			for index = 0, 1 do
				add(
					arm,
					Vector3.new(0.26, tall - index * 0.25, 0.26),
					CFrame.new(side * (0.3 - index * 0.45), 1.1 + tall / 2, 0) * angles(0, math.rad(45), 0),
					look.accent,
					ICE
				)
			end
		end
		for index = 0, 3 do
			add(
				"Torso",
				Vector3.new(0.22, 0.5, 0.6 - index * 0.1),
				CFrame.new(0, 0.85 - index * 0.5, 0.85) * angles(math.rad(35), 0, 0),
				look.edge,
				ICE
			)
		end
	elseif skin == "Electric" then
		-- Fins swept back, coils for shoulders, insulated panels and one narrow bolt of a visor.
		for _, side in { -1, 1 } do
			for index = 0, 1 do
				add(
					"Head",
					Vector3.new(0.09, 0.42, 1.5 - index * 0.35),
					CFrame.new(side * (0.6 + index * 0.18), 0.75 - index * 0.3, 0.55)
						* angles(math.rad(26), side * math.rad(12), 0),
					look.metal,
					METAL
				)
			end
			local arm = if side < 0 then "Left Arm" else "Right Arm"
			for index = 0, 3 do
				add(
					arm,
					Vector3.new(0.95 - index * 0.17, 0.12, 0.95 - index * 0.17),
					CFrame.new(side * 0.08, 1.2 + index * 0.19, 0) * angles(0, math.rad(45), 0),
					if index % 2 == 0 then look.accent else look.metal,
					if index % 2 == 0 then NEON else METAL
				)
			end
			-- Close black armour, each plate with one strip of light along its lower edge.
			for index = 0, 1 do
				local at = CFrame.new(side * 0.6, 0.52 - index * 0.62, -0.56)
					* angles(0, 0, side * math.rad(8 - index * 16))
				add("Torso", Vector3.new(0.66, 0.5, 0.12), at, look.metal, METAL)
				add(
					"Torso",
					Vector3.new(0.56, 0.045, 0.06),
					at * CFrame.new(0, -0.27, -0.03),
					look.accent,
					NEON
				)
			end
			add(
				if side < 0 then "Left Leg" else "Right Leg",
				Vector3.new(0.06, 1.1, 0.06),
				CFrame.new(side * 0.52, 0.2, 0),
				look.accent,
				NEON
			)
			add("Head", Vector3.new(0.06, 0.06, 1.1), CFrame.new(side * 0.83, 0.12, 0.05), look.accent, NEON)
		end
		for index = 0, 3 do -- a spine of insulators
			add(
				"Torso",
				Vector3.new(0.5 - index * 0.06, 0.14, 0.16),
				CFrame.new(0, 0.8 - index * 0.34, 0.76),
				if index % 2 == 0 then look.metal else look.accent,
				if index % 2 == 0 then METAL else NEON
			)
		end
		for index = -1, 1 do -- the visor
			add(
				"Head",
				Vector3.new(0.44, 0.07, 0.08),
				CFrame.new(index * 0.34, 0.1, -0.67) * angles(0, 0, math.rad(if index == 0 then -26 else 20)),
				look.eyes,
				NEON
			)
		end
		for _, limb in { "Left Leg", "Right Leg", "Left Arm", "Right Arm" } do
			for index = 0, 2 do
				add(
					limb,
					Vector3.new(0.07, 0.48, 0.06),
					CFrame.new(if index % 2 == 0 then 0.1 else -0.1, 0.1 - index * 0.36, -0.52)
						* angles(0, 0, math.rad(if index % 2 == 0 then 32 else -32)),
					look.accent,
					NEON
				)
			end
		end
	elseif skin == "DarkLord" then
		-- A crown of three points grown out of the hood, a tall flared collar lined with garnet, a mantle.
		local iron = rgb(86, 80, 102) -- brighter than the rest, or the crown is lost in a dark house
		add("Head", Vector3.new(1.56, 0.22, 1.52), CFrame.new(0, 0.8, 0.02), iron, METAL)
		for _, spec in { { -0.56, 0.95, 16 }, { 0, 1.45, 0 }, { 0.56, 0.95, -16 } } do
			local base = CFrame.new(spec[1], 0.85, -0.58) * angles(math.rad(-6), 0, math.rad(spec[3]))
			add(
				"Head",
				Vector3.new(0.36, spec[2] * 0.6, 0.2),
				base * CFrame.new(0, spec[2] * 0.3, 0),
				iron,
				METAL
			)
			add(
				"Head",
				Vector3.new(0.2, spec[2] * 0.45, 0.14),
				base * CFrame.new(0, spec[2] * 0.8, 0),
				iron,
				METAL
			)
			add(
				"Head",
				Vector3.new(0.16, 0.16, 0.1),
				base * CFrame.new(0, 0.16, -0.1) * angles(0, 0, math.rad(45)),
				look.accent,
				NEON
			)
		end
		for _, side in { -1, 1 } do
			local collar = CFrame.new(side * 0.95, 1.5, 0.28)
				* angles(math.rad(8), side * math.rad(18), -side * math.rad(24))
			add("Torso", Vector3.new(0.14, 1.7, 1.2), collar, look.metal, METAL)
			add(
				"Torso",
				Vector3.new(0.05, 1.6, 1.08),
				collar * CFrame.new(-side * 0.1, 0, 0),
				look.edge,
				FABRIC
			)
			add("Torso", Vector3.new(0.09, 2.1, 0.1), CFrame.new(side * 0.86, -0.4, 0.72), look.edge)
		end
		add(
			"Torso",
			Vector3.new(1.9, 1.5, 0.14),
			CFrame.new(0, 1.45, 0.84) * angles(math.rad(14), 0, 0),
			look.metal,
			METAL
		)
		add(
			"Torso",
			Vector3.new(1.76, 1.4, 0.05),
			CFrame.new(0, 1.45, 0.75) * angles(math.rad(14), 0, 0),
			look.edge,
			FABRIC
		)
		add(
			"Torso",
			Vector3.new(2.3, 1.7, 0.12),
			CFrame.new(0, -1.45, 0.82) * angles(math.rad(-10), 0, 0),
			look.cloth,
			FABRIC,
			true
		)
		-- Black iron over the coat, engraved, and a garnet at each shoulder.
		for _, side in { -1, 1 } do
			add(
				"Torso",
				Vector3.new(0.62, 1.05, 0.12),
				CFrame.new(side * 0.56, 0.2, -0.57) * angles(0, 0, side * math.rad(7)),
				look.metal,
				METAL
			)
			add(
				"Torso",
				Vector3.new(0.05, 0.9, 0.05),
				CFrame.new(side * 0.56, 0.2, -0.64) * angles(0, 0, side * math.rad(7)),
				look.edge
			)
			add(
				if side < 0 then "Left Arm" else "Right Arm",
				Vector3.new(0.12, 0.26, 0.26),
				CFrame.new(side * 0.82, 0.86, 0) * angles(math.rad(45), 0, 0),
				look.accent,
				ICE
			)
		end
		add(
			"Torso",
			Vector3.new(0.4, 0.4, 0.2),
			CFrame.new(0, 0.88, -0.68) * angles(0, 0, math.rad(45)),
			look.accent,
			ICE
		)
	end
	return list
end

local LIMBS = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }

local function paint(model: Model, colors: { [string]: Color3 })
	-- A BodyColors object would paint over these.
	for _, item in model:GetChildren() do
		if item:IsA("BodyColors") then
			item:Destroy()
		end
	end
	for _, name in LIMBS do
		local limb = model:FindFirstChild(name)
		if limb and limb:IsA("BasePart") then
			limb.Color = colors[name]
			limb.Transparency = 0
		end
	end
end

local function hold(limb: BasePart, part: Part, at: CFrame, hangs: boolean)
	if hangs then
		local weld = Instance.new("Weld")
		weld.Name = "Hang"
		weld.Part0, weld.Part1 = limb, part
		weld.C0 = at
		weld.Parent = part
	else
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = limb
		weld.Part1 = part
		weld.Parent = part
	end
end

-- The plain figure everybody starts as.
function Outfits.plain(model: Model)
	local c = Outfits.noob
	paint(model, {
		Head = c.skin,
		Torso = c.torso,
		["Left Arm"] = c.skin,
		["Right Arm"] = c.skin,
		["Left Leg"] = c.legs,
		["Right Leg"] = c.legs,
	})
	for _, name in { "Outfit", "Clothes" } do
		local old = model:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
end

local function add(
	model: Model,
	limb: string,
	size: Vector3,
	at: CFrame,
	color: Color3,
	surface: string?
): Part?
	local on = model:FindFirstChild(limb)
	if not on or not on:IsA("BasePart") then
		return nil
	end
	local part = Instance.new("Part")
	part.Size, part.Color = size, color
	part.Material = if surface then (Enum.Material :: any)[Materials.BASE[surface]] else SMOOTH
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
	part.CFrame = on.CFrame * at
	Materials.apply(part, surface, color)
	hold(on, part, at, false)
	return part
end

-- The blocky figure's own clothes: a collar, cuffs, a belt, a pocket, turn-ups and shoes. The same colours as
-- the figure, so it is still that figure. A Beast's costume takes them off again.
function Outfits.clothe(model: Model)
	local c = Outfits.noob
	local clothes = Instance.new("Model")
	clothes.Name = "Clothes"
	local pale, deep = c.torso:Lerp(Color3.new(1, 1, 1), 0.16), c.torso:Lerp(Color3.new(), 0.3)
	local hem, shoe = c.legs:Lerp(Color3.new(), 0.28), rgb(46, 40, 38)
	local cloth = "prop.cloth.linen"
	local list: { any } = {
		{ "Torso", Vector3.new(0.06, 1.3, 0.04), CFrame.new(0, 0.1, -0.52), deep },
		{ "Torso", Vector3.new(0.5, 0.46, 0.05), CFrame.new(0.5, 0.36, -0.52), pale, cloth },
		{ "Torso", Vector3.new(2.03, 0.2, 1.03), CFrame.new(0, -0.88, 0), shoe, "prop.leather" },
		{ "Torso", Vector3.new(0.3, 0.24, 0.06), CFrame.new(0, -0.88, -0.53), rgb(170, 134, 74) },
	}
	for index = 0, 2 do
		table.insert(list, {
			"Torso",
			Vector3.new(0.1, 0.1, 0.05),
			CFrame.new(0, 0.55 - index * 0.42, -0.54),
			pale,
		})
	end
	for _, side in { -1, 1 } do
		local arm = if side < 0 then "Left Arm" else "Right Arm"
		local leg = if side < 0 then "Left Leg" else "Right Leg"
		for _, item: any in
			{
				{
					"Torso",
					Vector3.new(0.56, 0.22, 0.12),
					CFrame.new(side * 0.3, 0.92, -0.5) * angles(0, 0, side * math.rad(20)),
					pale,
					cloth,
				},
				{ arm, Vector3.new(1.04, 0.74, 1.04), CFrame.new(0, 0.66, 0), c.torso, cloth },
				{ arm, Vector3.new(1.07, 0.12, 1.07), CFrame.new(0, 0.3, 0), deep, cloth },
				{ leg, Vector3.new(1.04, 0.14, 1.04), CFrame.new(0, -0.5, 0), hem, cloth },
				{ leg, Vector3.new(1.03, 0.36, 1.08), CFrame.new(0, -0.78, -0.02), shoe, "prop.leather" },
				{ leg, Vector3.new(1.06, 0.1, 1.14), CFrame.new(0, -0.96, -0.03), rgb(206, 198, 178) },
			}
		do
			table.insert(list, item)
		end
	end
	for _, item in list do
		local part = add(model, item[1], item[2], item[3], item[4], item[5])
		if part then
			part.Parent = clothes
		end
	end
	clothes.Parent = model
end

-- The colours of one bare Beast arm, for the hand its own player sees.
function Outfits.arm(skin: any): { limb: Color3, cloth: Color3, metal: Color3, accent: Color3, edge: Color3 }
	local look = LOOKS[skin] or LOOKS.Default
	return {
		limb = look.limb,
		cloth = look.cloth,
		metal = look.metal,
		accent = look.accent,
		edge = look.edge,
	}
end

-- Dresses a figure as the Beast. Unknown skins fall back to the original costume.
function Outfits.beast(model: Model, skin: string)
	local look = LOOKS[skin]
	if not look then
		skin, look = "Default", LOOKS.Default
	end
	Outfits.plain(model)
	paint(model, {
		Head = look.head,
		Torso = look.body,
		["Left Arm"] = look.limb,
		["Right Arm"] = look.limb,
		["Left Leg"] = look.limb,
		["Right Leg"] = look.limb,
	})
	local outfit = Instance.new("Model")
	outfit.Name = "Outfit"
	outfit:SetAttribute("Skin", skin)
	outfit:AddTag("BeastOutfit") -- the screens that may see it add its movement (CosmeticsController)
	for _, piece in pieces(skin, look) do
		local limb = model:FindFirstChild(piece.limb)
		if limb and limb:IsA("BasePart") then
			local part = Instance.new("Part")
			local at = if piece.exact then piece.at else fitted(piece.limb, piece.at)
			part.Size = if piece.exact then piece.size else piece.size * Outfits.GROWN
			part.Color = piece.color
			part.Material = piece.material
			part.TopSurface = Enum.SurfaceType.Smooth
			part.BottomSurface = Enum.SurfaceType.Smooth
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			part.CFrame = limb.CFrame * at
			Materials.apply(part, piece.surface, piece.color)
			hold(limb, part, at, piece.hangs)
			part.Parent = outfit
			limb.Transparency = 1
		end
	end
	outfit.Parent = model
	local torso = model:FindFirstChild("Torso")
	if look.particles and torso then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "Aura"
		emitter.Color = look.particles
		emitter.LightEmission = if skin == "Fire" then 0.6 else 0.2
		emitter.Rate = 5
		emitter.Lifetime = NumberRange.new(0.8, 1.4)
		emitter.Speed = NumberRange.new(0.6, 1.2)
		emitter.Acceleration = Vector3.new(0, if skin == "Fire" then 1.5 else -1, 0)
		emitter.Size = NumberSequence.new(0.16, 0)
		emitter.Transparency = NumberSequence.new(0.3, 1)
		emitter.Parent = outfit:FindFirstChildWhichIsA("BasePart")
	end
end

return Outfits
