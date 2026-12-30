--!strict
-- Moves copies between two saves so that a crash at any point loses nothing and doubles nothing.
--   1. the journal gets the whole deal, PREPARING
--   2. each save puts its own outgoing copies on hold
--   3. the journal decides, once: COMMITTED or ABORTED. That is the trade; everything after it is tidying.
--   4. committed: each save gives up its copies and takes the others, still on hold
--   5. when both have, the holds come off
-- Every step may be repeated, by any server, in any order. The two ports below are the only way out, so the
-- tests can cut the power between any two writes.

local Collection = require("./Collection")
local ProfileRules = require("./ProfileRules")

local Settlement = {}

Settlement.LEASE_SECONDS = 120 -- how long an undecided deal may stay undecided
Settlement.KEEP_RECEIPTS_SECONDS = 30 * 24 * 3600

export type Party = { userId: number, out: { string }, items: { [string]: Collection.Copy } }
export type Journal = {
	version: number,
	id: string,
	state: string, -- "PREPARING" | "COMMITTED" | "ABORTED"
	reason: string?,
	a: Party,
	b: Party,
	createdAt: number,
	leaseUntil: number,
	applied: { [string]: boolean },
	complete: boolean?,
}
-- Each runs its function on the stored value at once and stores what it returns; nil leaves it alone.
-- Returns whether the store answered, and what is stored after it.
export type Ports = {
	journal: (id: string, change: (any) -> any) -> (boolean, any),
	profile: (userId: number, change: (ProfileRules.Profile) -> ProfileRules.Profile?) -> (boolean, any),
	now: () -> number,
}

local SIDES = { "a", "b" }

local function keep(value: any): any
	return value
end

function Settlement.deal(id: string, a: Party, b: Party, now: number): Journal
	return {
		version = 1,
		id = id,
		state = "PREPARING",
		a = a,
		b = b,
		createdAt = now,
		leaseUntil = now + Settlement.LEASE_SECONDS,
		applied = {},
	}
end

local function sameParty(one: Party, two: Party): boolean
	return one.userId == two.userId and table.concat(one.out, "|") == table.concat(two.out, "|")
end

-- nil when the store did not answer, false when that id already belongs to another deal.
local function create(ports: Ports, deal: Journal): any
	local ok, stored = ports.journal(deal.id, function(old)
		return if old == nil then deal else old
	end)
	if not ok then
		return nil
	end
	return if sameParty(stored.a, deal.a) and sameParty(stored.b, deal.b) then stored else false
end

-- True when both saves have their copies on hold for this deal.
local function reserve(ports: Ports, deal: Journal): (boolean, string)
	local order = if deal.a.userId < deal.b.userId then { "a", "b" } else { "b", "a" }
	for _, side in order do
		local party: Party = (deal :: any)[side]
		local why = "Store"
		local ok, saved = ports.profile(party.userId, function(profile)
			local changed
			changed, why = ProfileRules.reserve(profile, deal.id, party.out, party.items)
			return changed
		end)
		if not ok or not saved or not saved.trade or saved.trade.id ~= deal.id then
			return false, why
		end
	end
	return true, ""
end

-- The one moment that counts. `wanted` only matters while nothing has been decided.
local function decide(ports: Ports, id: string, wanted: string, reason: string?): any
	local ok, stored = ports.journal(id, function(old)
		if old == nil or old.state ~= "PREPARING" then
			return old
		end
		local new = table.clone(old)
		new.state, new.reason = wanted, reason
		if wanted == "COMMITTED" and ports.now() >= old.leaseUntil then
			new.state, new.reason = "ABORTED", "Expired"
		end
		return new
	end)
	return if ok then stored else nil
end

-- Brings a deal to its end, whoever finds it and however far it got. Returns the final state, or nil when
-- something did not answer or it is still being prepared elsewhere: then everything stays on hold.
function Settlement.finish(ports: Ports, id: string): (string?, any)
	local ok, deal = ports.journal(id, keep)
	if not ok or deal == nil then
		return nil, nil -- unknown is not "aborted": wait
	end
	if deal.state == "PREPARING" then
		if ports.now() < deal.leaseUntil then
			return nil, deal
		end
		deal = decide(ports, id, "ABORTED", "Expired")
		if not deal then
			return nil, nil
		end
	end
	local committed = deal.state == "COMMITTED"
	if committed then
		for index, side in SIDES do
			if deal.applied[side] then
				continue
			end
			local party: Party, other: Party = (deal :: any)[side], (deal :: any)[SIDES[3 - index]]
			local saved
			ok, saved = ports.profile(party.userId, function(profile)
				return ProfileRules.applyTrade(profile, id, other.out, other.items)
			end)
			-- Written down only when this save shows it: applied, or already released after it.
			if not ok or not saved or not ProfileRules.hasApplied(saved, id) then
				return nil, deal
			end
			ok, deal = ports.journal(id, function(old)
				local new = table.clone(old)
				new.applied = table.clone(old.applied)
				new.applied[side] = true
				return new
			end)
			if not ok then
				return nil, nil
			end
		end
	end
	for _, side in SIDES do
		local saved
		ok, saved = ports.profile((deal :: any)[side].userId, function(profile)
			return ProfileRules.releaseTrade(profile, id, deal.state, ports.now())
		end)
		if not ok or not saved then
			return nil, deal
		end
	end
	if not deal.complete then
		ports.journal(id, function(old)
			local new = table.clone(old)
			new.complete = true
			return new
		end)
	end
	return deal.state, deal
end

-- The whole thing. `allowed` is asked once more after both holds, right before the decision.
function Settlement.run(ports: Ports, deal: Journal, allowed: () -> boolean): (string?, string)
	local stored = create(ports, deal)
	if not stored then
		return if stored == false then "ABORTED" else nil, "Store"
	end
	if stored.state == "PREPARING" then
		local held, why = reserve(ports, deal)
		local ok = held and allowed()
		if
			not decide(ports, deal.id, if ok then "COMMITTED" else "ABORTED", if held then "Policy" else why)
		then
			return nil, "Store"
		end
	end
	local state, final = Settlement.finish(ports, deal.id)
	return state, if final and final.reason then final.reason else ""
end

return Settlement
