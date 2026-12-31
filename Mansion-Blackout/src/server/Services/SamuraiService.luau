--!strict
-- The Great Samurai's kit, all of it decided here: armour that stops one hit, a Charging Slash, three caltrops
-- and, for whoever finished the Black Sword Quest, a Black Slash. TauntService lets the requests in and tells the
-- player; the numbers are Config's and the rules SamuraiRules'.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local FloorRules = require(ReplicatedStorage.Shared.FloorRules)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local SamuraiRules = require(ReplicatedStorage.Shared.SamuraiRules)
local WeaponRules = require(ReplicatedStorage.Shared.WeaponRules)
local ActorService = require(script.Parent.ActorService)
local BurstService = require(script.Parent.BurstService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local ProfileService = require(script.Parent.ProfileService)
local ProximityService = require(script.Parent.ProximityService)
local Settings = require(script.Parent.Settings)

local SamuraiService = {}

type Actor = ActorService.Actor
type Warrior = { actor: Actor, kit: SamuraiRules.Kit }
type Trap = { id: number, owner: Actor, at: Vector3, untilAt: number }
export type Hooks = {
	cue: (data: any) -> (), -- everybody who sees the normal world
	toBeast: (data: any) -> (),
	publish: (key: string, note: string?) -> (),
	watchers: () -> { Player }, -- everybody watching, whoever they look through
}

local config = Settings.values
local round: any
local hooks: Hooks
local warriors: { [string]: Warrior } = {}
local traps: { Trap } = {}
local trapCount = 0
local generation = 0 -- a new one every round: whatever was on its way in the last one is over
local lastBeast: Vector3? = nil

local STRIDE = 8 -- farther than the Beast can go between two looks

local function wear(warrior: Warrior, state: string?)
	local body = ActorService.character(warrior.actor)
	if body then
		body:SetAttribute("Samurai", state) -- clients draw the armour from this
	end
end

function SamuraiService.grant(actor: Actor)
	local warrior: Warrior = { actor = actor, kit = SamuraiRules.new() }
	warriors[actor.key] = warrior
	wear(warrior, "Intact")
end

local function unlocked(actor: Actor): boolean
	return actor.player ~= nil and ProfileService.hasBlackSword(actor.player)
end

-- What its own player is shown.
function SamuraiService.view(key: string): any
	local warrior = warriors[key]
	if not warrior then
		return nil
	end
	local kit, sword = warrior.kit, unlocked(warrior.actor)
	return {
		armor = kit.armor,
		slash = kit.slash,
		caltrops = kit.caltrops,
		black = kit.black,
		sword = sword,
		met = SamuraiRules.met(kit),
		ready = SamuraiRules.blackReady(kit, sword),
	}
end

-- A confirmed hit that no shield stopped. True when the armour takes it.
function SamuraiService.guard(key: string, attack: string?, now: number): boolean
	local warrior = warriors[key]
	if not warrior then
		return false
	end
	local stopped, cracked = SamuraiRules.guard(warrior.kit, attack, now, config.ArmorContactSeconds)
	if cracked then
		wear(warrior, "Cracked")
		hooks.publish(key, "Your armour took the hit. The next one gets through.")
		hooks.cue({ kind = "Crack", key = key })
		hooks.toBeast({ kind = "Blocked" })
	end
	return stopped
end

-- Tells both sides how the Beast is doing now. The round may be over because of it.
local function struck(by: string?, roundId: string)
	local health = round.beastHealth()
	hooks.cue({ kind = "Struck", by = by, health = health, roundId = roundId })
	hooks.toBeast({ kind = "Hurt", health = health, roundId = roundId })
end

local function clearLine(from: Vector3, to: Vector3): boolean
	local params = ActorService.worldParams()
	for _, height in { 0, 1.5 } do
		if workspace:Raycast(from, to + Vector3.new(0, height, 0) - from, params) == nil then
			return true
		end
	end
	return false
end

-- ---------------------------------------------------------------- Charging Slash

-- Is this hit one for the Black Sword Quest? Asked at the moment it lands, with the circle everybody else is
-- judged by.
local function counts(actor: Actor, at: Vector3, beastAt: Vector3): boolean
	local others: { SamuraiRules.Witness } = {}
	for _, hider in round.activeHiders() :: { Actor } do
		local root = ActorService.root(hider)
		if hider ~= actor and root then
			table.insert(others, {
				human = hider.player ~= nil,
				inside = (ProximityService.judge(beastAt, root.Position)) > 0,
			})
		end
	end
	return SamuraiRules.counts(
		round.isQualifying(),
		actor.player ~= nil,
		(ProximityService.judge(beastAt, at)) > 0,
		others
	)
end

function SamuraiService.slash(actor: Actor, context: any, revision: number)
	local warrior, root = warriors[actor.key], ActorService.root(actor)
	if
		not warrior
		or not root
		or warrior.kit.slash
		or MovementService.isFrozen(actor.key)
		or MovementService.isGliding(actor.key)
	then
		return
	end
	local direction, reach, note = BurstService.room(actor, config.SlashDistance)
	if not direction then
		hooks.publish(actor.key, note)
		return
	end
	warrior.kit.slash = true -- used now, hit or miss
	if reach > 0.5 then
		MovementService.glide(actor.key, direction, reach, config.SlashSeconds * reach / config.SlashDistance)
	end
	hooks.publish(actor.key)
	hooks.cue({
		kind = "Slash",
		key = actor.key,
		from = root.Position,
		to = root.Position + direction * reach,
	})
	local token, stop = generation, context.now + config.SlashSeconds
	task.spawn(function()
		repeat
			RunService.Heartbeat:Wait()
			local beast = round.hunter()
			local mine, theirs = ActorService.root(actor), beast and ActorService.root(beast)
			if
				token ~= generation
				or not beast
				or not mine
				or not theirs
				or not round.mayAct(actor, context.roundId, revision, "Hider")
				or MovementService.isFrozen(actor.key)
			then
				return
			end
			local offset = theirs.Position - mine.Position
			if
				SamuraiRules.slashReaches(config, offset.X, offset.Y, offset.Z, direction.X, direction.Z)
				and clearLine(mine.Position, theirs.Position)
			then
				local point = counts(actor, mine.Position, theirs.Position)
				if round.wound(context.roundId, actor, config.SlashShare, true) then
					struck(actor.key, context.roundId)
					local player = actor.player
					if point and player then
						local key = actor.key
						ProfileService.questPoint(player.UserId, context.roundId, function()
							if token == generation then
								hooks.publish(key)
							end
						end)
					end
				end
				return -- one hit
			end
		until workspace:GetServerTimeNow() >= stop
	end)
end

-- ---------------------------------------------------------------- caltrops

local function tellTrap(player: Player, trap: Trap, state: string)
	NetworkService.send(NetNames.HazardState, player, {
		roundId = round.context().roundId,
		id = trap.id,
		at = trap.at,
		untilAt = trap.untilAt,
		state = state,
	})
end

-- Everybody sees these, the Beast too. They never say whose they are.
local function showTrap(trap: Trap, state: string)
	local told: { [Player]: boolean } = {}
	for _, actor in round.playing() :: { Actor } do
		local player = actor.player
		if player then
			told[player] = true
		end
	end
	for _, player in hooks.watchers() do
		told[player] = true
	end
	for player in told do
		tellTrap(player, trap, state)
	end
end

-- The places round this body where one can lie: on this very floor, in the house, with room round it, nothing
-- in between, off the stairs and clear of the way in.
local function places(root: BasePart): { SamuraiRules.Offset }
	local params, from = ActorService.worldParams(), root.Position
	local layout, floor = MapService.layout, MapService.floorAt(from)
	local under = workspace:Raycast(from, Vector3.new(0, -4.5, 0), params)
	local good: { SamuraiRules.Offset } = {}
	if not floor or not under or FloorRules.place(layout, from.X, from.Y, from.Z).stair then
		return good
	end
	local look = root.CFrame.LookVector
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = params.FilterDescendantsInstances
	local door = layout.seekerSpawn
	for _, offset in SamuraiRules.scatter(config, math.atan2(-look.X, -look.Z)) do
		local x, z = from.X + offset.x, from.Z + offset.z
		local hit =
			workspace:Raycast(Vector3.new(x, under.Position.Y + 1.5, z), Vector3.new(0, -2.1, 0), params)
		if
			hit
			and hit.Normal.Y > 0.95
			and math.abs(hit.Position.Y - under.Position.Y) < 0.6
			and (x - door.x) ^ 2 + (z - door.z) ^ 2 > 16
		then
			local at = hit.Position
			local place = FloorRules.place(layout, x, at.Y + FloorRules.ROOT, z)
			if
				place.floor == floor
				and not place.stair
				and workspace:Raycast(from, at + Vector3.new(0, 0.8, 0) - from, params) == nil
				and #workspace:GetPartBoundsInBox(
						CFrame.new(at + Vector3.new(0, 1.2, 0)),
						Vector3.new(1.4, 1.6, 1.4),
						overlap
					)
					== 0
			then
				table.insert(good, offset)
			end
		end
	end
	return good
