--!strict
-- An Angel's wings and halo. Two mirrored wings, each a shoulder, an elbow and a wrist carrying three
-- layers of feathers: long ones at the hand, shorter ones along the arm, and a soft row over the top. They
-- are only drawn, one set per Angel, on each screen that may see it: nothing collides with them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Materials = require(ReplicatedStorage.Shared.Visuals.Materials)
local Quality = require(script.Parent.Quality)
local Rings = require(script.Parent.Rings)
local Theme = require(script.Parent.UI.Theme)

local Wings = {}

local IVORY, SILVER, GOLD =
	Color3.fromRGB(236, 230, 214), Color3.fromRGB(178, 186, 204), Color3.fromRGB(255, 226, 150)
local EDGE = Color3.fromRGB(150, 156, 176) -- the dim glow the wings always had, now only along their edges
local HALO = 10
local NEAR = 8 -- studs from the camera at which the wings begin to fade

-- Lengths of the arm, and how the arm stands closed and open: angles from straight up, outwards.
local UPPER, FORE = 0.95, 1.25
local CLOSED, OPEN =
	{ arm = 0.35, fore = 2.75, hand = 3.0, fan = 0.16 }, { arm = 0.85, fore = 1.2, hand = 1.15, fan = 1.25 }

type Feather = {
	part: Part,
	glow: Part?,
	quill: Part?,
	layer: string, -- Primary | Secondary | Covert | Down
	share: number, -- 0 to 1 along its layer
	length: number,
}
type Side = { side: number, feathers: { Feather }, upper: Part, fore: Part }
export type Rig = {
	model: Model,
	sides: { Side },
	halo: { Part },
	phase: number,
	open: number, -- each of these runs after what it should be
	sweep: number,
	bank: number,
	reach: number,
	pace: number,
	near: number, -- how far the wings have faded for a camera right behind them
}

