--!strict
-- Black solids and white edges for the Hunter's view, built once per map variant from MapLayout.
-- Solids hide what is behind them (real depth), edges are what the Seeker sees.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local BoxShape = require(Shared.BoxShape)
local Config = require(Shared.Config)
local MapLayout = require(Shared.MapLayout)

local Registry = {}
Registry.__index = Registry

type EdgeRecord =
	{ part: Part, position: Vector3, half: number, axis: string, level: number, hidden: boolean }
-- An edge that comes or goes when walls and furniture are broken.
type Conditional = { edge: EdgeRecord, group: string?, jamb: { string }? }
type Solid = { part: Part, position: Vector3, color: Color3, level: number }
type RoomProxy = { model: Model, edges: { EdgeRecord }, solids: { Solid }, shown: boolean }
type Gap = { axis: string, line: number, at: number, width: number }
type Portal = { room: string, door: Gap }

local LEVELS = 8 -- brightness steps between near (white) and the edge of sight (gone)
local EDGE_WIDTH = 0.13
-- What the house itself looks like to a Beast with Flash Step: dark, cool and flat, far below the Hiders' own
-- view. Everyone else's Beast sees these surfaces black.
local SHADES: { [string]: Color3 } = {
	slab = Color3.fromRGB(28, 32, 40),
	stair = Color3.fromRGB(44, 50, 62),
	wall = Color3.fromRGB(52, 59, 74),
	rail = Color3.fromRGB(62, 69, 84),
	prop = Color3.fromRGB(40, 45, 56),
}
local BLACK = Color3.new()

