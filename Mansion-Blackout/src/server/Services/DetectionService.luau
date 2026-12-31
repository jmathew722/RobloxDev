--!strict
-- Who the Beast may see, and until when: its own scan shows every Hider, a Scream shows the one who
-- screamed, a Mini Beast's alert shows one. No positions are streamed; the client outlines the avatars it
-- already has.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ScanRules = require(script.Parent.Parent.Logic.ScanRules)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local DetectionService = {}

type Grant = {
	source: string, -- "Scan", "Scream:<key>", "Alert:<key>" or "Bomb:<key>"
	roundId: string,
	sequence: number,
	expiresAt: number,
	nextScanAt: number,
	targets: { { key: string, floorId: string? } },
	also: Player?, -- the Mini Beast, for its own alert
}

local config = Settings.values
local nextScanAt = 0
local allowed = false -- only a Beast that chose Scan may scan
local sequence = 0
-- Every reveal is its own grant and ends by itself. What the Beast sees is all of them together.
local grants: { [string]: Grant } = {}
local viewers: { [Player]: boolean } = {}
local watchers: () -> { Player } = function()
	return {}
end

function DetectionService.nextScanAt(): number
	return nextScanAt
end

function DetectionService.allow(on: boolean)
	allowed = on
end

function DetectionService.reset()
	nextScanAt, grants, viewers = 0, {}, {}
end

local function show(player: Player, grant: Grant)
	viewers[player] = true
	NetworkService.send(NetNames.ScanStart, player, {
		source = grant.source,
		roundId = grant.roundId,
		sequence = grant.sequence,
		expiresAt = grant.expiresAt,
		nextScanAt = grant.nextScanAt,
		targets = grant.targets,
	})
end

local function targetOf(actor: ActorService.Actor): { key: string, floorId: string? }?
	local root = ActorService.root(actor)
	return if root then { key = actor.key, floorId = MapService.floorAt(root.Position) } else nil
end

-- Lets the Beast (and whoever watches through it) see these Hiders until a moment, and nobody else.
function DetectionService.grant(
	beast: ActorService.Actor?,
	source: string,
	hiders: { ActorService.Actor },
	context: any,
	expiresAt: number,
	also: Player?
)
	sequence += 1
	local grant: Grant = {
		source = source,
		roundId = context.roundId,
		sequence = sequence,
		expiresAt = math.min(expiresAt, context.deadline),
		nextScanAt = nextScanAt,
		targets = {},
		also = also,
	}
	for _, hider in hiders do
		local target = targetOf(hider)
		if target then
			table.insert(grant.targets, target)
		end
	end
	grants[source] = grant
	if beast and beast.player then
		show(beast.player, grant)
	end
	for _, watcher in watchers() do
		show(watcher, grant)
	end
	if also then
		show(also, grant)
	end
end

-- A spectator who switched to the Beast's view in the middle of a reveal sees the rest of it.
function DetectionService.join(player: Player, now: number)
	for _, grant in grants do
		if now < grant.expiresAt then
			show(player, grant)
		end
	end
end

-- Someone is no longer a living Hider: gone from every reveal at once. The others stay visible.
function DetectionService.remove(key: string)
	local roundId: string? = nil
	for _, grant in grants do
		for index, target in grant.targets do
			if target.key == key then
				table.remove(grant.targets, index)
				roundId = grant.roundId
				break
			end
		end
	end
	if roundId then
		for viewer in viewers do
			NetworkService.send(NetNames.ScanRemove, viewer, { roundId = roundId, key = key })
		end
	end
end

-- Ends one reveal early. Any other that shows the same Hider carries on.
function DetectionService.revoke(source: string)
	local grant = grants[source]
	if grant then
		grants[source] = nil
		for viewer in viewers do
			NetworkService.send(NetNames.ScanRemove, viewer, { roundId = grant.roundId, source = source })
		end
	end
end

-- Who a Beast bot may see right now. Empty the moment the last reveal ends.
function DetectionService.revealed(now: number): { string }
	local keys, listed = {}, {}
	for _, grant in grants do
		if now < grant.expiresAt then
			for _, target in grant.targets do
				if not listed[target.key] then
					listed[target.key] = true
					table.insert(keys, target.key)
				end
			end
		end
	end
	return keys
end

function DetectionService.scan(round: any, actor: ActorService.Actor, roundId: any)
	if not allowed or not round.canAct(actor, roundId) or not ActorService.root(actor) then
		return
	end
	local context = round.context()
	if not ScanRules.canScan(context.now, nextScanAt, context.deadline) then
		return
	end
	local hiders: { ActorService.Actor } = round.activeHiders()
	nextScanAt = context.now + config.ScanCooldownSeconds
	DetectionService.grant(
		actor,
		"Scan",
		hiders,
		context,
		ScanRules.expiresAt(context.now, config.ScanRevealSeconds, context.deadline)
	)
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
