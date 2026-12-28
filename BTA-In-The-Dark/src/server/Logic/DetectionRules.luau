--!strict

local DetectionRules = {}

function DetectionRules.canScan(now: number, nextScanAt: number, deadline: number): boolean
	return now >= nextScanAt and now < deadline
end

-- One snapshot: positions are copied once and never updated afterwards.
function DetectionRules.buildResult(
	roundId: string,
	sequence: number,
	now: number,
	revealSeconds: number,
	cooldownSeconds: number,
	targets: { { position: any, floorId: string? } }
)
	local markers = {}
	for index, target in targets do
		markers[index] = { markerId = index, position = target.position, floorId = target.floorId }
	end
	return {
		roundId = roundId,
		sequence = sequence,
		capturedAt = now,
		expiresAt = now + revealSeconds,
		nextScanAt = now + cooldownSeconds,
		markers = markers,
	}
end

return DetectionRules
