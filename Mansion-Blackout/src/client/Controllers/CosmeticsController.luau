--!strict
-- The Beast's cloak hangs, trails and settles, its skin gives off a little, and its swings leave a streak. Only
-- on screens that see the Beast in the open; the Beast's own view and whoever shares it get none of it. Looks
-- only: nothing here is told to the server, and nothing waits for it.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ClientState = require(script.Parent.Parent.ClientState)
local Quality = require(script.Parent.Parent.Quality)
local SkinFx = require(script.Parent.Parent.SkinFx)
local Theme = require(script.Parent.Parent.UI.Theme)
local remote = require(script.Parent.Parent.Net)

local CosmeticsController = {}

local TAG = "BeastOutfit"
local FAR = 110 -- studs; past this a cloak is a few pixels
local EVERY = 1 / 30

type Hang = { weld: Weld, rest: CFrame, half: number, phase: number }
type Streak = { trail: Trail, ends: { Attachment }, on: Instance }
type Worn = {
	outfit: Model,
	body: Model,
	profile: SkinFx.Profile,
	hangs: { Hang },
	aura: ParticleEmitter?,
	sparks: ParticleEmitter?,
	streaks: { Streak },
	weapon: any,
	lean: number,
	crackleAt: number,
	arrivals: RBXScriptConnection,
}
local worn: { [Instance]: Worn } = {}
local swingUntil = 0

function CosmeticsController.count(): number
	local count = 0
	for _ in worn do
		count += 1
	end
	return count
end
CosmeticsController.worn = worn -- the Studio tests read this

local function dropStreaks(item: Worn)
	for _, streak in item.streaks do
		streak.trail:Destroy()
		for _, at in streak.ends do
			at:Destroy()
		end
	end
	table.clear(item.streaks)
	item.weapon = nil
end

local function drop(outfit: Instance)
	local item = worn[outfit]
	if not item then
		return
	end
	worn[outfit] = nil
	item.arrivals:Disconnect()
	dropStreaks(item)
	if item.sparks then
		item.sparks:Destroy()
	end
	for _, hang in item.hangs do
		if hang.weld.Parent then
			hang.weld.C0 = hang.rest
		end
	end
end

-- One piece of a costume. They reach a screen one after another, some of them after the costume itself.
local function notice(item: Worn, piece: Instance)
	if piece:IsA("ParticleEmitter") and piece.Name == "Aura" then
		item.aura = piece
		return
	end
	local cloth = piece.Parent
	if not piece:IsA("Weld") or piece.Name ~= "Hang" or not cloth or not cloth:IsA("BasePart") then
		return
	end
	table.insert(item.hangs, {
		weld = piece,
		rest = piece.C0,
		half = cloth.Size.Y / 2,
		phase = #item.hangs * 1.3,
	})
end

local function put(outfit: Instance)
	if worn[outfit] or not outfit:IsA("Model") or not outfit:IsDescendantOf(workspace) then
		return
	end
	local body = outfit.Parent
	if not body or not body:IsA("Model") then
		return
	end
	local item: Worn = {
		outfit = outfit,
		body = body,
		profile = SkinFx[tostring(outfit:GetAttribute("Skin"))] or SkinFx.Default,
		hangs = {},
		aura = nil,
		sparks = nil,
		streaks = {},
		weapon = nil,
		lean = 0,
		crackleAt = 0,
		arrivals = outfit.DescendantAdded:Connect(function(piece)
			local wearing = worn[outfit]
			if wearing then
				notice(wearing, piece)
			end
		end),
	}
	worn[outfit] = item
	for _, piece in outfit:GetDescendants() do
		notice(item, piece)
	end
end

local function streak(item: Worn, on: BasePart, low: Vector3, high: Vector3)
	local a, b, trail = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
	a.Name, b.Name, trail.Name = "StreakLow", "StreakHigh", "Streak"
	a.Position, b.Position = low, high
	trail.Attachment0, trail.Attachment1 = a, b
	trail.Color = item.profile.trail or ColorSequence.new(Theme.ivory)
	trail.Transparency = NumberSequence.new(0.55, 1)
	trail.LightEmission, trail.LightInfluence = 0.15, 1 -- lit by the room, not a lamp of its own
	trail.Lifetime = item.profile.seconds
	trail.Enabled = false
	a.Parent, b.Parent, trail.Parent = on, on, on
	table.insert(item.streaks, { trail = trail, ends = { a, b }, on = on })
end

