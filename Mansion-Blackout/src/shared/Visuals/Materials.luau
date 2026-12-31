--!strict
-- Which picture each surface gets, by what it is and never by an asset number. A key such as
-- "mansion.wood.walnut" becomes the MaterialVariant "mansion_wood_walnut" once its pictures are on Roblox
-- (tools/visuals/realism.py writes those and Bound.luau). Until then the part keeps Roblox's own material and
-- its own colour, which is what `fallback` counts. Plain data apart from `apply`, so it runs offline.
local Bound = require("./Bound")

local Materials = {}

Materials.VERSION = 1

-- The Roblox material each one is a version of: it only ever goes on a part made of that already.
Materials.BASE = {
	["mansion.floor.parquet"] = "WoodPlanks",
	["mansion.floor.boards"] = "WoodPlanks",
	["mansion.floor.tile"] = "CeramicTiles",
	["mansion.floor.cellar"] = "Cobblestone",
	["mansion.floor.carpet"] = "Carpet",
	["mansion.wall.plaster"] = "Plaster",
	["mansion.wall.brick"] = "Brick",
	["mansion.wood.walnut"] = "Wood",
	["mansion.wood.oak"] = "Wood",
	["mansion.stone.marble"] = "Marble",
	["mansion.stone.travertine"] = "Limestone",
	["mansion.metal.brass"] = "Metal",
	["mansion.metal.steel"] = "Metal",
	["prop.cloth.damask"] = "Carpet",
	["prop.cloth.linen"] = "Carpet",
	["prop.leather"] = "Leather",
	["prop.foliage"] = "Grass",
	["prop.charred"] = "Wood",
	["skin.cloth.wool"] = "Carpet",
	["skin.leather.charcoal"] = "Leather",
	["skin.lava"] = "Basalt",
	["skin.ice"] = "Ice",
	["skin.feather"] = "SmoothPlastic",
} :: { [string]: string }

-- For each of the house's materials: what a colour of the palette means, and what everything else is.
-- `false` is deliberate: paint, glaze, glass and light look right as Roblox draws them.
local OTHERWISE = "*"
local SURFACES: { [string]: { [string]: string | false } } = {
	Wood = {
		wood = "mansion.wood.oak",
		crate = "mansion.wood.oak",
		cabinet = "mansion.wood.oak",
		cabinet2 = "mansion.wood.oak",
		worn = "mansion.wood.oak",
		landing = "mansion.wood.oak",
		trunk = "mansion.wood.oak",
		[OTHERWISE] = "mansion.wood.walnut",
	},
	WoodPlanks = { floor_hall = "mansion.floor.parquet", [OTHERWISE] = "mansion.floor.boards" },
	CeramicTiles = { [OTHERWISE] = "mansion.floor.tile" },
	Cobblestone = { [OTHERWISE] = "mansion.floor.cellar" },
	Plaster = {
		sky = false,
		hills = false,
		sun = false,
		art = false,
		art1 = false,
		art2 = false,
		art3 = false,
		art4 = false,
		art5 = false,
		[OTHERWISE] = "mansion.wall.plaster",
	},
	Brick = { [OTHERWISE] = "mansion.wall.brick" },
	Marble = { [OTHERWISE] = "mansion.stone.marble" },
	Limestone = { [OTHERWISE] = "mansion.stone.travertine" },
	Metal = {
		brass = "mansion.metal.brass",
		copper = "mansion.metal.brass",
		[OTHERWISE] = "mansion.metal.steel",
	},
	Leather = { [OTHERWISE] = "prop.leather" },
	Grass = { [OTHERWISE] = "prop.foliage" },
	Carpet = {
		floor_red = "mansion.floor.carpet",
		rug_edge = "mansion.floor.carpet",
		rug_line = "mansion.floor.carpet",
		rug_blue = "mansion.floor.carpet",
		rug_green = "mansion.floor.carpet",
		felt = "mansion.floor.carpet",
		curtain = "prop.cloth.damask",
		curtain2 = "prop.cloth.damask",
		leaf = false,
		leaf2 = false,
		bloom = false,
		[OTHERWISE] = "prop.cloth.linen",
	},
	Slate = { [OTHERWISE] = false },
	Sandstone = { [OTHERWISE] = false },
	Glass = { [OTHERWISE] = false },
	Neon = { [OTHERWISE] = false },
	SmoothPlastic = { [OTHERWISE] = false },
}

-- The key for a box of the house, or nil where Roblox's own material is meant to stay. The second value is
-- false for a material nobody has decided about.
function Materials.surface(material: string, color: string): (string?, boolean)
	local list = SURFACES[material]
	if not list then
		return nil, false
	end
	local key = list[color]
	if key == nil then
		key = list[OTHERWISE]
	end
	return if key then key else nil, true
end

function Materials.variantName(key: string): string
	return (string.gsub(key, "%.", "_"))
end

local warned: { [string]: boolean } = {}
local function complain(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[Visuals] " .. text)
	end
end

-- Is there a picture for this one in this place? Asked once per key.
local ready: { [string]: boolean } = {}
function Materials.ready(key: string): boolean
	local known = ready[key]
	if known == nil then
		known = false
		if Bound[key] then
			local variant = game:GetService("MaterialService"):FindFirstChild(Materials.variantName(key))
			known = variant ~= nil
				and variant:IsA("MaterialVariant")
				and variant.BaseMaterial.Name == Materials.BASE[key]
			if not known then
				complain(`{key} is listed as uploaded but its MaterialVariant is missing or of another kind`)
			end
		end
		ready[key] = known
	end
	return known
end

-- What colour a part must have so that, under the pattern, it still looks like `color`.
function Materials.tint(key: string, color: Color3): Color3
	local gain = Bound[key] or 1
	if gain == 0 then
		return Color3.new(1, 1, 1) -- a picture with colours of its own
	end
	-- Never past what a colour can hold: a pale blue pushed further would come out white.
	local lift = math.min(gain ^ (1 / 2.2), 1 / math.max(color.R, color.G, color.B, 0.001))
	return Color3.new(color.R * lift, color.G * lift, color.B * lift)
end

-- Dresses a part that is already made of the right material. Safe to call again. Never touches the material
-- itself, so what a part weighs and how it slides stay as they are.
function Materials.apply(part: BasePart, key: string?, color: Color3): boolean
	if not key then
		return false
	end
	local base = Materials.BASE[key]
	if not base or part.Material.Name ~= base then
		complain(`{key} does not fit a part made of {part.Material.Name}`)
		return false
	end
	if not Materials.ready(key) then
		return false
	end
	part.Color = Materials.tint(key, color)
	part.MaterialVariant = Materials.variantName(key)
	return true
end

return Materials
