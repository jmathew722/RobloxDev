--!strict
-- Practice bots: how many there are, and what each one does. A bot plays by the players' rules with
-- the players' speeds, through the same attack and scan code, and knows only what a person in its
-- place could notice (see BotRules).
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local RoomRules = require(ReplicatedStorage.Shared.RoomRules)
local BotRules = require(script.Parent.Parent.Logic.BotRules)
local BotSkill = require(script.Parent.Parent.Logic.BotSkill)
local AbilityService = require(script.Parent.AbilityService)
local ActorService = require(script.Parent.ActorService)
local BurnService = require(script.Parent.BurnService)
local DetectionService = require(script.Parent.DetectionService)
local FieldService = require(script.Parent.FieldService)
local FlameService = require(script.Parent.FlameService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local ProximityService = require(script.Parent.ProximityService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)
local TauntService = require(script.Parent.TauntService)
local WeaponService = require(script.Parent.WeaponService)
local ZoneService = require(script.Parent.ZoneService)

local BotService = {}

type Actor = ActorService.Actor

local config = Settings.values
local THINK = 0.2
local SIGHT = 55 -- how far a Hider bot notices the Beast
local random = Random.new()
local roster: { Actor } = {}
local generation = 0
local DIARY: { [string]: string } = {} -- what each Hider bot last decided, for the Studio tests
BotService.diary = DIARY
-- What a bot Beast decided and why, newest last, for the Studio tests. Never read by the bots.
export type Decision = {
	clock: number,
	source: string, -- "Reveal", "Entry" or "Near"
	waited: number, -- seconds since it noticed
	yaw: number,
	turned: number, -- degrees it had to turn first
	weapon: string,
}
BotService.decisions = {} :: { Decision }
BotService.paths = 0 -- worked out so far
BotService.fastestTurn = 0 -- degrees a second, over any one step
BotService.preset = "" -- what the last ProBot Beast was given

-- Repeats the same choices every time, for the tests.
function BotService.seed(number: number)
	random = Random.new(number)
end

function BotService.list(): { Actor }
	return roster
end

function BotService.count(): number
	return #roster
end

function BotService.proCount(): number
	local count = 0
	for _, actor in roster do
		count += if actor.pro then 1 else 0
	end
	return count
end

-- What a bot carries as the Beast this round. An ordinary one has the free loadout; a ProBot draws one of its
-- three, once, when the round locks. Nothing here belongs to anybody or is ever saved.
function BotService.loadoutFor(actor: Actor): Catalog.Loadout
	local loadout = table.clone(Catalog.default)
	if actor.pro then
		local preset = BotSkill.preset(random:NextNumber())
		loadout.weapon, loadout.circle, loadout.ability = preset.weapon, preset.circle, preset.ability
		BotService.preset = preset.name
	end
	return loadout
end

-- The one ability a bot has as a Hider this round.
function BotService.tauntFor(actor: Actor): string
	return if actor.pro then BotSkill.taunt(random:NextNumber()) else "NoTaunt"
end

function BotService.add(pro: boolean?)
	local slot = 1
	while ActorService.get(ActorRules.botKey(slot)) do
		slot += 1
	end
	local actor = ActorService.addBot(slot, pro)
	table.insert(roster, actor)
	SpawnService.toLobby(actor)
end

function BotService.remove()
	local actor = table.remove(roster)
	if actor then
		SpawnService.removeBot(actor)
	end
end

function BotService.trim(count: number)
	while #roster > count do
		BotService.remove()
	end
end

-- ---------------------------------------------------------------- walking

type Walk = {
	goal: Vector3?,
	points: { PathWaypoint },
	index: number,
	computing: boolean,
	nextPathAt: number,
	from: Vector3,
	fromAt: number,
	stalls: number, -- times in a row it stopped getting anywhere
	map: number, -- how many pieces were broken when the path was made
	failed: boolean,
	lost: number, -- places in a row that no path from here reached
	face: number?, -- the way it wants to look, whatever way it walks
	turn: number, -- how fast it can, in degrees a second
}

local function newWalk(): Walk
	return {
		goal = nil,
		points = {},
		index = 1,
		computing = false,
		nextPathAt = 0,
		from = Vector3.zero,
		fromAt = os.clock(),
		stalls = 0,
		map = 0,
		failed = false,
		lost = 0,
		face = nil,
		turn = 170,
	}
end

local function pathFrom(from: Vector3, to: Vector3): Path?
	BotService.paths += 1
	local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, WaypointSpacing = 5 })
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	return if ok and path.Status == Enum.PathStatus.Success then path else nil
end

