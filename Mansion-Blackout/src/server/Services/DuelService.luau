--!strict
-- Runs King's Challenges. Each is one person, one robot and one hall of its own, kept apart from the round
-- and from every other duel. The only thing it can ever give is the King's Challenge itself, once.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local NetNames = require(Shared.NetNames)
local Outfits = require(Shared.Outfits)
local WeaponModels = require(Shared.WeaponModels)
local DuelRules = require(script.Parent.Parent.Logic.DuelRules)
local DuelBuilder = require(script.Parent.Parent.Map.DuelBuilder)
local ActorService = require(script.Parent.ActorService)
local BulletService = require(script.Parent.BulletService)
local DevService = require(script.Parent.DevService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local ProfileService = require(script.Parent.ProfileService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)
local TauntService = require(script.Parent.TauntService)

local DuelService = {}

type Actor = ActorService.Actor
type Session = {
	id: string,
	player: Player,
	actor: Actor,
	robot: Actor,
	slot: number,
	hall: Model,
	origin: Vector3,
	duel: DuelRules.Duel,
	mood: string, -- what the robot is doing, for tests and the pose
	leaving: boolean,
	unranked: boolean, -- a developer trying it out: nothing is ever saved
	nextShotAt: number, -- its gun obeys the same second as every other
}

local ROBOT_SPEED, ROBOT_TIRED = 13.2, 4.8
local config = Settings.values
local sessions: { [Player]: Session } = {}
local starting: { [Player]: boolean } = {}
local random = Random.new()

-- Told how a run that does not count came out.
DuelService.onUnranked = function(_player: Player, _state: string, _reason: string) end

local function now(): number
	return workspace:GetServerTimeNow()
end

function DuelService.isDueling(player: Player): boolean
	return sessions[player] ~= nil or starting[player] == true
end

function DuelService.session(player: Player): Session?
	return sessions[player]
end

local function publish(session: Session)
	local duel = session.duel
	NetworkService.send(NetNames.DuelState, session.player, {
		id = session.id,
		state = duel.state,
		startsAt = duel.startsAt,
		endsAt = duel.endsAt,
		health = duel.health,
		punchReadyAt = duel.punchReadyAt,
		reason = duel.reason,
		robotKey = session.robot.key,
		unranked = session.unranked,
	})
end

local function cue(session: Session, data: any)
	data.duel = session.id
	NetworkService.send(NetNames.RoleCue, session.player, data)
end

-- Takes down one duel and nothing else.
local function close(session: Session)
	if sessions[session.player] ~= session then
		return
	end
	sessions[session.player] = nil
	MovementService.stop(session.actor.key)
	MovementService.stop(session.robot.key)
	SpawnService.removeBot(session.robot)
	SpawnService.setDueling(session.player, false)
	NetworkService.send(NetNames.DuelState, session.player, { id = session.id, state = "Closed" })
	if session.player.Parent == Players then
		SpawnService.toLobby(session.actor)
	end
	session.hall:Destroy()
end

local function conclude(session: Session)
	local duel = session.duel
	if session.unranked then
		DuelService.onUnranked(session.player, duel.state, duel.reason)
	elseif duel.state == "Won" then
		ProfileService.beatKing(session.player.UserId) -- safe to repeat: it is one flag
	end
	MovementService.setBase(session.robot.key, 0)
	publish(session)
end

-- Nothing but air between the robot's eyes and some part of a standard body. Hats and wings never count.
local function sees(robotRoot: BasePart, target: BasePart): Vector3?
	local params = ActorService.worldParams()
	local eyes = robotRoot.Position + Vector3.new(0, 1.5, 0)
	for _, height in { 0, 1.5 } do
		local point = target.Position + Vector3.new(0, height, 0)
		if workspace:Raycast(eyes, point - eyes, params) == nil then
			return point
		end
	end
	return nil
end

local function face(root: BasePart, at: Vector3)
	local flat = (at - root.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude > 0.5 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end
end

-- The shot goes where the robot decided to aim, not where the person is by then, and takes its time to get
-- there: stepping aside or behind a pillar really works.
local function shoot(session: Session, robotRoot: BasePart, aim: Vector3)
	local origin = robotRoot.Position + Vector3.new(0, 1.5, 0)
	local offset = aim - origin
	if offset.Magnitude < 0.1 or now() < session.nextShotAt then
		return
	end
	session.nextShotAt = now() + config.GunCooldownSeconds
	local direction = offset.Unit
	local id: string
	id = BulletService.launch({
		origin = origin,
		direction = direction,
		half = Vector3.new(1.2, 2.7, 0.8),
		lateral = 1.4,
		targets = function()
			return { session.actor }
		end,
		valid = function()
			return sessions[session.player] == session and not DuelRules.isOver(session.duel)
		end,
		ended = function(at, target, moment)
			cue(session, { kind = "RobotShotEnd", id = id, at = at })
			if target and DuelRules.shot(session.duel, moment) then
				conclude(session)
			end
		end,
	})
	cue(session, { kind = "RobotShot", id = id, from = origin, direction = direction })
end

-- Patrol -> Notice -> Telegraph -> Burst -> Recover -> Reposition
local function brain(session: Session)
	local function alive(): boolean
		return sessions[session.player] == session and not DuelRules.isOver(session.duel)
	end
	local function mood(name: string)
		session.mood = name
		local body = session.robot.model
		if body then
			body:SetAttribute("RobotMood", name)
		end
	end
	while alive() and session.duel.state == "Countdown" do
		task.wait(0.05)
	end
	local stop = random:NextInteger(1, #DuelBuilder.PATROL)
	local goal: Vector3 = session.origin + DuelBuilder.PATROL[stop]
	local lastSeen: Vector3? = nil
	local stuckAt, stuckFrom = os.clock(), Vector3.zero
	mood("Patrol")
	while alive() do
		task.wait(0.1)
		local robotRoot, humanoid = ActorService.root(session.robot), ActorService.humanoid(session.robot)
		local target = ActorService.root(session.actor)
		if not robotRoot or not humanoid then
			DuelRules.cancel(session.duel, "The robot broke down. Try again.")
			conclude(session)
			return
		end
		local seen = target and sees(robotRoot, target)
		if seen and target then
			mood("Notice")
			humanoid:MoveTo(robotRoot.Position)
			face(robotRoot, seen)
			task.wait(0.25)
			if not alive() then
				return
			end
			for _ = 1, config.DuelBurst do
				local aimed = sees(robotRoot, target)
				if not aimed or not target.Parent then
					break
				end
				lastSeen = aimed
				face(robotRoot, aimed)
				mood("Telegraph")
				local wait = math.max(config.DuelTelegraphSeconds, session.nextShotAt - now())
				cue(session, { kind = "RobotAim", seconds = wait })
				task.wait(wait + 0.02)
				if not alive() or not robotRoot.Parent then
					return
				end
				mood("Burst")
				shoot(session, robotRoot, aimed)
				if not alive() then
					return
				end
			end
			mood("Recover")
			MovementService.setBase(session.robot.key, ROBOT_TIRED)
			task.wait(config.DuelRecoverSeconds)
			if not alive() then
				return
			end
			MovementService.setBase(session.robot.key, ROBOT_SPEED)
			mood("Reposition")
			if lastSeen then
				goal = lastSeen
			end
		end
		if ((goal - robotRoot.Position) * Vector3.new(1, 0, 1)).Magnitude < 3 then
			lastSeen = nil
			stop = stop % #DuelBuilder.PATROL + 1
			goal = session.origin + DuelBuilder.PATROL[stop]
			mood("Patrol")
		end
		-- The patrol stops see each other round the plinth; anything else is walked round by the next stop.
		if (robotRoot.Position - stuckFrom).Magnitude > 1.5 then
			stuckFrom, stuckAt = robotRoot.Position, os.clock()
		elseif os.clock() - stuckAt > 1.2 then
			stuckAt = os.clock()
			local best, distance = goal, math.huge
			for index, spot in DuelBuilder.PATROL do
				local at = session.origin + spot
				local away = (at - robotRoot.Position).Magnitude
				local clear = workspace:Raycast(
					robotRoot.Position,
					(at - robotRoot.Position) * Vector3.new(1, 0, 1),
					ActorService.worldParams()
				) == nil
				if clear and away > 3 and away < distance then
					best, distance, stop = at, away, index
				end
			end
			goal = best
		end
		humanoid:MoveTo(Vector3.new(goal.X, robotRoot.Position.Y, goal.Z))
	end
end

local function freeSlot(): number
	local slot = 1
	while true do
		local used = false
		for _, session in sessions do
			used = used or session.slot == slot
		end
		if not used then
			return slot
		end
		slot += 1
	end
end

-- True once the hall is open.
function DuelService.begin(player: Player, isFree: (Player) -> boolean, unranked: boolean?): boolean
	local actor = ActorService.ofPlayer(player)
	local function refuse(text: string): boolean
		if not unranked then -- that one simply waits and tries again
			NetworkService.send(NetNames.Notice, player, { text = text })
		end
		return false
	end
	if DuelService.isDueling(player) then
		return false
	elseif DevService.isPreviewing(player) and not unranked then
		return refuse("Turn off the developer preview first.")
	elseif not ProfileService.isReady(player) then
		return refuse("Your save is still loading. Try again in a moment.")
	elseif not isFree(player) or not SpawnService.isReady(actor) then
		return refuse("The King's Challenge starts from the lobby.")
	end
	starting[player] = true
	SpawnService.setDueling(player, true) -- from here on no round can pick them
	local slot = freeSlot()
	local robot = ActorService.addRobot(player.UserId)
	local hall: Model? = nil
	local ok, err = pcall(function()
		local built = DuelBuilder.build(slot)
		hall = built
		local origin = DuelBuilder.originOf(slot)
		local body = SpawnService.robotBody(robot, origin + DuelBuilder.ROBOT)
		Outfits.beast(body, "Default")
		local hand = body:FindFirstChild("Right Arm")
		local gun = if hand and hand:IsA("BasePart") then WeaponModels.build(hand, "Gun") else nil
		if gun then
			gun.Parent = body
		end
		body:SetAttribute("BeastWeapon", "Gun")
		assert(SpawnService.put(actor, origin + DuelBuilder.PLAYER), "nobody to move")
		local session: Session = {
			id = HttpService:GenerateGUID(false),
			player = player,
			actor = actor,
			robot = robot,
			slot = slot,
			hall = built,
			origin = origin,
			duel = DuelRules.new(config, now()),
			mood = "Patrol",
			leaving = false,
			nextShotAt = 0,
			unranked = unranked == true,
		}
		sessions[player] = session
		MovementService.begin(actor.key, config.HiderWalkSpeed, false)
		MovementService.begin(robot.key, ROBOT_SPEED, false)
		MovementService.freeze(actor.key, session.duel.startsAt)
		MovementService.freeze(robot.key, session.duel.startsAt)
		publish(session)
		task.spawn(brain, session)
	end)
	starting[player] = nil
	if not ok then
		warn(`[Duel] could not start for {player.UserId}: {err}`)
		sessions[player] = nil
		SpawnService.removeBot(robot)
		if hall then
			hall:Destroy()
		end
		SpawnService.setDueling(player, false)
		SpawnService.toLobby(actor)
		return refuse("The hall could not be opened. Try again.")
	end
	return true
end

-- Ends a developer's test run and brings them home. A challenge that counts is never touched.
function DuelService.closeUnranked(player: Player)
	local session = sessions[player]
	if session and session.unranked and not session.leaving then
		session.leaving = true
		DuelRules.cancel(session.duel, "Ended.")
		close(session)
	end
end

function DuelService.punch(player: Player, id: any)
	local session = sessions[player]
	if not session or id ~= session.id or not DuelRules.swing(config, session.duel, now()) then
		return
	end
	publish(session)
	cue(session, { kind = "Punch", key = session.actor.key })
	task.delay(config.PunchContactSeconds, function()
		if
			sessions[player] == session
			and TauntService.palm(session.actor, session.robot, 1) -- no Skull in here
			and DuelRules.land(session.duel, now())
		then
			cue(session, { kind = "Struck", by = session.actor.key, health = session.duel.health })
			if DuelRules.isOver(session.duel) then
				conclude(session)
			else
				publish(session)
			end
		end
	end)
end

-- Fell, reset or lost their body.
function DuelService.died(actor: Actor)
	for _, session in sessions do
		if session.actor == actor or session.robot == actor then
			DuelRules.cancel(session.duel, "You left the hall.")
			conclude(session)
		end
	end
end

function DuelService.start(isFree: (Player) -> boolean)
	NetworkService.on(NetNames.RequestDuel, function(player: Player, action: any, id: any, _extra: any)
		local session = sessions[player]
		if action == "Start" then
			DuelService.begin(player, isFree)
		elseif action == "Punch" then
			DuelService.punch(player, id)
		elseif session and id == session.id and not session.leaving then
			if action == "Return" or (action == "Retry" and DuelRules.isOver(session.duel)) then
				session.leaving = true
				DuelRules.cancel(session.duel, "You left the hall.")
				close(session)
				-- A run that does not count is started again where it was started, not from here.
				if action == "Retry" and not session.unranked then
					DuelService.begin(player, isFree)
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local session = sessions[player]
		if session then
			DuelRules.cancel(session.duel, "Left the game.")
			close(session)
		end
		starting[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.1)
			for _, session in sessions do
				if DuelRules.step(session.duel, now()) then
					if DuelRules.isOver(session.duel) then
						conclude(session)
					else
						publish(session)
					end
				end
				-- A long look at the result, then home without being asked.
				if DuelRules.isOver(session.duel) and now() > session.duel.endsAt + 60 then
					session.leaving = true
					close(session)
				end
			end
		end
	end)
end

return DuelService
