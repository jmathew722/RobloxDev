--!strict
-- What the Beast is allowed to see for a few seconds: its scan (everyone), a Scream (one Hider) or its
-- Mini's alert (one Hider). Each reveal ends by itself; what shows is all of them together. Drawn in a
-- see-through layer above the Hunter's view and torn down with the last one.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local CharacterProxies = require(script.Parent.CharacterProxies)

local ScanController = {}

local MARGIN_X, MARGIN_Y = 90, 120

local gui: ScreenGui
local camera: Camera
local figures: CharacterProxies.CharacterProxies
local grants: { [string]: Types.ScanStart } = {}
local labels: { [string]: TextLabel } = {}
local connection: RBXScriptConnection? = nil
local lastSequence: { [string]: number } = {}
ScanController.nextScanAt = 0

local function clear()
	if connection then
		connection:Disconnect()
		connection = nil
	end
	grants = {}
	figures:clear()
	for _, label in labels do
		label:Destroy()
	end
	labels = {}
	gui.Enabled = false
end

local function label(key: string): TextLabel
	local item = labels[key]
	if not item then
		item = Theme.label(gui, "", 14, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			TextWrapped = false,
			BackgroundTransparency = 0.15,
			BackgroundColor3 = Theme.ink,
		})
		labels[key] = item
	end
	return item :: TextLabel
end

-- Everyone some reveal still covers, once each. Forgets reveals that are over.
local function targets(): { Types.ScanTarget }
	local list: { Types.ScanTarget }, listed: { [string]: boolean } = {}, {}
	for source, grant in grants do
		if ClientState.now() >= grant.expiresAt then
			grants[source] = nil
			continue
		end
		for _, target in grant.targets do
			if not listed[target.key] then
				listed[target.key] = true
				table.insert(list, target)
			end
		end
	end
	return list
end

local function draw()
	local view = workspace.CurrentCamera
	local revealed = targets()
	if
		not view
		or not next(grants)
		or ClientState.snapshot.phase ~= "HuntPhase"
		or not ClientState.viewingHunter()
	then
		clear()
		return
	end
	gui.Enabled = true
	camera.CFrame = view.CFrame
	camera.FieldOfView = view.FieldOfView

	local bodies: { Model } = {}
	local shown: { [string]: boolean } = {}
	for _, target in revealed do
		local character = Actors.character(target.key)
		if character then
			table.insert(bodies, character)
		end
	end
	figures:refresh(bodies)
	figures:move()

	-- Floor and distance beside each one; off screen it sits at the edge in that direction.
	local size = gui.AbsoluteSize
	local eye = view.CFrame
	for _, target in revealed do
		local root = Actors.root(target.key)
		if not root then
			continue
		end
		local floor = string.upper(target.floorId or "")
		local above = root.Position + Vector3.new(0, 3.6, 0)
		local point, onScreen = view:WorldToViewportPoint(above)
		local distance = math.floor((root.Position - eye.Position).Magnitude + 0.5)
		local text = label(target.key)
		shown[target.key] = true
		if onScreen and point.X > 0 and point.X < size.X and point.Y > 0 and point.Y < size.Y then
			text.Position = UDim2.fromOffset(point.X, point.Y)
			text.Text = ` {floor}  {distance} `
		else
			local offset = eye:PointToObjectSpace(root.Position)
			local direction = Vector2.new(offset.X, -offset.Y)
			if offset.Z > 0 and direction.Magnitude < 0.3 * offset.Z then
				direction = Vector2.new(if offset.X >= 0 then 1 else -1, 0) -- directly behind
			end
			direction = if direction.Magnitude > 0.001 then direction.Unit else Vector2.new(1, 0)
			local half = size / 2 - Vector2.new(MARGIN_X, MARGIN_Y)
			local reach = math.min(
				half.X / math.max(math.abs(direction.X), 0.001),
				half.Y / math.max(math.abs(direction.Y), 0.001)
			)
			local at = size / 2 + direction * reach
			text.Position = UDim2.fromOffset(at.X, at.Y)
			local arrow = if math.abs(direction.X) > math.abs(direction.Y)
				then (if direction.X > 0 then ">" else "<")
				else (if direction.Y > 0 then "v" else "^")
			text.Text = ` {arrow}  {floor}  {distance} `
		end
	end
	for key, item in labels do
		item.Visible = shown[key] == true
	end
end

function ScanController.markerCount(): number
	return #targets()
end

function ScanController.request()
	if
		ClientState.isHunting()
		and ClientState.snapshot.loadout.ability == "Scan"
		and ClientState.now() >= ScanController.nextScanAt
	then
		remote(NetNames.RequestScan):FireServer(ClientState.snapshot.roundId)
	end
end

function ScanController.init()
	gui = Theme.make("ScreenGui", {
		Name = "ScanReveal",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = -9, -- above the Hunter's view, below the HUD
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	local viewport = Theme.make("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Ambient = Color3.new(1, 1, 1),
		LightColor = Color3.new(),
		Parent = gui,
	}) :: ViewportFrame
	camera = Instance.new("Camera")
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	figures = CharacterProxies.new(world)

	remote(NetNames.ScanStart).OnClientEvent:Connect(function(reveal: Types.ScanStart)
		if
			reveal.roundId ~= ClientState.snapshot.roundId
			or reveal.sequence <= (lastSequence[reveal.source] or 0)
			or not ClientState.viewingHunter()
			or ClientState.now() >= reveal.expiresAt
		then
			return
		end
		lastSequence[reveal.source] = reveal.sequence
		grants[reveal.source] = reveal
		ScanController.nextScanAt = reveal.nextScanAt
		if not connection then
			connection = RunService.RenderStepped:Connect(draw)
		end
	end)
	remote(NetNames.ScanRemove).OnClientEvent:Connect(function(data)
		if data.source then
			local reveal = grants[data.source]
			if reveal and reveal.roundId == data.roundId then
				grants[data.source] = nil
			end
			return
		end
		for _, reveal in grants do
			for index, target in reveal.targets do
				if data.roundId == reveal.roundId and target.key == data.key then
					table.remove(reveal.targets, index)
					break
				end
			end
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			clear()
			lastSequence = {}
			ScanController.nextScanAt = 0
		elseif new.phase ~= "HuntPhase" or not ClientState.viewingHunter() then
			clear()
		end
	end)
end

return ScanController
