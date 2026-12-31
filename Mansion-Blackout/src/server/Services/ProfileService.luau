--!strict
-- Wins, trophies, upgrades, owned items and the chosen loadout. Live servers use a DataStore; Studio uses
-- memory, so testing can never touch real players' saves.
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local ChallengeRules = require(ReplicatedStorage.Shared.ChallengeRules)
local Collection = require(ReplicatedStorage.Shared.Collection)
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local DevService = require(script.Parent.DevService)
local NetworkService = require(script.Parent.NetworkService)
local PassService = require(script.Parent.PassService)

local ProfileService = {}

-- The name is from version 2 and stays: newer versions upgrade the same records in place.
local STORE_NAME = "MansionBlackout_PlayerProfiles_v2"

local store: DataStore? = nil
local memory: { [number]: any } = {}
local profiles: { [Player]: ProfileRules.Profile } = {}
local states: { [Player]: string } = {}
local pending: { [number]: number } = {} -- saves still in flight, by userId
local buying: { [Player]: boolean } = {}
local tail: { [number]: thread } = {} -- one save at a time per user

local function key(userId: number): string
	return `Player_{userId}`
end

local function read(userId: number): (boolean, any)
	if not store then
		return true, memory[userId]
	end
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	return pcall(function()
		return (store :: DataStore):GetAsync(key(userId), options)
	end)
end

-- transform returns nil to leave the stored value untouched.
local function write(userId: number, transform: (any) -> any): (boolean, any)
	if not store then
		local value = transform(memory[userId])
		if value ~= nil then
			memory[userId] = value
		end
		return true, value
	end
	return pcall(function()
		return (store :: DataStore):UpdateAsync(key(userId), function(old)
			local value = transform(old)
			if value == nil then
				return nil
			end
			return value, { userId }
		end)
	end)
end

-- What this player owns right now, and the loadout that follows from it.
function ProfileService.owned(player: Player): Catalog.Owned
	return ProfileRules.owned(profiles[player], PassService.owned(player), DevService.isPreviewing(player))
end

function ProfileService.loadout(player: Player): Catalog.Loadout
	local preview = DevService.loadout(player)
	if preview then
		return table.clone(preview)
	end
	local profile = profiles[player]
	return Catalog.resolve(
		if profile then profile.preferences else Catalog.default,
		ProfileService.owned(player)
	)
end

-- The upgrades that count for the next round: the last ones known to be saved, or 5/5 in a preview.
function ProfileService.stats(player: Player): StatsRules.Stats
	local profile = profiles[player]
	if DevService.isPreviewing(player) then
		return StatsRules.max()
	end
	return if profile then table.clone(profile.hunterStats) else StatsRules.fresh()
end

-- What has been earned for good, as it stands now. Fixed for a round when its roster locks.
function ProfileService.perks(player: Player): { king: boolean?, skull: boolean?, wild: number? }
	local profile = profiles[player]
	if not profile then
		return {}
	end
	local challenges = profile.challenges
	return {
		king = challenges.king,
		skull = ChallengeRules.hasSkull(challenges),
		wild = if challenges.wild.state == "Active" then challenges.wild.attempt else nil,
	}
end

-- The Black Sword Quest is the account's: it stays when the role is traded away. A preview has everything.
function ProfileService.hasBlackSword(player: Player): boolean
	local profile = profiles[player]
	return DevService.isPreviewing(player) or (profile ~= nil and profile.blackSword.unlocked)
end

-- What else is for sale for Robux, beside the game passes. ProductService fills this in.
ProfileService.products = function(): { [string]: any }
	return {}
end

local function send(player: Player)
	local profile, passes = profiles[player], PassService.status(player)
	for item, status in ProfileService.products() do
		(passes :: any)[item] = status
	end
	NetworkService.send(NetNames.ProfileSnapshot, player, {
		state = states[player] or "Loading",
		lifetimeWins = if profile then profile.lifetimeWins else 0,
		trophies = if profile then profile.trophies else 0,
		stats = if profile then profile.hunterStats else StatsRules.fresh(),
		owned = ProfileService.owned(player),
		loadout = ProfileService.loadout(player),
		challenges = if profile then profile.challenges else ChallengeRules.fresh(),
		copies = if profile then profile.copies else {},
		grants = if profile then profile.grants else {},
		tradePending = profile ~= nil and profile.trade ~= nil,
		saving = (pending[player.UserId] or 0) > 0,
		quest = {
			progress = if profile then profile.blackSword.progress else 0,
			unlocked = if profile then profile.blackSword.unlocked else false,
		},
		passes = passes,
	})
end
ProfileService.send = send

