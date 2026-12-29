--!strict
-- One effective speed. The strongest state wins; nothing multiplies anything else.

local MovementRules = {}

export type Config = { CircleSpeed: number, WallbreakerSpeed: number }

function MovementRules.speed(
	config: Config,
	base: number,
	frozen: boolean,
	wallbreaker: boolean,
	boosted: boolean
): number
	if frozen then
		return 0
	elseif wallbreaker then
		return base * config.WallbreakerSpeed
	elseif boosted then
		return base * config.CircleSpeed
	end
	return base
end

return MovementRules
