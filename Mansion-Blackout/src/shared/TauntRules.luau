--!strict
-- What the Taunt Roles may do and when. Plain numbers and times, so it runs offline.
-- Every window is [start, end): at the end itself it is over.

local TauntRules = {}

-- Shout & Slap ------------------------------------------------------------------------------------

-- Does a palm thrown from the origin along (lookX, lookZ) reach a body at (dx, dy, dz)?
function TauntRules.punchReaches(
	config: any,
	dx: number,
	dy: number,
	dz: number,
	lookX: number,
	lookZ: number,
	width: number
): boolean
	if math.abs(dy) > config.PunchVertical then
		return false
	end
	local flat, look = math.sqrt(dx * dx + dz * dz), math.sqrt(lookX * lookX + lookZ * lookZ)
	if flat > config.PunchReach or look < 1e-6 then
		return false
	elseif flat < 0.5 then
		return true
	end
	local along = (dx * lookX + dz * lookZ) / (flat * look)
	return along >= math.cos(math.rad(TauntRules.widen(config.PunchHalfAngle, width))) - 1e-9
end

-- Is a body at (dx, dy, dz) within arm's reach, whichever way the arm's owner looks?
function TauntRules.punchTouches(config: any, dx: number, dy: number, dz: number): boolean
	return math.abs(dy) <= config.PunchVertical and dx * dx + dz * dz <= config.PunchReach * config.PunchReach
end

-- A half angle whose cone is `width` times as wide at every distance.
function TauntRules.widen(halfAngle: number, width: number): number
	return math.deg(math.atan(width * math.tan(math.rad(halfAngle))))
end

-- Beast Cell Extractor ----------------------------------------------------------------------------

export type Injector = {
	state: "Stowed" | "Aiming" | "Recovering",
	session: number, -- goes up with every aim; a launch must name the one that is open
	until_: number, -- when the aim closes by itself, or the recovery ends
	hits: number,
}

function TauntRules.injector(): Injector
	return { state = "Stowed", session = 0, until_ = 0, hits = 0 }
end

function TauntRules.injectorStep(injector: Injector, now: number)
	if injector.state ~= "Stowed" and now >= injector.until_ then
		injector.state = "Stowed"
	end
end

function TauntRules.injectorAim(config: any, injector: Injector, now: number): boolean
	TauntRules.injectorStep(injector, now)
	if injector.state ~= "Stowed" then
		return false
	end
	injector.state = "Aiming"
	injector.session += 1
	injector.until_ = now + config.InjectorAimSeconds
	return true
end

function TauntRules.injectorCancel(injector: Injector)
	if injector.state == "Aiming" then
		injector.state = "Stowed"
	end
end

function TauntRules.injectorFire(config: any, injector: Injector, now: number, session: any): boolean
	TauntRules.injectorStep(injector, now)
	if injector.state ~= "Aiming" or session ~= injector.session then
		return false
	end
	injector.state = "Recovering"
	injector.until_ = now + config.InjectorRecoverySeconds
	return true
end

-- Where a syringe is after t seconds, from its start and unit direction.
function TauntRules.flight(
	config: any,
	x: number,
	y: number,
	z: number,
	dx: number,
	dy: number,
	dz: number,
	t: number
): (number, number, number)
	local speed = config.InjectorSpeed
	return x + dx * speed * t, y + dy * speed * t - 0.5 * config.InjectorGravity * t * t, z + dz * speed * t
end

-- The direction that makes a syringe land on a point `across` studs away and `up` studs above, by the
-- flatter of the two arcs. Out of reach: the best it can do that way. Aim help for the thrower's own
-- screen; the server only ever sees the direction.
function TauntRules.solve(config: any, across: number, up: number): number
	local v2, g = config.InjectorSpeed ^ 2, config.InjectorGravity
	if across < 0.5 then
		return if up >= 0 then math.pi / 3 else -math.pi / 3
	end
	local root = v2 * v2 - g * (g * across * across + 2 * up * v2)
	return if root < 0 then math.pi / 4 else math.atan((v2 - math.sqrt(root)) / (g * across))
end

-- Can a throw land there at all, before its life or its range runs out?
function TauntRules.reaches(config: any, across: number, up: number): boolean
	local v2, g = config.InjectorSpeed ^ 2, config.InjectorGravity
	if across < 0.5 then
		return math.abs(up) < 8
	elseif v2 * v2 - g * (g * across * across + 2 * up * v2) < 0 then
		return false
	end
	local pitch = TauntRules.solve(config, across, up)
	return math.abs(pitch) <= math.rad(config.InjectorMaxPitch)
		and across
			<= math.cos(pitch) * config.InjectorSpeed * TauntRules.flightTime(config, math.cos(pitch), 0) + 0.01
end

-- How long it may fly: until its life or its horizontal range runs out.
function TauntRules.flightTime(config: any, dx: number, dz: number): number
	local across = math.sqrt(dx * dx + dz * dz) * config.InjectorSpeed
	return if across < 1e-6
		then config.InjectorLife
		else math.min(config.InjectorLife, config.InjectorRange / across)
end

-- Which of two contacts counts first: the earlier touch, then the earlier throw.
function TauntRules.earlier(timeA: number, serialA: number, timeB: number, serialB: number): boolean
	if timeA ~= timeB then
		return timeA < timeB
	end
	return serialA < serialB
end

-- A direction no steeper than `degrees` up or down.
function TauntRules.clampPitch(x: number, y: number, z: number, degrees: number): (number, number, number)
	local flat = math.sqrt(x * x + z * z)
	local limit = math.rad(degrees)
	if flat < 1e-6 then
		return 0, math.clamp(y, -1, 1), 0
	end
	local pitch = math.clamp(math.atan2(y, flat), -limit, limit)
	local across = math.cos(pitch) / flat
	return x * across, math.sin(pitch), z * across
end

-- Angel, Protect and Alert ------------------------------------------------------------------------

function TauntRules.active(now: number, until_: number?): boolean
	return until_ ~= nil and now < until_
end

-- What one confirmed Beast hit does to a living Hider. `planted`: standing in their own Self-Destruct.
function TauntRules.verdict(now: number, shieldUntil: number?, armedUntil: number?, planted: boolean?): string
	if planted or TauntRules.active(now, shieldUntil) then
		return "Protected"
	elseif TauntRules.active(now, armedUntil) then
		return "Angel"
	end
	return "Eliminated"
end

export type Candidate = { key: string, distance: number }

-- The nearest within range; equal distances keep the order given (the roster's).
function TauntRules.nearest(list: { Candidate }, radius: number): string?
	local best: Candidate? = nil
	for _, item in list do
		if item.distance <= radius and (not best or item.distance < best.distance) then
			best = item
		end
	end
	return if best then best.key else nil
end

return TauntRules
