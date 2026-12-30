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
		Gems.stone(parent, colors, CFrame.identity, 3.1, 1.9, 1.7)
		for index, spec in { { 0, 0.15, 1.3 }, { -0.42, -0.1, 0.8 }, { 0.42, -0.1, 0.8 } } do
			bar(
				parent,
				Vector3.new(0.3, spec[3], 0.12),
				CFrame.new(spec[1], spec[2], front) * CFrame.Angles(0, 0, (index - 1) * -0.45 * index),
				colors.pale
			)
		end
	elseif id == "GemFreeze" then
		Gems.stone(parent, colors, CFrame.new(0, 0.35, 0), 2.7, 1.5, 0.7)
		Gems.stone(parent, colors, CFrame.new(0, -0.35, 0), 2.7, 0.7, 1.5)
		for index = 0, 2 do
			bar(
				parent,
				Vector3.new(0.16, 1.7, 0.12),
				CFrame.new(0, 0, front) * CFrame.Angles(0, 0, math.rad(index * 60)),
				colors.pale
			)
		end
	elseif id == "GemPlasma" then
		Gems.stone(parent, colors, CFrame.identity, 2.9, 1.45, 1.45)
		for index = 1, 26 do -- the band around it
			local angle = index / 26 * 2 * math.pi
			bar(
				parent,
				Vector3.new(0.55, 0.13, 0.13),
				CFrame.Angles(0.35, 0, 0.5) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -2.15),
				colors.pale
			)
		end
		local core = piece("Part", Vector3.one * 0.85, CFrame.new(0, 0, 1.4), rgb(96, 246, 255), true) :: Part
		core.Shape = Enum.PartType.Ball
		core.Parent = parent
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

return Gems
