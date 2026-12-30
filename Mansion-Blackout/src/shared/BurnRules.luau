--!strict
-- What fire may take, and how it goes: untouched, burning, gone. Only furniture on this list ever burns.
-- Everything else (walls, floors, stairs, rails, pillars, stone, metal, china) is left out on purpose, so a
-- piece nobody has thought about is safe. Plain data, so it runs offline.

local BurnRules = {}

BurnRules.TAG = "V9Burnable" -- the server's mark on every part that may burn
BurnRules.BURNING = "V9Burning" -- on one part of each piece while it burns; clients draw the fire from it

BurnRules.PREFABS = {
	armchair = true,
	barrels = true,
	bed = true,
	bench = true,
	bookshelf = true,
	crates = true,
	desk = true,
	dresser = true,
	hedge = true,
	longtable = true,
	mannequin = true,
	nook = true,
	pew = true,
	piano = true,
	plant = true,
	rack = true,
	screen = true,
	sofa = true,
	stacks = true,
	table = true,
	trunk = true,
	wardrobe = true,
	workbench = true,
} :: { [string]: boolean }

-- Two separate things have to agree: the kind of piece is on the list, and the house gave it the number of a
-- piece of furniture ("P12"), never that of a wall panel ("W…").
function BurnRules.allowed(prefab: string?, group: string?): boolean
	return prefab ~= nil
		and group ~= nil
		and BurnRules.PREFABS[prefab] == true
		and string.match(group, "^P%d+$") ~= nil
end

export type Burns = { [string]: number } -- when each piece is gone

-- Sets a piece alight. False if it already is: touching it again never starts it over.
function BurnRules.ignite(burns: Burns, id: string, now: number, seconds: number): boolean
	if burns[id] then
		return false
	end
	burns[id] = now + seconds
	return true
end

-- Takes out of the list whatever has burnt through by now.
function BurnRules.due(burns: Burns, now: number): { string }
	local list = {}
	for id, at in burns do
		if now >= at then
			table.insert(list, id)
		end
	end
	table.sort(list)
	for _, id in list do
		burns[id] = nil
	end
	return list
end

return BurnRules
