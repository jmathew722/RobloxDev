--!strict
-- The Great Samurai as everybody sees it: red lacquered plates over dark cloth, a horned helmet, and a katana in
-- its sheath at the hip. Only drawn, one set per Samurai, over whatever body the player has: nothing collides
-- with it and the body underneath stays the size it is.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Materials = require(ReplicatedStorage.Shared.Visuals.Materials)
local Quality = require(script.Parent.Quality)

local SamuraiArmor = {}

local rgb = Color3.fromRGB
local RED, DEEP, CLOTH, GOLD, STEEL, PALE, SPLIT =
	rgb(158, 24, 30),
	rgb(104, 14, 22),
	rgb(34, 30, 38),
	rgb(200, 160, 82),
	rgb(206, 212, 222),
	rgb(226, 150, 132),
	rgb(14, 10, 12)
SamuraiArmor.BLACK, SamuraiArmor.EDGE = rgb(12, 11, 16), rgb(214, 206, 232)

-- A stretch of the body, on any figure a player can have.
type Limb = { part: BasePart, frame: CFrame, size: Vector3 }
type Piece = {
	part: BasePart,
	limb: string,
	at: CFrame,
	when: string, -- "Always", "Intact" or "Cracked"
	tilt: CFrame?, -- how it hangs once cracked
}
export type Blade = { parts: { { part: BasePart, at: CFrame } } }
export type Suit = {
	body: Model,
	model: Model,
	limbs: { [string]: Limb },
	pieces: { Piece },
	hilt: { BasePart }, -- what leaves the sheath with the blade
	blade: Blade,
	dark: Blade,
}

-- R15 name, R6 name, and which share of the R6 limb it is: middle and height, from -0.5 to 0.5.
local LIMBS: { [string]: { any } } = {
	head = { "Head", "Head", 0, 1 },
	chest = { "UpperTorso", "Torso", 0.15, 0.7 },
	hip = { "LowerTorso", "Torso", -0.35, 0.3 },
	armL = { "LeftUpperArm", "Left Arm", 0.25, 0.5 },
	armR = { "RightUpperArm", "Right Arm", 0.25, 0.5 },
	foreL = { "LeftLowerArm", "Left Arm", -0.2, 0.45 },
	foreR = { "RightLowerArm", "Right Arm", -0.2, 0.45 },
	shinL = { "LeftLowerLeg", "Left Leg", -0.2, 0.5 },
	shinR = { "RightLowerLeg", "Right Leg", -0.2, 0.5 },
	thighL = { "LeftUpperLeg", "Left Leg", 0.28, 0.44 },
	thighR = { "RightUpperLeg", "Right Leg", 0.28, 0.44 },
}

local function limbsOf(body: Model): { [string]: Limb }
	local limbs: { [string]: Limb } = {}
	for name, spec in LIMBS do
		local modern = body:FindFirstChild(spec[1])
		local part = modern or body:FindFirstChild(spec[2])
		if part and part:IsA("BasePart") then
			local size = part.Size
			if (modern and body:FindFirstChild("UpperTorso")) or name == "head" then
				-- A classic head is wider than what is seen of it.
				local seen = if name == "head" then math.min(size.X, size.Y * 1.05) else size.X
				limbs[name] = {
					part = part,
					frame = CFrame.new(),
					size = Vector3.new(seen, size.Y, math.min(size.Z, seen)),
				}
			else
				limbs[name] = {
					part = part,
					frame = CFrame.new(0, size.Y * spec[3], 0),
					size = Vector3.new(size.X, size.Y * spec[4], size.Z),
				}
			end
		end
	end
	return limbs
end

-- Which material each picture was made for.
local UNDER: { [string]: Enum.Material } = {
	["prop.leather"] = Enum.Material.Leather,
	["prop.cloth.linen"] = Enum.Material.Carpet,
	["mansion.metal.brass"] = Enum.Material.Metal,
}

local function make(size: Vector3, color: Color3, surface: string?, class: string?): BasePart
	local item = Instance.new((class or "Part") :: any) :: BasePart
	item.Anchored = true
	item.CanCollide, item.CanQuery, item.CanTouch, item.CastShadow = false, false, false, false
	item.Material = Enum.Material.SmoothPlastic
	item.Color = color
	item.Size = size
	if surface then
		item.Material = UNDER[surface]
		Materials.apply(item, surface, color)
	end
	return item
