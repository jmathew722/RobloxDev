--!strict
-- What the Beast's own costume does to whoever it catches: a different end for each skin, about a second long,
-- at the very spot where the server settled the catch. A plain figure stands in for the one who was caught, so
-- that the Beast, who sees nobody, sees what it did. It never moves with anybody and never shows anybody else:
-- the server names one place, once, and only after that person is already out. In the Beast's sight the walls
-- of its own picture hide it like anything else.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Outfits = require(ReplicatedStorage.Shared.Outfits)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Gems = require(script.Parent.Parent.UI.Gems)
local Theme = require(script.Parent.Parent.UI.Theme)
local MaskController = require(script.Parent.MaskController)
local VisionController = require(script.Parent.VisionController)

local CatchController = {}

CatchController.SECONDS = 1.05
local MOST = 4

type Limb = { part: BasePart, rest: CFrame, size: Vector3, color: Color3 }
type Draw = (t: number) -> () -- seconds since it began
type Effect = { began: number, model: Model, draw: Draw, dark: boolean }

local effects: { Effect } = {}
local folder: Folder
local seen: { [number]: boolean } = {}
local seenRound = ""
CatchController.shown = 0 -- the Studio tests read these
CatchController.last = nil :: { skin: string, at: Vector3, dark: boolean }?

local rgb = Color3.fromRGB
local FEET = -3 -- from the middle of a body down to the floor

local function span(t: number, from: number, to: number): number
	return math.clamp((t - from) / (to - from), 0, 1)
end
local function out(x: number): number
	return 1 - (1 - x) * (1 - x)
end
-- The same number for the same piece every time, so nothing flickers.
local function scatter(index: number): number
	return (index * 0.61803) % 1
end
local function turned(index: number, count: number): CFrame
	return CFrame.Angles(0, index / count * 2 * math.pi, 0)
end

local function add(model: Model, size: Vector3, color: Color3, class: string?, plain: boolean?): BasePart
	local item = Gems.piece(class or "Part", size, CFrame.new(0, -500, 0), color, not plain)
	item.Parent = model
	return item
end

-- The one who was caught, as everybody looks: six blocks in the figure's own colours.
local function figure(model: Model): { Limb }
	local c = Outfits.noob
	local limbs: { Limb } = {}
	for _, spec in
		{
			{ Vector3.new(2, 2, 1), Vector3.new(0, 0, 0), c.torso },
			{ Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 1.6, 0), c.skin },
			{ Vector3.new(0.95, 2, 0.95), Vector3.new(-1.5, 0, 0), c.skin },
			{ Vector3.new(0.95, 2, 0.95), Vector3.new(1.5, 0, 0), c.skin },
			{ Vector3.new(0.95, 2, 0.95), Vector3.new(-0.5, -2, 0), c.legs },
			{ Vector3.new(0.95, 2, 0.95), Vector3.new(0.5, -2, 0), c.legs },
		} :: { { any } }
	do
		local part = add(model, spec[1], spec[3], nil, true)
		table.insert(limbs, { part = part, rest = CFrame.new(spec[2]), size = spec[1], color = spec[3] })
	end
	return limbs
end

