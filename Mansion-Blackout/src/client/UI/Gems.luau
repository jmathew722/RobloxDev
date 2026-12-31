--!strict
-- The four gemstones as faceted stones, for the store, the trade table and the catch effects. Drawn from
-- plain wedges, so nothing has to be uploaded.
local Gems = {}

export type Colors = { pale: Color3, mid: Color3, dark: Color3, ink: Color3 }

local rgb = Color3.fromRGB
Gems.colors = {
	NoGem = {
		pale = rgb(239, 248, 255),
		mid = rgb(156, 179, 200),
		dark = rgb(60, 80, 106),
		ink = rgb(22, 29, 50),
	},
	GemFire = {
		pale = rgb(255, 226, 154),
		mid = rgb(255, 114, 51),
		dark = rgb(173, 45, 36),
		ink = rgb(56, 25, 41),
	},
	GemFreeze = {
		pale = rgb(233, 255, 255),
		mid = rgb(94, 223, 255),
		dark = rgb(40, 123, 197),
		ink = rgb(10, 38, 78),
	},
	GemPlasma = {
		pale = rgb(244, 226, 255),
		mid = rgb(171, 131, 255),
		dark = rgb(98, 64, 187),
		ink = rgb(37, 21, 85),
	},
	GemRed = {
		pale = rgb(255, 187, 195),
		mid = rgb(255, 64, 89),
		dark = rgb(143, 25, 55),
		ink = rgb(39, 15, 37),
	},
} :: { [string]: Colors }

local function piece(class: string, size: Vector3, at: CFrame, color: Color3, neon: boolean?): BasePart
	local item = Instance.new(class :: any) :: BasePart
	item.Anchored = true
	item.CanCollide, item.CanQuery, item.CanTouch, item.CastShadow = false, false, false, false
	item.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	item.Size = size
	item.CFrame = at
	item.Color = color
	return item
end
Gems.piece = piece

-- A cut stone: four facets above, four below, each its own shade. The parts and where they sit from the middle.
function Gems.stone(
	parent: Instance,
	colors: Colors,
	at: CFrame,
	width: number,
	up: number,
	down: number,
	neon: boolean?
): { BasePart }
	local parts = {}
	local shades = { colors.pale, colors.mid, colors.dark, colors.mid }
	local half = width / 2
	for index = 0, 3 do
		for _, spec in { { 1, up }, { -1, down } } do
			local side, height = spec[1], spec[2]
			local flip = if side > 0 then CFrame.identity else CFrame.Angles(math.pi, 0, 0)
			local shade = shades[(index + (if side > 0 then 0 else 2)) % 4 + 1]
			local item = piece(
				"CornerWedgePart",
				Vector3.new(half, height, half),
				at
					* flip
					* CFrame.Angles(0, math.rad(45 + index * 90), 0)
					* CFrame.new(-half / 2, height / 2, half / 2),
				if side > 0 then shade else shade:Lerp(colors.ink, 0.35),
				neon
			)
			item.Parent = parent
			table.insert(parts, item)
		end
	end
	return parts
end

local function bar(parent: Instance, size: Vector3, at: CFrame, color: Color3)
	piece("Part", size, at, color, true).Parent = parent
end

