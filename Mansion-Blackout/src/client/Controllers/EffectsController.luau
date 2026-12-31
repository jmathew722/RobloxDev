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
local Quality = require(script.Parent.Parent.Quality)
local Theme = require(script.Parent.Parent.UI.Theme)
local BulletController = require(script.Parent.BulletController)
local FlameStream = require(script.Parent.FlameStream)
local ViewmodelController = require(script.Parent.ViewmodelController)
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

local FLAME_SPEED = 34
local FLAME_SPREAD = 22 -- degrees; each lick is wide enough to fill the rest of the real cone
local flameState = ""
local flameListeners: { (string) -> () } = {}
local burningAt = 0
local reach, reachAt = Config.FlameRange, 0
local sparks: ParticleEmitter
local smoke: ParticleEmitter
local core: ParticleEmitter -- the bright middle of the jet
local tongues: ParticleEmitter -- its torn, darker outside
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
	flames.LightEmission = 0.55
	flames.Brightness = 2.2
	flames.LightInfluence = 0
	flames.Size = NumberSequence.new(0.9, 5)
	flames.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.75, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	flames.Speed = NumberRange.new(FLAME_SPEED * 0.85, FLAME_SPEED)
	flames.SpreadAngle = Vector2.new(FLAME_SPREAD, FLAME_SPREAD)
	flames.Rotation = NumberRange.new(0, 360)
	flames.RotSpeed = NumberRange.new(-120, 120)
	flames.Enabled = false
	flames.Parent = jet
	core = flames:Clone()
	core.Name = "Core"
	core.Color = ColorSequence.new(Color3.fromRGB(255, 244, 200), Color3.fromRGB(255, 150, 50))
	core.LightEmission = 0.9
	core.Size = NumberSequence.new(0.8, 2.6)
	core.SpreadAngle = Vector2.new(FLAME_SPREAD * 0.35, FLAME_SPREAD * 0.35)
	core.Parent = jet
	tongues = flames:Clone()
	tongues.Name = "Tongues"
	tongues.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 150, 50)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(206, 62, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 24, 22)),
	})
	tongues.LightEmission = 0.3
	tongues.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.6, 3.4, 0.8),
		NumberSequenceKeypoint.new(1, 4.6, 1.2),
	})
	tongues.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(0.4, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	tongues.RotSpeed = NumberRange.new(-260, 260)
	tongues.Parent = jet
	sparks = flames:Clone()
	sparks.Name = "Sparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 232, 160), Color3.fromRGB(255, 120, 40))
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.4, 0)
	sparks.Transparency = NumberSequence.new(0, 1)
	sparks.Parent = jet
	smoke = flames:Clone()
	smoke.Name = "Smoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.fromRGB(90, 70, 60), Color3.fromRGB(34, 32, 34))
	smoke.LightEmission, smoke.LightInfluence = 0, 0.5
	smoke.Size = NumberSequence.new(0.6, 5)
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.6, 0.8),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Parent = jet
	chargeLight = Instance.new("PointLight")
	chargeLight.Color = Color3.fromRGB(255, 160, 70)
	chargeLight.Range = 16
	chargeLight.Brightness = 0
	chargeLight.Parent = jet
end

local function pour(on: boolean)
	local share = if Theme.reducedFlashes then 0.35 else 1
	flames.Enabled, core.Enabled, sparks.Enabled, smoke.Enabled = on, on, on, on
	tongues.Enabled, tongues.Rate = on and Quality.level() ~= "Low", 70 * share
	flames.Rate, core.Rate, sparks.Rate, smoke.Rate = 190 * share, 90 * share, 40 * share, 14 * share
end

-- Follows what the Beast is doing. The normal world gets particles; the Beast's own view gets the same fire
-- drawn its own way. Never both on one screen.
local function drawFlame(dt: number)
	local s = ClientState.snapshot
	local character = if s.phase == "HuntPhase" then Actors.character(s.hunterKey) else nil
	local action = character and character:GetAttribute("BeastAction")
	local state = if type(action) == "string" then action else ""
	if state ~= flameState then
		flameState = state
		burningAt = os.clock()
		reachAt = 0
		tellFlame(state)
	end
	FlameStream.step()
	local model = character and character:FindFirstChild("Flamethrower")
	local nozzle = model and model:FindFirstChild("Nozzle")
	local lit = state == "Charging" or state == "Firing"
	if not character or not nozzle or not nozzle:IsA("BasePart") or not lit then
		if jet.Parent then
			pour(false)
			chargeLight.Brightness = 0
			jet.Parent = nil
		end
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
	local burning = state == "Firing"
	if burning and clock >= reachAt then
		-- The fire you see stops at whatever stops the real one, and like the real one not at anybody: a gap in
		-- it would tell the Beast that somebody stands there. The real one starts at the head.
		reachAt = clock + 0.08
		local head = character:FindFirstChild("Head")
		local from = if head and head:IsA("BasePart") then head.Position else nozzle.Position
		local hit = workspace:Raycast(from, direction * Config.FlameRange, Actors.worldParams())
		reach = if hit then hit.Distance else Config.FlameRange
	end
	if burning and clock - burningAt >= 0.3 then
		burningAt = clock
		tellFlame("Burning")
	end
	if restricted then
		if jet.Parent then
			pour(false)
			jet.Parent = nil
		end
		if burning and camera then
			FlameStream.pour(
				VisionController.world(),
				ViewmodelController.muzzle(camera),
				direction,
				reach,
				FLAME_SPREAD,
				dt
			)
		end
		return
	end
	-- From the mouth of the weapon to where the real flame ends.
	local head = character:FindFirstChild("Head")
	local eye = if head and head:IsA("BasePart") then head.Position else nozzle.Position
	local stop = eye + direction * reach
	local along = stop - nozzle.Position
	jet.CFrame =
		CFrame.lookAt(nozzle.Position, if along.Magnitude > 0.5 then stop else nozzle.Position + direction)
	jet.Parent = workspace
	pour(burning)
	chargeLight.Brightness = if burning
		then 2.5
		else math.clamp((clock - burningAt) / Config.FlameChargeSeconds, 0, 1) * 1.6
	local life = NumberRange.new(math.max(0.08, along.Magnitude / FLAME_SPEED))
	flames.Lifetime, core.Lifetime, sparks.Lifetime, smoke.Lifetime = life, life, life, life
	tongues.Lifetime = life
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
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or (new.phase ~= "HuntPhase" and old.phase == "HuntPhase") then
			FlameStream.clear()
		end
		if new.phase ~= "HuntPhase" or new.status ~= "Active" then
			EffectsController.warningUntil, EffectsController.frozenUntil = 0, 0
			setTier(0)
		end
	end)
	RunService.RenderStepped:Connect(function(dt: number)
		-- The server repeats a live alert every second; silence means it is over.
		if tier > 0 and os.clock() - tierAt > 2.5 then
			setTier(0)
		end
		drawRing()
		drawFlame(dt)
	end)
end

return EffectsController
