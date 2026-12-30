--!strict
-- The Beast's three upgrades. Each goes from 0 to 5 and does one small, capped thing. Pure numbers:
-- the server uses them to decide, clients only to describe.

local StatsRules = {}

export type Stats = { speed: number, visibility: number, hitbox: number }

StatsRules.MAX = 5
StatsRules.COST = 5 -- trophies per point, always the same
StatsRules.kinds = { "speed", "visibility", "hitbox" }
StatsRules.titles = { speed = "Speed", visibility = "Visibility", hitbox = "Hitbox" } :: { [string]: string }

function StatsRules.fresh(): Stats
	return { speed = 0, visibility = 0, hitbox = 0 }
end

function StatsRules.max(): Stats
	return { speed = StatsRules.MAX, visibility = StatsRules.MAX, hitbox = StatsRules.MAX }
end

function StatsRules.isKind(kind: any): boolean
	return type(kind) == "string" and table.find(StatsRules.kinds, kind) ~= nil
end

local function level(value: any): number
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.clamp(math.floor(value), 0, StatsRules.MAX)
end

-- Whole levels from 0 to 5, whatever was stored.
function StatsRules.read(stored: any): Stats
	if type(stored) ~= "table" then
		return StatsRules.fresh()
	end
	return {
		speed = level(stored.speed),
		visibility = level(stored.visibility),
		hitbox = level(stored.hitbox),
	}
end

function StatsRules.remaining(stats: Stats): number
	return (StatsRules.MAX * #StatsRules.kinds - stats.speed - stats.visibility - stats.hitbox)
		* StatsRules.COST
end

-- The Beast's base walk speed. Boost and Wallbreaker replace each other on top of this, never stack.
function StatsRules.walkSpeed(config: any, stats: Stats): number
	return config.SeekerWalkSpeed * (1 + config.SpeedPerLevel * level(stats.speed))
end

-- How far the mansion's outlines reach. Hiders stay hidden at every level.
function StatsRules.visionRange(config: any, stats: Stats, weapon: string?): number
	local range = config.VisionDistance + config.VisionPerLevel * level(stats.visibility)
	return if weapon == "FlashStep" then math.max(range, config.FlashStepVision) else range
end

function StatsRules.gunInflation(config: any, stats: Stats): number
	return config.HitboxInflation + config.GunInflationPerLevel * level(stats.hitbox)
end

function StatsRules.fistTolerance(config: any, stats: Stats): number
	return math.min(
		config.ContactTolerance + config.FistTolerancePerLevel * level(stats.hitbox),
		config.FistToleranceMax
	)
end

function StatsRules.dashTolerance(config: any, stats: Stats): number
	return config.ContactTolerance + config.DashTolerancePerLevel * level(stats.hitbox)
end

function StatsRules.flameHalfAngle(config: any, stats: Stats): number
	return config.FlameHalfAngle + config.FlameAnglePerLevel * level(stats.hitbox)
end

return StatsRules