-- The Scythe's head, or both fists. The other weapons have effects of their own.
local function streaks(item: Worn)
	local weapon = item.body:GetAttribute("BeastWeapon")
	local gone = #item.streaks > 0 and not item.streaks[1].on:IsDescendantOf(workspace)
	if weapon == item.weapon and not gone then
		return
	end
	dropStreaks(item)
	if weapon == "Scythe" then
		local model = item.body:FindFirstChild("Scythe")
		local head = model and model:FindFirstChild("Accent")
		if head and head:IsA("BasePart") then
			-- The stone in the head sits an eighth of a turn round from the line of the blade.
			local out = CFrame.Angles(0, -math.pi / 4, 0) * Vector3.xAxis
			streak(item, head, out * 0.6, out * 2.1)
		else
			return -- it has not arrived yet: look again
		end
	elseif weapon == "Fist" then
		for _, name in { "Left Arm", "Right Arm" } do
			local arm = item.body:FindFirstChild(name)
			if arm and arm:IsA("BasePart") then
				streak(item, arm, Vector3.new(0, -1, -0.3), Vector3.new(0, -0.7, 0.3))
			end
		end
	end
	item.weapon = weapon
end

local function sparks(item: Worn): ParticleEmitter
	local made = item.sparks
	if not made then
		made = Instance.new("ParticleEmitter")
		local fresh = made :: ParticleEmitter
		fresh.Name = "Crackle"
		fresh.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		fresh.Color = item.profile.trail or ColorSequence.new(Theme.electric)
		fresh.LightEmission = 0.4
		fresh.Rate = 0
		fresh.Lifetime = NumberRange.new(0.15, 0.35)
		fresh.Speed = NumberRange.new(3, 6)
		fresh.SpreadAngle = Vector2.new(180, 180)
		fresh.Size = NumberSequence.new(0.14, 0)
		local torso = item.body:FindFirstChild("Torso")
		fresh.Parent = torso or item.outfit
		item.sparks = fresh
	end
	return made :: ParticleEmitter
end

local function step(dt: number)
	local clock = os.clock()
	local blind = ClientState.viewingHunter()
	local level = Quality.level()
	local rich, calm = level ~= "Low" and not blind, Theme.reducedFlashes
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for outfit, item in worn do
		local root = item.body:FindFirstChild("HumanoidRootPart")
		if not outfit:IsDescendantOf(workspace) or not root or not root:IsA("BasePart") then
			drop(outfit)
			continue
		end
		local near = (root.Position - eye).Magnitude < FAR
		local lively = rich and near
		if item.aura then
			item.aura.Enabled = lively and item.profile.motes > 0
			item.aura.Rate = item.profile.motes
				* (if level == "High" then 1.8 else 1)
				* (if calm then 0.5 else 1)
		end
		if lively then
			streaks(item)
		elseif #item.streaks > 0 then
			dropStreaks(item)
		end
		for _, made in item.streaks do
			made.trail.Enabled = not calm and (item.weapon == "Fist" or clock < swingUntil)
		end
		if item.profile.crackle and lively and not calm and clock >= item.crackleAt then
			item.crackleAt = clock + 1.4 + math.random() * 1.4
			sparks(item):Emit(item.profile.crackle)
		end
		-- The cloak: a slow breath at rest, lifted behind by speed, never into the back it hangs on.
		local seen = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
		local lift = if near and not blind then math.clamp(-seen.Z * 0.016, 0, 0.42) else 0
		item.lean += (lift - item.lean) * (1 - math.exp(-dt * 6))
		for _, hang in item.hangs do
			local weld = hang.weld
			if not weld.Parent then
				continue
			elseif not lively then
				if weld.C0 ~= hang.rest then
					weld.C0 = hang.rest
				end
				continue
			end
			local pace = 1.5 + item.lean * 9
			local wave = math.sin(clock * pace + hang.phase) * (if calm then 0.4 else 1)
			local back = item.lean * (1 + hang.phase * 0.06) + 0.02 + wave * (0.018 + item.lean * 0.09)
			local top = CFrame.new(0, hang.half, 0)
			weld.C0 = hang.rest * top * CFrame.Angles(-math.max(back, 0), 0, wave * 0.014) * top:Inverse()
		end
	end
end

function CosmeticsController.init()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(function(outfit)
		task.defer(put, outfit)
	end)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(drop)
	for _, outfit in CollectionService:GetTagged(TAG) do
		task.defer(put, outfit)
	end
	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.roundId ~= ClientState.snapshot.roundId then
			return
		elseif data.kind == "Dash" then
			swingUntil = os.clock() + 0.55
		elseif data.kind == "SweepWindup" then
			swingUntil = os.clock() + data.seconds + 0.4
		end
	end)
	local owed = 0
	RunService.Heartbeat:Connect(function(dt)
		owed += dt
		if owed >= EVERY then
			step(math.min(owed, 0.1))
			owed = 0
		end
	end)
end

return CosmeticsController
