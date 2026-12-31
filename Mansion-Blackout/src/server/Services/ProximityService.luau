--!strict
-- The Beast's circle, checked ten times a second. Each Hider hears only about themselves; the Beast
-- hears only "someone", with no name, count or direction. The equipped circle class then acts:
--   Boost:  the Beast is faster while anyone is inside, and for a moment it is told which way each of them
--           came in: one fixed point, no name, and nothing that follows them.
--   Freeze: whoever steps in from outside is held for a moment, then immune for a while.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EntryRules = require(ReplicatedStorage.Shared.EntryRules)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local CircleRules = require(script.Parent.Parent.Logic.CircleRules)
local ProximityRules = require(script.Parent.Parent.Logic.ProximityRules)
local ActorService = require(script.Parent.ActorService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)

local ProximityService = {}

type Actor = ActorService.Actor

type Entry = { id: number, at: Vector3, untilAt: number }
type Places = { hider: Vector3, beast: Vector3 }

local SLACK = 1 -- studs of a staircase or landing, for somebody already inside

local config = Settings.values
local circle = "Boost"
local tiers: { [Actor]: number } = {}
local holds: { [string]: CircleRules.Hold } = {}
local beast: Actor? = nil
local someoneNear = false
local roundId = ""
local entries: { [string]: Entry } = {} -- the newest of each Hider
local entryCount = 0
local places: { [Actor]: Places } = {} -- where everybody was at the last check
local placedAt = 0
local sequence = 0

local function tell(actor: Actor, tier: number)
	sequence += 1
	NetworkService.send(
		NetNames.ProximityState,
		actor.player,
		{ roundId = roundId, sequence = sequence, tier = tier }
	)
end

-- What a bot may know: its own alert, or for the Beast, "someone is near".
function ProximityService.tierOf(actor: Actor): number
	return tiers[actor] or 0
end

-- The one answer to "is this place in the circle of a Beast standing there?", for the alert, the Dead Zone and
-- everything else that asks. Also says whether they share a floor or a staircase at all.
function ProximityService.judge(beastAt: Vector3, at: Vector3, previous: number?): (number, boolean)
	local offset, before = at - beastAt, previous or 0
	local joined = MapService.connected(beastAt, at, if before > 0 then SLACK else nil)
	return ProximityRules.tier(config, before, offset.X, offset.Y, offset.Z, joined), joined
end

function ProximityService.someoneNear(): boolean
	return someoneNear
end

local function dropEntry(key: string)
	local entry = entries[key]
	entries[key] = nil
	if entry and beast then
		NetworkService.send(NetNames.EntryCue, beast.player, { roundId = roundId, id = entry.id })
	end
end

local function sendEntry(entry: Entry, replaces: number?)
	if beast then
		NetworkService.send(NetNames.EntryCue, beast.player, {
			roundId = roundId,
			id = entry.id,
			at = entry.at,
			untilAt = entry.untilAt,
			replaces = replaces,
		})
	end
end

local function noteEntry(key: string, at: Vector3, context: any)
	local old = entries[key]
	entryCount += 1
	local entry =
		{ id = entryCount, at = at, untilAt = math.min(context.now + config.EntrySeconds, context.deadline) }
	entries[key] = entry
	sendEntry(entry, if old then old.id else nil)
end

-- The last place somebody came in by, for as long as a person playing the Beast would see its arrow.
function ProximityService.newestEntry(now: number): Entry?
	local best: Entry? = nil
	for _, entry in entries do
		if now < entry.untilAt and (not best or entry.id > best.id) then
			best = entry
		end
	end
	return best
end

-- A Beast that asks for everything again gets the arrows still running, for the rest of their time.
function ProximityService.resend(player: Player)
	if beast and beast.player == player then
		local now = workspace:GetServerTimeNow()
		for _, entry in entries do
			if now < entry.untilAt then
				sendEntry(entry)
			end
		end
	end
end