-- Shadow: hooked claws of darkness close round them and pull them down into a pool.
local function shadow(model: Model, at: CFrame): Draw
	local limbs = figure(model)
	local ink, pale = rgb(34, 34, 42), rgb(214, 218, 228)
	local pool = add(model, Vector3.new(0.08, 1, 1), ink, nil, true) :: Part
	pool.Shape = Enum.PartType.Cylinder
	local claws, edges = {}, {}
	for index = 1, 7 do
		claws[index] = add(model, Vector3.new(0.5, 4, 0.3), ink, "WedgePart", true)
		edges[index] = add(model, Vector3.new(0.1, 3.6, 0.08), pale)
	end
	return function(t)
		local open, close = out(span(t, 0, 0.18)), out(span(t, 0.12, 0.42))
		local sink, gone = span(t, 0.42, 0.85) ^ 2, span(t, 0.8, 1.05)
		pool.Size = Vector3.new(0.08, 6 * open * (1 - gone), 6 * open * (1 - gone))
		pool.CFrame = at * CFrame.new(0, FEET + 0.06, 0) * CFrame.Angles(0, 0, math.pi / 2)
		pool.Transparency = gone
		for index = 1, 7 do
			local claw = at
				* turned(index, 7)
				* CFrame.new(0, FEET + 0.3 + close * 2.2 - sink * 3.4, -2.6 + close * 1.1)
				* CFrame.Angles(-0.9 + close * 1.25, 0, 0)
			claws[index].CFrame = claw
			edges[index].CFrame = claw * CFrame.new(0, 0.1, -0.2)
			local fade = math.max(1 - open, gone)
			claws[index].Transparency, edges[index].Transparency = fade, math.max(fade, 0.2)
		end
		for _, limb in limbs do
			limb.part.CFrame = at * CFrame.new(0, -sink * 5.4, 0) * limb.rest
			limb.part.Color = limb.color:Lerp(ink, close * 0.85)
			limb.part.Transparency = span(t, 0.75, 0.9)
		end
	end
end

-- Fire: they burn away from the feet up, and what is left goes up as embers in a spiral.
local function ember(model: Model, at: CFrame): Draw
	local limbs = figure(model)
	local hot, mid, coal = rgb(255, 232, 150), rgb(255, 122, 36), rgb(48, 26, 22)
	local line = add(model, Vector3.new(4, 0.16, 1.4), hot)
	local tongues, embers = {}, {}
	for index = 1, 8 do
		tongues[index] = add(model, Vector3.one, if index % 2 == 0 then mid else hot, "WedgePart")
	end
	for index = 1, 18 do
		embers[index] =
			add(model, Vector3.one * (0.14 + scatter(index) * 0.2), if index % 3 == 0 then hot else mid)
	end
	return function(t)
		local burnt = span(t, 0.12, 0.75)
		local height = FEET + burnt * 5.4 -- where the fire has got to
		line.CFrame = at * CFrame.new(0, height, 0)
		line.Transparency = if t < 0.12 then 1 else span(t, 0.65, 0.78)
		for _, limb in limbs do
			-- What the line has passed is gone; what it has not is still there, blackening.
			local bottom, top = limb.rest.Y - limb.size.Y / 2, limb.rest.Y + limb.size.Y / 2
			local from = math.clamp(height, bottom, top)
			local left = math.max(top - from, 0.02)
			limb.part.Size = Vector3.new(limb.size.X, left, limb.size.Z)
			limb.part.CFrame = at * CFrame.new(limb.rest.X, top - left / 2, limb.rest.Z)
			limb.part.Color = limb.color:Lerp(coal, math.clamp(burnt * 1.6, 0, 0.9))
			limb.part.Transparency = if left <= 0.02 then 1 else 0
		end
		for index, item in tongues do
			local lick = (t * 3.2 + scatter(index)) % 1
			local tall = 0.4 + math.sin(lick * math.pi) * 1.3
			item.Size = Vector3.new(0.5 * (1 - lick * 0.6), tall, 0.3)
			item.CFrame = at
				* CFrame.new(
					(scatter(index * 3) - 0.5) * 3.2,
					height + tall / 2,
					(scatter(index * 7) - 0.5) * 1.2
				)
				* CFrame.Angles(0, index, (scatter(index) - 0.5) * 0.6)
			item.Transparency = if t < 0.1 then 1 else math.max(0.1, span(t, 0.7, 0.85))
		end
		for index, item in embers do
			local start = 0.15 + scatter(index) * 0.45
			local rise = out(span(t, start, start + 0.45))
			item.CFrame = at
				* CFrame.Angles(0, scatter(index * 5) * 6.3 + rise * 4, 0)
				* CFrame.new(0, FEET + (start - 0.12) / 0.63 * 5 + rise * 3, -0.5 - rise * 1.3)
				* CFrame.Angles(index, rise * 6, 0)
			item.Transparency = if t < start then 1 else math.max(span(rise, 0.5, 1), span(t, 0.9, 1.05))
		end
	end
end

