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
local BulletController = require(script.Parent.BulletController)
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
	-- The Dead Zone has a ring of its own.
	local root = if s.phase == "HuntPhase" and s.zoneStep == 0 then Actors.root(s.hunterKey) else nil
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

-- Streaks left along the path of a dash.
local function dashTrail(from: Vector3, to: Vector3)
	local parent, color = effectParent()
	local along = to - from
	if along.Magnitude < 0.5 then
		return
	end
	local side = along.Unit:Cross(Vector3.yAxis)
	for index = 1, if Theme.reducedFlashes then 2 else 6 do
		local offset = side * (math.random(-14, 14) / 10) + Vector3.new(0, math.random(-20, 18) / 10, 0)
		task.delay(index * 0.035, function()
			flash(parent, from + offset, to + offset * 0.6, 0.08, color, 0.22)
		end)
	end
end

-- ---------------------------------------------------------------- the flame

local FLAME_SPEED = 26
local flameState = ""
local flameListeners: { (string) -> () } = {}
local burningAt, streakAt = 0, 0
local jet: Part
local flames: ParticleEmitter
local chargeLight: PointLight

function EffectsController.flameState(): string
	return flameState
end

function EffectsController.onFlame(listener: (string) -> ())
	table.insert(flameListeners, listener)
end

local function tellFlame(state: string)
	for _, listener in flameListeners do
		listener(state)
	end
end

local function buildFlame()
	jet = part(Vector3.new(0.2, 0.2, 0.2), Color3.new(), Enum.Material.SmoothPlastic)
	jet.Name = "FlameJet"
	jet.Transparency = 1
	flames = Instance.new("ParticleEmitter")
	flames.EmissionDirection = Enum.NormalId.Front
	flames.Texture = "rbxasset://textures/particles/fire_main.dds"
	flames.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 226, 150)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 130, 40)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 30, 20)),
	})
	flames.LightEmission = 0.7
	flames.LightInfluence = 0
	flames.Size = NumberSequence.new(0.6, 3)
	flames.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(0.7, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	flames.Speed = NumberRange.new(FLAME_SPEED * 0.85, FLAME_SPEED)
	flames.SpreadAngle = Vector2.new(17, 17)
	flames.Rotation = NumberRange.new(0, 360)
	flames.RotSpeed = NumberRange.new(-120, 120)
	flames.Enabled = false
	flames.Parent = jet
	chargeLight = Instance.new("PointLight")
	chargeLight.Color = Color3.fromRGB(255, 160, 70)
	chargeLight.Range = 16
	chargeLight.Brightness = 0
	chargeLight.Parent = jet
end

-- Follows what the Beast is doing. The normal world gets fire; the Beast's own view gets white streaks.
local function drawFlame()
	local s = ClientState.snapshot
	local character = if s.phase == "HuntPhase" then Actors.character(s.hunterKey) else nil
	local action = character and character:GetAttribute("BeastAction")
	local state = if type(action) == "string" then action else ""
	if state ~= flameState then
		flameState = state
		burningAt = os.clock()
		tellFlame(state)
	end
	local model = character and character:FindFirstChild("Flamethrower")
	local nozzle = model and model:FindFirstChild("Nozzle")
	if not character or not nozzle or not nozzle:IsA("BasePart") or state == "" or state == "Recharging" then
		flames.Enabled = false
		chargeLight.Brightness = 0
		jet.Parent = nil
		return
	end
	local clock = os.clock()
	local restricted = ClientState.viewingHunter()
	local root = character:FindFirstChild("HumanoidRootPart")
	local aim = character:GetAttribute("BeastAim")
	local camera = workspace.CurrentCamera
	local direction = if ClientState.isSeeker() and camera
		then camera.CFrame.LookVector
		elseif state == "Firing" and typeof(aim) == "Vector3" then aim
		elseif root and root:IsA("BasePart") then root.CFrame.LookVector
		else Vector3.zAxis
	jet.CFrame = CFrame.lookAt(nozzle.Position, nozzle.Position + direction)
	jet.Parent = if restricted then nil else workspace
	local burning = state == "Firing"
	flames.Enabled = burning and not restricted
	flames.Rate = if Theme.reducedFlashes then 24 else 70
	chargeLight.Brightness = if burning then 2.5 else math.clamp((clock - burningAt) / 3, 0, 1) * 1.6
	if burning and not restricted then
		-- The fire you see stops at whatever stops the real one.
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { character }
		local hit = workspace:Raycast(nozzle.Position, direction * Config.FlameRange, params)
		local length = if hit then hit.Distance else Config.FlameRange
		flames.Lifetime = NumberRange.new(math.max(0.08, length / FLAME_SPEED))
	end
	if burning and clock - burningAt >= 0.3 then
		burningAt = clock
		tellFlame("Burning")
	end
	if
		burning
		and restricted
		and camera
		and clock - streakAt >= (if Theme.reducedFlashes then 0.16 else 0.06)
	then
		streakAt = clock
		local from = (camera.CFrame * CFrame.new(0.7, -0.7, -1.4)).Position
		local frame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
		for _ = 1, 3 do
			local angle = math.random() * 2 * math.pi
			local wide = math.tan(math.rad(math.random(0, 20)))
			local toward =
				frame:VectorToWorldSpace(Vector3.new(math.cos(angle) * wide, math.sin(angle) * wide, -1).Unit)
			flash(
				VisionController.world(),
				from + toward * 1.5,
				from + toward * math.random(6, 11),
				0.05,
				Color3.new(1, 1, 1),
				0.1
			)
		end
	end
end

-- Rubble where the Beast broke through. The pieces themselves are removed by the server.
local function rubble(at: Vector3, burnt: boolean)
	local parent, color = effectParent()
	local restricted = ClientState.viewingHunter()
	for _ = 1, if Theme.reducedFlashes then 5 else 14 do
		local size = math.random(3, 9) / 10
		local item = part(
			Vector3.new(size, size, size),
			if restricted
				then color
				elseif burnt then Color3.fromRGB(255, 130, 50)
				else Color3.fromRGB(150, 135, 115),
			if restricted or burnt then Enum.Material.Neon else Enum.Material.Plaster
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
			item.Transparency = t / 0.7
		end)
	end
end

function EffectsController.init()
	worldRing = buildRing("HunterCircle", Color3.fromRGB(150, 70, 190), 0.3)
	viewRing = buildRing("HunterCircle", Color3.new(1, 1, 1), 0.14)
	buildFlame()

	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.roundId ~= ClientState.snapshot.roundId then
			return
		end
		if data.kind == "Shot" then
			local parent, color = effectParent()
			local camera = workspace.CurrentCamera
			local shown = if camera and ClientState.viewingHunter()
				then (camera.CFrame * CFrame.new(0.6, -0.6, -1.5)).Position
				else nil
			BulletController.fire(data.id, data.from, data.direction, parent, color, shown)
		elseif data.kind == "ShotEnd" then
			BulletController.finish(data.id, data.at)
		elseif data.kind == "Dash" then
			dashTrail(data.from, data.to)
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
			rubble(data.at, data.cause == "Flame")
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
		drawFlame()
	end)
end

return EffectsController
