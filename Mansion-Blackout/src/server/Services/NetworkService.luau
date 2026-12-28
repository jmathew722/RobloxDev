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
	[NetNames.RequestAttack] = { rate = 8, burst = 8, args = 3 },
	[NetNames.RequestScan] = { rate = 3, burst = 4, args = 1 },
	[NetNames.RequestWeapon] = { rate = 2, burst = 4, args = 1 },
	[NetNames.RequestSpectate] = { rate = 5, burst = 8, args = 2 },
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

function NetworkService.send(name: string, player: Player, payload: any)
	if player.Parent == Players then
		remotes[name]:FireClient(player, payload)
	end
end

return NetworkService
