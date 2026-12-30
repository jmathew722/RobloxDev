--!strict
-- The two devices a Hider can leave on the floor: the Self-Destruct field and the Flashbang. Where they
-- reach, when each stage begins, who learns of them and what they do. Plain numbers, so it runs offline.
-- Every window is [start, end). Distances are flat, the edge itself counts, and walls do not matter; being
-- on another floor does.

local FieldRules = {}

export type Kind = "Bomb" | "Flash"
export type Mask = { color: "Black" | "White", untilAt: number }

function FieldRules.radius(config: any, kind: Kind): number
	return if kind == "Bomb" then config.BombRadius else config.FlashRadius
end

function FieldRules.fuse(config: any, kind: Kind): number
	return if kind == "Bomb" then config.BombFuseSeconds else config.FlashFuseSeconds
end

function FieldRules.inside(dx: number, dz: number, radius: number, floor: string?, other: string?): boolean
	return floor ~= nil and floor == other and dx * dx + dz * dz <= radius * radius
end

-- When the Beast's side may first know of it.
function FieldRules.warnAt(config: any, kind: Kind, startedAt: number): number
	return if kind == "Bomb" then startedAt + config.BombFuseSeconds - config.BombWarnSeconds else startedAt
end

-- May someone playing (or watching through) this role know where the device is?
function FieldRules.sees(role: string, now: number, warnAt: number): boolean
	if role == "Hider" or role == "Angel" then
		return true
	end
	return (role == "Seeker" or role == "Mini") and now >= warnAt
end

-- Does it go off now? One that would go off exactly at the end of the round never does; one due before the
-- end still does, however late the server gets round to it.
function FieldRules.due(now: number, dueAt: number, deadline: number): boolean
	return now >= dueAt and dueAt < deadline
end

-- What the blast does to one person, judged from how things stood just before it.
function FieldRules.blast(role: string, planter: boolean, inside: boolean, shielded: boolean): string
	if planter then
		return "SelfSacrifice"
	elseif not inside then
		return "Keep"
	elseif role == "Seeker" then
		return "BombDamage"
	elseif role == "Mini" or (role == "Hider" and not shielded) then
		return "BlastCollateral"
	end
	return "Keep"
end

-- What someone caught by a flash sees. A second one while the first still lasts keeps the colour, so nothing
-- strobes, and lasts until the later of the two ends: they never add up.
function FieldRules.mask(config: any, role: string, burstAt: number, previous: Mask?): Mask?
	if role ~= "Seeker" and role ~= "Mini" and role ~= "Angel" and role ~= "Hider" then
		return previous
	end
	local beast = role == "Seeker"
	local untilAt = burstAt + (if beast then config.FlashBlackSeconds else config.FlashWhiteSeconds)
	if previous and previous.untilAt > burstAt then
		return { color = previous.color, untilAt = math.max(previous.untilAt, untilAt) }
	end
	return { color = if beast then "Black" else "White", untilAt = untilAt }
end

function FieldRules.masked(mask: Mask?, now: number): boolean
	return mask ~= nil and now < mask.untilAt
end

return FieldRules
