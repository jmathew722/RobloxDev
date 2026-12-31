--!strict
-- What a caught Hider's going looks like when the Beast wears a gemstone. The server says once for each
-- catch it settled; whoever may see the place gets the effect there, the Beast only a flash of colour at
-- the edge of the screen. Nothing here touches anybody, and nothing is shown late.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Gems = require(script.Parent.Parent.UI.Gems)
local Theme = require(script.Parent.Parent.UI.Theme)
local MaskController = require(script.Parent.MaskController)

local GemController = {}

GemController.SECONDS =
	{ GemFire = 0.9, GemFreeze = 1, GemPlasma = 0.8, GemRed = 1.1 } :: { [string]: number }
local MOST = 4
local EDGE_SECONDS = 0.6

type Draw = (t: number) -> () -- seconds since it began
type Effect = { gem: string, began: number, seconds: number, model: Model, draw: Draw }
local effects: { Effect } = {}
local folder: Folder
local edge: UIStroke
local edgeAt, edgeGem = -10, ""
local seen: { [number]: boolean } = {}
local seenRound = ""
GemController.shown = 0 -- the Studio tests read these
GemController.confirmed = 0

local function span(t: number, from: number, to: number): number
	return math.clamp((t - from) / (to - from), 0, 1)
end
local function out(x: number): number
	return 1 - (1 - x) * (1 - x)
end

local function add(model: Model, size: Vector3, color: Color3, class: string?): BasePart
	local item = Gems.piece(class or "Part", size, CFrame.new(0, -500, 0), color, true)
	item.Parent = model
	return item
end

-- A small seal of embers, tongues of flame curling up in a loose spiral, and an arc of ash.
local function fire(model: Model, at: CFrame, colors: Gems.Colors): Draw
	local seal, tongues, ash = {}, {}, {}
	for index = 1, 8 do
		seal[index] = add(model, Vector3.new(0.7, 0.08, 0.18), colors.dark)
	end
	for index = 1, 9 do
		tongues[index] = add(
			model,
			Vector3.new(0.5, 1.5, 0.22),
			if index % 3 == 0 then colors.pale else colors.mid,
			"WedgePart"
		)
	end
	for index = 1, 10 do
		ash[index] = add(model, Vector3.one * 0.14, colors.ink)
		ash[index].Material = Enum.Material.SmoothPlastic
	end
	return function(t)
		local open, gone = out(span(t, 0, 0.12)), span(t, 0.55, 0.9)
		for index, item in seal do
			item.CFrame = at * CFrame.Angles(0, index / 8 * 2 * math.pi, 0) * CFrame.new(0, 0.08, -1.5 * open)
			item.Transparency = gone
		end
		for index, item in tongues do
			local rise = out(span(t, 0.1 + index * 0.02, 0.55))
			local turn = index / 9 * 2 * math.pi + rise * 2.2
			local tall = 0.3 + math.sin(rise * math.pi) * 1.5
			item.Size = Vector3.new(0.2 + 0.35 * (1 - rise), tall, 0.22)
			item.CFrame = at
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(0, 0.4 + rise * (2.4 + index * 0.18), -1.2 * (1 - rise * 0.6))
				* CFrame.Angles(0.35, 0, 0.3)
			item.Transparency = if t < 0.1 then 1 else math.max(0.1, span(t, 0.45, 0.85))
		end
		for index, item in ash do
			local fly = out(span(t, 0.3, 0.9))
			item.CFrame = at
				* CFrame.Angles(0, index / 10 * math.pi - 0.4, 0)
				* CFrame.new(0, 1.8 + math.sin(fly * math.pi) * 1.5, -fly * 2.6)
			item.Transparency = if t < 0.3 then 1 else gone
		end
	end
end