-- Ice: frost climbs over them, a block closes, cracks, and falls apart in heavy splinters.
local function frost(model: Model, at: CFrame): Draw
	local limbs = figure(model)
	local pale, blue = rgb(226, 246, 255), rgb(120, 200, 236)
	local block = add(model, Vector3.one, blue, nil, true)
	block.Material = Enum.Material.Glass
	local cracks, splinters, rime = {}, {}, {}
	for index = 1, 6 do
		cracks[index] = add(model, Vector3.new(0.09, 1.8, 0.09), pale)
	end
	for index = 1, 16 do
		local big = 0.5 + scatter(index) * 0.7
		splinters[index] = add(
			model,
			Vector3.new(big, big * 1.7, big * 0.7),
			if index % 2 == 0 then pale else blue,
			"CornerWedgePart",
			true
		)
	end
	for index = 1, 6 do
		rime[index] = add(model, Vector3.new(0.12, 0.05, 1), pale)
	end
	return function(t)
		local cold, shut = out(span(t, 0, 0.25)), out(span(t, 0.12, 0.34))
		local broken = t >= 0.55
		block.Size = Vector3.new(4.3, math.max(0.1, 5.9 * shut), 2.2)
		block.CFrame = at * CFrame.new(0, FEET + 2.95 * shut, 0)
		block.Transparency = if broken or shut <= 0 then 1 else 0.5
		for index, item in cracks do
			local grown = span(t, 0.36 + index * 0.02, 0.54)
			item.Size = Vector3.new(0.09, math.max(0.05, 2.2 * grown), 0.09)
			item.CFrame = at
				* CFrame.new((index - 3.5) * 0.55, (scatter(index) - 0.5) * 2.6, -1.13)
				* CFrame.Angles(0, 0, (scatter(index * 3) - 0.5) * 2.2)
			item.Transparency = if broken or grown <= 0 then 1 else 0
		end
		for _, limb in limbs do
			limb.part.CFrame = at * limb.rest
			limb.part.Color = limb.color:Lerp(blue, cold * 0.75)
			limb.part.Transparency = if broken then 1 else 0
		end
		local fall = math.max(0, t - 0.55)
		for index, item in splinters do
			local way = CFrame.Angles(0, scatter(index * 3) * 6.3, 0)
			local up = (scatter(index * 7) - 0.4) * 4.2
			local speed = 3 + scatter(index * 5) * 6
			local y = math.max(FEET + 0.2, up + 4 * fall - 34 * fall * fall)
			item.CFrame = at
				* way
				* CFrame.new(0, y, -0.4 - speed * fall)
				* CFrame.Angles(index + fall * 7, index * 2, fall * 5)
			item.Transparency = if broken then span(t, 0.88, 1.05) else 1
		end
		for index, item in rime do
			local long = 3.2 * cold
			item.Size = Vector3.new(0.12, 0.05, math.max(0.05, long))
			item.CFrame = at * turned(index, 6) * CFrame.new(0, FEET + 0.06, -long / 2)
			item.Transparency = span(t, 0.8, 1.05)
		end
	end
end

