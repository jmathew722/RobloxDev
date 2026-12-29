--!strict
-- The Beast's circle, checked ten times a second. Each Hider hears only about themselves; the Beast
-- hears only "someone", with no name, count or direction. The equipped circle class then acts:
--   Boost:  the Beast is faster while anyone is inside.
--   Freeze: whoever steps in from outside is held for a moment, then immune for a while.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local CircleRules = require(script.Parent.Parent.Logic.CircleRules)
local ProximityRules = require(script.Parent.Parent.Logic.ProximityRules)
local ActorService = require(script.Parent.ActorService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)

local ProximityService = {}

type Actor = ActorService.Actor

local config = Settings.values
local circle = "Boost"
local tiers: { [Actor]: number } = {}
local holds: { [string]: CircleRules.Hold } = {}
local beast: Actor? = nil
local someoneNear = false
local roundId = ""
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

function ProximityService.someoneNear(): boolean
	return someoneNear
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
	tiers, holds, beast, someoneNear = {}, {}, nil, false
end

-- Someone stopped being a Hider in the middle of the circle.
function ProximityService.forget(key: string)
	for actor, tier in tiers do
		if actor.key == key then
			if tier > 0 then
				tell(actor, 0)
			end
			tiers[actor] = nil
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
			local seen: { [Actor]: boolean } = {}
			for _, hider in round.activeHiders() :: { Actor } do
				local other = ActorService.root(hider)
				if not other then
					continue
				end
				seen[hider] = true
				local previous = tiers[hider] or 0
				local offset = other.Position - root.Position
				local tier = ProximityRules.tier(config, previous, offset.X, offset.Y, offset.Z)
				tiers[hider] = tier
				any = any or tier > 0
				if previous == 0 and tier > 0 and circle == "Freeze" then
					freeze(hider, context)
				end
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
					tiers[hider] = nil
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
