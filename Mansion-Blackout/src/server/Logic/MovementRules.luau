--!strict
-- One effective speed. The strongest state wins; nothing multiplies anything else, except that Flash Step
-- lifts whatever that comes to and a Self-Destruct field takes its share off, once each.

local MovementRules = {}

export type Config = {
	CircleSpeed: number,
	WallbreakerSpeed: number,
	ScreamSpeed: number,
	BombSlow: number,
	FlashStepSpeed: number,
}

function MovementRules.speed(
	config: Config,
	base: number,
	frozen: boolean,
	wallbreaker: boolean,
	boosted: boolean,
	screaming: boolean?,
	slowed: boolean?,
	flash: boolean?
): number
	if frozen then
		return 0
	end
	local speed = if flash then base * config.FlashStepSpeed else base
	if wallbreaker then
		speed *= config.WallbreakerSpeed
	elseif screaming then
		speed *= config.ScreamSpeed
	elseif boosted then
		speed *= config.CircleSpeed
	end
	return if slowed then speed * config.BombSlow else speed
end

return MovementRules