-- Lightning: one bolt comes down through them, they jump apart into strips, and arcs run out over the floor.
local function volt(model: Model, at: CFrame): Draw
	local limbs = figure(model)
	local white, violet, night = rgb(238, 236, 255), rgb(150, 132, 255), rgb(30, 28, 54)
	local bolt, arcs, strips = {}, {}, {}
	for index = 1, 6 do
		bolt[index] = add(model, Vector3.new(0.26, 1.9, 0.26), if index % 2 == 0 then violet else white)
	end
	for index = 1, 15 do -- five arcs of three
		arcs[index] = add(model, Vector3.new(0.12, 0.12, 1.2), if index % 3 == 0 then white else violet)
	end
	for index = 1, 10 do
		strips[index] = add(model, Vector3.new(2.6, 0.12, 0.3), if index % 2 == 0 then violet else white)
	end
	return function(t)
		-- Eight shapes a second, each held still: quick, but never a strobe.
		local beat = math.floor(t * 8)
		local struck, gone = t >= 0.1, span(t, 0.72, 1.05)
		for index, item in bolt do
			local side = if (index + beat) % 2 == 0 then 1 else -1
			item.CFrame = at
				* CFrame.new(side * 0.32, FEET + 0.8 + (index - 1) * 1.5, 0)
				* CFrame.Angles(0, 0, side * 0.55)
			item.Transparency = if not struck then 1 else span(t, 0.28, 0.45)
		end
		for index, limb in limbs do
			local jolt = if struck and t < 0.5 then (scatter(index + beat * 3) - 0.5) * 0.35 else 0
			limb.part.CFrame = at * CFrame.new(jolt, 0, jolt * 0.5) * limb.rest
			limb.part.Color = if struck then night else limb.color
			limb.part.Transparency = if t >= 0.5 then 1 else 0
		end
		for index, item in strips do
			local apart = out(span(t, 0.5, 0.85))
			local side = if index % 2 == 0 then 1 else -1
			item.Size = Vector3.new(2.6 * (1 - apart * 0.8), 0.12, 0.3)
			item.CFrame = at * CFrame.new(side * apart * 3.2, FEET + 0.35 + index * 0.52, 0)
			item.Transparency = if t < 0.5 then 1 else math.max(0.1, gone)
		end
		for index, item in arcs do
			local arm, joint = math.ceil(index / 3), (index - 1) % 3
			local reach = out(span(t, 0.12 + joint * 0.08, 0.3 + joint * 0.08))
			local bend = if (joint + beat) % 2 == 0 then 0.6 else -0.6
			item.Size = Vector3.new(0.12, 0.12, math.max(0.05, 1.35 * reach))
			item.CFrame = at
				* turned(arm, 5)
				* CFrame.new(bend * 0.4, FEET + 0.12, -0.8 - joint * 1.15)
				* CFrame.Angles(0, bend, 0)
			item.Transparency = if reach <= 0 then 1 else math.max(0.05, gone)
		end
	end
end

-- The Dark Lord: garnet spikes grow out of the floor through a sigil and the figure comes apart like glass.
local function garnet(model: Model, at: CFrame): Draw
	local limbs = figure(model)
	local red, deep, pale = rgb(222, 34, 62), rgb(92, 14, 36), rgb(255, 170, 180)
	local sigil, spikes, shards = {}, {}, {}
	for index = 1, 10 do -- a five-pointed star in a broken ring
		sigil[index] = add(model, Vector3.new(0.14, 0.06, 1), if index <= 5 then red else deep)
	end
	for index = 1, 6 do
		spikes[index] = add(model, Vector3.one, if index % 2 == 0 then red else deep, "CornerWedgePart")
	end
	for index = 1, 14 do
		shards[index] =
			add(model, Vector3.new(0.4, 0.9, 0.14), if index % 4 == 0 then pale else red, "WedgePart")
	end
	return function(t)
		local drawn, grow = out(span(t, 0, 0.2)), out(span(t, 0.16, 0.42))
		local burst, gone = out(span(t, 0.42, 1)), span(t, 0.75, 1.05)
		for index, item in sigil do
			if index <= 5 then
				item.Size = Vector3.new(0.14, 0.06, math.max(0.05, 5.2 * drawn))
				item.CFrame = at * turned(index, 5) * CFrame.new(0.82, FEET + 0.06, 0)
			else
				item.Size = Vector3.new(0.14, 0.06, math.max(0.05, 2 * drawn))
				item.CFrame = at
					* turned(index, 5)
					* CFrame.Angles(0, 0.6, 0)
					* CFrame.new(0, FEET + 0.06, -3)
					* CFrame.Angles(0, math.pi / 2, 0)
			end
			item.Transparency = gone
		end
		for index, item in spikes do
			local tall = (3 + scatter(index) * 2.4) * grow
			item.Size = Vector3.new(0.8, math.max(0.05, tall), 0.8)
			item.CFrame = at
				* turned(index, 6)
				* CFrame.new(0, FEET + tall / 2, -1.5)
				* CFrame.Angles(0.32, index, 0)
			item.Transparency = if grow <= 0 then 1 else math.max(0.08, gone)
		end
		for _, limb in limbs do
			limb.part.CFrame = at * limb.rest
			limb.part.Color = limb.color:Lerp(deep, grow)
			limb.part.Transparency = if t >= 0.42 then 1 else 0
		end
		for index, item in shards do
			-- Up and round, like something taken: not a fall.
			item.CFrame = at
				* CFrame.Angles(0, scatter(index * 3) * 6.3 + burst * 1.6, 0)
				* CFrame.new(
					0,
					(scatter(index * 7) - 0.5) * 3.6 + burst * 2.4,
					-0.5 - burst * 1.9 * (1 - burst * 0.6)
				)
				* CFrame.Angles(index, burst * 5, index * 2)
			item.Transparency = if t < 0.42 then 1 else gone
		end
	end
