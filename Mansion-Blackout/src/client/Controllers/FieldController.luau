--!strict
-- What the Self-Destruct field and the Flashbang look like. The server tells this client only of devices it
-- may know about; here they get their rings, their clock and their end. A broken amber ring is a bomb, a
-- double cyan one a flash, and both are white in the Beast's sight. Nothing here decides anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local ActorRules = require(Shared.ActorRules)
local Config = require(Shared.Config)
local FieldRules = require(Shared.FieldRules)
local MapLayout = require(Shared.MapLayout)
local NetNames = require(Shared.NetNames)
local Types = require(Shared.Types)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Rings = require(script.Parent.Parent.Rings)
local Theme = require(script.Parent.Parent.UI.Theme)
local SoundController = require(script.Parent.SoundController)
local VisionController = require(script.Parent.VisionController)

local FieldController = {}

local AMBER, CYAN, WHITE = Color3.fromRGB(255, 170, 60), Color3.fromRGB(120, 230, 255), Color3.new(1, 1, 1)
local ARC = 16 -- pieces of the clock in the middle
local LOST = 1.5 -- a device whose end never arrived is put away this long after it was due

type View = {
	state: Types.FieldState,
	edges: { Rings.Ring },
	inside: { { boolean } }, -- which pieces lie in the house, on this floor
	arc: Rings.Ring,
	label: TextLabel,
	parent: Instance?,
}

local folder: Folder
local gui: ScreenGui
local views: { [number]: View } = {}

local function myKey(): string
	return ActorRules.humanKey(Players.LocalPlayer.UserId)
end

-- Someone who learned of a bomb and then changed sides must not carry it over.
local function mayShow(state: Types.FieldState, now: number): boolean
	local s = ClientState.snapshot
	local role = if ClientState.viewingHunter()
		then "Seeker"
		elseif s.role == "Mini" and s.status == "Active" then "Mini"
		else "Hider"
	return s.phase == "HuntPhase"
		and s.roundId == state.roundId
		and (ClientState.isPlaying() or ClientState.spectating ~= nil)
		and FieldRules.sees(role, now, state.warnAt)
end

local function drop(id: number)
	local view = views[id]
	if view then
		views[id] = nil
		for _, ring in view.edges do
			Rings.destroy(ring)
		end
		Rings.destroy(view.arc)
		view.label:Destroy()
	end
end

local function clear()
	for id in views do
		drop(id)
	end
end

-- A wall is no edge to these, but the ring must not hang outside the house or over a stairwell.
local function pieces(ring: Rings.Ring, state: Types.FieldState): { boolean }
	local layout = MapLayout.build(ClientState.snapshot.mapId)
	local list = {}
	for index in ring.parts do
		local at = state.at + Rings.offset(ring, index, 0)
		local room = MapLayout.roomAt(layout, at.X, state.at.Y + 1.5, at.Z)
		list[index] = room ~= nil and room.floor == state.floor
	end
	return list
end

local function add(state: Types.FieldState)
	drop(state.id)
	local radius = FieldRules.radius(Config, state.kind)
	local edges: { Rings.Ring } = if state.kind == "Bomb"
		then { Rings.new(radius, 36, 0.55, AMBER, 0.4) }
		else { Rings.new(radius, 56, 0.98, CYAN, 0.22), Rings.new(radius - 1, 56, 0.98, CYAN, 0.22) }
	local inside = {}
	for index, ring in edges do
		inside[index] = pieces(ring, state)
	end
	views[state.id] = {
		state = state,
		edges = edges,
		inside = inside,
		arc = Rings.new(2.4, ARC, 0.8, if state.kind == "Bomb" then AMBER else CYAN, 0.45),
		label = Theme.label(gui, "", 16, {
			Name = state.kind,
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 24),
			TextWrapped = false,
			Font = Enum.Font.GothamBold,
			BackgroundTransparency = 0.25,
			BackgroundColor3 = Theme.ink,
			Visible = false,
		}),
		parent = nil,
	}