-- Pressed against a counter, or standing on a bed, there is no path from here to anywhere. A few steps
-- away there is: go there first, with a jump, and on from there.
local function stepClear(from: Vector3, to: Vector3): { PathWaypoint }?
	local room = MapService.roomAt(from)
	if not room then
		return nil
	end
	for _, distance in { 3, 5, 8 } do
		for turn = 0, 7 do
			local direction = CFrame.Angles(0, turn * math.pi / 4, 0).LookVector
			local at = Vector3.new(from.X, room.y + 3, from.Z) + direction * distance
			if MapService.roomAt(at) == room then
				local path = pathFrom(at, to)
				if path then
					local points = path:GetWaypoints()
					points[1] = PathWaypoint.new(at, Enum.PathWaypointAction.Jump)
					return points
				end
			end
		end
	end
	return nil
end

local function stand(walk: Walk, actor: Actor)
	walk.goal, walk.points = nil, {}
	local humanoid = ActorService.humanoid(actor)
	local root = ActorService.root(actor)
	if humanoid and root then
		humanoid:MoveTo(root.Position)
	end
end

local function route(walk: Walk, root: BasePart)
	local goal = walk.goal
	if walk.computing or not goal or os.clock() < walk.nextPathAt then
		return
	end
	walk.computing = true
	walk.nextPathAt = os.clock() + 0.8
	walk.map = MapService.brokenCount()
	task.spawn(function()
		local path = pathFrom(root.Position, goal)
		local points, first = if path then path:GetWaypoints() else nil, 2
		if path then
			walk.lost = 0
		else
			walk.lost += 1
			if walk.lost >= 2 then
				points, first = stepClear(root.Position, goal), 1
			end
		end
		walk.computing = false
		if walk.goal ~= goal then
			return
		end
		if points then
			walk.points, walk.index = points, first
			walk.from, walk.fromAt = root.Position, os.clock()
		else
			walk.failed = true
		end
	end)
end

local function go(walk: Walk, root: BasePart, goal: Vector3)
	if walk.goal and (walk.goal - goal).Magnitude < 3 then
		return
	end
	walk.goal, walk.failed, walk.points = goal, false, {}
	walk.stalls = 0
	walk.nextPathAt = math.min(walk.nextPathAt, os.clock()) -- a new place may be looked up at once
	walk.from, walk.fromAt = root.Position, os.clock()
	route(walk, root)
end

local function arrived(walk: Walk, root: BasePart): boolean
	local goal = walk.goal
	return goal ~= nil
		and ((goal - root.Position) * Vector3.new(1, 0, 1)).Magnitude < 2.5
		and math.abs(goal.Y - root.Position.Y) < 6
end

-- Heading of a direction or a body, in radians: 0 looks along +Z.
local function yawOf(direction: Vector3): number
	return math.atan2(direction.X, direction.Z)
end

-- Turns the body towards where it wants to look, no faster than it can. Without a wish the legs decide.
local function look(walk: Walk, actor: Actor, dt: number)
	local root, humanoid = ActorService.root(actor), ActorService.humanoid(actor)
	if not root or not humanoid then
		return
	end
	local wish = walk.face
	if humanoid.AutoRotate ~= (wish == nil) then
		humanoid.AutoRotate = wish == nil
	end
	if not wish or MovementService.isFrozen(actor.key) then
		return
	end
	local from = yawOf(root.CFrame.LookVector)
	local to = BotSkill.turn(from, wish, math.rad(walk.turn) * dt)
	BotService.fastestTurn =
		math.max(BotService.fastestTurn, math.deg(math.abs(BotSkill.offBy(from, to))) / math.max(dt, 1e-3))
	root.CFrame = CFrame.lookAt(root.Position, root.Position + Vector3.new(math.sin(to), 0, math.cos(to)))
end

-- Follows the path. Runs often, so corners stay tidy.
local function step(walk: Walk, actor: Actor)
	local root, humanoid = ActorService.root(actor), ActorService.humanoid(actor)
	if not root or not humanoid or not walk.goal then
		return
	end
	if MovementService.isFrozen(actor.key) then
		walk.from, walk.fromAt = root.Position, os.clock()
		return
	end
	if #walk.points == 0 then
		if not walk.failed then
			route(walk, root)
		end
		return
	end
	-- The house changed: the old path still leads somewhere, so keep walking while a new one is worked out.
	if walk.map ~= MapService.brokenCount() then
		route(walk, root)
	end
	while walk.index <= #walk.points do
		local point = walk.points[walk.index]
		if ((point.Position - root.Position) * Vector3.new(1, 0, 1)).Magnitude > 1.6 then
			if point.Action == Enum.PathWaypointAction.Jump then
				humanoid.Jump = true
			end
			humanoid:MoveTo(point.Position)
			break
		end
		walk.index += 1
	end
	-- No progress for a while: work out another path from here. If that stalls too, give up on the place.
	if (root.Position - walk.from).Magnitude > 2 then
		walk.from, walk.fromAt = root.Position, os.clock()
	elseif os.clock() - walk.fromAt > 2 and not arrived(walk, root) then
		walk.from, walk.fromAt = root.Position, os.clock()
		walk.points = {}
		walk.stalls += 1
		walk.failed = walk.stalls >= 2
		humanoid.Jump = true
	end
