--!strict
-- The saved profile. Lifetime wins only ever go up and unlock things for free; trophies are earned at
-- the same rate and are spent on upgrades and shop items. Receipts stop anything counting twice.
-- Everything here is pure, so UpdateAsync may run it more than once.

local Catalog = require("./Catalog")
local ChallengeRules = require("./ChallengeRules")
local Collection = require("./Collection")
local RewardRules = require("./RewardRules")
local SamuraiRules = require("./SamuraiRules")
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
	userId: number, -- whose it is; part of the id of everything first given here
	copies: Collection.Copies, -- Beast skins and gemstones
	grants: Collection.Grants, -- which skins this account was ever given. Trading them away changes nothing here.
	trade: { id: string, out: { string }, applied: boolean }?, -- the one under way
	tradeReceipts: { [string]: { state: string, at: number } },
	ownedTaunts: { [string]: boolean }, -- Hider roles bought with trophies
	ownedCircles: { [string]: boolean }, -- B Circles bought with trophies
	ownedAbilities: { [string]: boolean }, -- Beast abilities bought with trophies
	blackSword: SamuraiRules.Quest, -- the Black Sword Quest: the account's own, whoever has the role now
	challenges: ChallengeRules.Challenges,
	preferences: Catalog.Loadout,
	awardReceipts: { [string]: AwardReceipt }, -- by roundId
	purchaseReceipts: { [string]: any }, -- by operation id
	migratedFromVersion: number?,
}

ProfileRules.VERSION = 6
ProfileRules.MAX_AWARD = 5
ProfileRules.RECEIPT_KEEP_SECONDS = 7 * 24 * 3600
ProfileRules.TRADE_KEEP_SECONDS = 30 * 24 * 3600
-- Retrying stops long before a receipt may be pruned.
ProfileRules.RETRY_LIMIT_SECONDS = 3600

local EARNED_SKINS = { "Fire", "Ice", "Electric" } -- all there was before version 6

