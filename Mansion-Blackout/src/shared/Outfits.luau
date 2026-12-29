--!strict
-- What everyone wears. Hiders and people in the lobby are all the same blocky figure; the Beast has
-- four costumes. Costumes are looks only: every piece is massless, never collides, never blocks a ray,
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
	accent: Color3,
	glow: boolean,
	particles: ColorSequence?,
}

local LOOKS: { [string]: Look } = {
	Default = {
		head = rgb(24, 22, 28),
		body = rgb(38, 36, 44),
		limb = rgb(30, 28, 35),
		cloth = rgb(50, 47, 58),
		accent = rgb(232, 228, 218),
		glow = false,
	},
	Fire = {
		head = rgb(22, 16, 15),
		body = rgb(44, 30, 27),
		limb = rgb(34, 23, 21),
		cloth = rgb(92, 34, 20),
		accent = rgb(214, 96, 22),
		glow = true,
		particles = ColorSequence.new(rgb(255, 170, 60), rgb(150, 30, 10)),
	},
	Ice = {
		head = rgb(16, 22, 38),
		body = rgb(30, 42, 66),
		limb = rgb(24, 34, 54),
		cloth = rgb(70, 88, 112),
		accent = rgb(120, 196, 220),
		glow = true,
		particles = ColorSequence.new(rgb(225, 245, 255), rgb(120, 190, 220)),
	},
	Electric = {
		head = rgb(20, 18, 32),
		body = rgb(34, 32, 54),
		limb = rgb(27, 25, 43),
		cloth = rgb(56, 48, 92),
		accent = rgb(112, 130, 255),
		glow = true,
		particles = ColorSequence.new(rgb(190, 205, 255), rgb(120, 80, 230)),
	},
}

