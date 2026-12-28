--!strict
-- The scan: one private snapshot of where every remaining Hider stood at that instant.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local DetectionRules = require(script.Parent.Parent.Logic.DetectionRules)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)
local SpawnService = require(script.Parent.SpawnService)
local Settings = require(script.Parent.Settings)

local DetectionService = {}

local config = Settings.values
local nextScanAt = 0
local sequence = 0
local markerOf: { [Player]: number } = {}

function DetectionService.nextScanAt(): number
	return nextScanAt
end

function DetectionService.reset()
	nextScanAt = 0
	markerOf = {}
end

-- Which marker, if any, the last scan gave this player.
function DetectionService.takeMarker(player: Player): number?
	local marker = markerOf[player]
	markerOf[player] = nil
	return marker
end

function DetectionService.start(round: any)
	NetworkService.on(NetNames.RequestScan, function(player: Player, roundId: any)
		if not round.canAct(player, roundId) or not SpawnService.livingRoot(player) then
			return
		end
		local context = round.context()
		if not DetectionRules.canScan(context.now, nextScanAt, context.deadline) then
			return
		end
		local hiders = round.activeHiders()
		local targets = {}
		markerOf = {}
		for _, hider in hiders do
			local root = SpawnService.livingRoot(hider)
			if root then
				table.insert(
					targets,
					{ position = root.Position, floorId = MapService.floorAt(root.Position) }
				)
				markerOf[hider] = #targets
			end
		end
		sequence += 1
		local result = DetectionRules.buildResult(
			context.roundId,
			sequence,
			context.now,
			config.ScanRevealSeconds,
			config.ScanCooldownSeconds,
			targets
		)
		nextScanAt = result.nextScanAt
		NetworkService.send(NetNames.ScanResult, player, result)
		for _, hider in hiders do
			NetworkService.send(NetNames.ScanWarning, hider, { roundId = context.roundId })
		end
	end)
end

return DetectionService
