--!strict
-- Firing by holding the right half of a touch screen. This only watches one finger and says whether the
-- trigger is down; it never moves the camera and never takes the touch from anybody.

local HoldRules = {}

export type Hold = { owner: any, since: number, firing: boolean }

function HoldRules.new(): Hold
	return { owner = nil, since = 0, firing = false }
end

-- A finger may become the trigger only where it lands: on the right half, on nothing else, with no other
-- finger holding already. Sliding into the right half later never counts.
function HoldRules.begin(
	hold: Hold,
	finger: any,
	x: number,
	width: number,
	taken: boolean,
	allowed: boolean,
	now: number
): boolean
	if hold.owner ~= nil or taken or not allowed or x < width / 2 then
		return false
	end
	hold.owner, hold.since, hold.firing = finger, now, false
	return true
end

-- True once, when the hold has lasted long enough to be a trigger and not a look around.
function HoldRules.step(hold: Hold, now: number, seconds: number): boolean
	if hold.owner == nil or hold.firing or now - hold.since < seconds then
		return false
	end
	hold.firing = true
	return true
end

-- The finger lifted, or (nil) anything else that must stop it. True if the trigger was down.
function HoldRules.finish(hold: Hold, finger: any): boolean
	if finger ~= nil and finger ~= hold.owner then
		return false
	end
	local was = hold.firing
	hold.owner, hold.firing = nil, false
	return was
end

return HoldRules