local function round(size: Vector3, color: Color3): Part
	local item = Rings.part(size, color)
	item.Material = Enum.Material.SmoothPlastic
	Materials.apply(item, "skin.feather", color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = item
	return item
end

-- Medium adds the lit edges, High also a quill down each long feather and a row of down along the arm.
function Wings.new(level: Quality.Level): Rig
	local rich, fine = level ~= "Low", level == "High"
	local model = Instance.new("Model")
	model.Name = "Wings"
	local sides: { Side } = {}
	for _, side in { -1, 1 } do
		local feathers: { Feather } = {}
		local function add(
			layer: string,
			count: number,
			width: number,
			length: (number) -> number,
			color: Color3,
			dark: number
		)
			for index = 1, count do
				local share = (index - 1) / (count - 1)
				local long = length(share)
				-- Every other one a shade darker, so each can be told from the next.
				local shade = color:Lerp(Color3.new(), dark + (if index % 2 == 0 then 0.1 else 0))
				local item = round(Vector3.new(width, long, 0.1), shade)
				item.Name = layer
				item.Parent = model
				local glow: Part? = nil
				if rich and layer == "Primary" then
					local edge = Rings.part(Vector3.new(0.035, long * 0.72, 0.035), EDGE, 0.35)
					edge.Name = "Edge"
					edge.Parent = model
					glow = edge
				end
				local quill: Part? = nil
				if fine and (layer == "Primary" or layer == "Secondary") then
					local shaft = Rings.part(Vector3.new(0.045, long * 0.86, 0.125), SILVER:Lerp(IVORY, 0.5))
					shaft.Material = Enum.Material.SmoothPlastic
					shaft.Name = "Quill"
					shaft.Parent = model
					quill = shaft
				end
				table.insert(feathers, {
					part = item,
					glow = glow,
					quill = quill,
					layer = layer,
					share = share,
					length = long,
				})
			end
		end
		add("Primary", 6, 0.5, function(share)
			return 2.5 - share * 0.6 + math.sin(share * math.pi) * 0.35
		end, IVORY, 0.12)
		add("Secondary", 5, 0.52, function(share)
			return 1.55 + share * 0.45
		end, SILVER, 0.1)
		add("Covert", 5, 0.44, function(share)
			return 0.8 + share * 0.2
		end, IVORY, 0)
		if fine then
			add("Down", 6, 0.34, function(share)
				return 0.46 + share * 0.1
			end, IVORY, 0.03)
		end
		local upper = round(Vector3.new(0.3, UPPER + 0.25, 0.26), IVORY)
		local fore = round(Vector3.new(0.27, FORE + 0.25, 0.24), IVORY)
		upper.Name, fore.Name = "Upper", "Fore"
		upper.Parent, fore.Parent = model, model
		table.insert(sides, { side = side, feathers = feathers, upper = upper, fore = fore })
	end
	local halo = {}
	for index = 1, HALO do
		halo[index] = Rings.part(Vector3.new(0.42, 0.07, 0.07), GOLD, 0.1)
		halo[index].Name = "Halo"
		halo[index].Parent = model
	end
	return {
		model = model,
		sides = sides,
		halo = halo,
		phase = 0,
		open = 0,
		sweep = 0.5,
		bank = 0,
		reach = 0.05,
		pace = 2,
		near = 0,
	}
end

-- With its back to a wall an Angel has the camera among its own feathers: they thin out as it comes close.
local function thin(rig: Rig, root: BasePart)
	local camera = workspace.CurrentCamera
	local away = if camera then (camera.CFrame.Position - root.Position).Magnitude else 99
	local near = math.floor(math.clamp((NEAR - away) / 4, 0, 1) * 18) / 20
	if near == rig.near then
		return
	end
	rig.near = near
	for _, item in rig.model:GetChildren() do
		if item:IsA("BasePart") then
			item.LocalTransparencyModifier = near
		end
	end
end

local function mix(a: number, b: number, share: number): number
	return a + (b - a) * share
end

-- Still: closed behind the back, breathing. Flying: open and beating, swept back with speed. Slow: spread
-- wide, one long beat. Turning lifts the outer wing. None of them ever jumps to the next.
function Wings.draw(rig: Rig, body: Model, root: BasePart, dt: number, parent: Instance)
	local speed = root.AssemblyLinearVelocity.Magnitude
	local moving, slow = speed > 2.5, body:GetAttribute("Gliding") == true
	local fast = math.clamp(speed / 250, 0, 1)
	local open = if moving or slow then 1 else 0.22
	local sweep = if slow then 0.12 elseif moving then 0.25 + fast * 0.55 else 0.45
	local reach = if slow then 0.13 elseif moving then 0.34 - fast * 0.12 else 0.05
	local pace = if slow then 1.7 elseif moving then 5 + fast * 4 else 1.6
	local bank = if moving then math.clamp(root.AssemblyAngularVelocity.Y * 0.09, -0.38, 0.38) else 0
	if Theme.reducedFlashes then
		pace, reach = math.min(pace, 2.5), reach * 0.6
	end
	local ease = 1 - math.exp(-math.min(dt, 0.1) * 7)
	rig.open = mix(rig.open, open, ease)
	rig.sweep = mix(rig.sweep, sweep, ease)
	rig.reach = mix(rig.reach, reach, ease)
	rig.pace = mix(rig.pace, pace, ease)
	rig.bank = mix(rig.bank, bank, ease)
	rig.phase = (rig.phase + dt * rig.pace) % (2 * math.pi)
	local beat, late = math.sin(rig.phase) * rig.reach, math.sin(rig.phase - 0.9) * rig.reach
	local o = rig.open
	local arm = mix(CLOSED.arm, OPEN.arm, o)
	local fore = mix(CLOSED.fore, OPEN.fore, o) - late * 0.5
	local hand = mix(CLOSED.hand, OPEN.hand, o) - late * 0.9
	local fan = mix(CLOSED.fan, OPEN.fan, o)
	local ex, ey = math.sin(arm) * UPPER, math.cos(arm) * UPPER
	local wx, wy = ex + math.sin(fore) * FORE, ey + math.cos(fore) * FORE
	for _, wing in rig.sides do
		local side = wing.side
		-- From here on x runs outwards along the wing and y up it, whichever side it is on.
		local base = root.CFrame
			* CFrame.new(side * 0.28, 0.55, 0.62)
			* CFrame.Angles(0, -side * rig.sweep, 0)
			* CFrame.Angles(0, 0, side * (beat + side * rig.bank))
		local function lay(x: number, y: number, depth: number, angle: number, length: number): CFrame
			return base
				* CFrame.new(side * x, y, depth)
				* CFrame.Angles(0, 0, -side * angle)
				* CFrame.new(0, length / 2, 0)
		end
		wing.upper.CFrame = lay(0, 0, 0, arm, UPPER)
		wing.fore.CFrame = lay(ex, ey, 0, fore, FORE)
		for _, feather in wing.feathers do
			local share = feather.share
			local angle: number, x: number, y: number, depth: number = 0, 0, 0, 0
			if feather.layer == "Primary" then
				angle = hand + share * fan
				x, y, depth = wx - share * 0.12 * o, wy - share * 0.12, 0.05 + share * 0.035
			elseif feather.layer == "Secondary" then
				-- From the wrist back to the shoulder.
				local along = 1 - share
				x = mix(ex * 0.35, wx, along)
				y = mix(ey * 0.35, wy, along)
				angle = mix(3.0, hand + fan + 0.12 + share * 0.45, o)
				depth = 0.12 + share * 0.03
			elseif feather.layer == "Down" then
				x = mix(ex * 0.15, wx, share)
				y = mix(ey * 0.15 + 0.14, wy + 0.06, share)
				angle = mix(2.9, 2.3 - share * 0.5, o)
				depth = -0.13 - share * 0.01
			else
				x = mix(ex * 0.3, wx, share)
				y = mix(ey * 0.3 + 0.1, wy, share)
				angle = mix(2.95, 2.45 - share * 0.55, o)
				depth = -0.08 - share * 0.012
			end
			feather.part.CFrame = lay(x, y, depth, angle, feather.length)
			local quill = feather.quill
			if quill then
				quill.CFrame = feather.part.CFrame
			end
			local glow = feather.glow
			if glow then
				glow.CFrame = feather.part.CFrame * CFrame.new(side * -0.2, 0.1, 0)
			end
		end
	end
	local head = body:FindFirstChild("Head")
	local over = if head and head:IsA("BasePart")
		then head.Position + Vector3.new(0, 1.15 + math.sin(rig.phase) * 0.03, 0)
		else root.Position
	for index, item in rig.halo do
		local angle = index / HALO * 2 * math.pi
		local at = over + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 0.62
		item.CFrame = CFrame.lookAt(at, over)
	end
	thin(rig, root)
	rig.model.Parent = parent
end

return Wings
