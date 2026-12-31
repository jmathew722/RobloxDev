--!strict
-- The Dead Zone at work: who stands in the Beast's circle, how long they have, and who is worn out. Each Hider
-- hears only about themselves, and the Beast hears nothing. The arithmetic is ZoneRules'.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ZoneRules = require(ReplicatedStorage.Shared.ZoneRules)
local ActorService = require(script.Parent.ActorService)
local MapService = require(script.Parent.MapService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)

local ZoneService = {}

type Actor = ActorService.Actor
type Worn = { key: string, at: number }

local config = Settings.values
local round: any
local cost = 0
local lives: { [string]: ZoneRules.Life } = {}
local told: { [string]: string } = {}

local function tell(actor: Actor, life: ZoneRules.Life, safe: boolean)
	local left = ZoneRules.hitsLeft(life.hp, cost)
	local text = `{left} {life.nextAt or 0} {safe}`
	if told[actor.key] ~= text then
		told[actor.key] = text
		NetworkService.send(NetNames.ZoneState, actor.player, {
			roundId = round.context().roundId,
			left = left,
			of = ZoneRules.hitsLeft(config.ZoneHealth, cost),
			nextAt = life.nextAt or 0,
			safe = safe,
		})
	end
end

-- Hands over everyone who ran out, in the order it happened; at the same moment they go together.
local function drain(worn: { Worn }, roundId: string)
	table.sort(worn, function(a: Worn, b: Worn)
		return a.at < b.at
	end)
	local index = 1
	while index <= #worn do
		local at, keys = worn[index].at, {}
		while index <= #worn and worn[index].at == at do
			table.insert(keys, worn[index].key)
			index += 1
		end
		round.drain(roundId, keys, at)
		for _, key in keys do
			if lives[key] then -- somebody else's rule held them back: one step short of the end
				lives[key].hp = cost
			end
		end
	end
end

-- Pays what fell due. With `before`, only what came earlier than that: a device goes off in between.
function ZoneService.step(before: number?)
	local context = round.context()
	if cost == 0 or context.phase ~= "HuntPhase" then
		return
	end
	local beast: Actor? = round.hunter()
	local centre = beast and ActorService.root(beast)
	local worn: { Worn } = {}
	for _, hider in round.activeHiders() :: { Actor } do
		local life = lives[hider.key]
		if not life then
			continue
		end
		local _hits, last
		if before then
			_hits, last = ZoneRules.settle(life, before, cost, context.deadline)
		else
			local root = ActorService.root(hider)
			local inside = false
			if centre and root then
				local offset = root.Position - centre.Position
				inside = ZoneRules.inside(
					config,
					offset.X,
					offset.Z,
					MapService.connected(centre.Position, root.Position)
				)
			end
			local safe = inside and round.isShielded(hider, context.now)
			_hits, last = ZoneRules.advance(life, context.now, inside and not safe, cost, context.deadline)
			tell(hider, life, safe)
		end
		if life.hp == 0 and last then
			table.insert(worn, { key = hider.key, at = last })
		end
	end
	if #worn > 0 then
		drain(worn, context.roundId)
	end
end

-- Where the ring is, for bots that can see it.
function ZoneService.ring(): { at: Vector3, radius: number, floor: string, dueAt: number, planter: string? }?
	local beast: Actor? = if cost > 0 then round.hunter() else nil
	local root = beast and ActorService.root(beast)
	local floor = root and MapService.floorAt(root.Position)
	if not root or not floor then
		return nil
	end
	return {
		at = root.Position,
		radius = config.ProximityRadius,
		floor = floor,
		dueAt = math.huge,
		planter = nil :: string?,
	}
end

function ZoneService.life(key: string): ZoneRules.Life?
	return lives[key]
end

-- No longer a living Hider.
function ZoneService.forget(key: string)
	local actor = ActorService.get(key)
	if lives[key] and actor then
		NetworkService.send(
			NetNames.ZoneState,
			actor.player,
			{ roundId = round.context().roundId, left = 0, of = 0, nextAt = 0, safe = false }
		)
	end
	lives[key], told[key] = nil, nil
end

function ZoneService.resend(player: Player)
	told[ActorService.ofPlayer(player).key] = nil
end

function ZoneService.begin(hiders: { Actor }, step: number)
	ZoneService.clear()
	cost = step
	if step > 0 then
		for _, actor in hiders do
			lives[actor.key] = ZoneRules.new(config)
		end
	end
end

function ZoneService.clear()
	cost, lives, told = 0, {}, {}
end

function ZoneService.start(roundService: any)
	round = roundService
end

return ZoneService
