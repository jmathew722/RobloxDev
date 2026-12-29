--!strict
-- The scan: for a few seconds the Hunter (and anyone watching through the Hunter) may see every
-- remaining Hider. No positions are streamed; the client outlines the avatars it already has.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ScanRules = require(script.Parent.Parent.Logic.ScanRules)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local DetectionService = {}

local config = Settings.values
local nextScanAt = 0
local sequence = 0
local active: any = nil
local viewers: { [Player]: boolean } = {}
local watchers: () -> { Player } = function()
	return {}
end

function DetectionService.nextScanAt(): number
	return nextScanAt
end

function DetectionService.reset()
	nextScanAt, active, viewers = 0, nil, {}
end

local function show(player: Player)
	viewers[player] = true
	NetworkService.send(NetNames.ScanStart, player, active)
end

-- A spectator who switched to the Hunter's view mid-scan sees the rest of it.
function DetectionService.join(player: Player, now: number)
	if active and now < active.expiresAt then
		show(player)
	end
end

function DetectionService.remove(key: string)
	if not active then
		return
	end
	for index, target in active.targets do
		if target.key == key then
			table.remove(active.targets, index)
			break
		end
	end
	for viewer in viewers do
		NetworkService.send(NetNames.ScanRemove, viewer, { roundId = active.roundId, key = key })
	end
end

-- Who a scan is showing right now, for a Beast bot. Empty the moment the reveal ends.
function DetectionService.revealed(now: number): { string }
	local keys = {}
	if active and now < active.expiresAt then
		for _, target in active.targets do
			table.insert(keys, target.key)
		end
	end
	return keys
end

function DetectionService.scan(round: any, actor: ActorService.Actor, roundId: any)
	if not round.canAct(actor, roundId) or not ActorService.root(actor) then
		return
	end
	local context = round.context()
	if not ScanRules.canScan(context.now, nextScanAt, context.deadline) then
		return
	end
	local hiders: { ActorService.Actor } = round.activeHiders()
	local targets = {}
	for _, hider in hiders do
		local root = ActorService.root(hider)
		if root then
			table.insert(targets, { key = hider.key, floorId = MapService.floorAt(root.Position) })
		end
	end
	sequence += 1
	nextScanAt = context.now + config.ScanCooldownSeconds
	active = {
		roundId = context.roundId,
		sequence = sequence,
		expiresAt = ScanRules.expiresAt(context.now, config.ScanRevealSeconds, context.deadline),
		nextScanAt = nextScanAt,
		targets = targets,
	}
	viewers = {}
	if actor.player then
		show(actor.player)
	end
	for _, watcher in watchers() do
		show(watcher)
	end
	for _, hider in hiders do
		NetworkService.send(NetNames.ScanWarning, hider.player, { roundId = context.roundId })
	end
end

function DetectionService.start(round: any, spectators: () -> { Player })
	watchers = spectators
	NetworkService.on(NetNames.RequestScan, function(player: Player, roundId: any)
		DetectionService.scan(round, ActorService.ofPlayer(player), roundId)
	end)
	Players.PlayerRemoving:Connect(function(player)
		viewers[player] = nil
	end)
end

return DetectionService
