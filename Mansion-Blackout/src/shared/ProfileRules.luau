--!strict
-- The saved profile. Lifetime wins only ever go up and unlock things for free; win credits are earned
-- at the same rate and can be spent. Receipts stop a win or a purchase counting twice.

local Catalog = require("./Catalog")

local ProfileRules = {}

export type Profile = {
	schemaVersion: number,
	lifetimeWins: number,
	winCredits: number,
	ownedSkins: { [string]: boolean },
	preferences: Catalog.Loadout,
	awardReceipts: { [string]: { amount: number, completedAt: number } }, -- by roundId
	purchaseReceipts: { [string]: { item: string, credits: number, at: number } },
	migratedFromVersion: number?,
}

ProfileRules.VERSION = 3
ProfileRules.MAX_AWARD = 5
ProfileRules.RECEIPT_KEEP_SECONDS = 7 * 24 * 3600
-- Retrying stops long before a receipt may be pruned.
ProfileRules.RETRY_LIMIT_SECONDS = 3600

function ProfileRules.fresh(): Profile
	return {
		schemaVersion = ProfileRules.VERSION,
		lifetimeWins = 0,
		winCredits = 0,
		ownedSkins = {},
		preferences = table.clone(Catalog.default),
		awardReceipts = {},
		purchaseReceipts = {},
	}
end

local function whole(value: any): number?
	if type(value) ~= "number" or value ~= value or value < 0 or value == math.huge then
		return nil
	end
	return math.floor(value)
end

-- V2 kept one number, "wins". Those wins become both lifetime wins and the first credits, once: after
-- this the record is version 3 and never comes through here again.
local function fromV2(stored: any): Profile?
	local wins = whole(stored.wins)
	if not wins then
		return nil
	end
	local profile = ProfileRules.fresh()
	profile.lifetimeWins, profile.winCredits = wins, wins
	profile.migratedFromVersion = 2
	if stored.preferredWeapon == "Scythe" then
		profile.preferences.weapon = "Scythe"
	end
	if type(stored.receipts) == "table" then
		for id, at in stored.receipts do
			if type(id) == "string" and type(at) == "number" then
				profile.awardReceipts[id] = { amount = 1, completedAt = at }
			end
		end
	end
	return profile
end

-- A copy of stored data in the current shape. nil means "not a profile we understand": the caller must
-- leave the stored value alone rather than overwrite it with a fresh one.
function ProfileRules.read(stored: any): Profile?
	if stored == nil then
		return ProfileRules.fresh()
	end
	if type(stored) ~= "table" then
		return nil
	end
	if stored.schemaVersion == 2 then
		return fromV2(stored)
	elseif stored.schemaVersion ~= ProfileRules.VERSION then
		return nil
	end
	local lifetime, credits = whole(stored.lifetimeWins), whole(stored.winCredits)
	if not lifetime or not credits then
		return nil
	end
	local profile = ProfileRules.fresh()
	profile.lifetimeWins, profile.winCredits = lifetime, credits
	profile.migratedFromVersion = stored.migratedFromVersion
	if type(stored.ownedSkins) == "table" and stored.ownedSkins.Fire == true then
		profile.ownedSkins.Fire = true
	end
	if type(stored.preferences) == "table" then
		for _, slot in Catalog.slots do
			if Catalog.find(slot, stored.preferences[slot]) then
				(profile.preferences :: any)[slot] = stored.preferences[slot]
			end
		end
	end
	if type(stored.awardReceipts) == "table" then
		for id, receipt in stored.awardReceipts do
			if
				type(id) == "string"
				and type(receipt) == "table"
				and type(receipt.completedAt) == "number"
			then
				profile.awardReceipts[id] =
					{ amount = whole(receipt.amount) or 0, completedAt = receipt.completedAt }
			end
		end
	end
	if type(stored.purchaseReceipts) == "table" then
		for id, receipt in stored.purchaseReceipts do
			if type(id) == "string" and type(receipt) == "table" then
				profile.purchaseReceipts[id] = table.clone(receipt)
			end
		end
	end
	return profile
end

function ProfileRules.owned(profile: Profile?, ice: boolean, preview: boolean): Catalog.Owned
	return {
		wins = if profile then profile.lifetimeWins else 0,
		fire = profile ~= nil and profile.ownedSkins.Fire == true,
		ice = ice,
		preview = preview,
	}
end

-- Pure, so UpdateAsync may run it more than once. A round pays out once however often it is retried.
function ProfileRules.award(
	profile: Profile,
	roundId: string,
	amount: number,
	completedAt: number,
	now: number
): Profile
	assert(amount >= 1 and amount <= ProfileRules.MAX_AWARD and amount % 1 == 0, "bad award")
	local copy = table.clone(profile)
	copy.awardReceipts = {}
	for id, receipt in profile.awardReceipts do
		if now - receipt.completedAt < ProfileRules.RECEIPT_KEEP_SECONDS then
			copy.awardReceipts[id] = receipt
		end
	end
	if profile.awardReceipts[roundId] then
		copy.awardReceipts[roundId] = profile.awardReceipts[roundId]
		return copy
	end
	copy.lifetimeWins += amount
	copy.winCredits += amount
	copy.awardReceipts[roundId] = { amount = amount, completedAt = completedAt }
	return copy
end

-- Spends credits on the Fire skin. Owning it is the permanent proof of purchase, so a repeat is free.
function ProfileRules.buyFire(profile: Profile, operationId: string, now: number): (Profile?, string)
	if profile.ownedSkins.Fire then
		return nil, "Owned"
	end
	local price = (Catalog.find("skin", "Fire") :: Catalog.Item).credits :: number
	if profile.winCredits < price then
		return nil, "Insufficient"
	end
	local copy = table.clone(profile)
	copy.winCredits -= price
	copy.ownedSkins = table.clone(profile.ownedSkins)
	copy.ownedSkins.Fire = true
	copy.purchaseReceipts = table.clone(profile.purchaseReceipts)
	copy.purchaseReceipts[operationId] = { item = "Fire", credits = price, at = now }
	return copy, "Bought"
end

-- nil when the item does not exist or is not owned. Touches preferences only.
function ProfileRules.prefer(profile: Profile, slot: any, id: any, owned: Catalog.Owned): Profile?
	if not Catalog.isOwned(slot, id, owned) then
		return nil
	end
	local copy = table.clone(profile)
	copy.preferences = table.clone(profile.preferences);
	(copy.preferences :: any)[slot] = id
	return copy
end

return ProfileRules
