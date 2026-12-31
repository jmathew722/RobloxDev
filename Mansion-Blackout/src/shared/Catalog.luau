--!strict
-- Everything a player can equip: one item per slot. Four slots are for the Beast, one ("taunt") is the
-- role a Hider takes into the round. Display text and unlock terms only; the server
-- decides who really owns what.

export type Loadout = {
	weapon: string,
	circle: string,
	ability: string,
	skin: string,
	gem: string,
	taunt: string,
}
-- items: ids bought with trophies or Robux, won as a rare drop, traded for, or verified as a game pass.
export type Owned = { wins: number, items: { [string]: boolean }, preview: boolean }
export type Item = {
	id: string,
	name: string,
	blurb: string,
	wins: number?, -- lifetime wins that unlock it for free
	trophies: number?, -- one-time price in trophies
	pass: boolean?, -- a Roblox game pass that can also be won (see RewardRules)
	with: string?, -- comes with this skin, or by trade
	product: boolean?, -- Robux buy it too, as a developer product
	legendary: boolean?,
}

local Config = require("./Config")

local Catalog = {}

Catalog.beastSlots = { "weapon", "circle", "ability", "skin", "gem" }
Catalog.slots = { "weapon", "circle", "ability", "skin", "gem", "taunt" }
Catalog.titles = {
	weapon = "Weapon",
	circle = "B Circle",
	ability = "Ability",
	skin = "Beast Skins",
	gem = "Gemstones",
	taunt = "Taunt Roles",
}
Catalog.default = {
	weapon = "Gun",
	circle = "Boost",
	ability = "Scan",
	skin = "Default",
	gem = "NoGem",
	taunt = "NoTaunt",
} :: Loadout

Catalog.items = {
	weapon = {
		{ id = "Gun", name = "Light Blaster", blurb = "Hold to fire: a shot a second. Walls stop it." },
		{ id = "Scythe", name = "Scythe", blurb = "Dash through Hiders, or sweep a whole room.", wins = 3 },
		{ id = "Fist", name = "Fist", blurb = "No button. Touching a Hider tags them.", wins = 10 },
		{
			id = "Flamethrower",
			name = "Flamethrower",
			blurb = `Hold {Config.FlameChargeSeconds}s to charge, then up to {Config.FlameFireSeconds}s of fire. Burns furniture away.`,
			trophies = 35,
		},
		{
			id = "FlashStep",
			name = "Flash Step",
			blurb = "Move 50% faster, walk through walls and furniture and see the mansion more clearly. No attack.",
			trophies = 10,
		},
	},
	circle = {
		{ id = "Boost", name = "B Circle", blurb = "Move 1.25x faster while a Hider is inside." },
		{
			id = "Freeze",
			name = "Freeze B Circle",
			blurb = "Hiders who enter freeze for 2 seconds.",
			wins = 5,
		},
		{
			id = "DeadZone",
			name = "Dead Zone",
			blurb = "Drain nearby Hiders every second. Seven seconds from full health.",
			trophies = 20,
		},
	},
	ability = {
		{
			id = "Scan",
			name = "Scan",
			blurb = `See every Hider for {Config.ScanRevealSeconds} seconds. Ready again {Config.ScanCooldownSeconds} seconds after each scan.`,
		},
		{
			id = "Wallbreaker",
			name = "Wallbreaker",
			blurb = "Replaces your scan. 2x speed for 5 seconds: smash the inner walls and furniture in your way.",
			wins = 7,
		},
		{
			id = "DownwardSmash",
			name = "Downward Smash",
			blurb = `Drop through the floors and stomp: catches Hiders within {Config.SmashRadius} studs. Walls protect. Every {Config.SmashCooldownSeconds}s.`,
			trophies = 15,
		},
	},
	skin = {
		{
			id = "Default",
			name = "Regular Beast",
			blurb = "A graphite hood, a jaw guard and a silver clasp.",
		},
		{
			id = "Fire",
			name = "Fire Beast",
			blurb = "Basalt and embers. Comes with the Fire gem.",
			trophies = 10,
		},
		{
			id = "Ice",
			name = "Ice Beast",
			blurb = "Shards and frost. Comes with the Freeze gem.",
			pass = true,
		},
		{
			id = "Electric",
			name = "Electric Beast",
			blurb = "Violet sparks. Comes with the Plasma Matter gem.",
			pass = true,
		},
		{
			id = "DarkLord",
			name = "Dark Lord",
			blurb = "A black iron crown. Comes with the Red Crystal gem.",
			trophies = Config.DarkLordTrophies,
		},
	},
	-- How a Hider the Beast has caught goes out. Looks only, and worn with any skin.
	gem = {
		{ id = "NoGem", name = "None", blurb = "No effect when you catch a Hider." },
		{ id = "GemFire", name = "Fire", blurb = "Curling flames and ash.", with = "Fire" },
		{ id = "GemFreeze", name = "Freeze", blurb = "Ice shards and cold mist.", with = "Ice" },
		{
			id = "GemPlasma",
			name = "Plasma Matter",
			blurb = "Violet rings that fall inwards.",
			with = "Electric",
		},
		{ id = "GemRed", name = "Red Crystal", blurb = "Ruby facets fold into a crown.", with = "DarkLord" },
	},
	-- Hiders only. Bought once, kept for good, one per round.
	taunt = {
		{ id = "NoTaunt", name = "None", blurb = "A plain Hider. Hide well and survive." },
		{
			id = "Dash",
			name = "Dash",
			blurb = "Burst forward through one wall or object. Eight-second cooldown.",
		},
		{
			id = "ShoutSlap",
			name = "Shout & Slap",
			blurb = "2x speed for 4s, but the Beast sees you for 3s. Five punches that aim themselves up close: ten from the team knock it out.",
			trophies = 5,
		},
		{
			id = "Angel",
			name = "Angel",
			blurb = "Arm it near the Beast. Caught within 15s, you return as a flying protector.",
			trophies = 10,
		},
		{
			id = "Extractor",
			name = "Beast Cell Extractor",
			blurb = "First to land 3 syringes changes sides: you become the one Mini Beast and win with the Beast.",
			trophies = 40,
		},
		{
			id = "SelfDestruct",
			name = "Self-Destruct",
			blurb = `Stand still for {Config.BombFuseSeconds}s, safe from every hit, then explode. You die. Deal half the Beast's max health and eliminate nearby teammates. One use shared by all Hiders.`,
			trophies = 15,
		},
		{
			id = "Flashbang",
			name = "Flashbang",
			blurb = `Aim, then throw it up to {Config.FlashRange} studs. It bursts {Config.FlashFuseSeconds}s after landing. The Beast sees black for {Config.FlashBlackSeconds}s. Others inside, including you, see white for {Config.FlashWhiteSeconds}s. Everyone can keep moving.`,
			trophies = 10,
		},
		{
			id = "GreatSamurai",
			name = "The Great Samurai",
			blurb = "Armour stops one hit. Once each: a Charging Slash (30%), three caltrops, and, after the Black Sword Quest, a Black Slash. Can be traded.",
			trophies = Config.SamuraiTrophies,
			product = true,
			legendary = true,
		},
	},
} :: { [string]: { Item } }

