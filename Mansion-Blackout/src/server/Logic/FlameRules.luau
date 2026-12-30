--!strict
-- The Flamethrower's state machine: hold to charge, burn until empty or released, let go, repeat.
-- Only times and presses, so it runs offline. A press is a number that goes up by at least one each time
-- the trigger is pulled; holding it down repeats the same number.

local FlameRules = {}

export type Config = {
	FlameChargeSeconds: number,
	FlameFireSeconds: number,
	FlameHoldTimeout: number,
}
-- Spent: the seven seconds are used up and the trigger is still down. It must be let go first.
export type State = "Ready" | "Charging" | "Firing" | "Spent"
export type Flame = {
	state: State,
	press: number, -- the newest press seen; older ones and repeats of a finished one do nothing
	heardAt: number, -- when the player was last known to be holding
	chargeEndsAt: number,
	fireEndsAt: number,
	burst: number, -- goes up each time the flame lights
}

function FlameRules.new(): Flame
	return {
		state = "Ready",
		press = 0,
		heardAt = 0,
		chargeEndsAt = 0,
		fireEndsAt = 0,
		burst = 0,
	}
end

-- Moves time forward. True when the state changed. Both ends are counted from the press itself, so a slow
-- server step never makes the charge or the flame any longer.
function FlameRules.step(config: Config, flame: Flame, now: number): boolean
	local before = flame.state
	if before == "Ready" then
		return false
	elseif now - flame.heardAt > config.FlameHoldTimeout then
		flame.state = "Ready"
		return true
	end
	if flame.state == "Charging" and now >= flame.chargeEndsAt then
		flame.state = "Firing"
		flame.burst += 1
	end
	if flame.state == "Firing" and now >= flame.fireEndsAt then
		flame.state = "Spent"
	end
	return flame.state ~= before
end

-- One message from the trigger. `allowed` is false while something else (Wallbreaker) forbids charging.
-- Letting go always ends it, and the next press starts a whole new charge.
function FlameRules.input(
	config: Config,
	flame: Flame,
	now: number,
	press: number,
	held: boolean,
	allowed: boolean
): boolean
	local changed = FlameRules.step(config, flame, now)
	if press < flame.press then
		return changed
	end
	local fresh = press > flame.press
	flame.press = press
	if not held then
		local before = flame.state
		flame.state = "Ready"
		return changed or before ~= "Ready"
	elseif not fresh then
		flame.heardAt = now
		return changed
	end
	-- A new press means the last one was let go, even if that message never came.
	local before = flame.state
	flame.state = "Ready"
	if allowed then
		flame.state = "Charging"
		flame.chargeEndsAt = now + config.FlameChargeSeconds
		flame.fireEndsAt = flame.chargeEndsAt + config.FlameFireSeconds
		flame.heardAt = now
	end
	return changed or flame.state ~= before or allowed
end

-- Unbroken time in the flame. Leaving it starts over; one slow frame cannot count for more than `most`.
function FlameRules.expose(current: number?, dt: number, most: number): number
	return (current or 0) + math.min(dt, most)
end

-- Is the offset (x, y, z) inside the cone along the unit direction (dx, dy, dz)?
function FlameRules.inCone(
	x: number,
	y: number,
	z: number,
	dx: number,
	dy: number,
	dz: number,
	range: number,
	halfAngle: number
): boolean
	local length = math.sqrt(x * x + y * y + z * z)
	if length > range then
		return false
	elseif length < 1 then
		return true
	end
	return (x * dx + y * dy + z * dz) / length >= math.cos(math.rad(halfAngle)) - 1e-9
end

return FlameRules