-- The skin and gemstone that come with a game pass Roblox has just confirmed, once for this account.
local licensing: { [Player]: boolean } = {}
local function giveLicensed(player: Player)
	local profile = profiles[player]
	local passes = PassService.owned(player)
	if not profile or licensing[player] or not ProfileRules.licence(profile, passes) then
		return
	end
	licensing[player] = true
	ProfileService.insist(
		player.UserId,
		function(latest)
			return ProfileRules.licence(latest, passes)
		end,
		"a game pass",
		function()
			licensing[player] = nil
		end
	)
end

local function load(player: Player)
	states[player] = "Loading"
	local attempt = 0
	while player.Parent == Players do
		local ok, value = read(player.UserId)
		local profile = if ok then ProfileRules.read(value, player.UserId) else nil
		if player.Parent ~= Players then
			return
		end
		if profile then
			profiles[player], states[player] = profile, "Ready"
			send(player)
			giveLicensed(player)
			-- A trade this account was in the middle of is finished before its items can be used.
			if profile.trade then
				ProfileService.onTradePending(profile.trade.id)
			end
			return
		end
		-- A failed or unreadable load is never treated as a new player: that would wipe real wins.
		attempt += 1
		states[player] = "Unavailable"
		warn(
			`[Profile] load failed for {player.UserId} (attempt {attempt}): {if ok
				then "unknown data"
				else value}`
		)
		send(player)
		task.wait(math.min(30, 2 ^ attempt) + math.random())
	end
end

local function queue(userId: number, job: () -> ())
	pending[userId] = (pending[userId] or 0) + 1
	local previous = tail[userId]
	local thread
	thread = task.spawn(function()
		while previous and coroutine.status(previous) ~= "dead" do
			task.wait(0.2)
		end
		local ok, err = pcall(job)
		if not ok then
			warn(`[Profile] save job failed for {userId}: {err}`)
		end
		pending[userId] -= 1
		local player = Players:GetPlayerByUserId(userId)
		if player then
			send(player)
		end
	end)
	tail[userId] = thread
end

local function reconcile(userId: number, saved: any)
	local player = Players:GetPlayerByUserId(userId)
	local fresh = saved and ProfileRules.read(saved, userId)
	local current = player and profiles[player]
	if player and fresh and current then
		fresh.preferences = current.preferences -- a newer choice may still be waiting its turn to save
		profiles[player] = fresh
	end
end

-- Wins, trophies and any rare skin together, keyed by the round and retried with the same receipt until
-- it lands. What was drawn is already fixed; the receipt records what it turned into.
function ProfileService.award(userId: number, award: ProfileRules.Award)
	local winner = Players:GetPlayerByUserId(userId)
	local passes = if winner then PassService.owned(winner) else {}
	queue(userId, function()
		local started, delay = os.clock(), 1
		while true do
			local ok, saved = write(userId, function(old)
				local profile = ProfileRules.read(old, userId)
				if not profile then
					return nil
				end
				return ProfileRules.award(profile, award, passes, os.time())
			end)
			if ok then
				if saved then
					reconcile(userId, saved)
					local receipt = saved.awardReceipts[award.roundId]
					NetworkService.send(NetNames.RoundReward, Players:GetPlayerByUserId(userId), {
						roundId = award.roundId,
						wins = receipt.amount,
						trophies = receipt.trophies,
						bonus = receipt.bonus or 0,
						wild = if award.wild then saved.challenges.wild else nil,
						candidate = receipt.candidate or "Trophies",
						skin = receipt.skin,
					})
				else
					warn(`[Profile] win for {userId} not saved: unreadable profile ({award.roundId})`)
				end
				return
			end
			if os.clock() - started > ProfileRules.RETRY_LIMIT_SECONDS then
				warn(`[Profile] gave up saving win {award.roundId} for {userId}: {saved}`)
				return
			end
			task.wait(delay)
			delay = math.min(60, delay * 2)
		end
	end)
	if winner then
		send(winner)
	end
end

-- Keeps trying until it lands: the change is safe to repeat.
local function insist(
	userId: number,
	change: (ProfileRules.Profile) -> ProfileRules.Profile?,
	what: string,
	done: (() -> ())?
)
	queue(userId, function()
		local started, delay = os.clock(), 1
		while true do
			local ok, saved = write(userId, function(old)
				local profile = ProfileRules.read(old, userId)
				return if profile then change(profile) else nil
			end)
			if ok then
				if saved then
					reconcile(userId, saved)
				end
				if done then
					(done :: () -> ())()
				end
				return
			elseif os.clock() - started > ProfileRules.RETRY_LIMIT_SECONDS then
				warn(`[Profile] gave up saving {what} for {userId}: {saved}`)
				return
			end
			task.wait(delay)
			delay = math.min(60, delay * 2)
		end
	end)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		send(player)
	end
