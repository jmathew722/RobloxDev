--!strict
-- For the Beast with the Boost circle: a small arrow for three seconds towards the place somebody came in
-- by. It turns with the camera, but the place itself is fixed: it says nothing about where they went.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EntryRules = require(ReplicatedStorage.Shared.EntryRules)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local MaskController = require(script.Parent.MaskController)

local EntryController = {}

type Arrow = { at: Vector3, untilAt: number, label: TextLabel }

local RADIUS, SIZE = 74, 16 -- pixels: from the middle of the screen, and across
local gui: ScreenGui
local arrows: { [number]: Arrow } = {}

local function drop(id: number?)
	local arrow = id and arrows[id]
	if id and arrow then
		arrow.label:Destroy()
		arrows[id] = nil
	end
end

-- For the Studio tests: how many can be seen, and which way the newest points, in degrees.
function EntryController.shown(): (number, number?)
	local count, newest, angle = 0, 0, nil :: number?
	for id, arrow in arrows do
		if arrow.label.Visible then
			count += 1
			if id > newest then
				newest, angle = id, arrow.label.Rotation
			end
		end
	end
	return count, angle
end

local function draw()
	local camera = workspace.CurrentCamera
	local s, now = ClientState.snapshot, ClientState.now()
	local on = camera ~= nil
		and ClientState.isSeeker()
		and s.phase == "HuntPhase"
		and s.loadout.circle == "Boost"
		and not MaskController.isOn() -- the time runs on behind a mask
	for id, arrow in arrows do
		if now >= arrow.untilAt then
			drop(id)
			continue
		end
		local look = if camera then camera.CFrame.LookVector * Vector3.new(1, 0, 1) else Vector3.zero
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local offset = if root and root:IsA("BasePart")
			then (arrow.at - root.Position) * Vector3.new(1, 0, 1)
			else Vector3.zero
		local clear = on and look.Magnitude > 1e-3 and offset.Magnitude > 0.05
		arrow.label.Visible = clear
		if clear and camera then
			local forward = look.Unit
			local right = forward:Cross(Vector3.yAxis)
			local angle = EntryRules.bearing(offset.X, offset.Z, forward.X, forward.Z, right.X, right.Z)
			arrow.label.Position = UDim2.new(0.5, math.sin(angle) * RADIUS, 0.5, -math.cos(angle) * RADIUS)
			arrow.label.Rotation = math.deg(angle)
			arrow.label.TextTransparency = math.clamp(1 - (arrow.untilAt - now) / 0.4, 0, 1) * 0.6
		end
	end
end

function EntryController.init()
	gui = Theme.make("ScreenGui", {
		Name = "Entries",
		ResetOnSpawn = false,
		DisplayOrder = 9,
		ScreenInsets = Enum.ScreenInsets.None,
		IgnoreGuiInset = true,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	remote(NetNames.EntryCue).OnClientEvent:Connect(function(cue: Types.EntryCue)
		drop(cue.replaces)
		drop(cue.id)
		if cue.at and cue.untilAt and cue.roundId == ClientState.snapshot.roundId then
			arrows[cue.id] = {
				at = cue.at,
				untilAt = cue.untilAt,
				label = Theme.label(gui, "▲", SIZE, {
					Name = "Entry",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(SIZE + 4, SIZE + 4),
					TextStrokeTransparency = 0.4,
					TextWrapped = false,
					Visible = false,
				}),
			}
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or new.phase ~= "HuntPhase" then
			for id in arrows do
				drop(id)
			end
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return EntryController
