--!strict
-- Owns every RemoteEvent. Incoming calls are rate limited before any handler sees them.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local RateLimiter = require(script.Parent.Parent.Logic.RateLimiter)

local NetworkService = {}

local remotes: { [string]: RemoteEvent } = {}
local INCOMING = {
	[NetNames.RequestSnapshot] = { rate = 1, burst = 3, args = 0 },
	[NetNames.RequestMapReady] = { rate = 1, burst = 3, args = 1 },
	[NetNames.RequestAttack] = { rate = 8, burst = 8, args = 3 },
	[NetNames.RequestScan] = { rate = 3, burst = 4, args = 1 },
	[NetNames.RequestLoadout] = { rate = 3, burst = 6, args = 2 },
	[NetNames.RequestBuy] = { rate = 0.5, burst = 2, args = 1 },
	[NetNames.RequestUpgrade] = { rate = 2, burst = 4, args = 2 },
	[NetNames.RequestPass] = { rate = 0.5, burst = 3, args = 2 },
	[NetNames.RequestTrigger] = { rate = 14, burst = 20, args = 4 },
	[NetNames.RequestAdmin] = { rate = 1, burst = 4, args = 3 },
	[NetNames.RequestBots] = { rate = 4, burst = 5, args = 1 },
	[NetNames.RequestRole] = { rate = 3, burst = 5, args = 1 },
	[NetNames.RequestAbility] = { rate = 3, burst = 4, args = 2 },
	[NetNames.RequestSpectate] = { rate = 5, burst = 8, args = 2 },
	[NetNames.RequestRoleAction] = { rate = 8, burst = 12, args = 5 },
	[NetNames.RequestChallenge] = { rate = 1, burst = 3, args = 1 },
	[NetNames.RequestDuel] = { rate = 6, burst = 8, args = 3 },
	[NetNames.RequestTrade] = { rate = 5, burst = 10, args = 4 },
	[NetNames.RequestAdminRun] = { rate = 3, burst = 6, args = 3 },
}

function NetworkService.init()
	local folder = Instance.new("Folder")
	folder.Name = NetNames.Folder
	for key, name in NetNames :: { [string]: string } do
		if key ~= "Folder" then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
			remotes[name] = remote
		end
	end
	folder.Parent = ReplicatedStorage
end

-- Handlers get exactly the declared number of arguments; anything else is dropped.
function NetworkService.on(name: string, handler: (Player, ...any) -> ())
	local rule = INCOMING[name]
	local limiter = RateLimiter.new(rule.rate, rule.burst, os.clock)
	remotes[name].OnServerEvent:Connect(function(player: Player, ...: any)
		if not limiter:allow(player) or select("#", ...) ~= rule.args then
			return
		end
		handler(player, ...)
	end)
	Players.PlayerRemoving:Connect(function(player)
		limiter:forget(player)
	end)
end

-- A nil player is a bot: there is nobody to tell.
function NetworkService.send(name: string, player: Player?, payload: any)
	if player and player.Parent == Players then
		remotes[name]:FireClient(player, payload)
	end
end

return NetworkService
