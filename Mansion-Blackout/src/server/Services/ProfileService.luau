--!strict
-- Wins, win credits, the Fire skin and the chosen loadout. Live servers use a DataStore; Studio uses memory, so testing can
-- never touch real players' saves.
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local DevService = require(script.Parent.DevService)
local NetworkService = require(script.Parent.NetworkService)
local PassService = require(script.Parent.PassService)

local ProfileService = {}

-- The name is from version 2 and stays: version 3 upgrades the same records in place.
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
	return ProfileRules.owned(profiles[player], PassService.owns(player), DevService.isPreviewing(player))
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

local function send(player: Player)
	local profile = profiles[player]
	NetworkService.send(NetNames.ProfileSnapshot, player, {
		state = states[player] or "Loading",
		lifetimeWins = if profile then profile.lifetimeWins else 0,
		winCredits = if profile then profile.winCredits else 0,
		owned = ProfileService.owned(player),
		loadout = ProfileService.loadout(player),
		saving = (pending[player.UserId] or 0) > 0,
		ice = PassService.status(player),
	})
end
ProfileService.send = send

local function load(player: Player)
	states[player] = "Loading"
	local attempt = 0
	while player.Parent == Players do
		local ok, value = read(player.UserId)
		local profile = if ok then ProfileRules.read(value) else nil
		if player.Parent ~= Players then
			return
		end
		if profile then
			profiles[player], states[player] = profile, "Ready"
			send(player)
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
	local fresh = saved and ProfileRules.read(saved)
	local current = player and profiles[player]
	if player and fresh and current then
		fresh.preferences = current.preferences -- a newer choice may still be waiting its turn to save
		profiles[player] = fresh
	end
end

-- Wins and credits together, keyed by the round, retried with the same receipt until it lands.
function ProfileService.award(userId: number, roundId: string, amount: number, completedAt: number)
	queue(userId, function()
		local started, delay = os.clock(), 1
		while true do
			local ok, saved = write(userId, function(old)
				local profile = ProfileRules.read(old)
				if not profile then
					return nil
				end
				return ProfileRules.award(profile, roundId, amount, completedAt, os.time())
			end)
			if ok then
				if saved then
					reconcile(userId, saved)
				else
					warn(`[Profile] win for {userId} not saved: unreadable profile ({roundId})`)
				end
				return
			end
			if os.clock() - started > ProfileRules.RETRY_LIMIT_SECONDS then
				warn(`[Profile] gave up saving win {roundId} for {userId}: {saved}`)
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

-- Studio tests only: sets a player's wins and credits without a round.
function ProfileService.testSetWins(player: Player, wins: number, credits: number?)
	assert(RunService:IsStudio(), "test hook")
	local profile = ProfileRules.fresh()
	profile.lifetimeWins, profile.winCredits = wins, credits or wins
	memory[player.UserId] = profile
	profiles[player], states[player] = table.clone(profile), "Ready"
	send(player)
end

-- Studio tests only: what is stored, as a later join would read it.
function ProfileService.testStored(player: Player): any
	assert(RunService:IsStudio(), "test hook")
	return memory[player.UserId]
end

local function shop(player: Player, result: string)
	NetworkService.send(NetNames.ShopFeedback, player, { item = "Fire", result = result })
end

-- The server knows the price and the balance; the client only says "I want it".
local function buyFire(player: Player)
	local profile = profiles[player]
	if DevService.isPreviewing(player) then
		return shop(player, "Preview")
	elseif not profile or buying[player] then
		return shop(player, if profile then "Busy" else "Unavailable")
	end
	local _, early = ProfileRules.buyFire(profile, "", 0)
	if early ~= "Bought" then
		return shop(player, early)
	end
	buying[player] = true
	local userId, operationId = player.UserId, HttpService:GenerateGUID(false)
	queue(userId, function()
		local result = "Failed"
		-- Safe to repeat: once the skin is owned the same purchase cannot charge again.
		for attempt = 1, 4 do
			local status = "Failed"
			local ok, saved = write(userId, function(old)
				local latest = ProfileRules.read(old)
				if not latest then
					return nil
				end
				if latest.purchaseReceipts[operationId] then
					status = "Bought" -- an earlier try did land
					return latest
				end
				local changed
				changed, status = ProfileRules.buyFire(latest, operationId, os.time())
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
		shop(player, result)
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
		local owned = ProfileService.owned(player)
		local chosen = ProfileRules.prefer(profile, slot, id, owned)
		if chosen then
			profiles[player] = chosen
			queue(player.UserId, function()
				write(player.UserId, function(old)
					local latest = ProfileRules.read(old)
					if not latest then
						return nil
					end
					-- Judged by the stored record, not by what this server remembers.
					return ProfileRules.prefer(latest, slot, id, ProfileRules.owned(latest, owned.ice, false))
				end)
			end)
		end
		changed(player)
	end)
	NetworkService.on(NetNames.RequestBuyFire, function(player: Player)
		if canChange(player) then
			buyFire(player)
		end
	end)
	NetworkService.on(NetNames.RequestIce, function(player: Player, action: any)
		if action == "Refresh" then
			PassService.refresh(player)
		elseif action == "Buy" and canChange(player) and not DevService.isPreviewing(player) then
			PassService.prompt(player)
		end
	end)
	PassService.start(changed)
	DevService.start(canChange, changed)
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		profiles[player], states[player], buying[player] = nil, nil, nil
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
