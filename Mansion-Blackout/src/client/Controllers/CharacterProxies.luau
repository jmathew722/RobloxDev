--!strict
-- White-outlined figures that follow avatars. Used only for the scan reveal, in a layer with no
-- walls, so they show through everything until the reveal ends.
local Registry = require(script.Parent.VisionProxyRegistry)

local CharacterProxies = {}
CharacterProxies.__index = CharacterProxies

type Limb = { solid: Part, edges: { Part }, size: Vector3 }
type Figure = { model: Model, limbs: { [string]: Limb } }

-- The six blocks of the figure and the avatar parts (R15 first, then R6) that position them.
local LIMBS = {
	{ name = "Head", from = { "Head" }, to = { "Head" }, size = Vector3.new(1.2, 1.2, 1.2) },
	{
		name = "Torso",
		from = { "UpperTorso", "Torso" },
		to = { "LowerTorso", "Torso" },
		size = Vector3.new(1.9, 2, 1),
	},
	{
		name = "LeftArm",
		from = { "LeftUpperArm", "Left Arm" },
		to = { "LeftHand", "Left Arm" },
		size = Vector3.new(0.8, 2, 0.8),
	},
	{
		name = "RightArm",
		from = { "RightUpperArm", "Right Arm" },
		to = { "RightHand", "Right Arm" },
		size = Vector3.new(0.8, 2, 0.8),
	},
	{
		name = "LeftLeg",
		from = { "LeftUpperLeg", "Left Leg" },
		to = { "LeftFoot", "Left Leg" },
		size = Vector3.new(0.85, 1.7, 0.85),
	},
	{
		name = "RightLeg",
		from = { "RightUpperLeg", "Right Leg" },
		to = { "RightFoot", "Right Leg" },
		size = Vector3.new(0.85, 1.7, 0.85),
	},
}
local EDGE = 0.1
local WHITE = Color3.new(1, 1, 1)

function CharacterProxies.new(world: WorldModel)
	return setmetatable({ world = world, figures = {} :: { [Player]: Figure } }, CharacterProxies)
end
export type CharacterProxies = typeof(CharacterProxies.new(nil :: any))

-- Offsets of a box's twelve edges, in the same order as buildFigure creates them.
local function edgeOffsets(size: Vector3): { Vector3 }
	local h = size / 2
	local list = {}
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			table.insert(list, Vector3.new(0, a * h.Y, b * h.Z))
			table.insert(list, Vector3.new(a * h.X, 0, b * h.Z))
			table.insert(list, Vector3.new(a * h.X, b * h.Y, 0))
		end
	end
	return list
end

local function buildFigure(): Figure
	local model = Instance.new("Model")
	model.Name = "Figure"
	local limbs: { [string]: Limb } = {}
	for _, spec in LIMBS do
		local size = spec.size
		local solid = Registry.newPart(size, Vector3.zero, Color3.new())
		solid.Parent = model
		local edges = {}
		for index = 1, 12 do
			local axis = (index - 1) % 3
			local length = if axis == 0 then size.X elseif axis == 1 then size.Y else size.Z
			local edgeSize = if axis == 0
				then Vector3.new(length + EDGE, EDGE, EDGE)
				elseif axis == 1 then Vector3.new(EDGE, length + EDGE, EDGE)
				else Vector3.new(EDGE, EDGE, length + EDGE)
			edges[index] = Registry.newPart(edgeSize, Vector3.zero, WHITE)
			edges[index].Parent = model
		end
		limbs[spec.name] = { solid = solid, edges = edges, size = size }
	end
	return { model = model, limbs = limbs }
end

local function firstPart(character: Model, names: { string }): BasePart?
	for _, name in names do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

-- Matches the figures to the revealed players who are still alive.
function CharacterProxies.refresh(self: CharacterProxies, targets: { Player })
	local listed: { [Player]: boolean } = {}
	for _, player in targets do
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			listed[player] = true
			if not self.figures[player] then
				local figure = buildFigure()
				figure.model.Parent = self.world
				self.figures[player] = figure
			end
		end
	end
	for player, figure in self.figures do
		if not listed[player] then
			figure.model:Destroy()
			self.figures[player] = nil
		end
	end
end

-- Fast pass: follow the avatars. Runs every frame.
function CharacterProxies.move(self: CharacterProxies)
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	for player, figure in self.figures do
		local character = player.Character
		if not character then
			continue
		end
		for _, spec in LIMBS do
			local a, b = firstPart(character, spec.from), firstPart(character, spec.to)
			if not a or not b then
				continue
			end
			local limb = figure.limbs[spec.name]
			local frame = a.CFrame
			if a ~= b then
				-- Aim the block from the joint above to the end of the limb.
				local up = a.Position - b.Position
				if up.Magnitude > 0.05 then
					frame = CFrame.fromMatrix(
						(a.Position + b.Position) / 2,
						up.Unit:Cross(a.CFrame.LookVector * -1).Unit,
						up.Unit
					)
				end
			end
			table.insert(parts, limb.solid)
			table.insert(frames, frame)
			for index, offset in edgeOffsets(limb.size) do
				table.insert(parts, limb.edges[index])
				table.insert(frames, frame * CFrame.new(offset))
			end
		end
	end
	if #parts > 0 then
		self.world:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function CharacterProxies.clear(self: CharacterProxies)
	for _, figure in self.figures do
		figure.model:Destroy()
	end
	self.figures = {}
end

return CharacterProxies
