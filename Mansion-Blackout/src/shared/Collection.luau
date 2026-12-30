--!strict
-- Beast skins and gemstones as single things with an identity of their own. A copy keeps its id and where it
-- came from through every trade. What an account was given is written down apart from what it has now, so
-- nothing is ever given twice. Pure.

local Collection = {}

export type Origin = "Earned" | "Paid" | "Unknown"
export type Copy = {
	kind: string, -- the slot it is worn in: "skin" or "gem"
	item: string,
	origin: Origin,
	hold: string?, -- the trade it is tied up in: until that ends nobody can wear or offer it
}
export type Copies = { [string]: Copy }
export type Grants = { [string]: Origin } -- by skin

-- Which gemstone comes with a skin the first time. The two plain ones belong to everybody and are no copies.
Collection.PAIRS =
	{ Fire = "GemFire", Ice = "GemFreeze", Electric = "GemPlasma", DarkLord = "GemRed" } :: { [string]: string }

local KINDS: { [string]: string } = {}
for skin, gem in Collection.PAIRS do
	KINDS[skin], KINDS[gem] = "skin", "gem"
end

function Collection.kindOf(item: any): string?
	return if type(item) == "string" then KINDS[item] else nil
end

-- The skin and its gemstone, once per account and for ever: the ids are made of the account and the skin, so
-- a repeat, on any server, makes the same two and not two more.
function Collection.grant(
	copies: Copies,
	grants: Grants,
	userId: number,
	skin: string,
	origin: Origin
): (Copies, Grants, boolean)
	local gem = Collection.PAIRS[skin]
	if not gem or grants[skin] then
		return copies, grants, false
	end
	copies, grants = table.clone(copies), table.clone(grants)
	grants[skin] = origin
	copies[`{userId}:{skin}`] = { kind = "skin", item = skin, origin = origin }
	copies[`{userId}:{gem}`] = { kind = "gem", item = gem, origin = origin }
	return copies, grants, true
end

-- Whatever is stored, except what makes no sense. An item this version has never heard of stays.
function Collection.read(stored: any): Copies
	local copies: Copies = {}
	for id, copy in (if type(stored) == "table" then stored else {}) :: { [any]: any } do
		if type(id) == "string" and type(copy) == "table" and type(copy.item) == "string" then
			local origin: Origin = if copy.origin == "Earned"
				then "Earned"
				elseif copy.origin == "Paid" then "Paid"
				else "Unknown"
			copies[id] = {
				kind = if type(copy.kind) == "string" then copy.kind else "",
				item = copy.item,
				origin = origin,
				hold = if type(copy.hold) == "string" then copy.hold else nil,
			}
		end
	end
	return copies
end

-- Why a copy may not be traded, or nil when it may. paidOk: Roblox allows paid items to be traded for
-- everybody taking part.
function Collection.refusal(copy: Copy?, paidOk: boolean): string?
	if not copy or KINDS[copy.item] ~= copy.kind then
		return "Bound"
	elseif copy.hold then
		return "Reserved"
	elseif copy.origin == "Unknown" then
		return "Unknown"
	elseif copy.origin == "Paid" and not paidOk then
		return "Paid"
	end
	return nil
end

-- How many of an item can be used right now.
function Collection.count(copies: Copies, item: string): number
	local count = 0
	for _, copy in copies do
		count += if copy.item == item and not copy.hold then 1 else 0
	end
	return count
end

return Collection
