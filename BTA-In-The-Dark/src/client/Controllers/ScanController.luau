--!strict
-- Draws scan markers. They mark where a Hider was at the scan and never move.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)

local ScanController = {}

type Marker = {
	id: number,
	position: Vector3,
	floor: string,
	frame: Frame,
	ring: Frame,
	arrow: TextLabel,
	label: TextLabel,
}

-- Keeps edge markers clear of the timer and the fire/scan controls.
local DESKTOP_MARGIN_X, TOUCH_MARGIN_X, MAX_MARGIN_Y = 80, 190, 150

local layer: ScreenGui
local markers: { Marker } = {}
local current: Types.ScanResult? = nil
local connection: RBXScriptConnection? = nil
local lastSequence = 0
ScanController.nextScanAt = 0

local function clear()
	if connection then
		connection:Disconnect()
		connection = nil
	end
	for _, marker in markers do
		marker.frame:Destroy()
	end
	markers = {}
	current = nil
end

local function newMarker(data: Types.ScanMarker): Marker
	local frame = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(120, 100),
		BackgroundTransparency = 1,
		Parent = layer,
	}) :: Frame
	local function diamond(size: number, fill: number): Frame
		local item = Theme.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			Rotation = 45,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = fill,
			BorderSizePixel = 0,
			Parent = frame,
		}) :: Frame
		Theme.make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = item })
		return item
	end
	diamond(12, 0)
	local ring = diamond(26, 1)
	local arrow = Theme.label(frame, ">", 24, {
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(30, 30),
		Visible = false,
	})
	local label = Theme.label(frame, "", 14, {
		Position = UDim2.fromScale(0.5, 1),
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		TextWrapped = false,
		BackgroundTransparency = 0.15,
		BackgroundColor3 = Theme.ink,
	})
	return {
		id = data.markerId,
		position = data.position,
		floor = string.upper(data.floorId or ""),
		frame = frame,
		ring = ring,
		arrow = arrow,
		label = label,
	}
end

local function draw()
	local result, camera = current, workspace.CurrentCamera
	if not result or not camera or ClientState.now() >= result.expiresAt or not ClientState.isHunting() then
		clear()
		return
	end
	local size = layer.AbsoluteSize
	local eye = camera.CFrame
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local marginX = if touch then math.min(TOUCH_MARGIN_X, size.X * 0.25) else DESKTOP_MARGIN_X
	local marginY = math.min(MAX_MARGIN_Y, size.Y * 0.25)
	local age = ClientState.now() - result.capturedAt
	for _, marker in markers do
		local point, onScreen = camera:WorldToViewportPoint(marker.position)
		local distance = math.floor((marker.position - eye.Position).Magnitude + 0.5)
		local inside = onScreen
			and point.X > marginX
			and point.X < size.X - marginX
			and point.Y > marginY
			and point.Y < size.Y - marginY
		if inside then
			marker.frame.Position = UDim2.fromOffset(point.X, point.Y)
		else
			-- Direction on screen, correct for targets behind the camera too.
			local offset = eye:PointToObjectSpace(marker.position)
			local direction = Vector2.new(offset.X, -offset.Y)
			if offset.Z > 0 and direction.Magnitude < 0.3 * offset.Z then
				direction = Vector2.new(if offset.X >= 0 then 1 else -1, 0) -- directly behind: turn around
			end
			direction = if direction.Magnitude > 0.001 then direction.Unit else Vector2.new(1, 0)
			local half = size / 2 - Vector2.new(marginX, marginY)
			local reach = math.min(
				half.X / math.max(math.abs(direction.X), 0.001),
				half.Y / math.max(math.abs(direction.Y), 0.001)
			)
			local at = size / 2 + direction * reach
			marker.frame.Position = UDim2.fromOffset(at.X, at.Y)
			marker.arrow.Rotation = math.deg(math.atan2(direction.Y, direction.X))
			marker.arrow.Position = UDim2.new(0.5, direction.X * 34, 0.5, direction.Y * 34)
		end
		marker.arrow.Visible = not inside
		marker.label.Text = ` {marker.floor}  {distance} `
		if not Theme.reducedFlashes then
			local pulse = age % 1
			marker.ring.Size = UDim2.fromOffset(16 + 34 * pulse, 16 + 34 * pulse)
			local stroke = marker.ring:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Transparency = pulse
			end
		end
	end
end

function ScanController.markerCount(): number
	return #markers
end

function ScanController.remove(markerId: number)
	for index, marker in markers do
		if marker.id == markerId then
			marker.frame:Destroy()
			table.remove(markers, index)
			return
		end
	end
end

function ScanController.request()
	if ClientState.isHunting() and ClientState.now() >= ScanController.nextScanAt then
		remote(NetNames.RequestScan):FireServer(ClientState.snapshot.roundId)
	end
end

function ScanController.init()
	layer = Theme.make("ScreenGui", {
		Name = "ScanMarkers",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 5,
		Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui

	remote(NetNames.ScanResult).OnClientEvent:Connect(function(result: Types.ScanResult)
		if
			result.roundId ~= ClientState.snapshot.roundId
			or result.sequence <= lastSequence
			or ClientState.now() >= result.expiresAt
		then
			return
		end
		lastSequence = result.sequence
		clear()
		current = result
		ScanController.nextScanAt = result.nextScanAt
		for _, data in result.markers do
			table.insert(markers, newMarker(data))
		end
		connection = RunService.RenderStepped:Connect(draw)
		draw()
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			clear()
			ScanController.nextScanAt = 0
		elseif not ClientState.isHunting() then
			clear()
		end
	end)
end

return ScanController
