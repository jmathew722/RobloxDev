--!strict
-- The Admin Room's shape and who may go in. Positions are relative to the middle of the lobby floor.
-- The code is a known part of the game, not a password: it never lets anyone in without the server's
-- own list of developers agreeing.

local AdminRules = {}

AdminRules.CODE = "admin"
AdminRules.MAX_CODE = 32

-- The doorway in the lobby's east wall, and the room behind it.
AdminRules.gate = { x = 32.5, z = 9, half = 3.5, height = 9 }
AdminRules.room = { x0 = 33, x1 = 57, z0 = -3, z1 = 21, height = 14 }

function AdminRules.gateDistance(x: number, z: number): number
	local gate = AdminRules.gate
	local dz = math.max(0, math.abs(z - gate.z) - gate.half)
	return math.sqrt((x - gate.x) ^ 2 + dz ^ 2)
end

function AdminRules.inRoom(x: number, y: number, z: number): boolean
	local room = AdminRules.room
	return x > room.x0 + 0.6
		and x < room.x1 + 2
		and z > room.z0 - 2
		and z < room.z1 + 2
		and y > -4
		and y < room.height + 4
end

export type Attempt = {
	tokenMatches: boolean,
	expired: boolean,
	near: boolean,
	free: boolean, -- in the lobby, not in a running round
	withinLimit: boolean,
	authorized: boolean, -- on the server's own list
	code: any,
}

function AdminRules.judge(attempt: Attempt): string
	if not attempt.tokenMatches or attempt.expired or not attempt.near or not attempt.free then
		return "Expired"
	elseif not attempt.withinLimit then
		return "TooMany"
	elseif type(attempt.code) ~= "string" or #attempt.code > AdminRules.MAX_CODE then
		return "Denied"
	elseif not attempt.authorized then
		return "Denied" -- whatever was typed
	elseif attempt.code ~= AdminRules.CODE then
		return "WrongCode"
	end
	return "Granted"
end

return AdminRules
