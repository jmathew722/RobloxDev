--!strict
-- The gate to the Admin Room. Walking up to the barrier asks for the game code. Getting in takes the
-- right code and being on the server's developer list, and lets through that one person only: the
-- barrier stays solid for everyone else. The button inside checks everything again.
local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local AdminRules = require(script.Parent.Parent.Logic.AdminRules)
local RateLimiter = require(script.Parent.Parent.Logic.RateLimiter)
local ActorService = require(script.Parent.ActorService)
local DevService = require(script.Parent.DevService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)

local AdminRoomService = {}

local PASS, BARRIER = "AdminPass", "AdminBarrier"
local ASK_WITHIN, KEEP_WITHIN, PERMIT_WITHIN = 4, 9, 16

type Visit = {
	token: string?, -- an open question
	expiresAt: number,
	body: Model?, -- the character the question was put to
	armed: boolean, -- has stepped away since last being asked
	permit: Model?, -- the one character allowed through
}

local visits: { [Player]: Visit } = {}
local config = Settings.values

local function visitOf(player: Player): Visit
	local known = visits[player]
	if known then
		return known
	end
	local visit: Visit = { expiresAt = 0, armed = true }
	visits[player] = visit
	return visit
end

local function tell(player: Player, state: string, text: string?, token: string?, expiresAt: number?)
	NetworkService.send(
		NetNames.AdminState,
		player,
		{ state = state, text = text, token = token, expiresAt = expiresAt }
	)
end

local function closeQuestion(player: Player, visit: Visit)
	if visit.token then
		visit.token, visit.body = nil, nil
		tell(player, "Closed")
	end
end

-- Where someone stands, measured from the middle of the lobby.
local function placeOf(player: Player): Vector3?
	local root = ActorService.root(ActorService.ofPlayer(player))
	local lobby = MapLayout.LOBBY
	return if root then root.Position - Vector3.new(lobby.x, lobby.y, lobby.z) else nil
end

local function revoke(player: Player, visit: Visit)
	if visit.permit then
		visit.permit = nil
		SpawnService.setGroup(ActorService.ofPlayer(player), nil)
	end
end

function AdminRoomService.hasPermit(player: Player): boolean
	local visit = visits[player]
	return visit ~= nil and visit.permit ~= nil and visit.permit == player.Character
end

local function watch(player: Player, isFree: (Player) -> boolean)
	local visit = visitOf(player)
	local at = placeOf(player)
	if not at or not isFree(player) then
		closeQuestion(player, visit)
		revoke(player, visit)
		return
	end
	local distance, inside = AdminRules.gateDistance(at.X, at.Z), AdminRules.inRoom(at.X, at.Y, at.Z)
	if visit.permit and (visit.permit ~= player.Character or (not inside and distance > PERMIT_WITHIN)) then
		revoke(player, visit)
	end
	if visit.token and (os.clock() > visit.expiresAt or distance > KEEP_WITHIN) then
		closeQuestion(player, visit)
	end
	if inside and not visit.permit then
		SpawnService.sendBack(ActorService.ofPlayer(player))
		return
	end
	if distance > ASK_WITHIN + 2 then
		visit.armed = true
	elseif distance <= ASK_WITHIN and visit.armed and not visit.permit and not visit.token then
		visit.armed = false
		visit.token = HttpService:GenerateGUID(false)
		visit.expiresAt = os.clock() + config.AdminCodeSeconds
		visit.body = player.Character
		tell(player, "Prompt", nil, visit.token, workspace:GetServerTimeNow() + config.AdminCodeSeconds)
	end
end

function AdminRoomService.start(isFree: (Player) -> boolean)
	for _, name in { PASS, BARRIER } do
		PhysicsService:RegisterCollisionGroup(name)
	end
	-- Someone let through is still an ordinary avatar to everybody else.
	PhysicsService:CollisionGroupSetCollidable(PASS, SpawnService.GROUP, false)
	PhysicsService:CollisionGroupSetCollidable(PASS, PASS, false)
	PhysicsService:CollisionGroupSetCollidable(PASS, BARRIER, false)
	local lobby = workspace:WaitForChild("Lobby");
	(lobby:WaitForChild("AdminBarrier") :: BasePart).CollisionGroup = BARRIER

	local attempts =
		RateLimiter.new(config.AdminAttempts / config.AdminAttemptWindow, config.AdminAttempts, os.clock)
	-- What was typed is compared and forgotten: it is never stored, logged or sent anywhere.
	NetworkService.on(NetNames.RequestAdmin, function(player: Player, action: any, token: any, code: any)
		local visit = visitOf(player)
		if not visit.token or token ~= visit.token then
			return
		elseif action == "Cancel" then
			closeQuestion(player, visit)
			return
		elseif action ~= "Submit" then
			return
		end
		local at = placeOf(player)
		local result = AdminRules.judge({
			tokenMatches = visit.body ~= nil and visit.body == player.Character,
			expired = os.clock() > visit.expiresAt,
			near = at ~= nil and AdminRules.gateDistance(at.X, at.Z) <= KEEP_WITHIN,
			free = isFree(player),
			withinLimit = attempts:allow(player),
			authorized = DevService.isAuthorized(player),
			code = code,
		})
		if result == "Granted" then
			visit.token, visit.body = nil, nil
			visit.permit = player.Character
			SpawnService.setGroup(ActorService.ofPlayer(player), PASS)
			tell(player, "Granted", "Welcome. Walk through the barrier.")
		elseif result == "Expired" then
			closeQuestion(player, visit)
		else
			tell(
				player,
				"Denied",
				if result == "WrongCode"
					then "Incorrect code."
					elseif result == "TooMany" then "Too many tries. Wait half a minute."
					else "Access denied."
			)
		end
	end)

	local function press(name: string, on: boolean)
		local prompt = lobby:FindFirstChild(name, true) :: ProximityPrompt
		prompt.Triggered:Connect(function(player: Player)
			local at = placeOf(player)
			if
				not at
				or not AdminRules.inRoom(at.X, at.Y, at.Z)
				or not AdminRoomService.hasPermit(player)
			then
				return
			end
			DevService.announce(player, DevService.set(player, on, isFree))
		end)
	end
	press("MaxPrompt", true)
	press("OffPrompt", false)

	Players.PlayerRemoving:Connect(function(player)
		visits[player] = nil
		attempts:forget(player)
	end)
	task.spawn(function()
		while true do
			task.wait(0.2)
			for _, player in Players:GetPlayers() do
				watch(player, isFree)
			end
		end
	end)
end

return AdminRoomService