end

-- Lies along -Z from the hand: grip, guard, and a blade of three pieces that bend a little.
function SamuraiArmor.blade(black: boolean): Blade
	local steel, edge = if black then SamuraiArmor.BLACK else STEEL, if black then SamuraiArmor.EDGE else PALE
	local parts: { { part: BasePart, at: CFrame } } = {}
	local function add(size: Vector3, at: CFrame, color: Color3, metal: boolean?)
		local item = make(size, color)
		item.Reflectance = if metal and not black then 0.18 else 0
		table.insert(parts, { part = item, at = at })
	end
	add(Vector3.new(0.16, 0.22, 0.95), CFrame.new(0, 0, 0.1), CLOTH)
	add(Vector3.new(0.5, 0.5, 0.08), CFrame.new(0, 0, -0.42), GOLD)
	local frame = CFrame.new(0, 0, -0.46)
	for _ = 1, 3 do
		frame *= CFrame.Angles(0.045, 0, 0)
		add(Vector3.new(0.07, 0.24, 1.06), frame * CFrame.new(0, 0, -0.52), steel, true)
		add(Vector3.new(0.03, 0.05, 1.06), frame * CFrame.new(0, -0.13, -0.52), edge)
		frame *= CFrame.new(0, 0, -1.03)
	end
	return { parts = parts }
end

function SamuraiArmor.hold(blade: Blade, at: CFrame?, parent: Instance)
	for _, item in blade.parts do
		if at then
			item.part.CFrame = at * item.at
		end
		item.part.Parent = if at then parent else nil
	end
end

