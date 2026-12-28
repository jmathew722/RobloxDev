--!strict

local ScanRules = {}

function ScanRules.canScan(now: number, nextScanAt: number, deadline: number): boolean
	return now >= nextScanAt and now < deadline
end

-- A reveal never outlasts the hunt.
function ScanRules.expiresAt(now: number, revealSeconds: number, deadline: number): number
	return math.min(now + revealSeconds, deadline)
end

return ScanRules
