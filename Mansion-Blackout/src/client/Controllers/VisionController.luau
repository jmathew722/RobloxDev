--!strict
-- The Hunter's sight: a full-screen black view with white outlines. While the Hunter's view is on
-- the curtain is up first and only comes down after the role ends, so a failure shows black, not colour.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.Parent.ClientState)
local Registry = require(script.Parent.VisionProxyRegistry)

local VisionController = {}
VisionController.HANDS_VIEW = 60 -- the field of view the weapon is drawn with, whatever the player's own is

local STEP_NAME = "Mansion_HunterVision"
local UPDATE_INTERVAL = 0.1

local gui: ScreenGui
local viewport: ViewportFrame
local status: TextLabel
local camera: Camera
local world: WorldModel
local hands: ViewportFrame -- the weapon in front of the eyes, lit and in colour
local handsWorld: WorldModel
local registry: Registry.Registry? = nil
local built: { [string]: Registry.Registry } = {} -- one per map variant
local building = false
local active = false
local lineScale = 1
local broken: { [string]: boolean } = {} -- in the real map, this round
local bubblesWereEnabled = true
local hushed: { [string]: boolean } = {} -- who wants the chat bubbles away

function VisionController.hush(reason: string, on: boolean)
	-- Chat bubbles draw above ScreenGuis and would show Hiders through walls.
	local bubbles = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	local before = next(hushed) ~= nil
	hushed[reason] = if on then true else nil
	local after = next(hushed) ~= nil
	if bubbles and before ~= after then
		if after then
			bubblesWereEnabled = bubbles.Enabled
		end
		bubbles.Enabled = not after and bubblesWereEnabled
	end
end

-- Switches to the outlines of the current map, building them the first time.
local function build()
	if building then
		return
	end
	local variant = ClientState.snapshot.mapId
	local ready = built[variant]
	if not ready then
		building = true
		local ok, result = pcall(Registry.new, world, Config.VisionDistance, variant)
		building = false
		if not ok then
			warn("[Vision] could not build the outline view: " .. tostring(result))
			return
		end
		ready = result
		built[variant] = result
	end
	if registry ~= ready then
		if registry then
			registry:hideAll()
		end
		registry = ready
	end
	ready:setWidth(lineScale)
	ready.range = ClientState.snapshot.visionRange
	ready:setClear(ClientState.snapshot.clearView)
	ready:setBroken(broken)
end

local sinceUpdate = math.huge

local function render(dt: number)
	local view = workspace.CurrentCamera
	local map = registry
	if not map or map ~= built[ClientState.snapshot.mapId] or not view then
		viewport.Visible, hands.Visible = false, false
		status.Text = if building
			then "Your eyes are adjusting..."
			else "Outline sight failed to start. Hold on for the next round."
		return
	end
	camera.CFrame = view.CFrame
	camera.FieldOfView = view.FieldOfView
	sinceUpdate += dt
	if sinceUpdate >= UPDATE_INTERVAL then
		sinceUpdate = 0
		map:update(view.CFrame.Position)
	end
	viewport.Visible, hands.Visible = true, true
	status.Text = ""
end

local function start()
	if active then
		return
	end
	active = true
	gui.Enabled = true
	sinceUpdate = math.huge
	VisionController.hush("Sight", true)
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
		local ok, err = pcall(render, dt)
		if not ok then
			viewport.Visible, hands.Visible = false, false
			status.Text = "Outline sight hit a problem."
			warn("[Vision] " .. tostring(err))
		end
	end)
end

local function stop()
	if not active then
		return
	end
	active = false
	RunService:UnbindFromRenderStep(STEP_NAME)
	if registry then
		registry:hideAll()
	end
	viewport.Visible, hands.Visible = false, false
	gui.Enabled = false
	VisionController.hush("Sight", false)
end

-- How many wall and furniture pieces are gone from the outline view.
function VisionController.brokenCount(): number
	local count = 0
	for _ in broken do
		count += 1
	end
	return count
end

-- The Wallbreaker removed these for the rest of the round.
function VisionController.breakGroups(groups: { string })
	local set = table.clone(broken)
	for _, id in groups do
		set[id] = true
	end
	broken = set
	if registry then
		registry:setBroken(set)
	end
end

function VisionController.setLineScale(scale: number)
	lineScale = scale
	if registry then
		registry:setWidth(scale)
	end
end

-- For effects that belong in the Hunter's view (the circle, the sweep outline).
function VisionController.world(): WorldModel
	return world
end

-- Only the Beast's own weapon and hand go in here. It is a picture of its own on top of the outlines, so it
-- can have light and colour without lighting anything in the dark.
function VisionController.hands(): WorldModel
	return handsWorld
end

function VisionController.isActive(): boolean
	return active
end

function VisionController.init()
	gui = Instance.new("ScreenGui")
	gui.Name = "SeekerVision"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.DisplayOrder = -10
	gui.Enabled = false

	local curtain = Instance.new("Frame")
	curtain.Name = "Curtain"
	curtain.Size = UDim2.fromScale(1, 1)
	curtain.BackgroundColor3 = Color3.new()
	curtain.BorderSizePixel = 0
	curtain.Parent = gui

	status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Size = UDim2.fromScale(1, 1)
	status.Font = Enum.Font.GothamMedium
	status.TextSize = 20
	status.TextColor3 = Color3.fromRGB(240, 234, 220)
	status.Text = ""
	status.Parent = curtain

	viewport = Instance.new("ViewportFrame")
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundColor3 = Color3.new()
	viewport.BackgroundTransparency = 0
	viewport.BorderSizePixel = 0
	-- Flat light: black stays black, white stays white, nothing is shaded.
	viewport.Ambient = Color3.new(1, 1, 1)
	viewport.LightColor = Color3.new()
	viewport.Visible = false
	viewport.ZIndex = 2
	viewport.Parent = gui

	camera = Instance.new("Camera")
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	world = Instance.new("WorldModel")
	world.Parent = viewport

	hands = Instance.new("ViewportFrame")
	hands.Name = "Hands"
	hands.Size = UDim2.fromScale(1, 1)
	hands.BackgroundTransparency = 1
	hands.BorderSizePixel = 0
	hands.Ambient = Color3.fromRGB(112, 112, 120)
	hands.LightColor = Color3.fromRGB(170, 163, 152)
	hands.LightDirection = Vector3.new(-0.6, -1, -0.8)
	hands.Active = false
	hands.Visible = false
	hands.ZIndex = 3
	hands.Parent = gui
	local handsCamera = Instance.new("Camera")
	handsCamera.CFrame = CFrame.identity
	handsCamera.FieldOfView = VisionController.HANDS_VIEW
	handsCamera.Parent = hands
	hands.CurrentCamera = handsCamera
	handsWorld = Instance.new("WorldModel")
	handsWorld.Parent = hands

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	task.spawn(build)

	ClientState.onChange(function(new, old)
		-- Snapshots carry the whole list, which also covers late joiners and the start of a new round.
		if new ~= old then
			broken = {}
			VisionController.breakGroups(new.broken)
			-- The Beast's Visibility upgrade: outlines reach farther. It never adds a Hider to the view.
			if registry then
				registry.range = new.visionRange
				registry:setClear(new.clearView)
			end
		end
		if new.mapId ~= old.mapId then
			task.spawn(build)
		end
		if ClientState.viewingHunter() then
			start()
			if registry ~= built[new.mapId] or not registry then
				task.spawn(build)
			end
		else
			stop()
		end
	end)
end

return VisionController
