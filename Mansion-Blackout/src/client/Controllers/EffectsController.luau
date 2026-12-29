--!strict
-- What combat and the Hunter's circle look like, in both the normal world and the Hunter's view.
-- Also holds the latest proximity alert.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local VisionController = require(script.Parent.VisionController)

local EffectsController = {}

local SEGMENTS = 56
local worldRing: Folder
local viewRing: Folder
local tier, tierAt, sequence = 0, 0, 0
local tierListeners: { (number) -> () } = {}
EffectsController.frozenUntil = 0 -- server time; this player is held by the Freeze B Circle
EffectsController.warningUntil = 0 -- a room sweep is coming for this player

local function part(size: Vector3, color: Color3, material: Enum.Material): Part
	local item = Instance.new("Part")
	item.Anchored = true
	item.CanCollide = false
	item.CanQuery = false
	item.CanTouch = false
	item.CastShadow = false
	item.Material = material
	item.Color = color
	item.Size = size
	return item
end

local function flash(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	width: number,
	color: Color3,
	seconds: number
)
	local length = (to - from).Magnitude
	if length < 0.3 then
		return
	end
	local item = part(Vector3.new(width, width, length), color, Enum.Material.Neon)
	item.CFrame = CFrame.lookAt((from + to) / 2, to)
	item.Parent = parent
	task.delay(seconds, function()
		item:Destroy()
	end)
end

local function effectParent(): (Instance, Color3)
	if ClientState.viewingHunter() then
		return VisionController.world(), Color3.new(1, 1, 1)
	end
	return workspace, Color3.fromRGB(176, 140, 255)
end

local function buildRing(name: string, color: Color3, thickness: number): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	local radius = Config.ProximityRadius
	local length = 2 * math.pi * radius / SEGMENTS * 0.7
	for index = 1, SEGMENTS do
		local item = part(Vector3.new(length, 0.08, thickness), color, Enum.Material.Neon)
		item:SetAttribute("Angle", (index - 1) / SEGMENTS * 2 * math.pi)
		item.Parent = folder
	end
	return folder
end

local lastCentre: { [Folder]: Vector3 } = {}

local function place(ring: Folder, parent: Instance?, centre: Vector3?)
	if not parent or not centre then
		ring.Parent = nil
		return
	end
	if not lastCentre[ring] or (lastCentre[ring] - centre).Magnitude > 0.05 then
		lastCentre[ring] = centre
		for _, item in ring:GetChildren() do
			local angle = item:GetAttribute("Angle") :: number
			local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * Config.ProximityRadius;
			(item :: Part).CFrame = CFrame.lookAt(centre + offset, centre)
		end
	end
	ring.Parent = parent
end

local function drawRing()
	local s = ClientState.snapshot
	local root = if s.phase == "HuntPhase" then Actors.root(s.hunterKey) else nil
	local centre: Vector3? = nil
	if root then
		centre = root.Position - Vector3.new(0, 2.85, 0)
	end
	local restricted = ClientState.viewingHunter()
	place(viewRing, if restricted then VisionController.world() else nil, centre)
	place(worldRing, if restricted then nil else workspace, centre)
end

function EffectsController.tier(): number
	return tier
end

function EffectsController.onTier(listener: (number) -> ())
	table.insert(tierListeners, listener)
end

local function setTier(value: number)
	if value == tier then
		return
	end
	tier = value
	for _, listener in tierListeners do
		listener(value)
	end
end

-- The floor of a room about to be swept, outlined for as long as the windup.
local function markRoom(room: any, seconds: number)
	local parent, color = effectParent()
	local y = room.y + 0.25
	local corners = {
		Vector3.new(room.x0 + 0.8, y, room.z0 + 0.8),
		Vector3.new(room.x1 - 0.8, y, room.z0 + 0.8),
		Vector3.new(room.x1 - 0.8, y, room.z1 - 0.8),
		Vector3.new(room.x0 + 0.8, y, room.z1 - 0.8),
	}
	for index, corner in corners do
		local following = corners[index % 4 + 1]
		flash(parent, corner, following, 0.45, color, seconds)
		flash(parent, corner, corner:Lerp(following, 0.5) + Vector3.new(0, 4, 0), 0.2, color, seconds)
	end
