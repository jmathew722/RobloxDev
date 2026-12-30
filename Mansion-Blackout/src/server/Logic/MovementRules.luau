--!strict
-- One effective speed. The strongest state wins; nothing multiplies anything else, except that a
-- Self-Destruct field takes its share off whatever that comes to, once.

local MovementRules = {}

export type Config = { CircleSpeed: number, WallbreakerSpeed: number, ScreamSpeed: number, BombSlow: number }

function MovementRules.speed(
	config: Config,
	base: number,
	frozen: boolean,
	wallbreaker: boolean,
	boosted: boolean,
	screaming: boolean?,
	slowed: boolean?
): number
	if frozen then
		return 0
	end
	local speed = base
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