local function newPart(size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.Position = position
	part.Color = color
	return part
end
Registry.newPart = newPart

function Registry.new(world: WorldModel, range: number, variant: string)
	local layout = MapLayout.build(variant)
	local self = setmetatable({
		layout = layout,
		world = world,
		range = range,
		width = EDGE_WIDTH,
		clear = false,
		rooms = {} :: { [string]: RoomProxy },
		shell = {} :: { { part: Part, half: Vector3, shown: boolean, hidden: boolean, solid: Solid } },
		solids = {} :: { [string]: { any } }, -- by breakable group
		conditional = {} :: { Conditional },
		broken = {} :: { [string]: boolean },
		gaps = {} :: { [string]: { Portal } }, -- openings made this round
		portals = {} :: { [string]: { Portal } },
		lastRoom = nil :: string?,
	}, Registry)

	for _, room in layout.rooms do
		local model = Instance.new("Model")
		model.Name = room.id
		self.rooms[room.id] = { model = model, edges = {}, solids = {}, shown = false }
		self.portals[room.id] = {}
	end
	for _, door in layout.doors do
		table.insert(self.portals[door.a], { room = door.b, door = door })
		table.insert(self.portals[door.b], { room = door.a, door = door })
	end

	local built = 0
	local function breathe()
		built += 1
		if built % 1500 == 0 then
			task.wait()
		end
	end
	for _, box in layout.boxes do
		if box.kind ~= "trim" then
			local part =
				newPart(Vector3.new(box.sx, box.sy, box.sz), Vector3.new(box.x, box.y, box.z), Color3.new())
			BoxShape(part, box)
			local solid: Solid =
				{ part = part, position = part.Position, color = SHADES[box.kind] or SHADES.prop, level = 0 }
			if box.kind == "prop" and box.room then
				table.insert(self.rooms[box.room].solids, solid)
				local model = self.rooms[box.room].model
				part.Parent = model
				if box.group then
					self.solids[box.group] = self.solids[box.group] or {}
					table.insert(self.solids[box.group], { part = part, model = model })
				end
			else
				-- Walls, floors, stairs and rails belong to no single room, so they are culled by distance.
				local item =
					{ part = part, half = part.Size / 2, shown = false, hidden = false, solid = solid }
				table.insert(self.shell, item)
				if box.group then
					self.solids[box.group] = self.solids[box.group] or {}
					table.insert(self.solids[box.group], item)
				end
			end
			breathe()
		end
	end
	for _, edge in layout.edges do
		local w = EDGE_WIDTH
		local size = if edge.axis == "x"
			then Vector3.new(edge.length + w, w, w)
			elseif edge.axis == "y" then Vector3.new(w, edge.length + w, w)
			else Vector3.new(w, w, edge.length + w)
		local position = Vector3.new(edge.x, edge.y, edge.z)
		local part = newPart(size, position, Color3.new())
		part.Transparency = 1
		if edge.yaw then
			part.CFrame = CFrame.new(position) * CFrame.Angles(0, edge.yaw, 0)
		end
		local proxy = self.rooms[edge.room]
		part.Parent = proxy.model
		local record: EdgeRecord = {
			part = part,
			position = position,
			half = edge.length / 2,
			axis = edge.axis,
			level = 0,
			hidden = edge.jamb ~= nil, -- raw wall ends only show once something is broken
		}
		table.insert(proxy.edges, record)
		if edge.group or edge.jamb then
			table.insert(self.conditional, { edge = record, group = edge.group, jamb = edge.jamb })
		end
		breathe()
	end
	return self
end

export type Registry = typeof(Registry.new(nil :: any, 0, ""))

-- Matches the outlines to what is broken in the real map. Pass the complete set.
function Registry.setBroken(self: Registry, broken: { [string]: boolean })
	local same = true
	for id in broken do
		same = same and self.broken[id] == true
	end
	for id in self.broken do
		same = same and broken[id] == true
	end
	if same then
		return
	end
	for id, list in self.solids do
		local gone = broken[id] == true
		if gone ~= (self.broken[id] == true) then
			for _, solid in list do
				if solid.model then
					solid.part.Parent = if gone then nil else solid.model
				else
					solid.hidden = gone
				end
			end
		end
	end
	self.broken = table.clone(broken)
	for _, item in self.conditional do
		local open = 0
		for _, id in item.jamb or {} do
			open += if broken[id] then 1 else 0
		end
		item.edge.hidden = (item.group ~= nil and broken[item.group] == true)
			or (item.jamb ~= nil and open ~= 1)
	end
	-- Sight passes through the holes. Neighbouring panels make one opening.
	self.gaps = {}
	local last: { a: string, b: string, y: number, hi: number, gap: Gap }? = nil
	for _, panel in self.layout.panels do
		if not broken[panel.id] then
			continue
		end
		if
			last
			and last.a == panel.a
			and last.b == panel.b
			and last.y == panel.y
			and last.gap.axis == panel.axis
			and last.gap.line == panel.line
			and math.abs(last.hi - panel.lo) < 0.01
		then
			local low = last.gap.at - last.gap.width / 2
			last.gap.at, last.gap.width, last.hi = (low + panel.hi) / 2, panel.hi - low, panel.hi
			continue
		end
		local gap: Gap = {
			axis = panel.axis,
			line = panel.line,
			at = (panel.lo + panel.hi) / 2,
			width = panel.hi - panel.lo,
		}
		last = { a = panel.a, b = panel.b, y = panel.y, hi = panel.hi, gap = gap }
		for _, pair in { { panel.a, panel.b }, { panel.b, panel.a } } do
			self.gaps[pair[1]] = self.gaps[pair[1]] or {}
			table.insert(self.gaps[pair[1]], { room = pair[2], door = gap })
		end
	end
end

-- Turns the surfaces of the house on or off. They hide exactly as much as before: only their shade changes.
function Registry.setClear(self: Registry, on: boolean)
	self.clear = on
end

-- How strong something this far away is, from 0 (gone) to LEVELS.
local function strength(self: Registry, distance: number): number
	local range = self.range
	if distance >= range then
		return 0
	elseif self.clear then
		local full = Config.FlashStepClear
		return math.ceil(math.min(1, (range - distance) / (range - full)) * LEVELS)
	end
	-- Full white for the nearer half, then fade out.
	return math.ceil(math.min(1, (1 - distance / range) * 2) * LEVELS)
end

local function shade(self: Registry, solid: Solid, distance: number)
	local level = if self.clear then strength(self, distance) else 0
	if level ~= solid.level then
		solid.level = level
		solid.part.Color = BLACK:Lerp(solid.color, level / LEVELS)
	end
end

-- Thicker or thinner lines: an accessibility setting, not extra information.
function Registry.setWidth(self: Registry, scale: number)
	local w = EDGE_WIDTH * scale
	if w == self.width then
		return
	end
	self.width = w
	local count = 0
	for _, proxy in self.rooms do
		for _, edge in proxy.edges do
			local length = edge.half * 2 + w
			edge.part.Size = if edge.axis == "x"
				then Vector3.new(length, w, w)
				elseif edge.axis == "y" then Vector3.new(w, length, w)
				else Vector3.new(w, w, length)
			count += 1
			if count % 1500 == 0 then
				task.wait()
			end
		end
	end
end

local TAU = math.pi * 2

-- Rooms with a line of sight through doorways. Works on the floor plan with angle ranges.
-- Rooms are convex, so inside one room everything is potentially visible.
function Registry.visibleRooms(self: Registry, eye: Vector3): { [string]: boolean }
	local layout = self.layout
	local current = MapLayout.roomAt(layout, eye.X, eye.Y, eye.Z)
	local start = if current then current.id else self.lastRoom
	local seen: { [string]: boolean } = {}
	if not start then
		return seen
	end
	self.lastRoom = start

	local visits = 0
	local visit: (string, number, number, number, string?) -> ()
	local function through(
		list: { Portal },
		id: string,
		low: number,
		high: number,
		depth: number,
		from: string?
	)
		for _, portal in list do
			if portal.room == from then
				continue
			end
			local door = portal.door
			local half = door.width / 2 + 1.5 -- slack covers movement between updates
			local ax, az, bx, bz
			if door.axis == "x" then
				ax, az, bx, bz = door.at - half, door.line, door.at + half, door.line
			else
				ax, az, bx, bz = door.line, door.at - half, door.line, door.at + half
			end
			local dx, dz =
				math.clamp(eye.X, math.min(ax, bx), math.max(ax, bx)) - eye.X,
				math.clamp(eye.Z, math.min(az, bz), math.max(az, bz)) - eye.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			if distance > self.range then
				continue
			end
			if distance < 3 then
				visit(portal.room, low, high, depth + 1, id)
				continue
			end
			local a, b = math.atan2(az - eye.Z, ax - eye.X), math.atan2(bz - eye.Z, bx - eye.X)
			local span = (b - a + math.pi) % TAU - math.pi
			if span < 0 then
				a, span = b, -span
			end
			-- Bring the door's range next to the current one, then intersect.
			local middle = (low + high) / 2
			local centre = a + span / 2
			centre += math.floor((middle - centre) / TAU + 0.5) * TAU
			local nextLow, nextHigh = math.max(low, centre - span / 2), math.min(high, centre + span / 2)
			if high - low >= TAU - 0.001 then
				nextLow, nextHigh = centre - span / 2, centre + span / 2
			end
			if nextHigh > nextLow then
				visit(portal.room, nextLow, nextHigh, depth + 1, id)
			end
		end
	end
	function visit(id: string, low: number, high: number, depth: number, from: string?)
		seen[id] = true
		visits += 1
		if depth >= 9 or visits > 1500 then
			return
		end
		through(self.portals[id], id, low, high, depth, from)
		if self.gaps[id] then
			through(self.gaps[id], id, low, high, depth, from)
		end
	end
	visit(start, 0, TAU, 0, nil)

	-- Stairwells open one floor to the next.
	for _, stair in layout.stairs do
		local lower, upper = seen[stair.lower], seen[stair.upper]
		if lower ~= upper then
			local rect = MapLayout.stairRect(stair)
			local dx = math.clamp(eye.X, rect.x0, rect.x1) - eye.X
			local dz = math.clamp(eye.Z, rect.z0, rect.z1) - eye.Z
			if dx * dx + dz * dz < self.range * self.range then
				seen[if lower then stair.upper else stair.lower] = true
			end
		end
	end
	return seen
end

-- Shows what can be seen from `eye` and fades edges with distance. Called about ten times a second.
function Registry.update(self: Registry, eye: Vector3)
	local range = self.range
	local visible = Registry.visibleRooms(self, eye)
	for id, proxy in self.rooms do
		local show = visible[id] == true
		if proxy.shown ~= show then
			proxy.shown = show
			proxy.model.Parent = if show then self.world else nil
		end
		if show then
			for _, solid in proxy.solids do
				shade(self, solid, (solid.position - eye).Magnitude)
			end
			for _, edge in proxy.edges do
				-- Distance to the nearest point of the segment.
				local offset = eye - edge.position
				local x, y, z = offset.X, offset.Y, offset.Z
				local half = edge.half
				if edge.axis == "x" then
					x = math.max(math.abs(x) - half, 0)
				elseif edge.axis == "y" then
					y = math.max(math.abs(y) - half, 0)
				else
					z = math.max(math.abs(z) - half, 0)
				end
				local distance = math.sqrt(x * x + y * y + z * z)
				local level = 0
				if not edge.hidden then
					level = strength(self, distance)
				end
				if level ~= edge.level then
					edge.level = level
					edge.part.Transparency = if level == 0 then 1 else 0
					local light = level / LEVELS
					edge.part.Color = Color3.new(light, light, light)
				end
			end
		end
	end
	for _, item in self.shell do
		local offset = item.part.Position - eye
		local half = item.half
		local x, y, z =
			math.max(math.abs(offset.X) - half.X, 0),
			math.max(math.abs(offset.Y) - half.Y, 0),
			math.max(math.abs(offset.Z) - half.Z, 0)
		local away = math.sqrt(x * x + y * y + z * z)
		local show = not item.hidden and away < range + 6
		if show then
			shade(self, item.solid, away)
		end
		if show ~= item.shown then
			item.shown = show
			item.part.Parent = if show then self.world else nil
		end
	end
end

function Registry.hideAll(self: Registry)
	for _, proxy in self.rooms do
		proxy.model.Parent = nil
		proxy.shown = false
	end
	for _, item in self.shell do
		item.part.Parent = nil
		item.shown = false
	end
	self.lastRoom = nil
end

return Registry