function SamuraiArmor.new(body: Model, level: Quality.Level): Suit
	local limbs = limbsOf(body)
	local model = Instance.new("Model")
	model.Name = "SamuraiArmor"
	local pieces: { Piece } = {}
	local fine = level ~= "Low"
	-- Sizes and places are shares of the limb, so the plates fit every avatar; `pad` is in studs.
	local function add(
		limb: string,
		share: Vector3,
		pad: Vector3,
		at: Vector3,
		color: Color3,
		surface: string?,
		turn: CFrame?,
		when: string?,
		tilt: CFrame?,
		class: string?
	): BasePart?
		local there = limbs[limb]
		if not there then
			return nil
		end
		local item = make(there.size * share + pad, color, surface, class)
		table.insert(pieces, {
			part = item,
			limb = limb,
			at = CFrame.new(there.size * at) * (turn or CFrame.new()),
			when = when or "Always",
			tilt = tilt,
		})
		return item
	end
	local function v(x: number, y: number, z: number): Vector3
		return Vector3.new(x, y, z)
	end
	local lacquer, cloth, brass = "prop.leather", "prop.cloth.linen", "mansion.metal.brass"
	local none = Vector3.zero

	-- Breast and back: overlapping rows, each a little wider than the one above it.
	for row = 0, 3 do
		add(
			"chest",
			v(1, 0.25, 1),
			v(0.16 + row * 0.03, 0.03, 0.2 + row * 0.04),
			v(0, 0.36 - row * 0.24, 0),
			if row % 2 == 0 then RED else DEEP,
			lacquer,
			nil,
			nil,
			if row == 1
				then CFrame.Angles(0, 0, 0.09)
				elseif row == 2 then CFrame.new(0.06, -0.05, -0.05) * CFrame.Angles(0, 0, -0.13)
				else nil
		)
		if fine then
			add(
				"chest",
				v(1, 0, 1),
				v(0.2 + row * 0.03, 0.05, 0.24 + row * 0.04),
				v(0, 0.24 - row * 0.24, 0),
				GOLD,
				brass
			)
		end
	end
	-- What a hit leaves: dark splits across the front, lighter wood where the lacquer is gone.
	for index, spec in
		{
			{ -0.18, 0.22, 0.9, 0.7 },
			{ 0.02, 0.02, -0.6, 0.8 },
			{ 0.2, -0.16, 0.75, 0.6 },
			{ 0.12, 0.3, -0.35, 0.45 },
			{ -0.26, -0.2, -0.9, 0.5 },
		} :: { { number } }
	do
		for step, color in { PALE, SPLIT } do
			add(
				"chest",
				v(0, 0, 1),
				v(
					if step == 1 then 0.17 else 0.08,
					spec[4] * (if step == 1 then 0.86 else 1),
					0.32 + step * 0.02
				),
				v(spec[1], spec[2], 0),
				color,
				nil,
				CFrame.Angles(0, 0, spec[3] + index * 0.02),
				"Cracked"
			)
		end
	end
	-- Sash and skirt.
	add("hip", v(1, 0.5, 1), v(0.24, 0.1, 0.26), v(0, 0.35, 0), CLOTH, cloth)
	for _, side in { -1, 1 } do
		for row = 0, 1 do
			add(
				if side < 0 then "thighL" else "thighR",
				v(0.96, 0.3, 1),
				v(0.12 + row * 0.05, 0, 0.18 + row * 0.08),
				v(0, 0.34 - row * 0.28, 0),
				if row == 0 then DEEP else RED,
				lacquer,
				nil,
				nil,
				if side > 0 and row == 1 then CFrame.Angles(0, 0, 0.16) else nil
			)
		end
		-- Shoulder plates hang outwards. A hit takes the lowest one on the left.
		local arm = if side < 0 then "armL" else "armR"
		for row = 0, 2 do
			add(
				arm,
				v(0.5, 0.3, 1),
				v(0.12, 0, 0.3),
				v(side * (0.42 + row * 0.06), 0.42 - row * 0.3, 0),
				if row % 2 == 0 then RED else DEEP,
				lacquer,
				CFrame.Angles(0, 0, side * (0.22 + row * 0.06)),
				if side < 0 and row == 2 then "Intact" else nil,
				if side < 0 and row == 1 then CFrame.Angles(0.12, 0, -0.3) else nil
			)
		end
		if fine then
			add(
				arm,
				v(0.5, 0, 1),
				v(0.16, 0.07, 0.34),
				v(side * 0.42, 0.58, 0),
				GOLD,
				brass,
				CFrame.Angles(0, 0, side * 0.22)
			)
		end
		local fore, shin = if side < 0 then "foreL" else "foreR", if side < 0 then "shinL" else "shinR"
		add(fore, v(1, 0.7, 1), v(0.1, 0, 0.1), none, CLOTH, cloth)
		add(fore, v(0.34, 0.66, 0.9), v(0.12, 0, 0.1), v(side * 0.42, 0, 0), RED, lacquer)
		add(shin, v(1, 0.8, 1), v(0.08, 0, 0.08), none, CLOTH, cloth)
		add(shin, v(0.8, 0.78, 0.3), v(0, 0, 0.12), v(0, 0, -0.42), RED, lacquer)
	end
	-- The helmet leaves the face free: a bowl, a brim, a neck guard and a pair of blades for a crest.
	local bowl = add("head", v(1, 0.6, 1), v(0.26, 0, 0.26), v(0, 0.36, 0.02), RED, lacquer)
	if bowl then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Scale = Vector3.new(1, 1.35, 1)
		mesh.Parent = bowl
	end
	add("head", v(1, 0.09, 1), v(0.32, 0, 0.34), v(0, 0.3, 0), CLOTH, nil)
	add(
		"head",
		v(1, 0.06, 0.35),
		v(0.22, 0, 0.1),
		v(0, 0.28, -0.6),
		DEEP,
		lacquer,
		CFrame.Angles(-0.25, 0, 0)
	)
	for row = 0, 2 do
		add(
			"head",
			v(1.05, 0.16, 0.16),
			v(0.24 + row * 0.12, 0, 0.06),
			v(0, 0.16 - row * 0.16, 0.6 + row * 0.07),
			if row % 2 == 0 then RED else DEEP,
			lacquer,
			CFrame.Angles(-0.3, 0, 0)
		)
		for _, side in { -1, 1 } do
			add(
				"head",
				v(0.12, 0.16, 0.7),
				v(0.05, 0, 0.1),
				v(side * (0.6 + row * 0.05), 0.16 - row * 0.16, 0.24),
				if row % 2 == 0 then RED else DEEP,
				lacquer,
				CFrame.Angles(0, 0, side * 0.3)
			)
		end
	end
	for _, side in { -1, 1 } do
		-- The left one snaps short when the armour goes.
		for step = 0, 1 do
			add(
				"head",
				none,
				v(0.13 - step * 0.03, 0.5, 0.07),
				v(side * (0.17 + step * 0.16), 0.62 + step * 0.32, -0.56),
				GOLD,
				brass,
				CFrame.Angles(0, 0, -side * (0.5 - step * 0.18)),
				if side < 0 and step == 1 then "Intact" else nil
			)
		end
	end
	add("head", none, v(0.24, 0.24, 0.08), v(0, 0.46, -0.58), GOLD, brass, CFrame.Angles(0, 0, math.pi / 4))

	-- The sheath at the left hip, slanting back, and what shows of the sword while it is in there.
	local hilt: { BasePart } = {}
	local slant = CFrame.new(-0.24, 0.1, 0) * CFrame.Angles(-0.5, 0.12, 0)
	local function sheath(size: Vector3, at: CFrame, color: Color3, surface: string?): BasePart?
		return add("hip", none, size, v(-0.5, 0.35, 0), color, surface, slant * at)
	end
	sheath(v(0.17, 0.27, 3), CFrame.new(0, 0, 1.1), DEEP, lacquer)
	sheath(v(0.21, 0.31, 0.16), CFrame.new(0, 0, -0.36), GOLD, brass)
	sheath(v(0.21, 0.31, 0.2), CFrame.new(0, 0, 2.55), GOLD, brass)
	for _, item in
		{
			sheath(v(0.46, 0.46, 0.08), CFrame.new(0, 0, -0.5), GOLD, brass),
			sheath(v(0.16, 0.22, 0.95), CFrame.new(0, 0, -1), CLOTH, cloth),
			sheath(v(0.19, 0.25, 0.1), CFrame.new(0, 0, -1.5), GOLD, brass),
		} :: { BasePart }
	do
		table.insert(hilt, item)
	end
	return {
		body = body,
		model = model,
		limbs = limbs,
		pieces = pieces,
		hilt = hilt,
		blade = SamuraiArmor.blade(false),
		dark = SamuraiArmor.blade(true),
	}
