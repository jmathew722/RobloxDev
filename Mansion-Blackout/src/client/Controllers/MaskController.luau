--!strict
-- What a Flashbang does to this player's eyes: one still sheet of black or white over the whole world until
-- the moment the server gave. It takes no input: walking, looking, shooting and every button carry on.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local VisionController = require(script.Parent.VisionController)

local MaskController = {}

local SOFT = Color3.fromRGB(112, 114, 120) -- instead of white, for eyes that need it
local ORDER = 11 -- the world and the crosshair are under this, the round's buttons (12) over it

local gui: ScreenGui
local sheet: Frame
local state: Types.SenseState? = nil
local lifted: { [ScreenGui]: number } = {}

function MaskController.isOn(): boolean
	return gui ~= nil and gui.Enabled
end

function MaskController.color(): string?
	return if state and gui.Enabled then state.color else nil
end

-- Roblox's own thumbstick and jump button stay in sight.
local function liftTouch(on: boolean)
	local touch = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local item = touch and touch:FindFirstChild("TouchGui")
	if on and item and item:IsA("ScreenGui") and not lifted[item] then
		lifted[item] = item.DisplayOrder
		item.DisplayOrder = ORDER + 1
	elseif not on then
		for screen, order in lifted do
			screen.DisplayOrder = order
		end
		lifted = {}
	end
end

local function update()
	local s, current = ClientState.snapshot, state
	local on = current ~= nil
		and ClientState.now() < current.untilAt
		and s.roundId == current.roundId
		and s.phase == "HuntPhase"
		and s.status == "Active"
		and ClientState.spectating == nil
	if on and current then
		sheet.BackgroundColor3 = if current.color == "Black"
			then Color3.new()
			elseif Theme.softFlash then SOFT
			else Color3.new(1, 1, 1)
	elseif current then
		state = nil
	end
	if gui.Enabled ~= on then
		gui.Enabled = on
		VisionController.hush("Mask", on) -- chat bubbles would show through
		liftTouch(on)
	elseif on then
		liftTouch(true)
	end
end

function MaskController.init()
	gui = Theme.make("ScreenGui", {
		Name = "Mask",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = ORDER,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	sheet = Theme.make("Frame", {
		Name = "Sheet",
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		Active = false,
		Interactable = false,
		Selectable = false,
		Parent = gui,
	}) :: Frame
	remote(NetNames.SenseState).OnClientEvent:Connect(function(new: Types.SenseState)
		-- An older one that arrives late must not replace or shorten a newer one.
		if state and state.roundId == new.roundId and new.version <= state.version then
			return
		end
		state = new
		update()
	end)
	ClientState.onChange(update)
	RunService.RenderStepped:Connect(update)
end

return MaskController
