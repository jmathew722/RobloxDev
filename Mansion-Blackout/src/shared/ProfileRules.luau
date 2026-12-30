--!strict
-- The saved profile. Lifetime wins only ever go up and unlock things for free; trophies are earned at
-- the same rate and are spent on upgrades and shop items. Receipts stop anything counting twice.
-- Everything here is pure, so UpdateAsync may run it more than once.

local Catalog = require("./Catalog")
local ChallengeRules = require("./ChallengeRules")
local RewardRules = require("./RewardRules")
local StatsRules = require("./StatsRules")

local ProfileRules = {}

-- What a round really paid, fixed when it was saved.
export type AwardReceipt = {
	amount: number, -- lifetime wins
	trophies: number, -- with the bonus
	bonus: number?, -- of those, how many King's Foot gave
	completedAt: number,
	candidate: string?,
	skin: string?, -- won for the first time, instead of the trophies
}
export type Award = {
	roundId: string,
	amount: number, -- lifetime wins, 0 for someone who did not win
	candidate: RewardRules.Candidate, -- drawn once, when the round ended
	bonus: number?, -- King's Foot, fixed when the round locked
	wild: { attempt: number, decision: ChallengeRules.Decision }?, -- what this round did to Call of the Wild
	completedAt: number,
}
export type Profile = {
	schemaVersion: number,
	lifetimeWins: number,
	trophies: number,
	hunterStats: StatsRules.Stats,
	ownedWeapons: { [string]: boolean }, -- bought with trophies
	ownedEarnedSkins: { [string]: boolean }, -- bought with trophies or won. Never a game pass.
	ownedTaunts: { [string]: boolean }, -- Hider roles bought with trophies
	ownedCircles: { [string]: boolean }, -- B Circles bought with trophies
	challenges: ChallengeRules.Challenges,
	preferences: Catalog.Loadout,
	awardReceipts: { [string]: AwardReceipt }, -- by roundId
	purchaseReceipts: { [string]: any }, -- by operation id
	migratedFromVersion: number?,
}

ProfileRules.VERSION = 5
ProfileRules.MAX_AWARD = 5
ProfileRules.RECEIPT_KEEP_SECONDS = 7 * 24 * 3600
-- Retrying stops long before a receipt may be pruned.
ProfileRules.RETRY_LIMIT_SECONDS = 3600

local EARNED_SKINS = { "Fire", "Ice", "Electric" }

