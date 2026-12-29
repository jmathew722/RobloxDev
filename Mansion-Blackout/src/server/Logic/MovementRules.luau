--!strict
-- One effective speed. The strongest state wins; nothing multiplies anything else.

local MovementRules = {}

export type Config = { CircleSpeed: number, WallbreakerSpeed: number, ScreamSpeed: number }

function MovementRules.speed(
	config: Config,
	base: number,
	frozen: boolean,
	wallbreaker: boolean,
	boosted: boolean,
	screaming: boolean?
): number
	if frozen then
		return 0
	elseif wallbreaker then
		return base * config.WallbreakerSpeed
	elseif screaming then
		return base * config.ScreamSpeed
	elseif boosted then
		return base * config.CircleSpeed
	end
	return base
end

return MovementRules