-- The picture of one gemstone, standing at the origin and looking towards +z. Each has its own outline and
-- its own mark, so they can be told apart without colour.
function Gems.icon(parent: Instance, id: string)
	local colors = Gems.colors[id] or Gems.colors.NoGem
	local front = 1.75
	if id == "GemFire" then
		-- A live coal: a burning core in a shell that has cracked open, each piece of it a different size.
		local core = piece("Part", Vector3.one * 2.3, CFrame.identity, colors.mid, true) :: Part
		core.Shape = Enum.PartType.Ball
		core.Parent = parent
		local heart =
			piece("Part", Vector3.one * 1.15, CFrame.new(0.1, -0.05, 0.75), colors.pale, true) :: Part
		heart.Shape = Enum.PartType.Ball
		heart.Parent = parent
		for index, spec in
			{
				{ -1.05, 0.75, 0.55, 1.35, 1.1, 24 },
				{ 0.95, 1, 0.35, 1.5, 0.95, -32 },
				{ 1.15, -0.5, 0.6, 1.05, 1.35, 14 },
				{ -0.95, -0.85, 0.6, 1.5, 0.95, -20 },
				{ 0.35, -1.35, 0.3, 1.25, 0.7, 38 },
				{ -0.15, 1.45, -0.1, 1.1, 0.7, 8 },
			}
		do
			piece(
				"Part",
				Vector3.new(spec[4], spec[5], 0.8),
				CFrame.new(spec[1], spec[2], spec[3])
					* CFrame.Angles(-spec[2] * 0.35, spec[1] * 0.45, math.rad(spec[6])),
				if index % 2 == 0 then colors.ink else colors.dark:Lerp(colors.ink, 0.6)
			).Parent =
				parent
		end
		for _, side in { -1, 1 } do -- two licks of flame off the top
			piece(
				"WedgePart",
				Vector3.new(0.3, 1.1, 0.6),
				CFrame.new(side * 0.45, 2.2, 0.1) * CFrame.Angles(0, side * 1.2, side * -0.2),
				if side > 0 then colors.pale else colors.mid,
				true
			).Parent =
				parent
		end
	elseif id == "GemFreeze" then
		-- Three shards of ice standing on a disc with a six-armed star cut into it.
		for _, spec in
			{
				{ 0, 0.55, 0, 0.95, 3.3, 4 },
				{ -0.95, 0, 0.3, 0.7, 2.1, 17 },
				{ 0.9, -0.15, 0.35, 0.6, 1.7, -20 },
			}
		do
			local at = CFrame.new(spec[1], spec[2], spec[3]) * CFrame.Angles(0, 0, math.rad(spec[6]))
			for index = 0, 1 do -- two boxes, an eighth of a turn apart: eight flat sides
				piece(
					"Part",
					Vector3.new(spec[4], spec[5], spec[4]),
					at * CFrame.Angles(0, index * math.pi / 4 + 0.2, 0),
					if index == 0 then colors.mid else colors.mid:Lerp(colors.dark, 0.35)
				).Parent =
					parent
			end
			for index = 0, 3 do -- and a point
				piece(
					"CornerWedgePart",
					Vector3.new(spec[4] / 2, spec[4] * 1.2, spec[4] / 2),
					at
						* CFrame.new(0, spec[5] / 2, 0)
						* CFrame.Angles(0, index * math.pi / 2 + 0.2, 0)
						* CFrame.new(-spec[4] / 4, spec[4] * 0.6, spec[4] / 4),
					if index % 2 == 0 then colors.pale else colors.mid
				).Parent =
					parent
			end
			bar(
				parent,
				Vector3.new(0.09, spec[5] * 0.8, 0.09),
				at * CFrame.new(spec[4] * 0.2, 0, spec[4] * 0.66),
				colors.pale
			)
		end
		local disc = piece(
			"Part",
			Vector3.new(0.4, 4, 4),
			CFrame.new(0, -1.35, 0) * CFrame.Angles(0.35, 0, math.pi / 2),
			colors.dark
		) :: Part
		disc.Shape = Enum.PartType.Cylinder
		disc.Parent = parent
		for index = 0, 2 do
			bar(
				parent,
				Vector3.new(3.4, 0.1, 0.18),
				CFrame.new(0, -1.35, 0)
					* CFrame.Angles(0.35, 0, 0)
					* CFrame.Angles(0, math.rad(index * 60), 0)
					* CFrame.new(0, 0.2, 0),
				colors.pale
			)
		end
	elseif id == "GemPlasma" then
		-- A coil: rings stacked round a bright rod, held between two caps, with a bolt jumping the gap in front.
		local rod = piece(
			"Part",
			Vector3.new(3.2, 0.7, 0.7),
			CFrame.Angles(0, 0, math.pi / 2),
			rgb(96, 246, 255),
			true
		) :: Part
		rod.Shape = Enum.PartType.Cylinder
		rod.Parent = parent
		for _, side in { -1, 1 } do
			local cap = piece(
				"Part",
				Vector3.new(0.45, 1.9, 1.9),
				CFrame.new(0, side * 1.65, 0) * CFrame.Angles(0, 0, math.pi / 2),
				colors.ink:Lerp(colors.dark, 0.4)
			) :: Part
			cap.Shape = Enum.PartType.Cylinder
			cap.Parent = parent
			local lip = piece(
				"Part",
				Vector3.new(0.14, 2.2, 2.2),
				CFrame.new(0, side * 1.38, 0) * CFrame.Angles(0, 0, math.pi / 2),
				colors.mid,
				true
			) :: Part
			lip.Shape = Enum.PartType.Cylinder
			lip.Parent = parent
		end
		for ring = -1, 1 do
			for index = 1, 18 do
				local angle = index / 18 * 2 * math.pi
				if math.cos(angle) > 0.86 and math.abs(math.sin(angle)) < 0.5 then
					continue -- the notch
				end
				piece(
					"Part",
					Vector3.new(0.6, 0.3, 0.3),
					CFrame.new(0, ring * 0.78, 0) * CFrame.Angles(0.12, angle, 0) * CFrame.new(0, 0, 1.45),
					if ring == 0 then colors.pale else colors.mid
				).Parent =
					parent
			end
		end
		for index, spec in { { 0.22, 0.75, -0.42 }, { 0, 0, 0.75 }, { -0.22, -0.75, -0.42 } } do
			bar(
				parent,
				Vector3.new(if index == 2 then 0.22 else 0.26, 1.05, 0.12),
				CFrame.new(spec[1], spec[2], 1.75) * CFrame.Angles(0, 0, spec[3]),
				rgb(255, 250, 190)
			)
		end
	elseif id == "GemRed" then
		Gems.stone(parent, colors, CFrame.identity, 2.1, 2.2, 1.9)
		for _, side in { -1, 1 } do
			Gems.stone(
				parent,
				colors,
				CFrame.new(side * 1.25, -0.75, -0.2) * CFrame.Angles(0, 0, -side * 0.3),
				1,
				1,
				0.9
			)
		end
	else
		Gems.stone(parent, colors, CFrame.identity, 2.7, 1.6, 1.6)
		bar(
			parent,
			Vector3.new(0.3, 4.4, 0.2),
			CFrame.new(0, 0, front) * CFrame.Angles(0, 0, math.rad(-42)),
			rgb(255, 255, 255)
		)
	end
