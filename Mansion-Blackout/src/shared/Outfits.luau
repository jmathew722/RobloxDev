--!strict
-- What everyone wears. Hiders and people in the lobby are all the same blocky figure; the Beast has
-- five costumes. Costumes are looks only: every piece is massless, never collides, never blocks a ray,
-- so no skin changes how anyone moves or gets hit. All of it is made from plain parts.

local Outfits = {}

local rgb = Color3.fromRGB
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

export type Piece = { limb: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material }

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

local METAL, FABRIC, GLASS = Enum.Material.Metal, Enum.Material.Fabric, Enum.Material.Glass
local angles = CFrame.Angles

local function pieces(skin: string, look: Look): { Piece }
	local list: { Piece } = {}
	local shine = if look.glow then NEON else METAL
	local function add(limb: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
		table.insert(
			list,
			{ limb = limb, size = size, at = at, color = color, material = material or SMOOTH }
		)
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
	add("Torso", Vector3.new(1.9, 2.5, 0.14), CFrame.new(0, -0.25, 0.62), look.cloth, FABRIC)
	add(
		"Torso",
		Vector3.new(0.9, 1.4, 0.12),
		CFrame.new(-0.44, -1.3, 0.68) * angles(math.rad(-6), 0, math.rad(5)),
		look.cloth,
		FABRIC
	)
	add(
		"Torso",
		Vector3.new(0.8, 1.1, 0.12),
		CFrame.new(0.5, -1.15, 0.66) * angles(math.rad(-6), 0, math.rad(-6)),
		look.cloth:Lerp(look.head, 0.35),
		FABRIC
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
				look.head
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
					Enum.Material.Basalt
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
				GLASS
			)
		end
		for _, side in { -1, 1 } do
			add(
				"Head",
				Vector3.new(0.34, 0.62, 0.14),
				CFrame.new(side * 0.52, -0.24, -0.6) * angles(0, side * 0.5, side * math.rad(18)),
				look.metal
			)
			add(
				"Torso",
				Vector3.new(0.2, 1.15, 0.7),
				CFrame.new(side * 0.95, 1.3, 0.05) * angles(0, 0, -side * math.rad(26)),
				look.accent,
				GLASS
			)
			local arm = if side < 0 then "Left Arm" else "Right Arm"
			local tall = if side < 0 then 0.55 else 0.95
			for index = 0, 1 do
				add(
					arm,
					Vector3.new(0.26, tall - index * 0.25, 0.26),
					CFrame.new(side * (0.3 - index * 0.45), 1.1 + tall / 2, 0) * angles(0, math.rad(45), 0),
					look.accent,
					GLASS
				)
			end
		end
		for index = 0, 3 do
			add(
				"Torso",
				Vector3.new(0.22, 0.5, 0.6 - index * 0.1),
				CFrame.new(0, 0.85 - index * 0.5, 0.85) * angles(math.rad(35), 0, 0),
				look.edge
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
			add("Torso", Vector3.new(0.5, 0.7, 0.1), CFrame.new(side * 0.68, 0.2, -0.54), look.cloth)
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
			add("Torso", Vector3.new(0.14, 1.7, 1.2), collar, look.metal)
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
			look.metal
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
			FABRIC
		)
		add(
			"Torso",
			Vector3.new(0.4, 0.4, 0.2),
			CFrame.new(0, 0.88, -0.68) * angles(0, 0, math.rad(45)),
			look.accent,
			GLASS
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
		end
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
	local old = model:FindFirstChild("Outfit")
	if old then
		old:Destroy()
	end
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
	for _, piece in pieces(skin, look) do
		local limb = model:FindFirstChild(piece.limb)
		if limb and limb:IsA("BasePart") then
			local part = Instance.new("Part")
			part.Size = piece.size
			part.Color = piece.color
			part.Material = piece.material
			part.TopSurface = Enum.SurfaceType.Smooth
			part.BottomSurface = Enum.SurfaceType.Smooth
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			part.CFrame = limb.CFrame * piece.at
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = limb
			weld.Part1 = part
			weld.Parent = part
			part.Parent = outfit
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