local function pieces(skin: string, look: Look): { Piece }
	local list: { Piece } = {}
	local shine = if look.glow then NEON else SMOOTH
	local function add(limb: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
		table.insert(
			list,
			{ limb = limb, size = size, at = at, color = color, material = material or SMOOTH }
		)
	end
	-- V5: a high collar split at the throat, a mantle heavier on one shoulder, a mask set back in the hood
	-- and a chin of it below, so the figure reads as the Beast from across a room and from behind.
	local mask = look.head:Lerp(Color3.new(), 0.45)
	add("Head", Vector3.new(1.1, 0.95, 0.12), CFrame.new(0, -0.02, -0.56), mask)
	add(
		"Head",
		Vector3.new(0.5, 0.34, 0.14),
		CFrame.new(0, -0.5, -0.6) * CFrame.Angles(0, 0, math.rad(45)),
		mask
	)
	add(
		"Head",
		Vector3.new(1.62, 0.2, 0.5),
		CFrame.new(0, 0.6, -0.55) * CFrame.Angles(math.rad(-20), 0, 0),
		look.cloth
	)
	for _, side in { -1, 1 } do
		add(
			"Torso",
			Vector3.new(0.18, 0.95, 1.15),
			CFrame.new(side * 0.8, 1.2, 0.12) * CFrame.Angles(0, 0, -side * math.rad(16)),
			look.cloth
		)
		add(
			"Torso",
			Vector3.new(0.6, 0.9, 0.16),
			CFrame.new(side * 0.5, 1.12, -0.56) * CFrame.Angles(0, 0, -side * math.rad(24)),
			look.cloth
		)
		add(
			"Torso",
			Vector3.new(0.07, 0.86, 0.08),
			CFrame.new(side * 0.24, 1.08, -0.66) * CFrame.Angles(0, 0, -side * math.rad(24)),
			look.accent,
			shine
		)
	end
	add("Torso", Vector3.new(1.7, 1, 0.18), CFrame.new(0, 1.2, 0.68), look.cloth)
	for index = 0, 2 do -- the heavy side: three plates, one over the other
		add(
			"Right Arm",
			Vector3.new(1.42 - index * 0.1, 0.24, 1.42 - index * 0.08),
			CFrame.new(0.1 + index * 0.04, 0.98 - index * 0.26, 0) * CFrame.Angles(0, 0, math.rad(-12)),
			look.cloth:Lerp(look.head, index * 0.3)
		)
	end
	add(
		"Right Arm",
		Vector3.new(0.2, 0.75, 0.2),
		CFrame.new(0.42, 1.4, 0) * CFrame.Angles(0, 0, math.rad(-20)),
		look.accent
	)
	add(
		"Torso",
		Vector3.new(0.9, 1.5, 0.12),
		CFrame.new(-0.42, -1.3, 0.66) * CFrame.Angles(math.rad(-6), 0, math.rad(5)),
		look.cloth
	)
	-- Hood, eyes and horns.
	add("Head", Vector3.new(1.5, 0.35, 1.5), CFrame.new(0, 0.62, 0.05), look.cloth)
	add("Head", Vector3.new(1.5, 1.3, 0.3), CFrame.new(0, 0, 0.7), look.cloth)
	for _, side in { -1, 1 } do
		add("Head", Vector3.new(0.22, 1.3, 1.4), CFrame.new(side * 0.7, 0, 0.05), look.cloth)
		add(
			"Head",
			Vector3.new(0.34, 0.09, 0.06),
			CFrame.new(side * 0.26, 0.1, -0.64) * CFrame.Angles(0, 0, side * math.rad(14)),
			look.accent,
			NEON
		)
		local tilt = CFrame.new(side * 0.55, 0.95, 0) * CFrame.Angles(0, 0, -side * math.rad(28))
		add("Head", Vector3.new(0.26, 0.6, 0.26), tilt, look.accent)
		add("Head", Vector3.new(0.16, 0.4, 0.16), tilt * CFrame.new(-side * 0.06, 0.45, 0), look.accent)
		-- Shoulders and cuffs.
		local arm = if side < 0 then "Left Arm" else "Right Arm"
		add(arm, Vector3.new(1.2, 0.4, 1.2), CFrame.new(0, 0.95, 0), look.cloth)
		add(arm, Vector3.new(1.1, 0.14, 1.1), CFrame.new(0, -0.5, 0), look.accent, shine)
	end
	-- Cloak, belt and the emblem: a ring broken by one bar.
	add("Torso", Vector3.new(1.9, 2.5, 0.16), CFrame.new(0, -0.25, 0.62), look.cloth)
	add("Torso", Vector3.new(2.08, 0.22, 1.08), CFrame.new(0, -0.85, 0), look.accent, shine)
	for index = 1, 6 do
		local angle = math.rad(index * 60)
		add(
			"Torso",
			Vector3.new(0.36, 0.1, 0.08),
			CFrame.new(math.cos(angle) * 0.36, 0.25 + math.sin(angle) * 0.36, -0.54)
				* CFrame.Angles(0, 0, angle + math.pi / 2),
			look.accent,
			shine
		)
	end
	add("Torso", Vector3.new(0.12, 1, 0.08), CFrame.new(0, 0.25, -0.55), look.accent, shine)
	if skin == "Ice" then
		for _, spec in
			{
				{ "Left Arm", -0.25, 0.7 },
				{ "Left Arm", 0.2, 0.45 },
				{ "Right Arm", 0.25, 0.7 },
				{ "Right Arm", -0.2, 0.45 },
			}
		do
			local height = spec[3] :: number
			add(
				spec[1] :: string,
				Vector3.new(0.24, height, 0.24),
				CFrame.new(spec[2] :: number, 1.1 + height / 2, 0) * CFrame.Angles(0, math.rad(45), 0),
				look.accent,
				Enum.Material.Glass
			)
		end
	elseif skin == "Electric" then
		-- Zigzag bolts down the legs and arms, and two short coils on the shoulders.
		local violet = rgb(150, 100, 240)
		for _, limb in { "Left Leg", "Right Leg", "Left Arm", "Right Arm" } do
			for index = 0, 2 do
				add(
					limb,
					Vector3.new(0.1, 0.5, 0.06),
					CFrame.new(if index % 2 == 0 then 0.1 else -0.1, 0.35 - index * 0.38, -0.52)
						* CFrame.Angles(0, 0, math.rad(if index % 2 == 0 then 32 else -32)),
					if index == 1 then violet else look.accent,
					NEON
				)
			end
		end
		for _, limb in { "Left Arm", "Right Arm" } do
			for index = 0, 2 do
				add(
					limb,
					Vector3.new(0.5 - index * 0.12, 0.09, 0.5 - index * 0.12),
					CFrame.new(0, 1.25 + index * 0.2, 0) * CFrame.Angles(0, math.rad(45), 0),
					if index == 1 then violet else look.accent,
					NEON
				)
			end
		end
	elseif skin == "Fire" then
		for _, spec in
			{ { "Left Leg", 0.3 }, { "Left Leg", -0.4 }, { "Right Leg", 0.1 }, { "Right Leg", -0.6 } }
		do
			add(
				spec[1] :: string,
				Vector3.new(0.5, 0.08, 0.06),
				CFrame.new(0, spec[2] :: number, -0.51) * CFrame.Angles(0, 0, math.rad(25)),
				look.accent,
				NEON
			)
		end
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
