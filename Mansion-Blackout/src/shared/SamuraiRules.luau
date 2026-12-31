--!strict
-- The Great Samurai: what is left of its kit this round, when the black blade may be drawn, what counts for the
-- Black Sword Quest and what its three attacks reach. Plain numbers, so it runs offline.

local SamuraiRules = {}

SamuraiRules.ID = "GreatSamurai"
SamuraiRules.QUEST_HITS = 5

-- One per Samurai per round. Nothing in it ever comes back before the next round.
export type Kit = {
	armor: boolean, -- still whole
	brokenBy: string?, -- the attack that cracked it
	brokenAt: number,
	slash: boolean, -- used, hit or miss
	caltrops: boolean,
	black: boolean,
}

function SamuraiRules.new(): Kit
	return {
		armor = true,
		brokenBy = nil,
		brokenAt = 0,
		slash = false,
		caltrops = false,
		black = false,
	}
end

-- The Fist touches without end and has no swings to tell apart: that is one hit until this long has passed.
local LASTING: { [string]: boolean } = { Fist = true }

-- A confirmed hit of the Beast that nothing else has stopped. True when the armour takes it. One attack counts
-- once, however many times it touches; the next one goes through.
function SamuraiRules.guard(
	kit: Kit,
	attack: string?,
	now: number,
	contactSeconds: number
): (boolean, boolean)
	if kit.armor then
		kit.armor, kit.brokenBy, kit.brokenAt = false, attack, now
		return true, true
	end
	local same = attack ~= nil
		and attack == kit.brokenBy
		and (not LASTING[attack] or now - kit.brokenAt < contactSeconds)
	return same, false
end

-- How many of the three things the black blade waits for have happened. In any order, and none has to hit.
function SamuraiRules.met(kit: Kit): number
	return (if kit.armor then 0 else 1) + (if kit.slash then 1 else 0) + (if kit.caltrops then 1 else 0)
end

function SamuraiRules.blackReady(kit: Kit, unlocked: boolean): boolean
	return unlocked and not kit.black and SamuraiRules.met(kit) == 3
end

export type Witness = { human: boolean, inside: boolean }

-- Does a Charging Slash that really hit count for the quest? `others` are the other living Hiders at that moment.
function SamuraiRules.counts(
	qualifying: boolean,
	human: boolean,
	inside: boolean,
	others: { Witness }
): boolean
	if not qualifying or not human or not inside then
		return false
	end
	for _, other in others do
		if other.human and other.inside then
			return true
		end
	end
	return false
end

-- ---------------------------------------------------------------- the Black Sword Quest, as saved

export type Quest = { progress: number, unlocked: boolean, rounds: { [string]: number } } -- when each counted

function SamuraiRules.freshQuest(): Quest
	return { progress = 0, unlocked = false, rounds = {} }
end

function SamuraiRules.readQuest(stored: any): Quest
	local quest = SamuraiRules.freshQuest()
	if type(stored) ~= "table" then
		return quest
	end
	local count = 0
	for id, at in (if type(stored.rounds) == "table" then stored.rounds else {}) :: { [any]: any } do
		if type(id) == "string" and type(at) == "number" then
			quest.rounds[id] = at
			count += 1
		end
	end
	local said = stored.progress
	local progress = if type(said) == "number" and said == said then math.floor(said) else 0
	quest.progress = math.clamp(math.max(progress, count), 0, SamuraiRules.QUEST_HITS)
	quest.unlocked = stored.unlocked == true or quest.progress == SamuraiRules.QUEST_HITS
	if quest.unlocked then
		quest.progress = SamuraiRules.QUEST_HITS
	end
	return quest
end

-- One point for one round, once. nil when there is nothing to write.
function SamuraiRules.point(quest: Quest, roundId: string, now: number): Quest?
	if quest.unlocked or quest.rounds[roundId] then
		return nil
	end
	local rounds = table.clone(quest.rounds)
	rounds[roundId] = now
	local progress = math.min(SamuraiRules.QUEST_HITS, quest.progress + 1)
	return { progress = progress, unlocked = progress == SamuraiRules.QUEST_HITS, rounds = rounds }
end

-- ---------------------------------------------------------------- reach

-- Is somebody (dx, dy, dz) away inside the blade's sweep? Ahead and to the sides, and all round up close.
function SamuraiRules.slashReaches(
	config: any,
	dx: number,
	dy: number,
	dz: number,
	lookX: number,
	lookZ: number
): boolean
	local flat = math.sqrt(dx * dx + dz * dz)
	if flat > config.SlashReach or math.abs(dy) > config.SlashVertical then
		return false
	end
	return flat < 2 or (dx * lookX + dz * lookZ) / flat >= -0.1
end

-- How far (x, z) is from the way between two points.
local function fromWay(x: number, z: number, ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	local long = dx * dx + dz * dz
	local t = if long < 1e-9 then 0 else math.clamp(((x - ax) * dx + (z - az) * dz) / long, 0, 1)
	return math.sqrt((ax + dx * t - x) ^ 2 + (az + dz * t - z) ^ 2)
end
SamuraiRules.fromWay = fromWay

-- Did somebody who went from a to b since the last look tread on a trap?
function SamuraiRules.trod(
	radius: number,
	x: number,
	z: number,
	ax: number,
	az: number,
	bx: number,
	bz: number,
	stride: number
): boolean
	-- Farther than anybody walks between two looks: they were moved, and only where they are now counts.
	if (bx - ax) ^ 2 + (bz - az) ^ 2 > stride * stride then
		ax, az = bx, bz
	end
	return fromWay(x, z, ax, az, bx, bz) <= radius
end

export type Offset = { x: number, z: number }

-- Where the caltrops may come down, best first: a fan in front, then all round, then closer in. `yaw` is which
-- way the thrower looks.
function SamuraiRules.scatter(config: any, yaw: number): { Offset }
	local list: { Offset } = {}
	for _, reach in { config.CaltropReach, config.CaltropReach * 0.7, config.CaltropReach * 1.4 } do
		for _, turn in { 0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1, 2.8, -2.8 } do
			local angle = yaw + turn
			table.insert(list, { x = -math.sin(angle) * reach, z = -math.cos(angle) * reach })
		end
	end
	return list
end

-- Picks three of the good places that do not crowd each other. Fewer than three is none at all.
function SamuraiRules.pick(config: any, good: { Offset }): { Offset }?
	local chosen: { Offset } = {}
	for _, spot in good do
		local free = true
		for _, other in chosen do
			free = free and (spot.x - other.x) ^ 2 + (spot.z - other.z) ^ 2 >= config.CaltropApart ^ 2
		end
		if free then
			table.insert(chosen, spot)
			if #chosen == config.CaltropCount then
				return chosen
			end
		end
	end
	return nil
end

-- ---------------------------------------------------------------- Downward Smash

-- Where to look for a landing: straight down first, then wider and wider.
function SamuraiRules.landings(reach: number): { Offset }
	local list: { Offset } = { { x = 0, z = 0 } }
	for ring = 2, reach, 2 do
		local count = 8 + ring
		for index = 1, count do
			local angle = index / count * 2 * math.pi
			table.insert(list, { x = math.cos(angle) * ring, z = math.sin(angle) * ring })
		end
	end
	return list
end

return SamuraiRules