end

local function paint(view: View, parent: Instance?)
	if view.parent == parent then
		return
	end
	view.parent = parent
	local white = parent ~= nil and parent ~= folder
	local color = if white then WHITE elseif view.state.kind == "Bomb" then AMBER else CYAN
	local at = view.state.at + Vector3.new(0, 0.12, 0)
	for number, ring in view.edges do
		Rings.place(ring, if parent then at else nil, 0, parent or folder)
		for index, item in ring.parts do
			item.Color = color
			if not view.inside[number][index] then
				item.Parent = nil
			end
		end
	end
	Rings.place(view.arc, if parent then at else nil, 0, parent or folder)
	for _, item in view.arc.parts do
		item.Color = color
	end
	view.label.TextColor3 = color
end

local function draw()
	if not next(views) then
		return
	end
	local now, camera = ClientState.now(), workspace.CurrentCamera
	for id, view in views do
		local state = view.state
		if now > state.dueAt + LOST or state.roundId ~= ClientState.snapshot.roundId then
			drop(id)
			continue
		end
		local shown = mayShow(state, now) and now < state.dueAt
		paint(
			view,
			if not shown then nil elseif VisionController.isActive() then VisionController.world() else folder
		)
		view.label.Visible = false
		if not shown then
			continue
		end
		local left = state.dueAt - now
		-- The clock in the middle runs out piece by piece.
		local full = left / FieldRules.fuse(Config, state.kind)
		for index, item in view.arc.parts do
			item.Transparency = if index / ARC <= full then 0.1 else 1
		end
		if state.kind == "Flash" and not Theme.reducedFlashes then
			-- One bright stretch goes slowly round the double line.
			local head = now % 2 / 2
			for _, ring in view.edges do
				for index, item in ring.parts do
					item.Transparency = 0.05 + 0.5 * ((head - index / #ring.parts) % 1)
				end
			end
		end
		if camera then
			local point, onScreen = camera:WorldToViewportPoint(state.at + Vector3.new(0, 1, 0))
			if onScreen then
				view.label.Position = UDim2.fromOffset(point.X, point.Y)
				view.label.Text = ` {if state.kind == "Bomb" then "BLAST" else "FLASH"}  {math.ceil(left)} `
				view.label.Visible = true
			end
		end
	end
end

local function animate(seconds: number, step: (number) -> (), done: () -> ())
	local began = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - began) / seconds
		if t >= 1 then
			connection:Disconnect()
			done()
		else
			step(t)
		end
	end)
end

-- One wave out to the edge and gone. Only a drawing: it pushes and breaks nothing.
local function wave(state: Types.FieldState, burst: boolean)
	local restricted = VisionController.isActive()
	local parent: Instance = if restricted then VisionController.world() else folder
	local color = if restricted then WHITE elseif state.kind == "Bomb" then AMBER else CYAN
	local radius = if burst then FieldRules.radius(Config, state.kind) else 3
	local ring = Rings.new(1, 40, 1, color, 0.5)
	local at = state.at + Vector3.new(0, 0.3, 0)
	for _, item in ring.parts do
		item.Size = Vector3.new(2 * math.pi * radius / 40, 0.12, 0.5)
	end
	animate(if burst then 0.55 else 0.35, function(t)
		ring.radius = 0.5 + (radius - 0.5) * math.sin(t * math.pi / 2)
		Rings.place(ring, at, 0, parent)
		for _, item in ring.parts do
			item.Transparency = 0.1 + t * 0.9
		end
	end, function()
		Rings.destroy(ring)
	end)
	if not burst or state.kind ~= "Bomb" or restricted or Theme.reducedFlashes then
		return
	end
	local shell = Rings.part(Vector3.one, AMBER, 0.6)
	shell.Shape = Enum.PartType.Ball
	shell.Material = Enum.Material.ForceField
	shell.Position = at
	shell.Parent = folder
	animate(0.45, function(t)
		shell.Size = Vector3.one * (2 + t * 16)
		shell.Transparency = 0.5 + t * 0.5
	end, function()
		shell:Destroy()
	end)
	for index = 1, 16 do
		local dust =
			Rings.part(Vector3.one * (0.3 + index % 4 * 0.12), if index % 2 == 0 then AMBER else Theme.muted)
		dust.Material = Enum.Material.SmoothPlastic
		dust.Parent = folder
		local angle = index / 16 * 2 * math.pi
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (5 + index % 5)
		animate(0.9, function(t)
			dust.Position = at + out * math.sin(t * math.pi / 2) + Vector3.new(0, 5 * t * (1 - t) * 2, 0)
			dust.Transparency = t
		end, function()
			dust:Destroy()
		end)
	end