end

ProfileService.insist = insist

-- One point for the Black Sword Quest, once for this round however often it is tried.
function ProfileService.questPoint(userId: number, roundId: string, done: () -> ())
	local at = os.time()
	insist(userId, function(latest)
		return ProfileRules.questPoint(latest, roundId, at)
	end, "Black Sword Quest", done)
end

-- One change to anybody's stored save, here or not, right now. Returns whether the store answered and what is
-- stored after it. For trades and Robux receipts, which bring their own order and their own retries.
function ProfileService.change(
	userId: number,
	change: (ProfileRules.Profile) -> ProfileRules.Profile?
): (boolean, any)
	local last: ProfileRules.Profile? = nil
	pending[userId] = (pending[userId] or 0) + 1
	local ok, problem = write(userId, function(old)
		local profile = ProfileRules.read(old, userId)
		last = profile
		if not profile then
			return nil
		end
		local changed = change(profile)
		last = changed or profile
		return changed
	end)
	pending[userId] -= 1
	if not ok then
		warn(`[Profile] a trade or receipt could not be written for {userId}: {problem}`)
		return false, nil
	end
	local player = Players:GetPlayerByUserId(userId)
	if last and player and profiles[player] then
		reconcile(userId, last)
		if not last.trade then
			-- What went away is taken off, also when it was put on a moment ago.
			profiles[player] = ProfileRules.tidy(profiles[player])
		end
		send(player)
	end
	return true, last
end

function ProfileService.copies(player: Player): { [string]: any }
	local profile = profiles[player]
	return if profile then profile.copies else {}
end

function ProfileService.isTradePending(player: Player): boolean
	local profile = profiles[player]
	return profile ~= nil and profile.trade ~= nil
end

ProfileService.onProduct = function(_player: Player) end
ProfileService.onTradePending = function(_id: string) end

function ProfileService.beatKing(userId: number)
	insist(userId, ProfileRules.beatKing, "King's Challenge")
end

function ProfileService.isReady(player: Player): boolean
	return states[player] == "Ready"
end

function ProfileService.isUnavailable(player: Player): boolean
	return states[player] == "Unavailable"
end

function ProfileService.wins(player: Player): number
	local profile = profiles[player]
	return if profile then profile.lifetimeWins else 0
end

-- Studio tests only: sets a player's wins and trophies without a round. Everything owned stays.
function ProfileService.testSetWins(player: Player, wins: number, trophies: number?)
	assert(RunService:IsStudio(), "test hook")
	local profile = table.clone(profiles[player] or ProfileRules.fresh(player.UserId))
	profile.lifetimeWins, profile.trophies = wins, trophies or wins
	memory[player.UserId] = profile
	profiles[player], states[player] = table.clone(profile), "Ready"
	send(player)
end

-- Studio tests only: gives skins (with their gemstones) as if they had been earned, or bought.
function ProfileService.testGrant(player: Player, skins: { [string]: any })
	assert(RunService:IsStudio(), "test hook")
	local profile = table.clone(profiles[player] or ProfileRules.fresh(player.UserId))
	for skin, origin in skins do
		profile.copies, profile.grants =
			Collection.grant(profile.copies, profile.grants, player.UserId, skin, origin)
	end
	memory[player.UserId] = profile
	profiles[player], states[player] = table.clone(profile), "Ready"
	send(player)
end

-- Studio tests only: any one change to what is stored, such as points of the Black Sword Quest.
function ProfileService.testChange(player: Player, change: (ProfileRules.Profile) -> ProfileRules.Profile)
	assert(RunService:IsStudio(), "test hook")
	local profile = change(table.clone(profiles[player] or ProfileRules.fresh(player.UserId)))
	memory[player.UserId] = profile
	profiles[player], states[player] = table.clone(profile), "Ready"
	send(player)
end

-- Studio tests only: forgets this player as if the server had stopped, and loads them again.
function ProfileService.testReload(player: Player)
	assert(RunService:IsStudio(), "test hook")
	profiles[player] = nil
	load(player)
end

-- Studio tests only: what is stored, as a later join would read it.
function ProfileService.testStored(player: Player): any
	assert(RunService:IsStudio(), "test hook")
	return memory[player.UserId]
end

