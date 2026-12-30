--!strict
-- Furniture on fire, from the server's mark on it. In the house: real flames and smoke while the piece chars.
-- In the Beast's view: the same fire drawn as soft balls. Only looks; the server takes the piece away.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BurnRules = require(ReplicatedStorage.Shared.BurnRules)
local Config = require(ReplicatedStorage.Shared.Config)
local Materials = require(ReplicatedStorage.Shared.Visuals.Materials)
local ClientState = require(script.Parent.Parent.ClientState)
local Theme = require(script.Parent.Parent.UI.Theme)
local FlameStream = require(script.Parent.FlameStream)
local VisionController = require(script.Parent.VisionController)

local BurnController = {}

type Fire = {
	mark: BasePart,
	parts: { [BasePart]: Color3 }, -- and the colour each had
	surfaces: { [BasePart]: string }, -- and its picture
	black: boolean, -- burnt far enough to show it in the wood itself
	centre: Vector3,
	size: Vector3,
	emitters: { ParticleEmitter },
	light: PointLight?,
	puffAt: number,
	charAt: number,
}

local CHAR = Color3.fromRGB(24, 19, 17)
local MOST_LIGHTS = 3
local fires: { [Instance]: Fire } = {}

function BurnController.count(): number
	local count = 0
	for _ in fires do
		count += 1
	end
	return count
end

local function emitter(parent: BasePart, smoke: boolean): ParticleEmitter
	local item = Instance.new("ParticleEmitter")
	item.Name = "Burning"
	item.Shape = Enum.ParticleEmitterShape.Box
	item.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	item.EmissionDirection = Enum.NormalId.Top
	item.Texture = if smoke
		then "rbxasset://textures/particles/smoke_main.dds"
		else "rbxasset://textures/particles/fire_main.dds"
	item.Color = if smoke
		then ColorSequence.new(Color3.fromRGB(70, 64, 62), Color3.fromRGB(30, 28, 30))
		else ColorSequence.new(Color3.fromRGB(255, 210, 120), Color3.fromRGB(210, 60, 20))
	item.LightEmission = if smoke then 0 else 0.8
	item.LightInfluence = if smoke then 0.6 else 0
	item.Size = if smoke then NumberSequence.new(1.2, 3.4) else NumberSequence.new(1.5, 0.2)
	item.Transparency = if smoke then NumberSequence.new(0.7, 1) else NumberSequence.new(0.2, 1)
	item.Lifetime = if smoke then NumberRange.new(0.9, 1.5) else NumberRange.new(0.35, 0.75)
	item.Speed = if smoke then NumberRange.new(3, 5) else NumberRange.new(3, 6)
	item.Rotation = NumberRange.new(0, 360)
	item.RotSpeed = NumberRange.new(-90, 90)
	item.Rate = (if smoke then 7 else 34) * (if Theme.reducedFlashes then 0.4 else 1)
	item.Parent = parent
	return item
end

local function put(mark: Instance)
	if fires[mark] or not mark:IsA("BasePart") or not mark:IsDescendantOf(workspace) then
		return
	end
	local id = mark:GetAttribute("BreakableGroupId")
	local parts: { [BasePart]: Color3 } = {}
	local surfaces: { [BasePart]: string } = {}
	local low: Vector3, high: Vector3 = mark.Position, mark.Position
	for _, part in if mark.Parent then mark.Parent:GetChildren() else {} do
		if part:IsA("BasePart") and part:GetAttribute("BreakableGroupId") == id then
			parts[part] = part.Color
			surfaces[part] = part.MaterialVariant
			local half: Vector3 = part.Size / 2
			low = low:Min(part.Position - half) :: Vector3
			high = high:Max(part.Position + half) :: Vector3
		end
	end
	local fire: Fire = {
		mark = mark,
		parts = parts,
		surfaces = surfaces,
		black = false,
		centre = (low + high) / 2,
		size = high - low,
		emitters = { emitter(mark, false), emitter(mark, true) },
		light = nil,
		puffAt = 0,
		charAt = 0,
	}
	if BurnController.count() < MOST_LIGHTS then
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 140, 60)
		light.Range, light.Brightness = 14, 1.4
		light.Parent = mark
		fire.light = light
	end
	fires[mark] = fire
end

-- The piece looks as it did: if it is gone, that is how it comes back next round.
local function out(mark: Instance)
	local fire = fires[mark]
	if not fire then
		return
	end
	fires[mark] = nil
	for _, item in fire.emitters do
		item:Destroy()
	end
	if fire.light then
		fire.light:Destroy()
	end
	for part, color in fire.parts do
		part.Color = color
		if fire.black then
			part.MaterialVariant = fire.surfaces[part]
		end
	end
end

-- Wood cracks into blocks once it is half gone.
local CHARRED = "prop.charred"
local function blacken(fire: Fire)
	fire.black = true
	for part in fire.parts do
		if part.Material.Name == Materials.BASE[CHARRED] and Materials.ready(CHARRED) then
			part.MaterialVariant = Materials.variantName(CHARRED)
		end
	end
end

local function step()
	local clock, now = os.clock(), ClientState.now()
	local dark = ClientState.viewingHunter()
	for mark, fire in fires do
		if not mark:IsDescendantOf(workspace) or not CollectionService:HasTag(mark, BurnRules.BURNING) then
			out(mark)
			continue
		end
		local ends = fire.mark:GetAttribute("BurnEndsAt")
		local left = if type(ends) == "number" then ends - now else 0
		if clock >= fire.charAt then
			fire.charAt = clock + 0.1
			local share = math.clamp(1 - left / Config.FlameBurnSeconds, 0, 1)
			if share > 0.45 and not fire.black then
				blacken(fire)
			end
			for part, color in fire.parts do
				part.Color = color:Lerp(CHAR, share * 0.95)
			end
		end
		if dark and clock >= fire.puffAt then
			fire.puffAt = clock + (if Theme.reducedFlashes then 0.12 else 0.05)
			local size = fire.size
			local from = fire.centre
				+ Vector3.new(
					(math.random() - 0.5) * size.X,
					(math.random() - 0.5) * size.Y,
					(math.random() - 0.5) * size.Z
				)
			FlameStream.puff(VisionController.world(), from, Vector3.new(0, 5, 0), 0.6, 1.3)
		end
	end
end

function BurnController.init()
	CollectionService:GetInstanceAddedSignal(BurnRules.BURNING):Connect(function(mark)
		task.defer(put, mark) -- its other parts and its number arrive with it
	end)
	CollectionService:GetInstanceRemovedSignal(BurnRules.BURNING):Connect(out)
	for _, mark in CollectionService:GetTagged(BurnRules.BURNING) do
		task.defer(put, mark)
	end
	RunService.RenderStepped:Connect(step)
end

return BurnController