function ProfileRules.fresh(userId: number?): Profile
	return {
		userId = userId or 0,
		copies = {},
		grants = {},
		trade = nil,
		tradeReceipts = {},
		schemaVersion = ProfileRules.VERSION,
		lifetimeWins = 0,
		trophies = 0,
		hunterStats = StatsRules.fresh(),
		ownedWeapons = {},
		ownedTaunts = {},
		ownedCircles = {},
		ownedAbilities = {},
		blackSword = SamuraiRules.freshQuest(),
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
local function fromV2(stored: any, userId: number?): Profile?
	local wins = whole(stored.wins)
	if not wins then
		return nil
	end
	local profile = ProfileRules.fresh(userId)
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
-- Version 6 turned the skins somebody had into copies with an id, each with its gemstone. An older server
-- does not understand version 6 and leaves the record alone, so it can never spend what it cannot see.
-- V3 called trophies "winCredits". What was left of them moves across as it is: spent credits stay spent.
function ProfileRules.read(stored: any, userId: number?): Profile?
	if stored == nil then
		return ProfileRules.fresh(userId)
	end
	if type(stored) ~= "table" then
		return nil
	end
	local version = stored.schemaVersion
	if version == 2 then
		return fromV2(stored, userId)
	elseif version ~= 3 and version ~= 4 and version ~= 5 and version ~= ProfileRules.VERSION then
		return nil
	end
	local lifetime = whole(stored.lifetimeWins)
	local trophies = whole(if version == 3 then stored.winCredits else stored.trophies)
	if not lifetime or not trophies then
		return nil
	end
	local profile = ProfileRules.fresh(userId or whole(stored.userId))
	profile.lifetimeWins, profile.trophies = lifetime, trophies
	profile.migratedFromVersion = if version == ProfileRules.VERSION
		then stored.migratedFromVersion
		else version
	if version < 6 then
		local skins = if version == 3 then stored.ownedSkins else stored.ownedEarnedSkins
		for _, id in EARNED_SKINS do
			-- V3 could only ever hold Fire here. All of these were earned: a pass was never saved.
			if type(skins) == "table" and skins[id] == true and (version ~= 3 or id == "Fire") then
				profile.copies, profile.grants =
					Collection.grant(profile.copies, profile.grants, profile.userId, id, "Earned")
			end
		end
	else
		profile.copies = Collection.read(stored.copies)
		profile.grants, profile.tradeReceipts, profile.trade = {}, {}, nil
		for id, origin in (if type(stored.grants) == "table" then stored.grants else {}) :: { [any]: any } do
			if type(id) == "string" then
				profile.grants[id] = origin
			end
		end
		for id, receipt in
			(if type(stored.tradeReceipts) == "table" then stored.tradeReceipts else {}) :: { [any]: any }
		do
			if type(id) == "string" and type(receipt) == "table" and type(receipt.at) == "number" then
				profile.tradeReceipts[id] = { state = tostring(receipt.state), at = receipt.at }
			end
		end
		local trade = stored.trade
		if type(trade) == "table" and type(trade.id) == "string" and type(trade.out) == "table" then
			profile.trade = { id = trade.id, out = table.clone(trade.out), applied = trade.applied == true }
		end
	end
	-- V4 had no Taunt Roles or challenges: they start empty and nothing else changes.
	if version >= 5 then
		-- Every role is kept, also one this version has never heard of: an older server must not take away
		-- what a newer one sold.
		for _, name in { "ownedTaunts", "ownedCircles", "ownedWeapons", "ownedAbilities" } do
			for id, has in (if type(stored[name]) == "table" then stored[name] else {}) :: { [any]: any } do
				if type(id) == "string" and has == true then
					(profile :: any)[name][id] = true
				end
			end
		end
		profile.challenges = ChallengeRules.read(stored.challenges)
		profile.blackSword = SamuraiRules.readQuest(stored.blackSword)
		for name, value in stored do
			if (profile :: any)[name] == nil and type(name) == "string" and name ~= "ownedEarnedSkins" then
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
		-- Whoever wore a skin before there were gemstones wears the one that belongs to it.
		local gem = Collection.PAIRS[profile.preferences.skin]
		if version < 6 and gem then
			profile.preferences.gem = gem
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
				-- comes back from there after a rollback. Not what can be traded away: that lives in `copies`.
				for slot, name in
					{
						taunt = "ownedTaunts",
						circle = "ownedCircles",
						weapon = "ownedWeapons",
						ability = "ownedAbilities",
					} :: { [string]: string }
				do
					if Catalog.find(slot, receipt.item) and not Collection.kindOf(receipt.item) then
						(profile :: any)[name][receipt.item] = true
					end
				end
			end
		end
	end
	return profile
end

-- Everything owned: bought or won (saved) plus the game passes Roblox has confirmed (never saved). A pass is
-- a right to wear the skin and stays with the account whatever happens to the copy that came with it.
-- What is on hold for a trade belongs to nobody until that is over.
function ProfileRules.owned(profile: Profile?, passes: { [string]: boolean }, preview: boolean): Catalog.Owned
	local items = table.clone(passes)
	if profile then
		for _, list in
			{ profile.ownedWeapons, profile.ownedTaunts, profile.ownedCircles, profile.ownedAbilities }
		do
			for id, has in list do
				items[id] = items[id] or (has and not Collection.kindOf(id))
			end
		end
		for _, copy in profile.copies do
			if not copy.hold then
				items[copy.item] = true
			end
		end
	end
	return { wins = if profile then profile.lifetimeWins else 0, items = items, preview = preview }
end

-- The copies that come with a game pass, once per account. nil when there is nothing to give.
function ProfileRules.licence(profile: Profile, passes: { [string]: boolean }): Profile?
	local copy: Profile? = nil
	for skin, has in passes do
		if has and Collection.PAIRS[skin] and not profile.grants[skin] then
			local new = copy or table.clone(profile)
			new.copies, new.grants = Collection.grant(new.copies, new.grants, profile.userId, skin, "Paid")
			copy = new
		end
	end
	return copy
end

-- ---------------------------------------------------------------- trades: one save's half of each step

-- Puts the outgoing copies on hold. `items` is what the deal says they are; a save that disagrees refuses.
function ProfileRules.reserve(
	profile: Profile,
	tradeId: string,
	out: { string },
	items: Collection.Copies
): (Profile?, string)
	if profile.trade then
		return nil, if profile.trade.id == tradeId then "" else "Busy"
	elseif profile.tradeReceipts[tradeId] then
		return nil, "Over"
	end
	local copy = table.clone(profile)
	copy.copies = table.clone(profile.copies)
	for _, id in out do
		local mine, said = profile.copies[id], items[id]
		if
			not mine
			or not said
			or mine.hold
			or mine.item ~= said.item
			or mine.origin ~= said.origin
			or Collection.refusal(mine, true) ~= nil
		then
			return nil, "Gone"
		end
		local held = table.clone(mine)
		held.hold = tradeId
		copy.copies[id] = held
	end
	copy.trade = { id = tradeId, out = table.clone(out), applied = false }
	return copy, ""
end

-- Gives up what was on hold and takes in the other side's, still on hold. Only ever from a hold of this very
-- trade, so a late repeat finds nothing to do.
function ProfileRules.applyTrade(
	profile: Profile,
	tradeId: string,
	incoming: { string },
	items: Collection.Copies
): Profile?
	local trade = profile.trade
	if not trade or trade.id ~= tradeId or trade.applied then
		return nil
	end
	local copy = table.clone(profile)
	copy.copies = table.clone(profile.copies)
	for _, id in trade.out do
		copy.copies[id] = nil
	end
	for _, id in incoming do
		local item = table.clone(items[id])
		item.hold = tradeId
		copy.copies[id] = item
	end
	copy.trade = { id = tradeId, out = trade.out, applied = true }
	return copy
end

function ProfileRules.hasApplied(profile: Profile, tradeId: string): boolean
	local receipt = profile.tradeReceipts[tradeId]
	return (profile.trade ~= nil and profile.trade.id == tradeId and profile.trade.applied)
		or (receipt ~= nil and receipt.state == "COMMITTED")
end

-- The deal is over: holds off, a receipt kept, and nothing worn that is no longer there.
function ProfileRules.releaseTrade(profile: Profile, tradeId: string, state: string, now: number): Profile?
	local trade = profile.trade
	if not trade or trade.id ~= tradeId or (state == "COMMITTED") ~= trade.applied then
		return nil
	end
	local copy = table.clone(profile)
	copy.copies = {}
	for id, item in profile.copies do
		if item.hold == tradeId then
			item = table.clone(item)
			item.hold = nil
		end
		copy.copies[id] = item
	end
	copy.trade = nil
	copy.tradeReceipts = { [tradeId] = { state = state, at = now } }
	for id, receipt in profile.tradeReceipts do
		if now - receipt.at < ProfileRules.TRADE_KEEP_SECONDS then
			copy.tradeReceipts[id] = receipt
		end
	end
	return ProfileRules.tidy(copy)
end

-- Takes off a skin, gemstone or role whose last copy has gone. A skin from a game pass can still be worn.
function ProfileRules.tidy(profile: Profile): Profile
	local worn = table.clone(profile.preferences)
	for _, slot in { "skin", "gem", "taunt" } do
		local item = (worn :: any)[slot]
		if
			Collection.kindOf(item)
			and Collection.count(profile.copies, item) == 0
			and not (slot == "skin" and profile.grants[item] == "Paid")
		then
			(worn :: any)[slot] = (Catalog.default :: any)[slot]
		end
	end
	local copy = table.clone(profile)
	copy.preferences = worn
	return copy
end

-- Settles one round for one person, once, however often it is retried. The receipt records what was really given, so a
-- replay reports the same thing even if the player owns more by then.
-- A rare skin (with its gemstone) replaces the trophies, never the lifetime wins or the King's Foot bonus. Someone who was
-- given it before gets trophies, also when they have traded it away since. Losing can still pay the bonus, and always decides Call of the Wild.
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
		if not (profile.grants[award.candidate] or passes[award.candidate]) then
			skin = award.candidate
		end
	end
	local trophies = (if skin then 0 else amount) + bonus
	copy.lifetimeWins += amount
	copy.trophies += trophies
	if skin then
		copy.copies, copy.grants =
			Collection.grant(profile.copies, profile.grants, profile.userId, skin, "Earned")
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
			skin = "grants",
			taunt = "ownedTaunts",
			ability = "ownedAbilities",
		} :: { [string]: string }
	do
		local item = Catalog.find(slot, id)
		if item and item.trophies then
			return if Collection.ROLES[id] then "copies" else key, item.trophies
		end
	end
	return nil, 0