end

-- ---------------------------------------------------------------- hiding

local claimed: { [string]: any } = {} -- which hiding place each bot is using

local function spotAt(cover: any): Vector3
	return Vector3.new(cover.x, cover.y + 3, cover.z)
end

local function clearBetween(from: Vector3, to: Vector3, params: RaycastParams): boolean
	return workspace:Raycast(from, to - from, params) == nil
end

-- Ways out of a spot: open floor for a few steps in each direction.
local function exitsFrom(at: Vector3, params: RaycastParams): number
	local count = 0
	for quarter = 0, 3 do
		local direction = CFrame.Angles(0, quarter * math.pi / 2 + math.pi / 4, 0).LookVector
		if workspace:Raycast(at, direction * 7, params) == nil then
			count += 1
		end
	end
	return count
end

local MARGIN = 3 -- how far outside a ring a bot wants to be

-- The ring this place lies in, of those the bot may see now. Dazzled bots see none.
local function fieldAt(at: Vector3, threats: { FieldService.Threat }, margin: number): FieldService.Threat?
	local floor = MapService.floorAt(at)
	for _, threat in threats do
		local offset = at - threat.at
		if floor == threat.floor and BotRules.unsafe(offset.X, offset.Z, threat.radius, margin) then
			return threat
		end
	end
	return nil
end

-- How far it really is to walk there, or nil when there is no way. Takes a moment.
local function walkingDistance(from: Vector3, to: Vector3): number?
	local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5 })
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return nil
	end
	local total, last = 0, from
	for _, point in path:GetWaypoints() do
		total += (point.Position - last).Magnitude
		last = point.Position
	end
	return total
end

