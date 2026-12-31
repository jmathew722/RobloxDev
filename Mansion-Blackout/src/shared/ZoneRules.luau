--!strict
-- The Dead Zone: a circle that wears nearby Hiders down, one step for every full second they stay in it.
-- Leaving throws away the second that had begun but gives nothing back. Plain numbers, so it runs offline.

local ZoneRules = {}

-- `nextAt` is when the second now running is full; nil while outside or protected.
export type Life = { hp: number, nextAt: number? }

function ZoneRules.new(config: any): Life
	return { hp = config.ZoneHealth, nextAt = nil }
end

-- What one second costs, or 0 when the Beast has no Dead Zone.
function ZoneRules.step(config: any, weapon: string, circle: string): number
	if circle ~= "DeadZone" then
		return 0
	end
	return if weapon == "FlashStep" then config.ZoneStepFlash else config.ZoneStep
end

-- How many more steps this Hider can take.
function ZoneRules.hitsLeft(hp: number, step: number): number
	return if step > 0 then math.ceil(hp / step) else 0
end

-- The flat distance counts, the edge included. Walls do not matter; `joined` says whether the two share a floor
-- or a staircase (FloorRules).
function ZoneRules.inside(config: any, dx: number, dz: number, joined: boolean): boolean
	return joined and dx * dx + dz * dz <= config.ProximityRadius ^ 2
end

local function tick(life: Life, step: number, at: number)
	life.hp = math.max(0, life.hp - step)
	life.nextAt = if life.hp == 0 then nil else at + 1
end

-- Pays every second that was full before `before` (and before the round's end). Returns how many, and when
-- the last of them fell due.
function ZoneRules.settle(life: Life, before: number, step: number, deadline: number): (number, number?)
	local hits, last = 0, nil :: number?
	while step > 0 and life.nextAt and life.nextAt < before and life.nextAt < deadline do
		last = life.nextAt
		tick(life, step, life.nextAt)
		hits += 1
	end
	return hits, last
end

-- One moment for one living Hider: what was due earlier is paid first, then where they stand now counts. Being
-- outside at the very moment a second fills up saves them; a second that fills at the end of the round is late.
function ZoneRules.advance(
	life: Life,
	now: number,
	eligible: boolean,
	step: number,
	deadline: number
): (number, number?)
	if step == 0 or life.hp == 0 then
		life.nextAt = nil
		return 0, nil
	end
	local hits, last = ZoneRules.settle(life, now, step, deadline)
	if life.hp == 0 or now >= deadline or not eligible then
		life.nextAt = nil
	elseif not life.nextAt then
		life.nextAt = now + 1
	elseif life.nextAt == now then
		tick(life, step, now)
		hits, last = hits + 1, now
	end
	return hits, last
end

return ZoneRules