end

function SamuraiService.caltrops(actor: Actor, context: any)
	local warrior, root = warriors[actor.key], ActorService.root(actor)
	if not warrior or not root or warrior.kit.caltrops or MovementService.isFrozen(actor.key) then
		return
	end
	local chosen = SamuraiRules.pick(config, places(root))
	if not chosen then
		hooks.publish(actor.key, "No room for three caltrops here.") -- costs nothing
		return
	end
	warrior.kit.caltrops = true
	local params = ActorService.worldParams()
	for _, offset in chosen do
		local x, z = root.Position.X + offset.x, root.Position.Z + offset.z
		local hit = workspace:Raycast(Vector3.new(x, root.Position.Y - 1, z), Vector3.new(0, -4, 0), params)
		trapCount += 1
		local trap = {
			id = trapCount,
			owner = actor,
			at = if hit then hit.Position else Vector3.new(x, root.Position.Y - 3, z),
			untilAt = math.min(context.now + config.CaltropSeconds, context.deadline),
		}
		table.insert(traps, trap)
		showTrap(trap, "Placed")
	end
	hooks.publish(actor.key)
	hooks.cue({ kind = "Scatter", key = actor.key })
end

local function stepTraps()
	local beast = round.hunter()
	local root = beast and ActorService.root(beast)
	local before = lastBeast
	lastBeast = if root then root.Position else nil
	if #traps == 0 then
		return
	end
	local context, token = round.context(), generation
	for _, trap in table.clone(traps) do
		local owner = round.participant(trap.owner)
		local over = context.now >= trap.untilAt or not owner or owner.left
		local hit = false
		if not over and beast and root then
			local at, from = root.Position, before or root.Position
			hit = math.abs(at.Y - FloorRules.ROOT - trap.at.Y) < 2
				and not MovementService.isGliding(beast.key)
				and SamuraiRules.trod(
					config.CaltropRadius,
					trap.at.X,
					trap.at.Z,
					from.X,
					from.Z,
					at.X,
					at.Z,
					STRIDE
				)
				and workspace:Raycast(
						at,
						trap.at + Vector3.new(0, 0.8, 0) - at,
						ActorService.worldParams()
					)
					== nil
		end
		if over or hit then
			local index = table.find(traps, trap)
			if index then
				table.remove(traps, index)
			end
			showTrap(trap, if hit then "Sprung" else "Gone")
		end
		if hit and beast and round.wound(context.roundId, trap.owner, config.CaltropShare, false) then
			MovementService.slow(
				beast.key,
				"Caltrops",
				config.CaltropSlow,
				context.now + config.CaltropSlowSeconds
			)
			struck(nil, context.roundId)
			if token ~= generation then
				return -- that was the end of the round
			end
		end
	end
