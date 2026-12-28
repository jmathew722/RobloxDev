--!strict
-- Lifetime wins and weapon choice. Live servers use a DataStore; Studio uses memory, so testing can
-- never touch real players' saves.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ProfileRules = require(script.Parent.Parent.Logic.ProfileRules)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)

local ProfileService = {}

local STORE_NAME = "MansionBlackout_PlayerProfiles_v2"
local config = Settings.values

local store: DataStore? = nil
local memory: { [number]: any } = {}
local profiles: { [Player]: ProfileRules.Profile } = {}
local states: { [Player]: string } = {}
local pending: { [number]: number } = {} -- saves still in flight, by userId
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

local function send(player: Player)
	local profile = profiles[player]
	NetworkService.send(NetNames.ProfileSnapshot, player, {
		state = states[player] or "Loading",
		wins = if profile then profile.wins else 0,
		weapon = ProfileRules.weaponFor(profile, config.ScytheUnlockWins),
		unlocked = profile ~= nil and ProfileRules.unlocked(profile, config.ScytheUnlockWins),
		saving = (pending[player.UserId] or 0) > 0,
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
		fresh.wins = math.max(fresh.wins, current.wins)
		profiles[player] = fresh
	end
end

-- One win, keyed by the round, retried with the same receipt until it lands.
function ProfileService.award(userId: number, roundId: string, completedAt: number)
	queue(userId, function()
		local started, delay = os.clock(), 1
		while true do
			local ok, saved = write(userId, function(old)
				local profile = ProfileRules.read(old)
				if not profile then
					return nil
				end
				return ProfileRules.award(profile, roundId, completedAt, os.time())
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

function ProfileService.weapon(player: Player): string
	return ProfileRules.weaponFor(profiles[player], config.ScytheUnlockWins)
end

function ProfileService.wins(player: Player): number
	local profile = profiles[player]
	return if profile then profile.wins else 0
end

-- Studio tests only: sets a player's wins without a round.
function ProfileService.testSetWins(player: Player, wins: number)
	assert(RunService:IsStudio(), "test hook")
	local profile = ProfileRules.fresh()
	profile.wins = wins
	memory[player.UserId] = profile
	profiles[player], states[player] = table.clone(profile), "Ready"
	send(player)
end

-- canChange says whether the player is free to change (not locked into a running round).
function ProfileService.start(canChange: (Player) -> boolean)
	if not RunService:IsStudio() then
		store = DataStoreService:GetDataStore(STORE_NAME)
	end
	NetworkService.on(NetNames.RequestWeapon, function(player: Player, weapon: any)
		local profile = profiles[player]
		if not profile or not canChange(player) then
			send(player)
			return
		end
		local changed = ProfileRules.prefer(profile, weapon, config.ScytheUnlockWins)
		if changed then
			profiles[player] = changed
			queue(player.UserId, function()
				write(player.UserId, function(old)
					local latest = ProfileRules.read(old)
					return latest and ProfileRules.prefer(latest, weapon, config.ScytheUnlockWins)
				end)
			end)
		end
		send(player)
	end)
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		profiles[player], states[player] = nil, nil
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
