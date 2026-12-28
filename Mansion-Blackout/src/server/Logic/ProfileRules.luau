--!strict
-- The saved profile: lifetime wins, weapon choice and receipts that stop a win counting twice.

local ProfileRules = {}

export type Profile = {
	schemaVersion: number,
	wins: number,
	preferredWeapon: string,
	receipts: { [string]: number }, -- roundId -> completedAt
}

ProfileRules.RECEIPT_KEEP_SECONDS = 7 * 24 * 3600
-- Retrying stops long before a receipt may be pruned.
ProfileRules.RETRY_LIMIT_SECONDS = 3600

function ProfileRules.fresh(): Profile
	return { schemaVersion = 2, wins = 0, preferredWeapon = "Gun", receipts = {} }
end

-- A copy of stored data with bad fields repaired. nil means "not a profile we understand": the caller
-- must leave the stored value alone rather than overwrite it with a fresh one.
function ProfileRules.read(stored: any): Profile?
	if stored == nil then
		return ProfileRules.fresh()
	end
	if type(stored) ~= "table" or stored.schemaVersion ~= 2 then
		return nil
	end
	local wins = stored.wins
	if type(wins) ~= "number" or wins ~= wins or wins < 0 or wins == math.huge then
		return nil
	end
	local receipts = {}
	if type(stored.receipts) == "table" then
		for id, at in stored.receipts do
			if type(id) == "string" and type(at) == "number" then
				receipts[id] = at
			end
		end
	end
	return {
		schemaVersion = 2,
		wins = math.floor(wins),
		preferredWeapon = if stored.preferredWeapon == "Scythe" then "Scythe" else "Gun",
		receipts = receipts,
	}
end

function ProfileRules.unlocked(profile: Profile, unlockWins: number): boolean
	return profile.wins >= unlockWins
end

-- Pure, so UpdateAsync may run it more than once. Adds exactly one win per round.
function ProfileRules.award(profile: Profile, roundId: string, completedAt: number, now: number): Profile
	local receipts = {}
	for id, at in profile.receipts do
		if now - at < ProfileRules.RECEIPT_KEEP_SECONDS then
			receipts[id] = at
		end
	end
	local wins = profile.wins
	if profile.receipts[roundId] == nil then
		wins += 1
	end
	receipts[roundId] = completedAt
	return { schemaVersion = 2, wins = wins, preferredWeapon = profile.preferredWeapon, receipts = receipts }
end

function ProfileRules.prefer(profile: Profile, weapon: any, unlockWins: number): Profile?
	if weapon ~= "Gun" and not (weapon == "Scythe" and ProfileRules.unlocked(profile, unlockWins)) then
		return nil
	end
	local copy = table.clone(profile)
	copy.preferredWeapon = weapon
	return copy
end

function ProfileRules.weaponFor(profile: Profile?, unlockWins: number): string
	if profile and profile.preferredWeapon == "Scythe" and ProfileRules.unlocked(profile, unlockWins) then
		return "Scythe"
	end
	return "Gun"
end

return ProfileRules