end

-- Where the right hand holds a sword. Its blade points the way the forearm does.
function SamuraiArmor.grip(suit: Suit): CFrame?
	local fore = suit.limbs.foreR
	if not fore or not fore.part.Parent then
		return nil
	end
	return fore.part.CFrame
		* fore.frame
		* CFrame.new(0, -fore.size.Y * 0.5 - 0.15, 0)
		* CFrame.Angles(-math.pi / 2 + 0.5, 0, 0)
end

-- Puts every plate where the body is now. `drawn`: no sword, the steel one or the black one in the hand.
function SamuraiArmor.draw(suit: Suit, cracked: boolean, drawn: string?, parent: Instance)
	for _, piece in suit.pieces do
		local limb = suit.limbs[piece.limb]
		local shown = piece.when == "Always" or (piece.when == "Cracked") == cracked
		if drawn and table.find(suit.hilt, piece.part) then
			shown = false
		end
		if shown and limb.part.Parent then
			local at = if cracked and piece.tilt then piece.at * piece.tilt else piece.at
			piece.part.CFrame = limb.part.CFrame * limb.frame * at
			-- Close to the camera it fades with the body it is on.
			piece.part.LocalTransparencyModifier = limb.part.LocalTransparencyModifier
			piece.part.Parent = suit.model
		else
			piece.part.Parent = nil
		end
	end
	local grip = SamuraiArmor.grip(suit)
	SamuraiArmor.hold(suit.blade, if drawn == "Steel" then grip else nil, suit.model)
	SamuraiArmor.hold(suit.dark, if drawn == "Black" then grip else nil, suit.model)
	suit.model.Parent = parent
end

function SamuraiArmor.destroy(suit: Suit)
	for _, piece in suit.pieces do
		piece.part:Destroy()
	end
	for _, blade in { suit.blade, suit.dark } do
		for _, item in blade.parts do
			item.part:Destroy()
		end
	end
	suit.model:Destroy()
end

return SamuraiArmor
