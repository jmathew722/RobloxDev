--!strict
-- A bullet's flight between two moments: what it meets first. Plain numbers, so it runs offline.

local BulletRules = {}

-- Distances along this stretch of the flight. A wall at the very same distance as a body wins.
function BulletRules.impact(wall: number?, body: number?, length: number): "Cover" | "Body" | "Flight"
	if wall and wall <= length and (not body or wall <= body) then
		return "Cover"
	elseif body and body <= length then
		return "Body"
	end
	return "Flight"
end

-- How far it is from the muzzle this long after the shot.
function BulletRules.travelled(speed: number, range: number, age: number): number
	return math.clamp(speed * age, 0, range)
end

return BulletRules
