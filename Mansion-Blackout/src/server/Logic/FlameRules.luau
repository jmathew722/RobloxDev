--!strict
-- The Flamethrower's state machine: hold to charge, burn until empty or released, recharge, repeat.
-- Only times and presses, so it runs offline. A press is a number that goes up by at least one each time
-- the trigger is pulled; holding it down repeats the same number.

local FlameRules = {}

export type Config = {
	FlameChargeSeconds: number,
	FlameFireSeconds: number,
	FlameRechargeSeconds: number,
	FlameHoldTimeout: number,
}
export type State = "Ready" | "Charging" | "Firing" | "Recharging"
export type Flame = {
	state: State,
	press: number, -- the newest press seen; older ones and repeats of a finished one do nothing
	heardAt: number, -- when the player was last known to be holding
	chargeEndsAt: number,
	fireEndsAt: number,
	readyAt: number,
	burst: number, -- goes up each time the flame lights
}

function FlameRules.new(): Flame
	return {
		state = "Ready",
		press = 0,
		heardAt = 0,
		chargeEndsAt = 0,
		fireEndsAt = 0,
		readyAt = 0,
		burst = 0,
	}
end

local function recharge(config: Config, flame: Flame, now: number)
	flame.state = "Recharging"
	flame.readyAt = now + config.FlameRechargeSeconds
end

-- Letting go early costs nothing before the flame lights, and the whole tank after.
local function letGo(config: Config, flame: Flame, now: number)
	if flame.state == "Charging" then
		flame.state = "Ready"
	elseif flame.state == "Firing" then
		recharge(config, flame, now)
	end
end

-- Moves time forward. True when the state changed.
function FlameRules.step(config: Config, flame: Flame, now: number): boolean
	local before = flame.state
	if before == "Charging" or before == "Firing" then
		if now - flame.heardAt > config.FlameHoldTimeout then
			letGo(config, flame, now)
		elseif before == "Charging" and now >= flame.chargeEndsAt then
			flame.state = "Firing"
			flame.fireEndsAt = now + config.FlameFireSeconds
			flame.burst += 1
		elseif before == "Firing" and now >= flame.fireEndsAt then
			recharge(config, flame, now)
		end
	elseif before == "Recharging" and now >= flame.readyAt then
		flame.state = "Ready"
	end
	return flame.state ~= before
end

-- One message from the trigger. `allowed` is false while something else (Wallbreaker) forbids charging.
-- A press made while recharging is used up: the trigger has to be pulled again once ready.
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
		letGo(config, flame, now)
		return changed or flame.state ~= before
	end
	if fresh and flame.state == "Ready" and allowed then
		flame.state = "Charging"
		flame.chargeEndsAt = now + config.FlameChargeSeconds
		flame.heardAt = now
		return true
	elseif not fresh then
		flame.heardAt = now
	end
	return changed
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
