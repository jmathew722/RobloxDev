-- Run with: lune run tests/visuals     The materials, the costumes and the weapons, built for real with Lune's
-- copies of Roblox's types.
local fs, luau, process, serde =
	require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/serde")
local R = require("@lune/roblox")
local MapLayout = require("../src/shared/MapLayout")
local Materials = require("../src/shared/Visuals/Materials")

local passed, failed = 0, 0
local function check(what: string, ok: any, note: any?)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL {what}{if note ~= nil then `: {note}` else ""}`)
	end
end

-- ---------------------------------------------------------------- the registry
local manifest = serde.decode("json", fs.readFile("assets/visuals/v11/manifests/manifest.json"))
local listed = {}
for _, item in manifest.materials do
	check(`{item.materialKey} is in the registry once`, not listed[item.materialKey])
	listed[item.materialKey] = true
	check(
		`{item.materialKey} is a version of the same Roblox material`,
		Materials.BASE[item.materialKey] == item.baseMaterial
	)
	check(
		`{item.materialKey} names a real material`,
		pcall(function()
			return R.Enum.Material[item.baseMaterial]
		end)
	)
end
for key in Materials.BASE do
	check(`{key} has pictures`, listed[key])
end
for _, id in { "Compact", "Medium", "LargerMedium" } do
	local dressed, plain, unknown, total = 0, 0, {}, 0
	for _, box in MapLayout.build(id).boxes do
		local key, known = Materials.surface(box.material, box.color)
		total += 1
		if not known then
			unknown[box.material] = true
		elseif key then
			dressed += 1
			if Materials.BASE[key] ~= box.material then
				unknown[key] = true
			end
		else
			plain += 1
		end
	end
	check(`{id}: every surface is decided`, next(unknown) == nil, next(unknown))
	print(`{id}: {total} parts, {dressed} with a picture of their own, {plain} left as Roblox draws them`)
end

-- ---------------------------------------------------------------- loading modules that need Roblox's types
local loaded = {}
-- The place's MaterialService, from the same files Rojo puts there.
local variants = {}
for _, file in fs.readDir("assets/visuals/v11/studio") do
	local name = string.match(file, "^(.+)%.model%.json$")
	if name then
		local model = serde.decode("json", fs.readFile("assets/visuals/v11/studio/" .. file))
		variants[name] = {
			BaseMaterial = { Name = model.Properties.BaseMaterial },
			IsA = function(_, class)
				return class == model.ClassName
			end,
		}
	end
end
local materialService = {
	FindFirstChild = function(_, name)
		return variants[name]
	end,
}
local place = {
	GetService = function(_, name)
		return if name == "MaterialService" then materialService else error(`{name} is not here offline`)
	end,
}
local function node(path)
	return setmetatable({ __path = path }, {
		__index = function(_, name)
			return node(if name == "Parent" then (string.gsub(path, "/[^/]+$", "")) else `{path}/{name}`)
		end,
	})
end
local function load(path: string): any
	if not loaded[path] then
		local env = {
			script = node(path),
			game = place,
			warn = function(text)
				check("no warning", false, text)
			end,
			require = function(what)
				if type(what) == "string" then
					return load((string.gsub(string.gsub(path, "/[^/]+$", "") .. "/" .. what, "/%./", "/")))
				end
				return load(what.__path)
			end,
		}
		for _, name in
			{
				"Vector3",
				"CFrame",
				"Color3",
				"Enum",
				"Instance",
				"ColorSequence",
				"NumberRange",
				"NumberSequence",
			}
		do
			env[name] = (R :: any)[name]
		end
		setmetatable(env, { __index = getfenv(0) })
		local code = luau.compile(fs.readFile(path .. ".luau"))
		loaded[path] = luau.load(code, { debugName = path, environment = env :: any })()
	end
	return loaded[path]
end
local Bound = load("src/shared/Visuals/Bound")
local Linked = load("src/shared/Visuals/Materials")
for key in Materials.BASE do
	check(`{key}: its pictures are linked`, Bound[key] ~= nil and Linked.ready(key))
end
do
	local pale = Linked.tint("skin.ice", R.Color3.new(0.5, 0.75, 0.9))
	check("a pale colour keeps its hue under a dark picture", pale.B > 0.999 and pale.R < 0.6, tostring(pale))
end
local Outfits = load("src/shared/Outfits")
local WeaponModels = load("src/shared/WeaponModels")

local BODY = {
	Head = { 0, 4.5, 1.2, 1.2, 1.2 },
	Torso = { 0, 3, 2, 2, 1 },
	["Left Arm"] = { -1.5, 3, 1, 2, 1 },
	["Right Arm"] = { 1.5, 3, 1, 2, 1 },
	["Left Leg"] = { -0.5, 1, 1, 2, 1 },
	["Right Leg"] = { 0.5, 1, 1, 2, 1 },
}
local function body()
	local model = R.Instance.new("Model")
	for name, spec in BODY do
		local limb = R.Instance.new("Part")
		limb.Name = name
		limb.Size = R.Vector3.new(spec[3], spec[4], spec[5])
		limb.CFrame = R.CFrame.new(spec[1], spec[2], 0)
		limb.Parent = model
	end
	return model
end
local function parts(model): { any }
	local list = {}
	for _, item in model:GetDescendants() do
		if item.ClassName == "Part" then
			table.insert(list, item)
		end
	end
	return list
end
local function extent(list: { any }): (any, any)
	local low, high = R.Vector3.one * 1e6, R.Vector3.one * -1e6
	for _, item in list do
		for _, x in { -0.5, 0.5 } do
			for _, y in { -0.5, 0.5 } do
				for _, z in { -0.5, 0.5 } do
					local at = (item.CFrame * R.CFrame.new(item.Size * R.Vector3.new(x, y, z))).Position
					low, high = low:Min(at), high:Max(at)
				end
			end
		end
	end
	return low, high
end
local function harmless(what: string, list: { any })
	for _, item in list do
		if item.CanCollide or item.CanQuery or item.CanTouch or not item.Massless then
			check(`{what} touches nothing and weighs nothing`, false, item.Name)
			return
		end
	end
	check(`{what} touches nothing and weighs nothing`, true)
end

-- ---------------------------------------------------------------- costumes
-- How far each reached before V11 (its own lowest and highest corner). A better coat may not make a bigger
-- Beast, or one that is harder to miss.
local WAS: { [string]: { number } } = {
	Default = { -2.31, 0.96, -0.87, 2.31, 5.44, 1.20 },
	Fire = { -2.31, 0.29, -0.87, 2.31, 6.14, 1.20 },
	Ice = { -2.31, 0.96, -0.87, 2.31, 6.56, 1.24 },
	Electric = { -2.31, 0.16, -0.87, 2.31, 5.76, 1.31 },
	DarkLord = { -2.31, 0.70, -0.87, 2.31, 6.84, 1.20 },
}
local AURA = { Fire = true, Ice = true, Electric = true }
for _, skin in { "Default", "Fire", "Ice", "Electric", "DarkLord" } do
	local model = body()
	Outfits.clothe(model)
	Outfits.beast(model, skin)
	Outfits.beast(model, skin)
	local outfits, clothes = 0, 0
	for _, item in model:GetChildren() do
		outfits += if item.Name == "Outfit" then 1 else 0
		clothes += if item.Name == "Clothes" then 1 else 0
	end
	check(`{skin}: dressing twice leaves one costume and no old clothes`, outfits == 1 and clothes == 0)
	local outfit = model:FindFirstChild("Outfit")
	local list = parts(outfit)
	harmless(skin, list)
	check(`{skin}: keeps its own ID`, outfit:GetAttribute("Skin") == skin)
	check(`{skin}: marked for its movement`, outfit:HasTag("BeastOutfit"))
	check(`{skin}: at most 150 pieces`, #list <= 150, #list)
	local hangs, lights = 0, 0
	for _, item in outfit:GetDescendants() do
		if item.ClassName == "Weld" then
			hangs += 1
			local off = (item.Part0.CFrame * item.C0).Position - item.Part1.CFrame.Position
			check(`{skin}: a hanging piece rests where it was drawn`, off.Magnitude < 1e-3)
		elseif string.find(item.ClassName, "Light$") then
			lights += 1
		end
	end
	check(`{skin}: the cloak hangs`, hangs >= 3)
	check(`{skin}: gives no light`, lights == 0)
	check(
		`{skin}: the bits in the air are as they were`,
		(outfit:FindFirstChild("Aura", true) ~= nil) == (AURA[skin] == true)
	)
	local low, high = extent(list)
	local now = { low.X, low.Y, low.Z, high.X, high.Y, high.Z }
	local was = WAS[skin]
	if was then
		for index, value in now do
			-- Boots reach the floor, as the feet in them always did.
			local limit = if index == 2 then 0 else was[index]
			local out = if index <= 3 then limit - value else value - limit
			-- V12: about an eighth bigger than it was, and no more: a little to each side, the rest upwards.
			local most = if index == 5 then 0.8 elseif index == 2 then 0.13 else 0.3
			check(`{skin}: only as much bigger as it should be`, out <= most, `side {index} by {out}`)
			if index == 5 then
				check(`{skin}: taller than a Hider`, out >= 0.5, out)
			end
		end
	else
		print(`{skin} = \{ {table.concat(now, ", ")} \},`)
	end
end
local odd = body()
Outfits.beast(odd, "NoSuchSkin")
check(
	"an unknown skin wears the ordinary coat",
	odd:FindFirstChild("Outfit"):GetAttribute("Skin") == "Default"
)
Outfits.plain(odd)
check("undressed again", odd:FindFirstChild("Outfit") == nil)
Outfits.clothe(odd)
harmless("the blocky figure's clothes", parts(odd:FindFirstChild("Clothes")))
local low, high = extent(parts(odd))
check(
	"the blocky figure is still that size",
	low.X > -2.1 and high.X < 2.1 and low.Y > -0.05 and high.Y < 5.2
)

-- ---------------------------------------------------------------- weapons
local REACH = { Gun = 3.4, Scythe = 6.2, Flamethrower = 4.2 } -- longest side it may have
for _, skin in { "Default", "Fire", "Ice", "Electric", "DarkLord", "NoSuchSkin" } do
	for weapon, reach in REACH do
		local hand = R.Instance.new("Part")
		hand.Size, hand.CFrame = R.Vector3.new(1, 2, 1), R.CFrame.new(0, 1, 0)
		local model = WeaponModels.build(hand, weapon, skin)
		local what = `{weapon} of {skin}`
		harmless(what, parts(model))
		check(
			`{what}: named as the rest of the game expects`,
			model.Name == (if weapon == "Gun" then "TagBlaster" else weapon)
		)
		local from, to = extent(parts(model))
		local size = to - from
		check(`{what}: no longer than it was`, math.max(size.X, size.Y, size.Z) <= reach, size)
		check(`{what}: at most 45 pieces`, #parts(model) <= 45, #parts(model))
		local lights = 0
		for _, item in model:GetDescendants() do
			if item.ClassName == "PointLight" then
				lights += 1
				check(`{what}: its lamp is as it was`, item.Range == (if weapon == "Gun" then 10 else 9))
			end
		end
		check(`{what}: one lamp`, lights == 1)
		if weapon == "Flamethrower" then
			local mouth = model:FindFirstChild("Nozzle")
			local at = hand.CFrame
				* R.CFrame.new(0, -1, 0)
				* R.CFrame.Angles(-math.pi / 2, 0, 0)
				* R.CFrame.new(0, 0, -2.5)
			check(
				`{what}: the mouth is where the fire starts`,
				(mouth.CFrame.Position - at.Position).Magnitude < 1e-3
			)
		end
	end
	local bare = R.Instance.new("Part")
	check(
		"bare hands need no model",
		WeaponModels.build(bare, "Fist", skin) == nil and WeaponModels.build(bare, "FlashStep", skin) == nil
	)
end

print(`visuals: {passed} passed, {failed} failed`)
if failed > 0 then
	process.exit(1)
end
