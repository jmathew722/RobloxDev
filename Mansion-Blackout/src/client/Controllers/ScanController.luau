--!strict
-- The scan reveal: every remaining Hider outlined through walls, moving, for a few seconds. It is
-- drawn in its own see-through layer above the Hunter's view and torn down when time is up.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local CharacterProxies = require(script.Parent.CharacterProxies)

local ScanController = {}

local MARGIN_X, MARGIN_Y = 90, 120

local gui: ScreenGui
local camera: Camera
local figures: CharacterProxies.CharacterProxies
local current: Types.ScanStart? = nil
local labels: { [number]: TextLabel } = {}
local connection: RBXScriptConnection? = nil
local lastSequence = 0
ScanController.nextScanAt = 0

local function clear()
	if connection then
		connection:Disconnect()
		connection = nil
	end
	current = nil
	figures:clear()
	for _, label in labels do
		label:Destroy()
	end
	labels = {}
	gui.Enabled = false
end

local function label(userId: number): TextLabel
	local item = labels[userId]
	if not item then
		item = Theme.label(gui, "", 14, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			TextWrapped = false,
			BackgroundTransparency = 0.15,
			BackgroundColor3 = Theme.ink,
		})
		labels[userId] = item
	end
	return item :: TextLabel
end

local function draw()
	local reveal, view = current, workspace.CurrentCamera
	if
		not reveal
		or not view
		or ClientState.now() >= reveal.expiresAt
		or ClientState.snapshot.phase ~= "HuntPhase"
		or not ClientState.viewingHunter()
	then
		clear()
		return
	end
	gui.Enabled = true
	camera.CFrame = view.CFrame
	camera.FieldOfView = view.FieldOfView

	local targets: { Player } = {}
	local floors: { [Player]: string } = {}
	local shown: { [number]: boolean } = {}
	for _, target in reveal.targets do
		local player = Players:GetPlayerByUserId(target.userId)
		if player then
			table.insert(targets, player)
			floors[player] = string.upper(target.floorId or "")
		end
	end
	figures:refresh(targets)
	figures:move()

	-- Floor and distance beside each one; off screen it sits at the edge in that direction.
	local size = gui.AbsoluteSize
	local eye = view.CFrame
	for _, player in targets do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			continue
		end
		local above = root.Position + Vector3.new(0, 3.6, 0)
		local point, onScreen = view:WorldToViewportPoint(above)
		local distance = math.floor((root.Position - eye.Position).Magnitude + 0.5)
		local text = label(player.UserId)
		shown[player.UserId] = true
		if onScreen and point.X > 0 and point.X < size.X and point.Y > 0 and point.Y < size.Y then
			text.Position = UDim2.fromOffset(point.X, point.Y)
			text.Text = ` {floors[player]}  {distance} `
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
			text.Text = ` {arrow}  {floors[player]}  {distance} `
		end
	end
	for userId, item in labels do
		item.Visible = shown[userId] == true
	end
end

function ScanController.markerCount(): number
	return if current then #current.targets else 0
end

function ScanController.request()
	if ClientState.isHunting() and ClientState.now() >= ScanController.nextScanAt then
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
			or reveal.sequence < lastSequence
			or ClientState.now() >= reveal.expiresAt
		then
			return
		end
		lastSequence = reveal.sequence
		clear()
		current = reveal
		ScanController.nextScanAt = reveal.nextScanAt
		connection = RunService.RenderStepped:Connect(draw)
	end)
	remote(NetNames.ScanRemove).OnClientEvent:Connect(function(data)
		local reveal = current
		if reveal and data.roundId == reveal.roundId then
			for index, target in reveal.targets do
				if target.userId == data.userId then
					table.remove(reveal.targets, index)
					break
				end
			end
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			clear()
			ScanController.nextScanAt = 0
		elseif new.phase ~= "HuntPhase" or not ClientState.viewingHunter() then
			clear()
		end
	end)
end

return ScanController
