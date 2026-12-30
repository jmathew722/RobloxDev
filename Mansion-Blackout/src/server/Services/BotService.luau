--!strict
-- Practice bots: how many there are, and what each one does. A bot plays by the players' rules with
-- the players' speeds, through the same attack and scan code, and knows only what a person in its
-- place could notice (see BotRules).
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local BotRules = require(script.Parent.Parent.Logic.BotRules)
local ActorService = require(script.Parent.ActorService)
local DetectionService = require(script.Parent.DetectionService)
local FieldService = require(script.Parent.FieldService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local ProximityService = require(script.Parent.ProximityService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)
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

function BotService.list(): { Actor }
	return roster
end

function BotService.count(): number
	return #roster
end

function BotService.add()
	local slot = 1
	while ActorService.get(ActorRules.botKey(slot)) do
		slot += 1
	end
	local actor = ActorService.addBot(slot)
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
	}
end

local function pathFrom(from: Vector3, to: Vector3): Path?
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
	threats: { FieldService.Threat }
): any
	local list = MapService.layout.cover
	local params = ActorService.worldParams()
	local best, bestScore = nil, -math.huge
	local here = MapService.roomAt(root.Position)
	for _ = 1, 14 do
		local cover = list[random:NextInteger(1, #list)]
		local taken = cover == claimed[actor.key]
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

local function playHider(actor: Actor, round: any, alive: () -> boolean, walk: Walk)
	local since, patience, committedUntil = os.clock(), BotRules.patience(random:NextNumber()), 0
	local danger: Vector3? = nil
	local dangerUntil = 0
	local roll, lastTier = random:NextNumber(), 0
	local recent: { any } = {}
	local failures = 0
	local threats: { FieldService.Threat } = {}
	local clearingUntil = 0
	local function leave(from: Vector3?)
		local root = ActorService.root(actor)
		local cover = root and pickCover(actor, root, from, recent, threats)
		if root and cover then
			go(walk, root, spotAt(cover))
			patience = BotRules.patience(random:NextNumber())
		end
	end
	while alive() do
		task.wait(THINK)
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
		-- The Dead Zone's ring is one more to stay out of, once it is close enough to notice.
		local zone = if hunting and not dazzled then ZoneService.ring() else nil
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
		end
		local settled = walk.goal ~= nil and arrived(walk, root)
		if not settled then
			since = now
		end
		local action = BotRules.hider({
			frozen = MovementService.isFrozen(actor.key),
			sees = sees,
			tier = tier,
			hidden = settled,
			waited = now - since,
			patience = patience,
			roll = roll,
			field = field ~= nil,
		})
		if settled then
			failures = 0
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
				committedUntil = now + 2.5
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

local function shoot(round: any, actor: Actor, at: Vector3, spread: number)
	local character = ActorService.character(actor)
	local head = character and character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end
	local error = Vector3.new(
		random:NextNumber(-spread, spread),
		random:NextNumber(-spread, spread) * 0.5,
		random:NextNumber(-spread, spread)
	)
	local aim = at + error - head.Position
	if aim.Magnitude > 0.5 then
		WeaponService.attack(round, actor, round.context().roundId, "Fire", aim.Unit)
	end
end

local function face(root: BasePart, at: Vector3)
	local flat = (at - root.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude > 0.5 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end
end

local function openLine(root: BasePart, at: Vector3): boolean
	return workspace:Raycast(root.Position, at - root.Position, ActorService.worldParams()) == nil
end

local function playBeast(actor: Actor, round: any, alive: () -> boolean, walk: Walk)
	while alive() and round.context().phase ~= "HuntPhase" do
		task.wait(THINK)
	end
	local memory: { at: Vector3, untilTime: number }? = nil
	local reactAt, wasRevealed = 0, false
	local lastEntry = 0
	local clearingUntil = 0
	local nextShot, nextScan = 0, os.clock() + random:NextNumber(1, 4)
	while alive() do
		task.wait(THINK)
		local root = ActorService.root(actor)
		if not root then
			continue
		end
		local context, now = round.context(), os.clock()
		if now >= nextScan and context.now >= DetectionService.nextScanAt() then
			DetectionService.scan(round, actor, context.roundId)
			nextScan = now + random:NextNumber(1, 6)
		end
		-- Positions come only from a live scan, exactly while a person would see the outlines.
		local target: BasePart? = nil
		-- Under a blackout there are no outlines to see, only where they last were.
		local dazzled = FieldService.isMasked(actor.key, context.now)
		local threats = if dazzled then {} else FieldService.threats("Seeker", context.now)
		local field = fieldAt(root.Position, threats, 0)
		for _, key in if dazzled then {} else DetectionService.revealed(context.now) do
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
				target = other
			end
		end
		local entry = if dazzled then nil else ProximityService.newestEntry(context.now)
		if target and not wasRevealed then
			reactAt = now + random:NextNumber(0.3, 0.8)
		end
		wasRevealed = target ~= nil
		if target then
			memory = { at = target.Position, untilTime = now + 14 }
		elseif entry and entry.id ~= lastEntry then
			-- Somebody came into its circle: it sees where, once, for as long as a person's arrow lasts.
			lastEntry = entry.id
			reactAt = now + random:NextNumber(0.3, 0.8) -- and needs as long as after a scan
			memory = { at = entry.at, untilTime = now + entry.untilAt - context.now }
		elseif
			memory
			and (
				now > memory.untilTime
				or (memory.at - root.Position).Magnitude < 4
				-- No way there: look elsewhere instead of standing about until it is forgotten.
				or (walk.failed and walk.goal and (walk.goal - memory.at).Magnitude < 3)
			)
		then
			memory = nil
		end
		local action = BotRules.beast({
			revealed = target ~= nil,
			memory = memory ~= nil,
			near = ProximityService.someoneNear(),
			field = field ~= nil,
		})
		if action == "Clear" and field then
			if now >= clearingUntil or walk.failed then
				clearingUntil = now + 2
				local at = wayOut(root, threats, field)
				if at then
					go(walk, root, at)
				end
			end
		end
		if (action == "Chase" or action == "Recall" or action == "Clear") and memory then
			-- It does not walk back into a ring it can see; it waits outside and shoots.
			if action ~= "Clear" and not fieldAt(memory.at, threats, MARGIN) then
				go(walk, root, memory.at)
			elseif action ~= "Clear" and now >= clearingUntil then
				stand(walk, actor)
			end
			-- On its way out it may still shoot whoever it can see: that stops a bomb.
			if
				(action ~= "Clear" or target)
				and now >= reactAt
				and now >= nextShot
				and openLine(root, memory.at)
			then
				face(root, memory.at)
				shoot(round, actor, memory.at, 1.6)
				nextShot = now + config.GunCooldownSeconds + random:NextNumber(0, 0.4)
			end
		elseif action ~= "Clear" and (not walk.goal or walk.failed or arrived(walk, root)) then
			-- Look around the nearest furniture when someone is near, otherwise wander the house.
			local list = MapService.layout.cover
			local best: Vector3? = nil
			for _ = 1, 12 do
				local at = spotAt(list[random:NextInteger(1, #list)])
				local distance = (at - root.Position).Magnitude
				if action ~= "Search" then
					best = at
					break
				elseif distance > 4 and (not best or distance < (best - root.Position).Magnitude) then
					best = at
				end
			end
			if best then
				go(walk, root, best)
			end
		end
		-- Someone is near but unseen: try a shot at a likely hiding place in plain view.
		if action == "Search" and now >= nextShot then
			nextShot = now + config.GunCooldownSeconds + random:NextNumber(0, 0.7)
			for _ = 1, 8 do
				local cover = MapService.layout.cover[random:NextInteger(1, #MapService.layout.cover)]
				local at = spotAt(cover)
				if (at - root.Position).Magnitude < config.ProximityRadius and openLine(root, at) then
					face(root, at)
					shoot(round, actor, at, 1)
					break
				end
			end
		end
	end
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
		local body = actor.model
		local function alive(): boolean
			return mine == generation and round.isPlaying(actor) and actor.model == body
		end
		task.spawn(function()
			task.wait(index * 0.05) -- spreads the thinking out
			if actor == beast then
				playBeast(actor, round, alive, walk)
			else
				playHider(actor, round, alive, walk)
			end
			stand(walk, actor)
		end)
		task.spawn(function()
			while alive() do
				step(walk, actor)
				task.wait(0.05)
			end
		end)
	end
end

function BotService.stop()
	generation += 1
	claimed = {}
end

return BotService
