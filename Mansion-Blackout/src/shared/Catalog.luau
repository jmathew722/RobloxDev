--!strict
-- Everything a Beast can equip: one item per slot. Display text and unlock terms only; the server
-- decides who really owns what.

export type Loadout = { weapon: string, circle: string, ability: string, skin: string }
-- items: ids bought with trophies, won as a rare drop, or verified as a game pass.
export type Owned = { wins: number, items: { [string]: boolean }, preview: boolean }
export type Item = {
	id: string,
	name: string,
	blurb: string,
	wins: number?, -- lifetime wins that unlock it for free
	trophies: number?, -- one-time price in trophies
	pass: boolean?, -- a Roblox game pass that can also be won (see RewardRules)
}

local Catalog = {}

Catalog.slots = { "weapon", "circle", "ability", "skin" }
Catalog.titles = { weapon = "Weapon", circle = "B Circle", ability = "Ability", skin = "Skins" }
Catalog.default = { weapon = "Gun", circle = "Boost", ability = "None", skin = "Default" } :: Loadout

Catalog.items = {
	weapon = {
		{ id = "Gun", name = "Light Blaster", blurb = "Hold to fire. Three shots a second." },
		{ id = "Scythe", name = "Scythe", blurb = "Dash through Hiders, or sweep a whole room.", wins = 3 },
		{ id = "Fist", name = "Fist", blurb = "No button. Touching a Hider tags them.", wins = 10 },
		{
			id = "Flamethrower",
			name = "Flamethrower",
			blurb = "Hold 3s to charge, then 3s of flame. Burns inner walls.",
			trophies = 35,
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
	},
	ability = {
		{ id = "None", name = "None", blurb = "Just your scan." },
		{
			id = "Wallbreaker",
			name = "Wallbreaker",
			blurb = "2x speed for 5 seconds. Smash inner walls and furniture.",
			wins = 7,
		},
	},
	skin = {
		{ id = "Default", name = "Beast", blurb = "The original hood and horns." },
		{ id = "Fire", name = "Fire Beast", blurb = "Charcoal and embers. Looks only.", trophies = 10 },
		{ id = "Ice", name = "Ice Beast", blurb = "Midnight and frost. Looks only.", pass = true },
		{ id = "Electric", name = "Electric Beast", blurb = "Indigo and sparks. Looks only.", pass = true },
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
	elseif item.trophies or item.pass then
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

return Catalog