-- A pale star on the floor, blue shards that rise and break, and a cold mist.
local function freeze(model: Model, at: CFrame, colors: Gems.Colors): Draw
	local star, shards, mist = {}, {}, {}
	for index = 1, 6 do
		star[index] = add(model, Vector3.new(0.16, 0.06, 1), colors.pale)
	end
	for index = 1, 6 do
		shards[index] = add(
			model,
			Vector3.new(0.5, 1.8, 0.5),
			if index % 2 == 0 then colors.mid else colors.dark,
			"CornerWedgePart"
		)
		shards[index].Material = Enum.Material.Glass
	end
	for index = 1, 5 do
		local ball = add(model, Vector3.one, colors.pale)
		ball.Material = Enum.Material.SmoothPlastic;
		(ball :: Part).Shape = Enum.PartType.Ball
		mist[index] = ball
	end
	return function(t)
		local open, gone = out(span(t, 0, 0.18)), span(t, 0.65, 1)
		for index, item in star do
			local long = 2.6 * open
			item.Size = Vector3.new(0.16, 0.06, math.max(0.05, long))
			item.CFrame = at * CFrame.Angles(0, index / 6 * 2 * math.pi, 0) * CFrame.new(0, 0.07, -long / 2)
			item.Transparency = gone
		end
		local rise, crack = out(span(t, 0.15, 0.5)), out(span(t, 0.5, 0.95))
		for index, item in shards do
			item.CFrame = at
				* CFrame.Angles(0, index / 6 * 2 * math.pi, 0)
				* CFrame.new(0, 0.9 * rise + crack * 0.7, -0.8 - crack * 1.4)
				* CFrame.Angles(crack * 0.9, index, 0)
			item.Transparency = if t < 0.15 then 1 else 0.15 + span(t, 0.5, 0.95) * 0.85
		end
		for index, item in mist do
			item.Size = Vector3.one * (0.6 + crack * 1.3)
			item.CFrame = at
				* CFrame.Angles(0, index * 1.3, 0)
				* CFrame.new(0, 0.6 + crack * 0.6, -1.1 * crack)
			item.Transparency = if t < 0.5 then 1 else 0.72 + span(t, 0.5, 1) * 0.28
		end
	end
end

-- A violet core, two tilted bands that fall into it, and fine threads between them.
local function plasma(model: Model, at: CFrame, colors: Gems.Colors): Draw
	local core = add(model, Vector3.one, colors.mid) :: Part
	core.Shape = Enum.PartType.Ball
	local bands, threads = {}, {}
	for band = 1, 2 do
		for index = 1, 14 do
			table.insert(bands, {
				part = add(model, Vector3.new(0.5, 0.1, 0.1), if band == 1 then colors.pale else colors.mid),
				tilt = CFrame.Angles(if band == 1 then 0.6 else -0.7, 0, if band == 1 then 0.4 else -0.5),
				angle = index / 14 * 2 * math.pi,
				way = if band == 1 then 1 else -1,
			})
		end
	end
	for index = 1, 6 do
		threads[index] = add(model, Vector3.new(0.05, 0.05, 1), Color3.fromRGB(96, 246, 255))
	end
	return function(t)
		local fall, gone = span(t, 0.1, 0.55), span(t, 0.58, 0.8)
		local radius = 2.4 * (1 - fall * fall)
		local middle = at * CFrame.new(0, 2.6, 0)
		core.Size = Vector3.one
			* (if t < 0.55 then 0.4 + out(span(t, 0, 0.3)) * 0.6 - fall * 0.7 else 0.3 + gone * 1.6)
		core.CFrame = middle
		core.Color = colors.mid:Lerp(colors.pale, fall)
		core.Transparency = gone
		for _, item in bands do
			item.part.Size = Vector3.new(0.12 + radius * 0.2, 0.1, 0.1)
			item.part.CFrame = middle
				* item.tilt
				* CFrame.Angles(0, item.angle + t * 7 * item.way, 0)
				* CFrame.new(0, 0, -radius)
			item.part.Transparency = math.max(1 - out(span(t, 0, 0.12)), span(t, 0.5, 0.6))
		end
		for index, item in threads do
			item.Size = Vector3.new(0.05, 0.05, math.max(0.05, radius * 0.8))
			item.CFrame = middle
				* CFrame.Angles(index * 1.1, index * 2.4, 0)
				* CFrame.new(0, 0, -radius * 0.45)
			item.Transparency = if t < 0.15 then 1 else math.max(0.2, span(t, 0.45, 0.6))
		end
	end
end

