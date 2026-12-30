--!strict
-- The Dead Zone as players see it. Everyone in the round sees the ring round the Beast, all the time and
-- whoever is in it. Only the Hider being worn down sees how many seconds they have left.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local NetNames = require(Shared.NetNames)
local Types = require(Shared.Types)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Rings = require(script.Parent.Parent.Rings)
local VisionController = require(script.Parent.VisionController)

local ZoneController = {}

local CRIMSON, PALE, WHITE = Color3.fromRGB(158, 44, 58), Color3.fromRGB(236, 214, 206), Color3.new(1, 1, 1)

type Look = { rings: { Rings.Ring }, at: Vector3?, parent: Instance?, marks: number }

local state: Types.ZoneState? = nil
local folder: Folder
local world: Look? = nil -- as Hiders see it
local sight: Look? = nil -- as the Beast sees it

-- `marks` short strokes point inwards: seven or four, as many as the seconds a fresh Hider has.
local function build(marks: number, restricted: boolean): Look
	local radius = Config.ProximityRadius
	local rings = if restricted
		then { Rings.new(radius, 56, 0.98, WHITE, 0.16), Rings.new(radius - 0.9, 56, 0.98, WHITE, 0.16) }
		else { Rings.new(radius, 56, 0.96, CRIMSON, 0.5), Rings.new(radius - 0.9, 56, 0.4, PALE, 0.14) }
	local strokes = Rings.new(radius - 2.1, marks, 1, if restricted then WHITE else PALE, 1.5)
	for _, item in strokes.parts do
		item.Size = Vector3.new(0.35, 0.08, 1.5)
	end
	table.insert(rings, strokes)
	return { rings = rings, at = nil, parent = nil, marks = marks }
end

local function show(look: Look?, at: Vector3?, parent: Instance)
	if not look then
		return
	end
	local wanted: Instance? = if at then parent else nil
	if wanted == look.parent and (not at or (look.at and (look.at - at).Magnitude < 0.05)) then
		return
	end
	look.at, look.parent = at, wanted
	for _, ring in look.rings do
		Rings.place(ring, at, 0, parent)
	end
end

local function drop(look: Look?)
	for _, ring in if look then look.rings else {} do
		Rings.destroy(ring)
	end
end

function ZoneController.isOn(): boolean
	local s = ClientState.snapshot
	return s.phase == "HuntPhase" and s.zoneStep > 0
end

local function draw()
	local s = ClientState.snapshot
	local root = if ZoneController.isOn() then Actors.root(s.hunterKey) else nil
	if root then
		local marks = math.ceil(Config.ZoneHealth / s.zoneStep)
		if not world or world.marks ~= marks then
			drop(world)
			drop(sight)
			world, sight = build(marks, false), build(marks, true)
		end
	end
	local at = if root then root.Position - Vector3.new(0, 2.8, 0) else nil
	local restricted = ClientState.viewingHunter()
	show(world, if restricted then nil else at, folder)
	show(sight, if restricted then at else nil, VisionController.world())
end

export type Gauge = { left: number, of: number, share: number, safe: boolean }

-- This player's own seconds, while the Dead Zone has touched them. nil when there is nothing to show.
function ZoneController.gauge(): Gauge?
	local s = ClientState.snapshot
	if
		not state
		or state.roundId ~= s.roundId
		or not ZoneController.isOn()
		or s.role ~= "Hider"
		or s.status ~= "Active"
		or state.of == 0
	then
		return nil
	end
	local running = state.nextAt > 0
	if not running and not state.safe and state.left == state.of then
		return nil
	end
	return {
		left = state.left,
		of = state.of,
		share = if running then math.clamp(1 - (state.nextAt - ClientState.now()), 0, 1) else 0,
		safe = state.safe,
	}
end

function ZoneController.init()
	folder = Instance.new("Folder")
	folder.Name = "DeadZone"
	folder.Parent = workspace
	remote(NetNames.ZoneState).OnClientEvent:Connect(function(new: Types.ZoneState)
		state = new
	end)
	RunService.RenderStepped:Connect(draw)
end

return ZoneController