end

-- For anybody who asked for calm effects: the figure, taking the skin's colour and fading.
local CALM: { [string]: Color3 } = {
	Default = rgb(120, 124, 138),
	Fire = rgb(255, 122, 36),
	Ice = rgb(140, 218, 240),
	Electric = rgb(150, 132, 255),
	DarkLord = rgb(214, 34, 62),
}
local function calm(model: Model, at: CFrame, skin: string): Draw
	local limbs = figure(model)
	return function(t)
		for _, limb in limbs do
			limb.part.CFrame = at * limb.rest
			limb.part.Color = limb.color:Lerp(CALM[skin], span(t, 0, 0.5))
			limb.part.Transparency = span(t, 0.35, 1.05)
		end
	end
end

local MAKE: { [string]: (Model, CFrame) -> Draw } =
	{ Default = shadow, Fire = ember, Ice = frost, Electric = volt, DarkLord = garnet }
CatchController.MAKE = MAKE

function CatchController.count(): number
	return #effects
end

local function drop(index: number)
	(table.remove(effects, index) :: Effect).model:Destroy()
end

function CatchController.clear()
	for index = #effects, 1, -1 do
		drop(index)
	end
end

-- `dark`: for the Beast's own picture, where it stands behind that picture's walls.
function CatchController.play(skin: string, position: Vector3, yaw: number, dark: boolean)
	local id = if MAKE[skin] then skin else "Default"
	if #effects >= MOST then
		drop(1)
	end
	local model = Instance.new("Model")
	model.Name = `Catch_{id}`
	local at = CFrame.new(position) * CFrame.Angles(0, yaw, 0)
	local draw = if Theme.reducedFlashes then calm(model, at, id) else MAKE[id](model, at)
	draw(0)
	model.Parent = if dark then VisionController.world() else folder
	table.insert(effects, { began = os.clock(), model = model, draw = draw, dark = dark })
	CatchController.shown += 1
	CatchController.last = { skin = id, at = position, dark = dark }
end

type Cue = { roundId: string, serial: number, skin: string, at: Vector3, yaw: number }

local function onCue(data: Cue)
	local s = ClientState.snapshot
	if data.roundId ~= s.roundId or (s.phase ~= "HuntPhase" and s.phase ~= "RoundEnd") then
		return
	elseif seenRound ~= data.roundId then
		seenRound, seen = data.roundId, {}
	end
	if seen[data.serial] then
		return
	end
	seen[data.serial] = true
	if not MaskController.isOn() then
		CatchController.play(data.skin, data.at, data.yaw, VisionController.isActive())
	end
end

local function draw()
	local now, dark = os.clock(), VisionController.isActive()
	for index = #effects, 1, -1 do
		local effect = effects[index]
		local t = now - effect.began
		if t >= CatchController.SECONDS or effect.dark ~= dark then
			drop(index) -- over, or this screen has changed sides
		else
			effect.draw(t)
		end
	end
end

function CatchController.init()
	folder = Instance.new("Folder")
	folder.Name = "CatchEffects"
	folder.Parent = workspace
	remote(NetNames.CatchCue).OnClientEvent:Connect(onCue)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or (new.phase ~= "HuntPhase" and new.phase ~= "RoundEnd") then
			CatchController.clear()
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return CatchController