-- The quickest way out of every ring: straight across open floor where that is possible, otherwise to
-- the hiding place outside with the shortest walk. A near one behind a wall can be a long way round.
local function wayOut(root: BasePart, threats: { FieldService.Threat }, field: FieldService.Threat): Vector3?
	local params = ActorService.worldParams()
	local from = root.Position
	local floor = MapService.floorAt(from)
	local best: Vector3?, bestScore = nil, math.huge
	for turn = 0, 15 do
		local direction = CFrame.Angles(0, turn * math.pi / 8, 0).LookVector
		for distance = 4, field.radius * 2 + MARGIN, 3 do
			local at = from + direction * distance
			if distance >= bestScore or not MapService.roomAt(at) then
				break
			elseif not fieldAt(at, threats, MARGIN) then
				-- Low enough to notice furniture, and wide enough to fit through.
				local low = from - Vector3.new(0, 1.8, 0)
				if
					MapService.floorAt(at) == floor
					and workspace:Spherecast(low, 1, direction * (distance + 1), params) == nil
				then
					best, bestScore = at, distance
				end
				break
			end
		end
	end
	if best then
		return best
	end
	local places: { { at: Vector3, straight: number } } = {}
	for _, cover in MapService.layout.cover do
		local at = spotAt(cover)
		if not fieldAt(at, threats, MARGIN) then
			table.insert(places, { at = at, straight = (at - from).Magnitude })
		end
	end
	table.sort(
		places,
		function(a: { at: Vector3, straight: number }, b: { at: Vector3, straight: number }): boolean
			return a.straight < b.straight
		end
	)
	for index = 1, math.min(6, #places) do
		local place = places[index]
		if place.straight >= bestScore then
			break
		end
		local distance = walkingDistance(from, place.at)
		if distance and distance < bestScore then
			best, bestScore = place.at, distance
		end
	end
	return best
end

-- A free hiding place, the best of a handful of random ones (see BotRules.cover).
local function pickCover(
	actor: Actor,
	root: BasePart,
	danger: Vector3?,
	recent: { any },
	threats: { FieldService.Threat },
	skill: BotSkill.Skill
): any
	local list = MapService.layout.cover
	local params = ActorService.worldParams()
	local best, bestScore = nil, -math.huge
	local here = MapService.roomAt(root.Position)
	for _ = 1, skill.places do
		local cover = list[random:NextInteger(1, #list)]
		-- Nobody hides beside something that is burning or gone.
		local taken = cover == claimed[actor.key]
			or BurnService.isBurning(cover.group)
			or MapService.isBroken(cover.group)
		for key, other in claimed do
			taken = taken or (key ~= actor.key and other == cover)
		end
		local at = spotAt(cover)
		local toward = (at - root.Position) * Vector3.new(1, 0, 1)
		if taken or toward.Magnitude < 6 or fieldAt(at, threats, MARGIN) then
			continue
		end
		local away = 0
		if danger then
			local from = (root.Position - danger) * Vector3.new(1, 0, 1)
			away = if from.Magnitude > 0.1 then from.Unit:Dot(toward.Unit) else 0
		end
		local room = MapService.roomAt(at)
		local score = random:NextNumber(0, 8)
			+ BotRules.cover({
				walk = (at - root.Position).Magnitude,
				danger = if danger then (at - danger).Magnitude else nil,
				away = away,
				hidden = danger ~= nil and not clearBetween(danger, at, params),
				exits = exitsFrom(at, params),
				otherRoom = room ~= nil and here ~= nil and room.id ~= here.id,
				recent = table.find(recent, cover) ~= nil,
			})
		if skill.pro and away < -0.3 then
			score -= 40 -- never past the Beast, unless there is nothing else
		end
		if score > bestScore then
			best, bestScore = cover, score
		end
	end
	if best then
		claimed[actor.key] = best
		table.insert(recent, 1, best)
		recent[4] = nil
	end
	return best
end

local function canSee(root: BasePart, other: BasePart): boolean
	local offset = other.Position - root.Position
	if offset.Magnitude > SIGHT then
		return false
	end
	-- Someone right behind goes unnoticed unless they are very close.
	if offset.Magnitude > 14 and root.CFrame.LookVector:Dot(offset.Unit) < -0.2 then
		return false
	end
	return workspace:Raycast(root.Position, offset, ActorService.worldParams()) == nil
end

-- A ProBot's one ability, used to get away and never just because it is ready.
local function useAbility(
	actor: Actor,
	round: any,
	root: BasePart,
	beast: BasePart,
	walk: Walk,
	blocked: boolean
)
	local kit, participant = TauntService.kitOf(actor.key, round.context().now), round.participant(actor)
	if not kit or not participant then
		return
	end
	local toBeast = (beast.Position - root.Position) * Vector3.new(1, 0, 1)
	local act = BotSkill.escape({
		taunt = kit.taunt,
		ready = kit.ready,
		sees = true,
		distance = toBeast.Magnitude,
		away = if toBeast.Magnitude > 0.1 then -root.CFrame.LookVector:Dot(toBeast.Unit) else 0,
		blocked = blocked,
		punches = config.PunchesEach - participant.punches,
		roll = random:NextNumber(),
	})
	if not act then
		return
	elseif act == "Punch" then
		local wish = yawOf(toBeast)
		walk.face = wish
		if math.abs(BotSkill.offBy(yawOf(root.CFrame.LookVector), wish)) > 0.6 then
			return -- still turning round to it
		end
	end
	if act == "Flash" then
		-- At the feet of the Beast it sees, or beyond: far enough off that it is out of the ring itself.
		local floor = beast.Position - Vector3.new(0, 3, 0)
		TauntService.toss(actor, floor + (if toBeast.Magnitude > 0.1 then toBeast.Unit * 6 else Vector3.zero))
	else
		TauntService.press(actor, act)
	end
	if act == "Burst" then
		walk.points, walk.nextPathAt = {}, 0 -- somewhere else now: a new way on from there
	end
end

local function playHider(actor: Actor, round: any, alive: () -> boolean, walk: Walk, skill: BotSkill.Skill)
	local since, patience, committedUntil = os.clock(), BotRules.patience(random:NextNumber()), 0
	local danger: Vector3? = nil
	local dangerUntil = 0
	local roll, lastTier = random:NextNumber(), 0
	local recent: { any } = {}
	local failures = 0
	local threats: { FieldService.Threat } = {}
	local clearingUntil = 0
	local noticedAt, heardAt, wasSeen = 0, 0, false
	local function leave(from: Vector3?)
		local root = ActorService.root(actor)
		local cover = root and pickCover(actor, root, from, recent, threats, skill)
		if root and cover then
			go(walk, root, spotAt(cover))
			patience = BotRules.patience(random:NextNumber())
		end
	end
	while alive() do
		task.wait(if skill.pro then THINK * random:NextNumber(0.8, 1.25) else THINK)
		local root = ActorService.root(actor)
		if not root then
			continue
		end
		local hunting = round.context().phase == "HuntPhase"
		local beast: Actor? = if hunting then round.hunter() else nil
		local beastRoot = beast and ActorService.root(beast)
		local clock = round.context().now
		local dazzled = FieldService.isMasked(actor.key, clock)
		threats = if hunting and not dazzled then FieldService.threats("Hider", clock) else {}
		local sees = beastRoot ~= nil and not dazzled and canSee(root, beastRoot)
		if skill.pro then
			-- In plain sight is not the same as noticed.
			if sees and not wasSeen then
				noticedAt = os.clock() + BotSkill.between(skill.react, random:NextNumber())
			end
			wasSeen = sees
			sees = sees and os.clock() >= noticedAt
		end
		-- The Dead Zone's ring is one more to stay out of, once it is close enough to notice.
		local zone: FieldService.Threat? = if hunting and not dazzled then ZoneService.ring() else nil
		if zone and (sees or ProximityService.tierOf(actor) > 0) then
			threats = table.clone(threats)
			table.insert(threats, zone)
		end
		local field = fieldAt(root.Position, threats, 0)
		local now = os.clock()
		if sees and beastRoot then
			danger, dangerUntil = beastRoot.Position, now + 4
		elseif now > dangerUntil then
			danger = nil
		end
		local tier = ProximityService.tierOf(actor)
		if tier ~= lastTier then
			roll, lastTier = random:NextNumber(), tier
			heardAt = now + (if skill.pro then BotSkill.between(skill.react, random:NextNumber()) else 0)
		end
		local settled = walk.goal ~= nil and arrived(walk, root)
		if not settled then
			since = now
		end
		local action = BotRules.hider({
			frozen = MovementService.isFrozen(actor.key),
			sees = sees,
			tier = if now >= heardAt then tier else 0,
			hidden = settled,
			waited = now - since,
			patience = patience,
			roll = roll,
			field = field ~= nil,
			near = skill.near,
			close = skill.close,
		})
		if settled then
			failures = 0
		end
		walk.face = nil
		if skill.pro then
			local mine = claimed[actor.key]
			if
				action == "Wait"
				and mine
				and (BurnService.isBurning(mine.group) or MapService.isBroken(mine.group))
			then
				action = "Move" -- its cover is on fire
			elseif sees and beastRoot and action ~= "Clear" then
				useAbility(actor, round, root, beastRoot, walk, walk.failed)
			end
		end
		DIARY[actor.key] = action
		if action == "Clear" and field then
			-- One way out and then on along it, so it never dithers at the edge.
			if now >= clearingUntil or walk.failed then
				clearingUntil = now + 2
				local at = wayOut(root, threats, field)
				if at then
					claimed[actor.key] = nil
					go(walk, root, at)
				elseif not walk.goal then
					leave(danger)
				end
			end
		elseif now < clearingUntil and walk.goal and not settled and not walk.failed then
			continue
		elseif action == "Flee" then
			-- Commit to a way out for a moment, but choose again at once if it is blocked.
			if now >= committedUntil or settled or walk.failed then
				committedUntil = now + skill.commit
				leave(danger or root.Position)
			end
		elseif action == "Move" then
			leave(danger)
		elseif action == "Hide" and (not walk.goal or walk.failed) then
			if walk.failed then
				failures += 1
				if failures % 6 == 0 then
					local room = MapService.roomAt(root.Position)
					warn(
						`[Bot] {actor.key} cannot find a way after {failures} tries: {MapService.layout.variant}, {if room
							then room.id
							else "no room"}, at {root.Position}`
					)
				end
			end
			leave(danger)
		end
	end
	claimed[actor.key] = nil
	DIARY[actor.key] = nil
end

-- ---------------------------------------------------------------- hunting

local function openLine(root: BasePart, at: Vector3): boolean
	return workspace:Raycast(root.Position, at - root.Position, ActorService.worldParams()) == nil
end

-- What it has to go on. Never more than a person playing the Beast is shown: outlines while a reveal lasts,
-- the arrow where somebody came into its circle, and "someone is near", which has no place in it at all.
type Evidence = {
	source: string,
	at: Vector3, -- where it believes they are; always a little old or a little wrong
	move: Vector3, -- how they were moving while it could see them
	noticedAt: number,
	actAt: number, -- not a moment before this
	untilTime: number,
}
-- An attack it has settled on: turn that way first, then do it.
type Plan = { direction: Vector3, by: number, attack: string }

local function playBeast(actor: Actor, round: any, alive: () -> boolean, walk: Walk, skill: BotSkill.Skill)
	local function roll(range: BotSkill.Range): number
		return BotSkill.between(range, random:NextNumber())
	end
	while alive() and round.context().phase ~= "HuntPhase" do
		task.wait(THINK)
	end
	walk.turn = skill.turn
	local evidence: Evidence? = nil
	local seenKey, seenAt, seenClock = "", Vector3.zero, 0 -- the last look at whoever it can see
	local lastEntry = 0
	local nearSince, nearActAt = 0, 0
	local clearingUntil = 0
	local nextAttack, nextScan = 0, os.clock() + roll({ 1, 4 })
	local plan: Plan? = nil
	local press, holding, coldAt = 0, false, 0 -- the Flamethrower's trigger
	local sector, sectorUntil = 0, 0 -- which way it is guessing
	local visited: { [string]: number } = {}

	-- Its aim at a place: off by a different amount every time.
	local function aimAt(from: Vector3, at: Vector3): Vector3
		local d = at - from
		return Vector3.new(
			BotSkill.aim(d.X, d.Y, d.Z, roll(skill.cone), random:NextNumber(), random:NextNumber())
		)
	end
	local function note(source: string, since: number, root: BasePart, direction: Vector3, weapon: string)
		local list = BotService.decisions
		local yaw = yawOf(direction)
		table.insert(list, {
			clock = os.clock(),
			source = source,
			waited = os.clock() - since,
			yaw = math.deg(yaw),
			turned = math.deg(math.abs(BotSkill.offBy(yawOf(root.CFrame.LookVector), yaw))),
			weapon = weapon,
		})
		if #list > 400 then
			table.remove(list, 1)
		end
	end
	-- A hiding place it could be looking at from here, or simply a direction.
	local function guess(root: BasePart): Vector3
		for _ = 1, 8 do
			local cover = MapService.layout.cover[random:NextInteger(1, #MapService.layout.cover)]
			local at = spotAt(cover)
			if (at - root.Position).Magnitude < config.ProximityRadius and openLine(root, at) then
				return at
			end
		end
		local angle = random:NextNumber(0, 2 * math.pi)
		return root.Position + Vector3.new(math.sin(angle), 0, math.cos(angle)) * 12
	end
	local function letGo()
		if holding then
			holding = false
			FlameService.trigger(round, actor, round.context().roundId, press, false, false)
			nextAttack = os.clock() + roll(skill.decide)
		end
	end

	while alive() do
		task.wait(THINK * random:NextNumber(0.85, 1.2))
		local root = ActorService.root(actor)
		if not root then
			continue
		end
		local context, now = round.context(), os.clock()
		if
			AbilityService.equipped() == "Scan"
			and now >= nextScan
			and context.now >= DetectionService.nextScanAt()
		then
			DetectionService.scan(round, actor, context.roundId)
			nextScan = now + roll(skill.scan)
		end
		-- Positions come only from a live reveal, exactly while a person would see the outlines.
		local target: BasePart?, targetKey = nil, ""
		-- Under a blackout there are no outlines to see, only where they last were.
		local dazzled = FieldService.isMasked(actor.key, context.now)
		local threats = if dazzled then {} else FieldService.threats("Seeker", context.now)
		local field = fieldAt(root.Position, threats, 0)
		local doomed: { [string]: boolean } = {} -- about to blow up, as the ring says: no use hitting them
		for _, threat in threats do
			doomed[threat.planter or ""] = true
		end
		for _, key in if dazzled then {} else DetectionService.revealed(context.now) do
			if doomed[key] then
				continue
			end
			local hider = ActorService.get(key)
			local other = hider and ActorService.root(hider)
			if
				other
				and (
					not target
					or (other.Position - root.Position).Magnitude
						< (target.Position - root.Position).Magnitude
				)
			then
				target, targetKey = other, key
			end
		end
		local entry = if dazzled then nil else ProximityService.newestEntry(context.now)
		if target then
			-- It goes by its last look, not by this one, and a ProBot also by which way they were going.
			local here = target.Position
			local same = seenKey == targetKey and now - seenClock < 1
			local move = if same and now > seenClock
				then (here - seenAt) / (now - seenClock)
				else Vector3.zero
			if move.Magnitude > 40 then
				move = Vector3.zero
			end
			local first = if evidence and evidence.source == "Reveal" then evidence.noticedAt else now
			evidence = {
				source = "Reveal",
				at = if same then seenAt else here,
				move = move,
				noticedAt = first,
				actAt = if evidence and evidence.source == "Reveal"
					then evidence.actAt
					else now + roll(skill.react),
				untilTime = now + 14,
			}
			seenKey, seenAt, seenClock = targetKey, here, now
		elseif entry and entry.id ~= lastEntry then
			-- Somebody came into its circle: roughly where, once, for as long as a person's arrow lasts.
			lastEntry = entry.id
			evidence = {
				source = "Entry",
				at = entry.at + Vector3.new(
					random:NextNumber(-skill.blur, skill.blur),
					0,
					random:NextNumber(-skill.blur, skill.blur)
				),
				move = Vector3.zero,
				noticedAt = now,
				actAt = now + roll(skill.react),
				untilTime = now + entry.untilAt - context.now + (if skill.pro then 2 else 0),
			}
		elseif
			evidence
			and (
				now > evidence.untilTime
				or (evidence.at - root.Position).Magnitude < 4
				-- No way there: look elsewhere instead of standing about until it is forgotten.
				or (walk.failed and walk.goal and (walk.goal - evidence.at).Magnitude < 14)
			)
		then
			evidence, plan = nil, nil
		end
		local near = ProximityService.someoneNear()
		if near and nearSince == 0 then
			nearSince, nearActAt = now, now + roll(skill.react)
		elseif not near then
			nearSince = 0
		end
		local action = BotRules.beast({
			revealed = target ~= nil,
			memory = evidence ~= nil,
			near = near,
			field = field ~= nil,
		})
		local room = MapService.roomAt(root.Position)
		if room then
			visited[room.id] = now
		end

		-- Walking.
		if action == "Clear" and field then
			if now >= clearingUntil or walk.failed then
				clearingUntil = now + 2
				local at = wayOut(root, threats, field)
				if at then
					go(walk, root, at)
				end
			end
		elseif evidence then
			-- It does not walk back into a ring it can see; it waits outside and shoots.
			local ahead = evidence.at + (if skill.pro then evidence.move * 0.6 else Vector3.zero)
			if fieldAt(evidence.at, threats, MARGIN) then
				if now >= clearingUntil then
					stand(walk, actor)
				end
			else
				go(walk, root, if MapService.roomAt(ahead) then ahead else evidence.at)
			end
		elseif not walk.goal or walk.failed or arrived(walk, root) then
			-- Look around the nearest furniture when someone is near, otherwise wander the house. A ProBot
			-- wanders to where it has not been for longest.
			local list = MapService.layout.cover
			local best: Vector3?, bestScore = nil, -math.huge
			for _ = 1, if skill.pro then 18 else 12 do
				local cover = list[random:NextInteger(1, #list)]
				local at = spotAt(cover)
				local distance = (at - root.Position).Magnitude
				local score = if action == "Search"
					then (if distance > 4 then -distance else -math.huge)
					elseif skill.pro then BotSkill.patrol(now - (visited[cover.room] or 0), distance)
					else random:NextNumber()
				if score > bestScore then
					best, bestScore = at, score
				end
			end
			if best then
				go(walk, root, best)
			end
		end

		-- Attacking. On its way out of a ring it may still go for whoever it can see.
		local weapon = WeaponService.weapon()
		local sure = evidence ~= nil and now >= evidence.actAt and (action ~= "Clear" or target ~= nil)
		local unsure = evidence == nil and near and nearSince > 0 and now >= nearActAt and action ~= "Clear"
		local since = if evidence then evidence.noticedAt else nearSince
		local source = if evidence then evidence.source else "Near"

		if weapon == "Flamethrower" then
			-- Worth the fuel only where the fire can get to: not at somebody's outline behind a wall.
			local close, coming = false, false
			if evidence and math.abs(evidence.at.Y - root.Position.Y) < 6 then
				local distance = (evidence.at - root.Position).Magnitude
				close = distance < 9 or (distance < config.FlameRange * 1.1 and openLine(root, evidence.at))
				coming = distance < config.FlameRange * 1.7 -- charge on the way, to be ready on arrival
			end
			local state = FlameService.stateOf(actor)
			local want = (sure and (close or (coming and state ~= "Firing"))) or unsure
			if want then
				coldAt = now + 1.4
			end
			if not holding and want and now >= nextAttack then
				holding = true
				press += 1
				sectorUntil = 0
			elseif holding and (state == "Spent" or now >= coldAt) then
				letGo()
				walk.face = nil
			end
			if holding then
				-- Something new while it burns takes as long to sink in as anything else.
				local certain = evidence ~= nil and close and now >= evidence.actAt
				if now >= sectorUntil and (certain or unsure or sectorUntil == 0) then
					local at = if evidence and certain then evidence.at + evidence.move * 0.3 else guess(root)
					local direction = aimAt(root.Position, at)
					sector, sectorUntil = yawOf(direction), now + roll(skill.decide)
					note(source, since, root, direction, weapon)
				end
				-- The flame goes where the body really looks by now, swept a little from side to side.
				walk.face = sector + math.sin(now * 2.6) * 0.2
				local real = root.CFrame.LookVector * Vector3.new(1, 0, 1)
				if real.Magnitude > 0.1 then
					FlameService.trigger(round, actor, context.roundId, press, true, real.Unit)
				end
			end
			continue
		end

		if plan then
			local yaw = yawOf(plan.direction)
			walk.face = yaw
			if now > plan.by then
				plan = nil
			elseif math.abs(BotSkill.offBy(yawOf(root.CFrame.LookVector), yaw)) < 0.12 then
				WeaponService.attack(round, actor, context.roundId, plan.attack, plan.direction)
				plan = nil
				nextAttack = now
					+ math.max(roll(skill.decide), if weapon == "Gun" then config.GunCooldownSeconds else 0)
			end
			continue
		end
		walk.face = nil
		if not (sure or unsure) or now < nextAttack then
			continue
		elseif random:NextNumber() < skill.hesitate then
			nextAttack = now + roll(skill.decide)
			continue
		end
		if weapon == "Gun" then
			local at = if evidence then evidence.at else guess(root)
			if evidence and skill.pro then
				at += evidence.move * math.min(
					0.5,
					(at - root.Position).Magnitude / config.GunBulletSpeed + 0.2
				)
			end
			if openLine(root, at) then
				local direction = aimAt(root.Position, at)
				note(source, since, root, direction, weapon)
				plan = { direction = direction, by = now + 1.6, attack = "Fire" }
			elseif
				skill.pro
				and evidence
				and AbilityService.isReady("Wallbreaker", context.now)
				and (at - root.Position).Magnitude > 10
			then
				AbilityService.use(round, actor, context.roundId, "Wallbreaker") -- straight through to them
				nextAttack = now + 0.6
			end
		elseif weapon == "Scythe" then
			local theirs = if evidence then MapService.roomAt(evidence.at) else nil
			local worth = if evidence
				then theirs ~= nil and room ~= nil and theirs.id == room.id
				else random:NextNumber() < 0.3
			if worth and RoomRules.sweepable(room) and context.now >= WeaponService.readyAt("RoomSweep") then
				note(source, since, root, root.CFrame.LookVector, "Sweep")
				WeaponService.attack(round, actor, context.roundId, "RoomSweep", nil)
				nextAttack = now + config.SweepWindupSeconds + roll(skill.decide)
				if evidence and theirs and room and theirs.id == room.id then
					stand(walk, actor) -- it only works if it is still in there
				end
			elseif evidence and context.now >= WeaponService.readyAt("Dash") then
				local at = evidence.at + (if skill.pro then evidence.move * 0.3 else Vector3.zero)
				local offset = at - root.Position
				if
					offset.Magnitude < config.DashDistance + 2
					and math.abs(offset.Y) < 5
					and openLine(root, at)
				then
					local direction = aimAt(root.Position, at)
					note(source, since, root, direction, weapon)
					plan = { direction = direction, by = now + 1.2, attack = "Dash" }
				end
			end
		end
	end
	letGo()
	walk.face = nil
end

-- ---------------------------------------------------------------- rounds

-- Starts a brain for every bot in the locked round.
function BotService.play(round: any, actors: { Actor }, beast: Actor)
	generation += 1
	local mine = generation
	claimed = {}
	for index, actor in actors do
		if actor.player then
			continue
		end
		local walk = newWalk()
		local skill = if actor.pro then BotSkill.Pro else BotSkill.Normal
		local body = actor.model
		local function alive(): boolean
			return mine == generation and round.isPlaying(actor) and actor.model == body
		end
		task.spawn(function()
			task.wait(index * 0.05) -- spreads the thinking out
			if actor == beast then
				playBeast(actor, round, alive, walk, skill)
			else
				playHider(actor, round, alive, walk, skill)
			end
			stand(walk, actor)
		end)
		task.spawn(function()
			local dt = 0.05
			while alive() do
				step(walk, actor)
				look(walk, actor, dt)
				dt = math.min(task.wait(0.05), 0.15)
			end
			walk.face = nil
			look(walk, actor, dt)
		end)
	end
end

function BotService.stop()
	generation += 1
	claimed = {}
end

return BotService
