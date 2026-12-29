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
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local ProximityService = require(script.Parent.ProximityService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)
local WeaponService = require(script.Parent.WeaponService)

local BotService = {}

type Actor = ActorService.Actor

local config = Settings.values
local THINK = 0.2
local SIGHT = 55 -- how far a Hider bot notices the Beast
local random = Random.new()
local roster: { Actor } = {}
local generation = 0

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
	failed: boolean,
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
		failed = false,
	}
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
	task.spawn(function()
		local path =
			PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, WaypointSpacing = 5 })
		local ok = pcall(function()
			path:ComputeAsync(root.Position, goal)
		end)
		walk.computing = false
		if walk.goal ~= goal then
			return
		end
		if ok and path.Status == Enum.PathStatus.Success then
			walk.points, walk.index = path:GetWaypoints(), 2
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
	-- No progress for a while: forget this path; a second failure gives up on the place.
	if (root.Position - walk.from).Magnitude > 2 then
		walk.from, walk.fromAt = root.Position, os.clock()
	elseif os.clock() - walk.fromAt > 2 and not arrived(walk, root) then
		walk.from, walk.fromAt = root.Position, os.clock()
		walk.points, walk.failed = {}, true
		humanoid.Jump = true
	end
end

-- ---------------------------------------------------------------- hiding

local claimed: { [string]: any } = {} -- which hiding place each bot is using

local function spotAt(cover: any): Vector3
	return Vector3.new(cover.x, cover.y + 3, cover.z)
end

-- A free hiding place, the best of a handful of random ones: far from danger, not on the way to it.
local function pickCover(actor: Actor, root: BasePart, danger: Vector3?): any
	local list = MapService.layout.cover
	local best, bestScore = nil, -math.huge
	for _ = 1, 10 do
		local cover = list[random:NextInteger(1, #list)]
		local taken = false
		for key, other in claimed do
			taken = taken or (key ~= actor.key and other == cover)
		end
		if not taken then
			local at = spotAt(cover)
			local score = random:NextNumber(0, 20)
			if danger then
				local away = (root.Position - danger) * Vector3.new(1, 0, 1)
				local toward = (at - root.Position) * Vector3.new(1, 0, 1)
				score += math.min((at - danger).Magnitude, 80)
				if away.Magnitude > 0.1 and toward.Magnitude > 0.1 then
					score += 25 * away.Unit:Dot(toward.Unit)
				end
			else
				score -= (at - root.Position).Magnitude * 0.3
			end
			if score > bestScore then
				best, bestScore = cover, score
			end
		end
	end
	claimed[actor.key] = best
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
	local since, patience, committedUntil = os.clock(), random:NextNumber(25, 60), 0
	local danger: Vector3? = nil
	local dangerUntil = 0
	local roll, lastTier = random:NextNumber(), 0
	while alive() do
		task.wait(THINK)
		local root = ActorService.root(actor)
		if not root then
			continue
		end
		local hunting = round.context().phase == "HuntPhase"
		local beast: Actor? = if hunting then round.hunter() else nil
		local beastRoot = beast and ActorService.root(beast)
		local sees = beastRoot ~= nil and canSee(root, beastRoot)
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
		})
		if action == "Flee" then
			if now >= committedUntil or settled then
				committedUntil = now + 2.5
				local cover = pickCover(actor, root, danger or root.Position)
				if cover then
					go(walk, root, spotAt(cover))
				end
			end
		elseif action == "Move" or (action == "Hide" and (not walk.goal or walk.failed)) then
			patience = random:NextNumber(25, 60)
			local cover = pickCover(actor, root, danger)
			if cover then
				go(walk, root, spotAt(cover))
			end
		end
	end
	claimed[actor.key] = nil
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
		for _, key in DetectionService.revealed(context.now) do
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
		if target and not wasRevealed then
			reactAt = now + random:NextNumber(0.3, 0.8)
		end
		wasRevealed = target ~= nil
		if target then
			memory = { at = target.Position, untilTime = now + 14 }
		elseif memory and (now > memory.untilTime or (memory.at - root.Position).Magnitude < 4) then
			memory = nil
		end
		local action = BotRules.beast({
			revealed = target ~= nil,
			memory = memory ~= nil,
			near = ProximityService.someoneNear(),
		})
		if (action == "Chase" or action == "Recall") and memory then
			go(walk, root, memory.at)
			if now >= reactAt and now >= nextShot and openLine(root, memory.at) then
				face(root, memory.at)
				shoot(round, actor, memory.at, 1.6)
				nextShot = now + random:NextNumber(0.35, 0.7)
			end
		elseif not walk.goal or walk.failed or arrived(walk, root) then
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
			nextShot = now + random:NextNumber(0.7, 1.4)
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
