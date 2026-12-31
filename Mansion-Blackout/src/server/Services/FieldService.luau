--!strict
-- The devices Hiders leave on the floor. This keeps where they lie, tells those who may know, slows the
-- Beast inside a Self-Destruct field and sets everything off on time. What a blast means for the round is
-- the RoundMachine's to say; the numbers are FieldRules'.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local FieldRules = require(ReplicatedStorage.Shared.FieldRules)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ActorService = require(script.Parent.ActorService)
local DetectionService = require(script.Parent.DetectionService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)

local FieldService = {}

type Actor = ActorService.Actor
type Device = {
	id: number,
	kind: FieldRules.Kind,
	actor: Actor,
	body: Model?, -- the planter's figure then; another one means they started over
	at: Vector3, -- on the floor
	floor: string,
	roundId: string,
	warnAt: number,
	dueAt: number,
	shown: { [Player]: boolean },
	warned: boolean,
}

local REACH = 4.5 -- from the middle of a figure to the floor it stands on, with room for a stair
local STAND = "Stand on the floor first."

local config = Settings.values
local round: any
local hunterWatchers: () -> { Player }, everyWatcher: () -> { Player }
local devices: { Device } = {}
local masks: { [string]: FieldRules.Mask } = {}
local versions = 0
local serial = 0
local stepping = false

local function sourceOf(device: Device): string
	return `Bomb:{device.actor.key}`
end

-- Where somebody stands, if that is a place a device can lie: floor that nobody can break away.
local function site(actor: Actor): (Vector3?, string?)
	local root = ActorService.root(actor)
	if not root then
		return nil, nil
	end
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -REACH, 0), ActorService.worldParams())
	if not hit or hit.Normal.Y < 0.5 or hit.Instance:GetAttribute("BreakableGroupId") then
		return nil, nil
	end
	local floor = MapService.floorAt(root.Position)
	return if floor then hit.Position else nil, floor
end

-- Everyone looking on, with the role whose knowledge they share.
local function audience(): { [Player]: string }
	local list: { [Player]: string } = {}
	for _, player in everyWatcher() do
		list[player] = "Hider"
	end
	for _, player in hunterWatchers() do
		list[player] = "Seeker"
	end
	for _, actor in round.playing() :: { Actor } do
		if actor.player then
			list[actor.player] = round.participant(actor).role
		end
	end
	return list
end

local function tell(player: Player, device: Device, state: string)
	NetworkService.send(NetNames.FieldState, player, {
		roundId = device.roundId,
		id = device.id,
		state = state,
		kind = device.kind,
		at = device.at,
		floor = device.floor,
		warnAt = device.warnAt,
		dueAt = device.dueAt,
		planter = if device.kind == "Bomb" then device.actor.key else nil,
	})
end

-- Takes one device away and with it everything it holds: the planter, the Beast's slow and the reveal.
local function remove(device: Device)
	local index = table.find(devices, device)
	if index then
		table.remove(devices, index)
	end
	if device.kind == "Bomb" then
		MovementService.plant(device.actor.key, false)
		local beast = round.hunter()
		if beast then
			MovementService.slow(beast.key, "Bomb")
		end
		if device.warned then
			DetectionService.revoke(sourceOf(device))
		end
	end
end

local function finish(device: Device, state: string)
	remove(device)
	for player in device.shown do
		if player.Parent then
			tell(player, device, state)
		end
	end
end

local function isInside(actor: Actor, device: Device): boolean
	local root = ActorService.root(actor)
	if not root then
		return false
	end
	local offset = root.Position - device.at
	return FieldRules.inside(
		offset.X,
		offset.Z,
		FieldRules.radius(config, device.kind),
		MapService.floorAt(root.Position),
		device.floor
	)
end

local function detonate(device: Device)
	-- Everything is read before anything changes.
	local caught: { string }, beastHit = {}, false
	for _, actor in round.playing() :: { Actor } do
		local result = FieldRules.blast(
			round.participant(actor).role,
			actor == device.actor,
			isInside(actor, device),
			round.isShielded(actor, device.dueAt)
		)
		if result == "BombDamage" then
			beastHit = true
		elseif result == "BlastCollateral" then
			table.insert(caught, actor.key)
		end
	end
	remove(device)
	local burst = round.blast(device.roundId, device.actor, caught, beastHit, device.dueAt)
	finish(device, if burst then "Burst" else "Fizzle")
end

local function dazzle(device: Device)
	for _, actor in round.playing() :: { Actor } do
		if isInside(actor, device) then
			local mask =
				FieldRules.mask(config, round.participant(actor).role, device.dueAt, masks[actor.key])
			if mask then
				masks[actor.key] = mask
				versions += 1
				if actor.player then
					NetworkService.send(NetNames.SenseState, actor.player, {
						roundId = device.roundId,
						version = versions,
						color = mask.color,
						untilAt = mask.untilAt,
					})
				end
			end
		end
	end
	finish(device, "Burst")
end

-- A bomb needs its planter alive, in the round and in the same body.
local function holds(device: Device): boolean
	local humanoid = ActorService.humanoid(device.actor)
	if not humanoid or humanoid.Health <= 0 or not round.isPlaying(device.actor) then
		return false
	end
	return round.participant(device.actor).role == "Hider"
		and ActorService.character(device.actor) == device.body
end