end

local function near(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude < 90
end

local function hears(state: Types.FieldState)
	local s, now = ClientState.snapshot, ClientState.now()
	if state.roundId ~= s.roundId then
		return
	elseif state.state == "Placed" then
		if now < state.dueAt then
			if not views[state.id] and mayShow(state, now) and near(state.at) then
				SoundController.play(if state.kind == "Bomb" then "BombSet" else "FlashSet")
			end
			add(state)
		end
		return
	end
	local shown = mayShow(state, now)
	drop(state.id)
	if now < state.dueAt + 1 and shown then
		local burst = state.state == "Burst"
		wave(state, burst)
		if near(state.at) then
			SoundController.play(
				if not burst then "Fizzle" elseif state.kind == "Bomb" then "Blast" else "FlashPop"
			)
		end
	end
end

-- Whose Self-Destruct is armed, as far as this client may know.
function FieldController.planter(): string?
	local now = ClientState.now()
	for _, view in views do
		if view.state.planter and now < view.state.dueAt and mayShow(view.state, now) then
			return view.state.planter
		end
	end
	return nil
end

-- What to say about the devices round this player, the most pressing first.
function FieldController.warning(): (string?, Color3)
	local now = ClientState.now()
	local text: string?, color, soonest = nil, AMBER, math.huge
	local root = Actors.root(myKey())
	for _, view in views do
		local state = view.state
		local left = state.dueAt - now
		if left <= 0 or left >= soonest or not mayShow(state, now) then
			continue
		end
		local seconds = math.ceil(left)
		local inside = false
		if root then
			local offset = root.Position - state.at
			local radius = FieldRules.radius(Config, state.kind)
			inside = FieldRules.inside(offset.X, offset.Z, radius, "", "") and math.abs(offset.Y) < 9
		end
		if state.planter == myKey() then
			text, color, soonest = `ARMED • BLAST IN {seconds}`, AMBER, left
		elseif state.kind == "Bomb" and ClientState.viewingHunter() then
			text, color, soonest = `SELF-DESTRUCT • {seconds} • GET OUT OR TAG THEM`, WHITE, left
		elseif state.kind == "Bomb" and inside then
			text, color, soonest = `BLAST IN {seconds} • GET OUT OF THE RING`, AMBER, left
		elseif state.kind == "Flash" and inside then
			text, soonest = `FLASH IN {seconds} • LEAVE THE DOUBLE RING`, left
			color = if ClientState.viewingHunter() then WHITE else CYAN
		end
	end
	return text, color
end

-- How many devices are on this screen now. For the Studio tests.
function FieldController.count(): (number, number)
	local known, shown = 0, 0
	for _, view in views do
		known += 1
		shown += if view.parent then 1 else 0
	end
	return known, shown
end

function FieldController.init()
	folder = Instance.new("Folder")
	folder.Name = "Fields"
	folder.Parent = workspace
	gui = Theme.make("ScreenGui", {
		Name = "Fields",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = -8, -- above the Beast's sight, below any flash
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	remote(NetNames.FieldState).OnClientEvent:Connect(hears)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or new.phase ~= "HuntPhase" then
			clear()
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return FieldController