end

function SamuraiService.trapCount(): number
	return #traps
end

function SamuraiService.traps(): { Trap }
	return traps
end

-- ---------------------------------------------------------------- Black Slash

function SamuraiService.black(actor: Actor, context: any, revision: number, payload: any)
	local warrior, root = warriors[actor.key], ActorService.root(actor)
	local aim = if type(payload) == "table" then payload.aim else nil
	if
		not warrior
		or not root
		or typeof(aim) ~= "Vector3"
		or not SamuraiRules.blackReady(warrior.kit, unlocked(actor))
		or MovementService.isFrozen(actor.key)
		or MovementService.isGliding(actor.key)
	then
		return
	end
	local x, y, z = WeaponRules.normalizeAim(aim.X, aim.Y, aim.Z)
	if not (x and y and z) then
		return
	end
	local direction = Vector3.new(x, math.clamp(y, -0.5, 0.5), z).Unit
	warrior.kit.black = true
	hooks.publish(actor.key)
	hooks.cue({ kind = "BlackDraw", key = actor.key })
	local token = generation
	task.delay(config.BlackDrawSeconds, function()
		local body = ActorService.root(actor)
		if
			token ~= generation
			or not body
			or not round.mayAct(actor, context.roundId, revision, "Hider")
			or MovementService.isFrozen(actor.key)
		then
			return
		end
		-- Fixed from here on: where it starts, which way it goes, and the first solid thing it meets.
		local from = body.Position + Vector3.new(0, 0.5, 0)
		local hit = workspace:Raycast(from, direction * config.BlackRange, ActorService.worldParams())
		local range = if hit then hit.Distance else config.BlackRange
		hooks.cue({ kind = "BlackSlash", key = actor.key, from = from, direction = direction, range = range })
		local began, last = workspace:GetServerTimeNow(), 0
		repeat
			RunService.Heartbeat:Wait()
			local beast = round.hunter()
			local theirs = beast and ActorService.root(beast)
			local now = round.context()
			if token ~= generation or not beast or not theirs or now.phase ~= "HuntPhase" then
				return
			end
			local at = math.min(range, (workspace:GetServerTimeNow() - began) * config.BlackSpeed)
			-- The nearest the blade came to them on this stretch.
			local offset = theirs.Position - from
			local along = math.clamp(offset:Dot(direction), last, at)
			local point = from + direction * along
			local gap = theirs.Position - point
			if
				math.sqrt(gap.X ^ 2 + gap.Z ^ 2) <= config.BlackRadius
				and math.abs(gap.Y) <= config.BlackVertical
				and clearLine(point, theirs.Position)
			then
				MovementService.slow(
					beast.key,
					"BlackSlash",
					config.BlackSlow,
					now.now + config.BlackSlowSeconds
				)
				hooks.cue({ kind = "BlackHit", key = actor.key, at = theirs.Position })
				hooks.toBeast({ kind = "Slowed", seconds = config.BlackSlowSeconds })
				return
			end
			last = at
		until last >= range
	end)
end

-- ---------------------------------------------------------------- the round

-- For somebody who asked for everything again.
function SamuraiService.resend(player: Player)
	for _, trap in traps do
		tellTrap(player, trap, "Placed")
	end
end

function SamuraiService.clear()
	generation += 1
	for _, trap in traps do
		showTrap(trap, "Gone")
	end
	for _, warrior in warriors do
		wear(warrior, nil)
	end
	warriors, traps, lastBeast = {}, {}, nil
end

function SamuraiService.start(roundService: any, given: Hooks)
	round, hooks = roundService, given
	RunService.Heartbeat:Connect(stepTraps)
end

return SamuraiService
