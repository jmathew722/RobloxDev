--!strict
-- Works out where a Hider's Dash may go: what lies along the way, what of it may be crossed, and where there is
-- floor to stand on. DashRules decides; MovementService does the carrying.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DashRules = require(ReplicatedStorage.Shared.DashRules)
local ActorService = require(script.Parent.ActorService)
local MapService = require(script.Parent.MapService)
local MovementService = require(script.Parent.MovementService)
local Settings = require(script.Parent.Settings)

local BurstService = {}

type Actor = ActorService.Actor

local config = Settings.values
local STEP = 0.6 -- anything lower is walked over
local TALL = 4.9 -- of a figure
local LEAVING = 0.6 -- something touched at the start is ignored if it is behind by then

-- Neighbouring panels of one wall are one wall to somebody passing through it.
local function keyOf(part: BasePart): string?
	local id = part:GetAttribute("BreakableGroupId")
	if type(id) ~= "string" then
		return nil
	end
	for _, panel in MapService.layout.panels do
		if panel.id == id then
			return `{panel.floor}{panel.axis}{panel.line}`
		end
	end
	return id
end

local function footprint(part: BasePart): (DashRules.Rect, number, number)
	local at, half, frame = part.Position, part.Size / 2, part.CFrame
	local x, y, z = frame.RightVector, frame.UpVector, frame.LookVector
	local hx = math.abs(x.X) * half.X + math.abs(y.X) * half.Y + math.abs(z.X) * half.Z
	local hy = math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z
	local hz = math.abs(x.Z) * half.X + math.abs(y.Z) * half.Y + math.abs(z.Z) * half.Z
	return { x0 = at.X - hx, x1 = at.X + hx, z0 = at.Z - hz, z1 = at.Z + hz }, at.Y - hy, at.Y + hy
end

-- The height of the floor under someone standing on it, or nil in the air.
local function ground(actor: Actor, root: BasePart, params: RaycastParams): number?
	local humanoid = ActorService.humanoid(actor)
	if not humanoid then
		return nil
	end
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6
		then 3
		else humanoid.HipHeight + root.Size.Y / 2
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -legs - 0.7, 0), params)
	return if hit and hit.Normal.Y > 0.7 then hit.Position.Y else nil
end

local function spansFrom(
	root: BasePart,
	direction: Vector3,
	feet: number,
	params: RaycastParams,
	range: number
): { DashRules.Span }
	local spans: { DashRules.Span } = {}
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = params.FilterDescendantsInstances
	local middle = Vector3.new(root.Position.X, feet + TALL / 2, root.Position.Z) + direction * range / 2
	local lane = CFrame.lookAt(middle, middle + direction)
	for _, part in workspace:GetPartBoundsInBox(lane, Vector3.new(4, TALL, range + 4), overlap) do
		local rect, low, high = footprint(part)
		if not part.CanCollide or high <= feet + STEP or low >= feet + TALL then
			continue
		end
		local lo, hi = DashRules.overlap(root.Position.X, root.Position.Z, direction.X, direction.Z, rect)
		if lo and hi and (hi > LEAVING or lo > 0) then
			local key = keyOf(part)
			table.insert(spans, {
				lo = math.max(lo, 0.01),
				hi = hi,
				key = key or part.Name,
				hard = key == nil,
			})
		end
	end
	-- No floor there, or a floor at another height: that is as far as it goes.
	for at = 1, range do
		local point = root.Position + direction * at
		local under = workspace:Raycast(
			Vector3.new(point.X, feet + 0.5, point.Z),
			Vector3.new(0, -0.5 - STEP, 0),
			params
		)
		if not under then
			table.insert(spans, { lo = math.max(0.01, at - 1), hi = range + 1, key = "Edge", hard = true })
			break
		end
	end
	return spans
end

-- Which way this body looks and how far it can be carried there without going through anything at all. No
-- direction, and a reason, for somebody in the air.
function BurstService.room(actor: Actor, range: number): (Vector3?, number, string?)
	local root = ActorService.root(actor)
	if not root then
		return nil, 0, nil
	end
	local params = ActorService.worldParams()
	local feet = ground(actor, root, params)
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if not feet or flat.Magnitude < 0.1 then
		return nil, 0, "Stand on the floor first."
	end
	local direction = flat.Unit
	local spans = spansFrom(root, direction, feet, params, range)
	for _, span in spans do
		span.hard = true
	end
	return direction, (DashRules.route(spans, range)), nil
end

-- Starts the dash. nil, with a reason to show, if there is nowhere to go: that costs nothing.
function BurstService.go(actor: Actor): (Vector3?, Vector3?, string?)
	local root = ActorService.root(actor)
	if not root then
		return nil, nil, nil
	end
	local params = ActorService.worldParams()
	local feet = ground(actor, root, params)
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if not feet or flat.Magnitude < 0.1 then
		return nil, nil, "Stand on the floor first."
	end
	local direction = flat.Unit
	local reach, crossed =
		DashRules.route(spansFrom(root, direction, feet, params, config.BurstDistance), config.BurstDistance)
	if reach < 0.5 then
		return nil, nil, "No room to dash that way."
	end
	local from = root.Position
	MovementService.glide(
		actor.key,
		direction,
		reach,
		config.BurstSeconds * reach / config.BurstDistance,
		crossed
	)
	return from, from + direction * reach, nil
end

return BurstService