end

-- One plain sign for each costume, a few flat strokes facing +z, for where a whole Beast would be too small to
-- read. No two share an outline.
function Gems.sign(parent: Instance, skin: string)
	local function stroke(
		x: number,
		y: number,
		wide: number,
		tall: number,
		turn: number,
		color: Color3,
		z: number?
	)
		bar(
			parent,
			Vector3.new(wide, tall, 0.2),
			CFrame.new(x, y, z or 0) * CFrame.Angles(0, 0, math.rad(turn)),
			color
		)
	end
	if skin == "Fire" then -- an ember split down the middle
		local hot, mid, low = rgb(255, 226, 140), rgb(255, 122, 36), rgb(176, 46, 22)
		stroke(-0.75, -0.2, 1.5, 3, 24, mid)
		stroke(0.85, 0.15, 1.35, 3.4, -20, low)
		stroke(-0.55, -0.75, 0.7, 1.3, 24, hot, 0.2)
		stroke(0.05, 0.1, 0.34, 4.6, 7, rgb(24, 14, 14), 0.4)
	elseif skin == "Ice" then -- a six-armed frost star with barbs
		local pale, blue = rgb(230, 248, 255), rgb(110, 200, 236)
		for index = 0, 2 do
			stroke(0, 0, 0.42, 4.6, index * 60, if index == 0 then pale else blue)
		end
		for _, up in { -1, 1 } do
			for _, side in { -1, 1 } do
				stroke(side * 0.42, up * 1.5, 0.3, 1.1, side * up * -45, pale, 0.2)
			end
		end
	elseif skin == "Electric" then -- one bolt
		local pale, violet = rgb(236, 232, 255), rgb(150, 132, 255)
		stroke(0.55, 1.15, 0.95, 2.5, -24, violet)
		stroke(0, 0.05, 2.6, 0.75, 14, pale, 0.2)
		stroke(-0.55, -1.2, 0.8, 2.6, -24, violet)
	elseif skin == "DarkLord" then -- three points of a crown over a garnet
		local red, iron = rgb(222, 34, 62), rgb(150, 142, 170)
		stroke(0, -1.1, 3.7, 0.75, 0, iron)
		for _, x in { -1.45, 0, 1.45 } do
			stroke(x, if x == 0 then 0.6 else 0.2, 0.75, if x == 0 then 3 else 2.1, x * -9, iron)
		end
		stroke(0, -1.1, 0.95, 0.95, 45, red, 0.3)
	else -- a hood and two eyes
		local cloth, pale = rgb(126, 132, 150), rgb(236, 240, 248)
		stroke(-0.85, 0.75, 0.85, 3, -38, cloth)
		stroke(0.85, 0.75, 0.85, 3, 38, cloth)
		stroke(-1.7, -1.1, 0.75, 2, 0, cloth)
		stroke(1.7, -1.1, 0.75, 2, 0, cloth)
		stroke(-0.62, -0.75, 0.9, 0.36, -16, pale, 0.2)
		stroke(0.62, -0.75, 0.9, 0.36, 16, pale, 0.2)
	end
end

return Gems