end

-- Spends trophies on anything the shop sells for them. Having it is the permanent proof of purchase, so a
-- repeat is free. A skin comes with its gemstone, for one price, once per account. A role that can be traded can be
-- bought again by somebody who has none left.
function ProfileRules.buy(profile: Profile, id: any, operationId: string, now: number): (Profile?, string)
	local key, price = shelf(id)
	if not key then
		return nil, "Invalid"
	elseif profile.purchaseReceipts[operationId] then
		return table.clone(profile), "Bought" -- an earlier try did land
	elseif if key == "copies" then Collection.has(profile.copies, id) else (profile :: any)[key][id] then
		return nil, "Owned"
	elseif profile.trophies < price then
		return nil, "Insufficient"
	end
	local copy = table.clone(profile)
	copy.trophies -= price
	if key == "grants" then
		copy.copies, copy.grants =
			Collection.grant(profile.copies, profile.grants, profile.userId, id, "Earned")
	elseif key == "copies" then
		copy.copies = Collection.give(profile.copies, profile.userId, id, operationId, "Earned")
	else
		local list = table.clone((profile :: any)[key])
		list[id] = true
		(copy :: any)[key] = list
	end
	copy.purchaseReceipts = table.clone(profile.purchaseReceipts)
	copy.purchaseReceipts[operationId] = { item = id, trophies = price, at = now }
	return copy, "Bought"
end

-- What Robux paid for, once for each purchase Roblox reports, however often it reports it. Somebody who already
-- has one gets another all the same, to keep or to trade: money never buys nothing. nil: it is there already.
function ProfileRules.receipt(
	profile: Profile,
	item: string,
	purchaseId: string,
	robux: number,
	now: number
): Profile?
	local id = `robux:{purchaseId}`
	if profile.purchaseReceipts[id] then
		return nil
	end
	local copy = table.clone(profile)
	copy.copies = Collection.give(profile.copies, profile.userId, item, id, "Paid")
	copy.purchaseReceipts = table.clone(profile.purchaseReceipts)
	copy.purchaseReceipts[id] = { item = item, robux = robux, at = now }
	return copy
end

function ProfileRules.hasReceipt(profile: Profile, purchaseId: string): boolean
	return profile.purchaseReceipts[`robux:{purchaseId}`] ~= nil
end

-- A Charging Slash that counted, once for each round. nil when it was written down already, or is not needed.
function ProfileRules.questPoint(profile: Profile, roundId: string, now: number): Profile?
	local quest = SamuraiRules.point(profile.blackSword, roundId, now)
	if not quest then
		return nil
	end
	local copy = table.clone(profile)
	copy.blackSword = quest
	return copy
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
