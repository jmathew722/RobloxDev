--!strict
-- How good a bot is, in plain numbers, and the sums behind its aim. Two kinds: the ordinary practice bot and
-- the ProBot. A better bot notices sooner, wastes less and picks better; neither knows anything a person in its
-- place would not. Every roll is a number from 0 to 1 handed in from outside, so a seed repeats a run exactly.

local BotSkill = {}

export type Range = { number } -- lowest, highest
export type Skill = {
	pro: boolean,
	react: Range, -- seconds from noticing something to doing anything about it
	decide: Range, -- seconds from one attack to thinking about the next
	cone: Range, -- how far off its aim may be, in degrees; how far it really is differs every time
	turn: number, -- degrees a second
	hesitate: number, -- how often it lets a chance go by
	blur: number, -- studs: how well it judges where somebody came into the circle
	scan: Range, -- seconds a ready scan waits
	near: number, -- as a Hider: how often a faint heartbeat makes it run
	close: number, -- and a loud one
	commit: number, -- seconds it keeps to one way of escape
	places: number, -- hiding places it compares
}

BotSkill.Normal = {
	pro = false,
	react = { 0.7, 1.3 },
	decide = { 0.6, 1.4 },
	cone = { 8, 18 },
	turn = 170,
	hesitate = 0.18,
	blur = 6,
	scan = { 1, 6 },
	near = 0.25,
	close = 0.6,
	commit = 2.5,
	places = 14,
} :: Skill

BotSkill.Pro = {
	pro = true,
	react = { 0.25, 0.65 },
	decide = { 0.35, 0.85 },
	cone = { 3, 10 },
	turn = 300,
	hesitate = 0.06,
	blur = 2.5,
	scan = { 0.2, 1.5 },
	near = 0.55,
	close = 0.85,
	commit = 1.6,
	places = 24,
} :: Skill

export type Preset = { name: string, weapon: string, circle: string, ability: string }

-- What a ProBot Beast may carry: one of exactly these three, for the whole round. Every id is a real one from the
-- Catalog. Only the Scythe has the Sweep, so the Flamethrower goes with the circle whose arrows tell it where to
-- burn, and the Scythe with the circle that holds people still for it.
BotSkill.PRESETS = {
	{ name = "Pressure", weapon = "Flamethrower", circle = "Boost", ability = "Scan" },
	{ name = "Pursuit", weapon = "Scythe", circle = "Freeze", ability = "Scan" },
	{ name = "Balanced", weapon = "Gun", circle = "Boost", ability = "Wallbreaker" },
} :: { Preset }

-- What a ProBot Hider may bring: one of these. The Extractor would turn it against its team, the Self-Destruct
-- would take people with it, and an Angel needs somebody to fly it.
BotSkill.TAUNTS = { "Dash", "ShoutSlap", "Flashbang" }

local function pick<T>(list: { T }, roll: number): T
	return list[math.clamp(math.floor(roll * #list) + 1, 1, #list)]
end

function BotSkill.preset(roll: number): Preset
	return pick(BotSkill.PRESETS, roll)
end

function BotSkill.taunt(roll: number): string
	return pick(BotSkill.TAUNTS, roll)
end

function BotSkill.between(range: Range, roll: number): number
	return range[1] + (range[2] - range[1]) * roll
end

-- The shorter way round from one heading to another, in radians.
function BotSkill.offBy(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

-- One step of a turn: never more than `most`, so nothing ever snaps round.
function BotSkill.turn(from: number, to: number, most: number): number
	return from + math.clamp(BotSkill.offBy(from, to), -most, most)
end

-- Where it really aims when it means to aim along (dx, dy, dz): somewhere in a cone of `cone` degrees round it.
-- `size` says how far out, `side` which way round.
function BotSkill.aim(
	dx: number,
	dy: number,
	dz: number,
	cone: number,
	size: number,
	side: number
): (number, number, number)
	local flat = math.sqrt(dx * dx + dz * dz)
	local yaw, pitch = math.atan2(dx, dz), math.atan2(dy, flat)
	local off, around = math.rad(cone) * math.sqrt(size), side * 2 * math.pi
	yaw += off * math.cos(around)
	-- People are as good as level with it, so most of a miss is to the side.
	pitch = math.clamp(pitch + off * math.sin(around) * 0.35, -1.4, 1.4)
	return math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch)
end

-- How much a place is worth going to look at: not seen for a while, and not a hike across the house.
function BotSkill.patrol(sinceSeen: number, walk: number): number
	return math.min(sinceSeen, 60) - walk * 0.35
end

-- What an escaping ProBot does with its one ability. Facts it can see for itself; nil means keep running.
export type EscapeFacts = {
	taunt: string,
	ready: boolean,
	sees: boolean,
	distance: number?, -- to the Beast, only while it sees it
	away: number, -- 1 when it is running straight away from it
	blocked: boolean, -- no way on from here
	punches: number,
	roll: number,
}
function BotSkill.escape(facts: EscapeFacts): string?
	local distance = facts.distance
	if not facts.sees or not distance then
		return nil
	elseif facts.taunt == "ShoutSlap" and facts.punches > 0 and distance < 4.5 then
		return "Punch" -- cornered, or as good as
	elseif not facts.ready then
		return nil
	elseif facts.taunt == "Dash" and distance < 24 and facts.away > 0.2 then
		return "Burst"
	elseif facts.taunt == "ShoutSlap" and distance < 13 and (facts.blocked or facts.roll < 0.5) then
		return "Scream" -- it will be seen anyway, and now it is fast
	elseif facts.taunt == "Flashbang" and distance < 17 then
		return "Flash"
	end
	return nil
end

return BotSkill