local function update()
	local context = round.context()
	if #devices == 0 or context.phase ~= "HuntPhase" then
		return
	end
	local now = context.now
	local queue = table.clone(devices)
	table.sort(queue, function(a: Device, b: Device)
		return if a.dueAt == b.dueAt then a.id < b.id else a.dueAt < b.dueAt
	end)
	for _, device in queue do
		-- An earlier one may have ended the round and taken the rest with it.
		if not table.find(devices, device) then
			continue
		elseif device.kind == "Bomb" and not holds(device) then
			finish(device, "Fizzle")
		elseif FieldRules.due(now, device.dueAt, context.deadline) then
			if device.kind == "Bomb" then
				detonate(device)
			else
				dazzle(device)
			end
		end
	end
	if #devices == 0 or now >= context.deadline then
		return
	end
	local beast = round.hunter()
	local people = audience()
	for _, device in devices do
		if device.kind == "Bomb" then
			if beast then
				MovementService.slow(
					beast.key,
					"Bomb",
					if isInside(beast, device) then config.BombSlow else nil
				)
			end
			if not device.warned and now >= device.warnAt then
				device.warned = true
				DetectionService.grant(beast, sourceOf(device), { device.actor }, context, device.dueAt)
			end
		end
		for player, role in people do
			if not device.shown[player] and FieldRules.sees(role, now, device.warnAt) then
				device.shown[player] = true
				tell(player, device, "Placed")
			end
		end
	end
end

-- Sets off whatever is due and brings the rest up to date. The round asks for this before it judges
-- anything else, so it must never start over inside itself.
function FieldService.step()
	if stepping then
		return
	end
	stepping = true
	local ok, problem = pcall(update)
	stepping = false
	if not ok then
		warn(`[Fields] {problem}`)
	end
end

-- Puts a device on the floor there and starts its fuse. Says what to know about it.
local function put(actor: Actor, kind: FieldRules.Kind, at: Vector3, floor: string): string?
	local context = round.context()
	serial += 1
	local dueAt = context.now + FieldRules.fuse(config, kind)
	table.insert(devices, {
		id = serial,
		kind = kind,
		actor = actor,
		body = ActorService.character(actor),
		at = at,
		floor = floor,
		roundId = context.roundId,
		warnAt = FieldRules.warnAt(config, kind, context.now),
		dueAt = dueAt,
		shown = {},
		warned = false,
	})
	if kind == "Bomb" then
		MovementService.plant(actor.key, true)
	end
	FieldService.step()
	return if dueAt >= context.deadline then "The round ends before it goes off." else nil
end

-- Leaves a Self-Destruct where this Hider stands. `claim` takes the use, and only once the place is good. Says
-- why not, or what to know.
function FieldService.place(actor: Actor, claim: () -> boolean): (boolean, string?)
	local at, floor = site(actor)
	if not at or not floor then
		return false, STAND
	elseif not claim() then
		return false, nil
	end
	return true, put(actor, "Bomb", at, floor)
end

-- A thrown Flashbang came down here. False if that is nowhere in the house.
function FieldService.land(actor: Actor, at: Vector3): (boolean, string?)
	local floor = MapService.floorAt(at + Vector3.new(0, 3, 0))
	if not floor then
		return false, nil
	end
	return true, put(actor, "Flash", at, floor)
end

-- Someone left the round. Their bomb dies with them; a flash already on the floor still goes off.
function FieldService.out(key: string)
	masks[key] = nil
	for _, device in table.clone(devices) do
		if device.kind == "Bomb" and device.actor.key == key then
			finish(device, "Fizzle")
		end
	end
end

function FieldService.clear()
	for _, device in table.clone(devices) do
		remove(device)
	end
	devices, masks = {}, {}
end

-- When this Hider's own bomb goes off, or nil if they have none lying armed.
function FieldService.plantedUntil(key: string): number?
	for _, device in devices do
		if device.kind == "Bomb" and device.actor.key == key then
			return device.dueAt
		end
	end
	return nil
end

-- When the next device goes off, if any is lying armed.
function FieldService.nextDue(): number?
	local soonest: number? = nil
	for _, device in devices do
		if not soonest or device.dueAt < soonest then
			soonest = device.dueAt
		end
	end
	return soonest
end

function FieldService.isMasked(key: string, now: number): boolean
	return FieldRules.masked(masks[key], now)
end

export type Threat = { at: Vector3, radius: number, floor: string, dueAt: number, planter: string? }

-- The fields somebody of this role may know of now, for the bots.
function FieldService.threats(role: string, now: number): { Threat }
	local list = {}
	for _, device in devices do
		if FieldRules.sees(role, now, device.warnAt) then
			table.insert(list, {
				at = device.at,
				radius = FieldRules.radius(config, device.kind),
				floor = device.floor,
				dueAt = device.dueAt,
				planter = if device.kind == "Bomb" then device.actor.key else nil,
			})
		end
	end
	return list
end

-- A client that asked for everything again learns of the same devices, and of what is left on its eyes.
function FieldService.resend(player: Player)
	for _, device in devices do
		device.shown[player] = nil
	end
	local mask = masks[ActorService.ofPlayer(player).key]
	if mask then
		versions += 1
		NetworkService.send(NetNames.SenseState, player, {
			roundId = round.context().roundId,
			version = versions,
			color = mask.color,
			untilAt = mask.untilAt,
		})
	end
end

function FieldService.start(roundService: any, spectators: () -> { Player }, beastWatchers: () -> { Player })
	round, everyWatcher, hunterWatchers = roundService, spectators, beastWatchers
	RunService.Heartbeat:Connect(function()
		round.due() -- in turn with the Dead Zone
	end)
	Players.PlayerRemoving:Connect(function(player)
		for _, device in devices do
			device.shown[player] = nil
		end
	end)
end

return FieldService