function Catalog.find(slot: any, id: any): Item?
	if type(slot) ~= "string" or type(id) ~= "string" then
		return nil
	end
	for _, item in Catalog.items[slot] or {} do
		if item.id == id then
			return item
		end
	end
	return nil
end

function Catalog.isOwned(slot: any, id: any, owned: Owned): boolean
	local item = Catalog.find(slot, id)
	if not item then
		return false
	elseif owned.preview then
		return true
	elseif item.trophies or item.pass or item.with then
		return owned.items[item.id] == true
	end
	return owned.wins >= (item.wins or 0)
end

-- The wanted loadout with anything not owned replaced by the free default.
function Catalog.resolve(wanted: Loadout, owned: Owned): Loadout
	local result = table.clone(Catalog.default) :: any
	for _, slot in Catalog.slots do
		local id = (wanted :: any)[slot]
		if Catalog.isOwned(slot, id, owned) then
			result[slot] = id
		end
	end
	return result
end

-- Free unlocks passed when lifetime wins go from one number to another.
function Catalog.unlockedBetween(before: number, after: number): { Item }
	local list: { Item } = {}
	for _, slot in Catalog.slots do
		for _, item in Catalog.items[slot] do
			if item.wins and before < item.wins and after >= item.wins then
				table.insert(list, item)
			end
		end
	end
	table.sort(list, function(a: Item, b: Item)
		return (a.wins :: number) < (b.wins :: number)
	end)
	return list
end

-- Can this Beast hurt anyone at all? Flash Step has no attack of its own.
function Catalog.isHarmless(loadout: Loadout): boolean
	return loadout.weapon == "FlashStep"
		and loadout.circle ~= "DeadZone"
		and loadout.ability ~= "DownwardSmash"
end

return Catalog