-- Where this Hider crossed into the circle since the last check, even if they are already out again on the
-- other side. nil if they did not, or if somebody was moved rather than walked.
local function crossing(before: Places?, now: Places, seconds: number): Vector3?
	if not before then
		return nil
	end
	local limit = 180 * seconds + 2 -- a Dash is the fastest thing there is
	local moved, beastMoved = now.hider - before.hider, now.beast - before.beast
	if moved.Magnitude > limit or beastMoved.Magnitude > limit then
		return nil
	end
	local rel, change = before.hider - before.beast, moved - beastMoved
	local u = EntryRules.enter(rel.X, rel.Z, change.X, change.Z, config.ProximityRadius)
	if not u or math.abs(rel.Y + change.Y * u) > config.ProximityVertical then
		return nil
	end
	return before.hider + moved * u
end

-- The class is fixed when the round locks.
function ProximityService.setCircle(class: string)
	circle = class
	holds = {}
end

function ProximityService.reset()
	for actor, tier in tiers do
		if tier > 0 then
			tell(actor, 0)
		end
	end
	if beast then
		if someoneNear then
			tell(beast, 0)
		end
		MovementService.boost(beast.key, false)
	end
	for key in entries do
		dropEntry(key)
	end
	entries, places, placedAt = {}, {}, 0
	tiers, holds, beast, someoneNear = {}, {}, nil, false
end

-- Someone stopped being a Hider in the middle of the circle.
function ProximityService.forget(key: string)
	dropEntry(key)
	for actor, tier in tiers do
		if actor.key == key then
			if tier > 0 then
				tell(actor, 0)
			end
			tiers[actor], places[actor] = nil, nil
			holds[key] = nil
			return
		end
	end
end

local function freeze(hider: Actor, context: any)
	local hold =
		CircleRules.enter(holds[hider.key], context.now, config.FreezeSeconds, config.FreezeImmunitySeconds)
	if hold then
		hold.frozenUntil = math.min(hold.frozenUntil, context.deadline)
		holds[hider.key] = hold
		MovementService.freeze(hider.key, hold.frozenUntil)
		-- Only the frozen Hider is told. The Beast learns nothing new.
		NetworkService.send(
			NetNames.FreezeState,
			hider.player,
			{ roundId = context.roundId, frozenUntil = hold.frozenUntil, immuneUntil = hold.immuneUntil }
		)
	end
end

function ProximityService.start(round: any)
	task.spawn(function()
		local beat = 0
		while true do
			task.wait(0.1)
			local context = round.context()
			local seeker: Actor? = if context.phase == "HuntPhase" then round.hunter() else nil
			local root = seeker and ActorService.root(seeker)
			if not seeker or not root or context.now >= context.deadline then
				if beast or next(tiers) then
					ProximityService.reset()
				end
				continue
			end
			roundId, beast = context.roundId, seeker
			beat += 1
			local any = false
			local passed = context.now - placedAt
			placedAt = context.now
			local seen: { [Actor]: boolean } = {}
			for _, hider in round.activeHiders() :: { Actor } do
				local other = ActorService.root(hider)
				if not other then
					continue
				end
				seen[hider] = true
				local previous = tiers[hider] or 0
				local tier, joined = ProximityService.judge(root.Position, other.Position, previous)
				tiers[hider] = tier
				any = any or tier > 0
				local here: Places = { hider = other.Position, beast = root.Position }
				if previous == 0 and circle == "Boost" then
					local at = if joined then crossing(places[hider], here, passed) else nil
					if tier > 0 or at then
						noteEntry(hider.key, at or other.Position, context)
					end
				elseif previous == 0 and tier > 0 and circle == "Freeze" then
					freeze(hider, context)
				end
				places[hider] = here
				-- Changes go at once; a slow repeat covers a lost message.
				if tier ~= previous or (tier > 0 and beat % 10 == 0) then
					tell(hider, tier)
				end
			end
			for hider, tier in tiers do
				if not seen[hider] then
					if tier > 0 then
						tell(hider, 0)
					end
					tiers[hider], places[hider] = nil, nil
					dropEntry(hider.key)
				end
			end
			if any ~= someoneNear or (any and beat % 10 == 0) then
				someoneNear = any
				tell(seeker, if any then 1 else 0)
			end
			MovementService.boost(seeker.key, any and circle == "Boost")
		end
	end)
end

return ProximityService
