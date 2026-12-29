--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NetNames"))

local root = script.Parent
local remotes = ReplicatedStorage:WaitForChild(NetNames.Folder, 60)
if not remotes then
	error("[Mansion] the server did not start; no remotes found")
end

local ClientState = require(root.ClientState)
local Controllers = root.Controllers
local AbilityController = require(Controllers.AbilityController)
local CameraController = require(Controllers.CameraController)
local EffectsController = require(Controllers.EffectsController)
local HUDController = require(Controllers.HUDController)
local InputController = require(Controllers.InputController)
local MapController = require(Controllers.MapController)
local PoseController = require(Controllers.PoseController)
local ScanController = require(Controllers.ScanController)
local SoundController = require(Controllers.SoundController)
local SpectatorController = require(Controllers.SpectatorController)
local VisionController = require(Controllers.VisionController)
local WeaponController = require(Controllers.WeaponController)

-- The curtain goes first, so the Hunter is never shown the normal world.
VisionController.init()
MapController.init()
CameraController.init()
EffectsController.init()
SoundController.init()
ScanController.init()
WeaponController.init()
AbilityController.init()
PoseController.init()
SpectatorController.init()
HUDController.init()
InputController.init({
	fire = HUDController.ui.fireButton,
	scan = HUDController.ui.scanButton,
	sweep = HUDController.ui.sweepButton,
	ability = HUDController.ui.abilityButton,
}, {
	attack = WeaponController.request,
	release = WeaponController.release,
	sweep = WeaponController.sweep,
	scan = ScanController.request,
	ability = AbilityController.request,
	toggleHud = HUDController.toggle,
	spectate = SpectatorController.request,
});

(remotes:WaitForChild(NetNames.RoundSnapshot) :: RemoteEvent).OnClientEvent:Connect(ClientState.apply)
-- Asking for a snapshot also tells the server this client is ready to play. Retry until answered.
task.spawn(function()
	repeat
		(remotes:WaitForChild(NetNames.RequestSnapshot) :: RemoteEvent):FireServer()
		task.wait(2)
	until ClientState.snapshot.revision >= 0
end)