function ProfileRules.fresh(): Profile
	return {
		schemaVersion = ProfileRules.VERSION,
		lifetimeWins = 0,
		trophies = 0,
		hunterStats = StatsRules.fresh(),
		ownedWeapons = {},
		ownedEarnedSkins = {},
		ownedTaunts = {},
		ownedCircles = {},
		challenges = ChallengeRules.fresh(),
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

-- V2 kept one number, "wins". Those wins become both lifetime wins and the first trophies, once: after
-- this the record is in the current version and never comes through here again.
local function fromV2(stored: any): Profile?
	local wins = whole(stored.wins)
	if not wins then
		return nil
	end
	local profile = ProfileRules.fresh()
	profile.lifetimeWins, profile.trophies = wins, wins
	profile.migratedFromVersion = 2
	if stored.preferredWeapon == "Scythe" then
		profile.preferences.weapon = "Scythe"
	end
	if type(stored.receipts) == "table" then
		for id, at in stored.receipts do
			if type(id) == "string" and type(at) == "number" then
				local receipt: AwardReceipt = { amount = 1, trophies = 1, completedAt = at }
				profile.awardReceipts[id] = receipt
			end
		end
	end
	return profile
end

-- A copy of stored data in the current shape. nil means "not a profile we understand": the caller must
-- leave the stored value alone rather than overwrite it with a fresh one.
-- V3 called trophies "winCredits". What was left of them moves across as it is: spent credits stay spent.
function ProfileRules.read(stored: any): Profile?
	if stored == nil then
		return ProfileRules.fresh()
	end
	if type(stored) ~= "table" then
		return nil
	end
	local version = stored.schemaVersion
	if version == 2 then
		return fromV2(stored)
	elseif version ~= 3 and version ~= 4 and version ~= ProfileRules.VERSION then
		return nil
	end
	local lifetime = whole(stored.lifetimeWins)
	local trophies = whole(if version == 3 then stored.winCredits else stored.trophies)
	if not lifetime or not trophies then
		return nil
	end
	local profile = ProfileRules.fresh()
	profile.lifetimeWins, profile.trophies = lifetime, trophies
	profile.migratedFromVersion = if version == ProfileRules.VERSION
		then stored.migratedFromVersion
		else version
	local skins = if version == 3 then stored.ownedSkins else stored.ownedEarnedSkins
	if type(skins) == "table" then
		for _, id in EARNED_SKINS do
			-- V3 could only ever hold Fire here.
			if skins[id] == true and (version ~= 3 or id == "Fire") then
				profile.ownedEarnedSkins[id] = true
			end
		end
	end
	-- V4 had no Taunt Roles or challenges: they start empty and nothing else changes.
	if version == ProfileRules.VERSION then
		-- Every role is kept, also one this version has never heard of: an older server must not take away
		-- what a newer one sold.
		for _, name in { "ownedTaunts", "ownedCircles", "ownedWeapons" } do
			for id, has in (if type(stored[name]) == "table" then stored[name] else {}) :: { [any]: any } do
				if type(id) == "string" and has == true then
					(profile :: any)[name][id] = true
				end
			end
		end
		profile.challenges = ChallengeRules.read(stored.challenges)
		for name, value in stored do
			if (profile :: any)[name] == nil and type(name) == "string" then
				(profile :: any)[name] = value -- the same for whole fields
			end
		end
	end
	if version ~= 3 then
		profile.hunterStats = StatsRules.read(stored.hunterStats)
		if type(stored.ownedWeapons) == "table" and stored.ownedWeapons.Flamethrower == true then
			profile.ownedWeapons.Flamethrower = true
		end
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
				local amount = whole(receipt.amount) or 0
				profile.awardReceipts[id] = {
					amount = amount,
					trophies = whole(receipt.trophies) or amount,
					bonus = whole(receipt.bonus),
					completedAt = receipt.completedAt,
					candidate = receipt.candidate,
					skin = receipt.skin,
				}
			end
		end
	end
	if type(stored.purchaseReceipts) == "table" then
		for id, receipt in stored.purchaseReceipts do
			if type(id) == "string" and type(receipt) == "table" then
				profile.purchaseReceipts[id] = table.clone(receipt)
				-- Version 5 servers dropped roles they did not know but kept the receipt, so what was paid for
				-- comes back from there after a rollback.
				for slot, name in
					{ taunt = "ownedTaunts", circle = "ownedCircles", weapon = "ownedWeapons" } :: { [string]: string }
				do
					if Catalog.find(slot, receipt.item) then
						(profile :: any)[name][receipt.item] = true
					end
				end
			end
		end
	end
	return profile
end

-- Everything owned: bought or won (saved) plus the game passes Roblox has confirmed (never saved).
function ProfileRules.owned(profile: Profile?, passes: { [string]: boolean }, preview: boolean): Catalog.Owned
	local items = table.clone(passes)
	if profile then
		for _, list in
			{ profile.ownedWeapons, profile.ownedEarnedSkins, profile.ownedTaunts, profile.ownedCircles }
		do
			for id, has in list do
				items[id] = items[id] or has
			end
		end
	end
	return { wins = if profile then profile.lifetimeWins else 0, items = items, preview = preview }
end

-- Settles one round for one person, once, however often it is retried. The receipt records what was really given, so a
-- replay reports the same thing even if the player owns more by then.
-- A rare skin replaces the trophies, never the lifetime wins or the King's Foot bonus. Someone who already
-- has it gets trophies. Losing can still pay the bonus, and always decides Call of the Wild.
function ProfileRules.award(
	profile: Profile,
	award: Award,
	passes: { [string]: boolean },
	now: number
): Profile
	local amount, roundId = award.amount, award.roundId
	local bonus = award.bonus or 0
	assert(bonus == 0 or bonus == 1, "bad bonus")
	assert(amount >= 0 and amount <= ProfileRules.MAX_AWARD and amount % 1 == 0, "bad award")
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
	local skin: string? = nil
	if amount > 0 and award.candidate ~= "Trophies" then
		if not (profile.ownedEarnedSkins[award.candidate] or passes[award.candidate]) then
			skin = award.candidate
		end
	end
	local trophies = (if skin then 0 else amount) + bonus
	copy.lifetimeWins += amount
	copy.trophies += trophies
	if skin then
		copy.ownedEarnedSkins = table.clone(profile.ownedEarnedSkins)
		copy.ownedEarnedSkins[skin] = true
	end
	copy.awardReceipts[roundId] = {
		amount = amount,
		trophies = trophies,
		bonus = bonus,
		completedAt = award.completedAt,
		candidate = award.candidate,
		skin = skin,
	}
	if award.wild then
		copy.challenges = ChallengeRules.settle(profile.challenges, award.wild.attempt, award.wild.decision)
	end
	return copy
end

local function shelf(id: any): (string?, number)
	for slot, key in
		{
			weapon = "ownedWeapons",
			circle = "ownedCircles",
			skin = "ownedEarnedSkins",
			taunt = "ownedTaunts",
		} :: { [string]: string }
	do
		local item = Catalog.find(slot, id)
		if item and item.trophies then
			return key, item.trophies
		end
	end
	return nil, 0
end

-- Spends trophies on the Flamethrower, the Fire skin or a Taunt Role. Owning it is the permanent proof of purchase,
-- so a repeat is free.
function ProfileRules.buy(profile: Profile, id: any, operationId: string, now: number): (Profile?, string)
	local key, price = shelf(id)
	if not key then
		return nil, "Invalid"
	elseif profile.purchaseReceipts[operationId] then
		return table.clone(profile), "Bought" -- an earlier try did land
	elseif (profile :: any)[key][id] then
		return nil, "Owned"
	elseif profile.trophies < price then
		return nil, "Insufficient"
	end
	local copy = table.clone(profile)
	copy.trophies -= price
	local list = table.clone((profile :: any)[key])
	list[id] = true
	(copy :: any)[key] = list
	copy.purchaseReceipts = table.clone(profile.purchaseReceipts)
	copy.purchaseReceipts[operationId] = { item = id, trophies = price, at = now }
	return copy, "Bought"
end

-- One point of one stat for five trophies. `from` is the level the player was looking at: if that is
-- no longer true the click was stale and nothing is spent.
function ProfileRules.upgrade(
	profile: Profile,
	kind: any,
	from: any,
	operationId: string,
	now: number
): (Profile?, string)
	if not StatsRules.isKind(kind) then
		return nil, "Invalid"
	elseif profile.purchaseReceipts[operationId] then
		return table.clone(profile), "Upgraded"
	end
	local level = (profile.hunterStats :: any)[kind] :: number
	if level >= StatsRules.MAX then
		return nil, "Maxed"
	elseif from ~= level then
		return nil, "Stale"
	elseif profile.trophies < StatsRules.COST then
		return nil, "Insufficient"
	end
	local copy = table.clone(profile)
	copy.trophies -= StatsRules.COST
	copy.hunterStats = table.clone(profile.hunterStats);
	(copy.hunterStats :: any)[kind] = level + 1
	copy.purchaseReceipts = table.clone(profile.purchaseReceipts)
	copy.purchaseReceipts[operationId] =
		{ stat = kind, from = level, to = level + 1, trophies = StatsRules.COST, at = now }
	return copy, "Upgraded"
end

-- King's Challenge beaten: the check mark and King's Foot, for good. Doing it again changes nothing.
function ProfileRules.beatKing(profile: Profile): Profile
	local copy = table.clone(profile)
	copy.challenges = table.clone(profile.challenges)
	copy.challenges.king = true
	return copy
end

-- Starts (or restarts) Call of the Wild. nil when it is already running or finished.
function ProfileRules.activateWild(profile: Profile): Profile?
	local challenges = ChallengeRules.activate(profile.challenges)
	if not challenges then
		return nil
	end
	local copy = table.clone(profile)
	copy.challenges = challenges
	return copy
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