-- Every purchase goes through here. `apply` is a pure rule that knows the price; the client only ever
-- said "I want it". It is judged on what this server remembers first, then on the stored record.
local function spend(
	player: Player,
	item: string,
	apply: (ProfileRules.Profile, string, number) -> (ProfileRules.Profile?, string)
)
	local function answer(result: string)
		NetworkService.send(NetNames.ShopFeedback, player, { item = item, result = result })
	end
	local profile = profiles[player]
	if DevService.isPreviewing(player) then
		return answer("Preview")
	elseif not profile or buying[player] then
		return answer(if profile then "Busy" else "Unavailable")
	end
	local possible, early = apply(profile, "", 0)
	if not possible then
		return answer(early)
	end
	buying[player] = true
	local userId, operationId = player.UserId, HttpService:GenerateGUID(false)
	queue(userId, function()
		local result = "Failed"
		-- Safe to repeat: the receipt for this operation is saved with the change itself.
		for attempt = 1, 4 do
			local status = "Failed"
			local ok, saved = write(userId, function(old)
				local latest = ProfileRules.read(old, userId)
				if not latest then
					return nil
				end
				local changed
				changed, status = apply(latest, operationId, os.time())
				return changed
			end)
			if ok then
				result = status
				if saved then
					reconcile(userId, saved)
				end
				break
			end
			task.wait(attempt)
		end
		buying[player] = nil
		answer(result)
	end)
	send(player)
end

-- canChange says whether the player is free to change (not locked into a running round).
function ProfileService.start(canChange: (Player) -> boolean, changed: (Player) -> ())
	if not RunService:IsStudio() then
		store = DataStoreService:GetDataStore(STORE_NAME)
	end
	NetworkService.on(NetNames.RequestLoadout, function(player: Player, slot: any, id: any)
		local profile = profiles[player]
		if canChange(player) and DevService.isPreviewing(player) then
			DevService.choose(player, slot, id)
			changed(player)
			return
		elseif not canChange(player) or not profile then
			send(player)
			return
		end
		local owned, passes = ProfileService.owned(player), PassService.owned(player)
		local chosen = ProfileRules.prefer(profile, slot, id, owned)
		if chosen then
			profiles[player] = chosen
			queue(player.UserId, function()
				write(player.UserId, function(old)
					local latest = ProfileRules.read(old, player.UserId)
					if not latest then
						return nil
					end
					-- Judged by the stored record, not by what this server remembers.
					return ProfileRules.prefer(latest, slot, id, ProfileRules.owned(latest, passes, false))
				end)
			end)
		end
		changed(player)
	end)
	NetworkService.on(NetNames.RequestBuy, function(player: Player, id: any)
		if canChange(player) and type(id) == "string" and #id < 40 then
			spend(player, id, function(profile, operationId, at)
				return ProfileRules.buy(profile, id, operationId, at)
			end)
		end
	end)
	-- `from` is the level the player saw, so a repeated click can never buy a second point by accident.
	NetworkService.on(NetNames.RequestUpgrade, function(player: Player, kind: any, from: any)
		if canChange(player) and StatsRules.isKind(kind) then
			spend(player, kind, function(profile, operationId, at)
				return ProfileRules.upgrade(profile, kind, from, operationId, at)
			end)
		end
	end)
	NetworkService.on(NetNames.RequestPass, function(player: Player, skin: any, action: any)
		if type(skin) == "string" and ProfileService.products()[skin] then
			local profile = profiles[player]
			if
				action == "Buy"
				and canChange(player)
				and profile
				and not DevService.isPreviewing(player)
				and not Collection.has(profile.copies, skin)
			then
				ProfileService.onProduct(player)
			end
		elseif action == "Refresh" then
			PassService.refresh(player, skin)
		elseif
			action == "Buy"
			and canChange(player)
			and not Catalog.isOwned("skin", skin, ProfileService.owned(player))
		then
			PassService.prompt(player, skin)
		end
	end)
	NetworkService.on(NetNames.RequestChallenge, function(player: Player, name: any)
		local profile = profiles[player]
		if name ~= "Wild" or not profile or not canChange(player) or DevService.isPreviewing(player) then
			return
		end
		-- Judged against what the player saw, so a retried or doubled click cannot start twice.
		local attempt = profile.challenges.wild.attempt
		if not ProfileRules.activateWild(profile) or (pending[player.UserId] or 0) > 0 then
			send(player)
			return
		end
		insist(player.UserId, function(latest)
			return if latest.challenges.wild.attempt == attempt
				then ProfileRules.activateWild(latest)
				else nil
		end, "Call of the Wild")
	end)
	PassService.start(function(player)
		giveLicensed(player)
		changed(player)
	end)
	DevService.start(canChange, changed)
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		profiles[player], states[player], buying[player], licensing[player] = nil, nil, nil, nil
	end)
	game:BindToClose(function()
		local stop = os.clock() + 25
		while os.clock() < stop do
			local busy = false
			for _, count in pending do
				busy = busy or count > 0
			end
			if not busy then
				return
			end
			task.wait(0.2)
		end
	end)
end

return ProfileService