-- Three dark ruby facets around a taller crystal; they fold into the outline of a crown and fall to glints.
local function crystal(model: Model, at: CFrame, colors: Gems.Colors): Draw
	local tall = Gems.stone(model, colors, CFrame.identity, 1.1, 2, 0.8, true)
	local rest: { CFrame } = {}
	for index, item in tall do
		rest[index] = item.CFrame
	end
	local facets, crown, glints = {}, {}, {}
	for index = 1, 3 do
		facets[index] = add(model, Vector3.new(0.9, 1.9, 0.25), colors.dark, "WedgePart")
	end
	for index = 1, 9 do
		crown[index] = add(model, Vector3.new(0.8, 0.14, 0.14), colors.mid)
	end
	for index = 1, 9 do
		glints[index] = add(model, Vector3.one * 0.18, if index % 2 == 0 then colors.pale else colors.mid)
	end
	return function(t)
		local rise, fold = out(span(t, 0, 0.35)), out(span(t, 0.4, 0.7))
		local apart, gone = out(span(t, 0.72, 1.1)), span(t, 0.8, 1.1)
		for index, item in tall do
			item.CFrame = at * CFrame.new(0, 1 + rise * 1.4, 0) * CFrame.Angles(0, t * 1.5, 0) * rest[index]
			item.Transparency = math.max(1 - rise, span(t, 0.55, 0.8))
		end
		for index, item in facets do
			item.CFrame = at
				* CFrame.Angles(0, index / 3 * 2 * math.pi, 0)
				* CFrame.new(0, 0.4 + rise * 1.2 + fold, -1.7 + fold * 0.8)
				* CFrame.Angles(fold * 0.9, 0, 0)
			item.Transparency = math.max(1 - rise, span(t, 0.6, 0.78))
		end
		for index, item in crown do -- a zigzag bent into a ring: three points
			local point = index % 3 == 0
			item.CFrame = at
				* CFrame.Angles(0, index / 9 * 2 * math.pi, 0)
				* CFrame.new(0, 3 + (if point then 0.35 else 0), -1.1)
				* CFrame.Angles(0, 0, if point then 0 else (if index % 3 == 1 then -0.7 else 0.7))
			item.Transparency = math.max(1 - fold, gone)
		end
		for index, item in glints do
			item.CFrame = at
				* CFrame.Angles(0, index / 9 * 2 * math.pi + 0.3, 0)
				* CFrame.new(0, 3 + math.sin(apart * math.pi) * 0.8 - apart * 0.6, -1.1 - apart * 1.6)
				* CFrame.Angles(index, index, 0)
			item.Transparency = if t < 0.72 then 1 else gone
		end
	end
end

-- For anybody who asked for calm effects: the stone itself, fading.
local function calm(model: Model, at: CFrame, gem: string, seconds: number): Draw
	local stone = Instance.new("Model")
	Gems.icon(stone, gem)
	stone.WorldPivot = CFrame.identity
	stone:ScaleTo(0.45)
	stone:PivotTo(at * CFrame.new(0, 2.8, 0))
	stone.Parent = model
	return function(t)
		for _, item in stone:GetChildren() do
			(item :: BasePart).Transparency = math.clamp(t / seconds, 0, 1)
		end
	end
end

local MAKE: { [string]: (Model, CFrame, Gems.Colors) -> Draw } =
	{ GemFire = fire, GemFreeze = freeze, GemPlasma = plasma, GemRed = crystal }

function GemController.count(): number
	return #effects
end

function GemController.clear()
	for _, effect in effects do
		effect.model:Destroy()
	end
	effects = {}
	edgeAt = -10
end

-- Also used to show one off in a preview.
function GemController.play(gem: string, position: Vector3, parent: Instance?)
	local make, colors = MAKE[gem], Gems.colors[gem]
	if not make or not colors then
		return
	end
	if #effects >= MOST then
		(table.remove(effects, 1) :: Effect).model:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = gem
	local seconds = GemController.SECONDS[gem]
	-- The place is a body's middle; the effect stands on the floor below it.
	local at = CFrame.new(position - Vector3.new(0, 2.9, 0))
	local draw = if Theme.reducedFlashes then calm(model, at, gem, seconds) else make(model, at, colors)
	draw(0)
	model.Parent = parent or folder
	table.insert(effects, { gem = gem, began = os.clock(), seconds = seconds, model = model, draw = draw })
	GemController.shown += 1
end

local function onCue(data: { roundId: string, serial: number, gem: string, at: Vector3? })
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
	if MaskController.isOn() then
		return -- not shown now, and not later either
	elseif data.at and not ClientState.viewingHunter() then
		GemController.play(data.gem, data.at)
	else
		edgeAt, edgeGem = os.clock(), data.gem
		GemController.confirmed += 1
	end
end

local function draw()
	local now = os.clock()
	for index = #effects, 1, -1 do
		local effect = effects[index]
		local t = now - effect.began
		if t >= effect.seconds then
			effect.model:Destroy()
			table.remove(effects, index)
		else
			effect.draw(t)
		end
	end
	local t = (now - edgeAt) / EDGE_SECONDS
	edge.Enabled = t < 1 and not MaskController.isOn()
	if t < 1 then
		edge.Color = Gems.colors[edgeGem].mid
		edge.Transparency = 0.45 + t * 0.55
	end
end

function GemController.init()
	folder = Instance.new("Folder")
	folder.Name = "GemEffects"
	folder.Parent = workspace
	local gui = Theme.make("ScreenGui", {
		Name = "GemEdge",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 8,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	local frame = Theme.make("Frame", {
		Name = "Edge",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	edge = Theme.make("UIStroke", { Thickness = 10, Enabled = false, Parent = frame }) :: UIStroke
	remote(NetNames.GemCue).OnClientEvent:Connect(onCue)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or (new.phase ~= "HuntPhase" and new.phase ~= "RoundEnd") then
			if #effects > 0 then
				GemController.clear()
			end
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return GemController
