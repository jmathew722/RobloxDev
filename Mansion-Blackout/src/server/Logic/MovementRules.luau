--!strict
-- One effective speed. The strongest state wins; nothing multiplies anything else, except that Flash Step
-- lifts whatever that comes to and the strongest slow takes its share off, once each.

local MovementRules = {}

export type Config = {
	CircleSpeed: number,
	WallbreakerSpeed: number,
	ScreamSpeed: number,
	FlashStepSpeed: number,
}

function MovementRules.speed(
	config: Config,
	base: number,
	frozen: boolean,
	wallbreaker: boolean,
	boosted: boolean,
	screaming: boolean?,
	slow: number?,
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
	return speed * (slow or 1)
end

export type Slow = { share: number, untilAt: number }

-- What is left of somebody's speed. Any number of things may slow them at once, each under its own name, so that
-- doing it again only starts its time over. They never add up: the strongest one counts alone.
function MovementRules.slow(slows: { [string]: Slow }, now: number): number
	local share = 1
	for _, slow in slows do
		if now < slow.untilAt then
			share = math.min(share, slow.share)
		end
	end
	return share
end

return MovementRules