end

local function slash(from: Vector3, facing: Vector3)
	local parent, color = effectParent()
	local base = CFrame.lookAt(from, from + facing * Vector3.new(1, 0, 1))
	local previous: Vector3? = nil
	for step = -5, 5 do
		local angle = math.rad(step * Config.MeleeArcDegrees / 10)
		local point = base:PointToWorldSpace(
			Vector3.new(math.sin(angle), -0.04 * step, -math.cos(angle)) * Config.MeleeRange * 0.75
		)
		if previous then
			flash(parent, previous, point, 0.22, color, 0.16)
		end
		previous = point
	end
end

-- Rubble where the Beast broke through. The pieces themselves are removed by the server.
local function rubble(at: Vector3)
	local parent, color = effectParent()
	local restricted = ClientState.viewingHunter()
	for _ = 1, if Theme.reducedFlashes then 5 else 14 do
		local size = math.random(3, 9) / 10
		local item = part(
			Vector3.new(size, size, size),
			if restricted then color else Color3.fromRGB(150, 135, 115),
			if restricted then Enum.Material.Neon else Enum.Material.Plaster
		)
		local start = at + Vector3.new(math.random(-20, 20), math.random(-20, 25), math.random(-20, 20)) / 10
		item.Position = start
		item.Parent = parent
		local fall = Vector3.new(math.random(-40, 40) / 10, 0, math.random(-40, 40) / 10)
		local began = os.clock()
		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function()
			local t = os.clock() - began
			if t > 0.7 then
				connection:Disconnect()
				item:Destroy()
				return
			end
			item.CFrame = CFrame.new(start + fall * t + Vector3.new(0, 4 * t - 14 * t * t, 0))
				* CFrame.Angles(t * 6, t * 4, 0)
		end)
	end
end

function EffectsController.init()
	worldRing = buildRing("HunterCircle", Color3.fromRGB(150, 70, 190), 0.3)
	viewRing = buildRing("HunterCircle", Color3.new(1, 1, 1), 0.14)

	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.roundId ~= ClientState.snapshot.roundId then
			return
		end
		if data.kind == "Shot" then
			local parent, color = effectParent()
			local from = data.from
			local camera = workspace.CurrentCamera
			if camera and ClientState.viewingHunter() then
				from = (camera.CFrame * CFrame.new(0.6, -0.6, -1.5)).Position
			end
			flash(parent, from, data.to, 0.14, color, 0.1)
		elseif data.kind == "Slash" then
			local root = Actors.root(ClientState.snapshot.hunterKey)
			if root then
				slash(data.from, root.CFrame.LookVector)
			end
		elseif data.kind == "SweepWindup" then
			markRoom(data.room, data.seconds)
			if ClientState.snapshot.role == "Hider" and ClientState.snapshot.status == "Active" then
				EffectsController.warningUntil = os.clock() + data.seconds
			end
		end
	end)
	remote(NetNames.DestructionDelta).OnClientEvent:Connect(function(data)
		if data.roundId == ClientState.snapshot.roundId then
			VisionController.breakGroups(data.groups)
			rubble(data.at)
		end
	end)
	remote(NetNames.FreezeState).OnClientEvent:Connect(function(data)
		if data.roundId == ClientState.snapshot.roundId then
			EffectsController.frozenUntil = data.frozenUntil
		end
	end)
	remote(NetNames.ProximityState).OnClientEvent:Connect(function(data)
		if data.roundId ~= ClientState.snapshot.roundId or data.sequence <= sequence then
			return
		end
		sequence, tierAt = data.sequence, os.clock()
		if ClientState.snapshot.phase == "HuntPhase" then
			setTier(data.tier)
		end
	end)
	ClientState.onChange(function(new)
		if new.phase ~= "HuntPhase" or new.status ~= "Active" then
			EffectsController.warningUntil, EffectsController.frozenUntil = 0, 0
			setTier(0)
		end
	end)
	RunService.RenderStepped:Connect(function()
		-- The server repeats a live alert every second; silence means it is over.
		if tier > 0 and os.clock() - tierAt > 2.5 then
			setTier(0)
		end
		drawRing()
	end)
end

return EffectsController
