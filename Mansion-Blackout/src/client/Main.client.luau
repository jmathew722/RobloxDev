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
local AdminRunController = require(Controllers.AdminRunController)
local AngelController = require(Controllers.AngelController)
local BulletController = require(Controllers.BulletController)
local AmbientController = require(Controllers.AmbientController)
local BurnController = require(Controllers.BurnController)
local CameraController = require(Controllers.CameraController)
local CosmeticsController = require(Controllers.CosmeticsController)
local CostumeController = require(Controllers.CostumeController)
local EffectsController = require(Controllers.EffectsController)
local EntryController = require(Controllers.EntryController)
local FieldController = require(Controllers.FieldController)
local ZoneController = require(Controllers.ZoneController)
local CatchController = require(Controllers.CatchController)
local GemController = require(Controllers.GemController)
local HUDController = require(Controllers.HUDController)
local HazardController = require(Controllers.HazardController)
local InputController = require(Controllers.InputController)
local LocomotionController = require(Controllers.LocomotionController)
local MapController = require(Controllers.MapController)
local MaskController = require(Controllers.MaskController)
local PoseController = require(Controllers.PoseController)
local RoleController = require(Controllers.RoleController)
local RoleEffects = require(Controllers.RoleEffects)
local SamuraiController = require(Controllers.SamuraiController)
local ScanController = require(Controllers.ScanController)
local SoundController = require(Controllers.SoundController)
local SpectatorController = require(Controllers.SpectatorController)
local TradeController = require(Controllers.TradeController)
local ViewmodelController = require(Controllers.ViewmodelController)
local VisionController = require(Controllers.VisionController)
local WeaponController = require(Controllers.WeaponController)

-- The curtain goes first, so the Hunter is never shown the normal world.
VisionController.init()
MapController.init()
CameraController.init()
EffectsController.init()
ViewmodelController.init()
AmbientController.init()
BurnController.init()
BulletController.init()
RoleController.init()
SoundController.init()
ScanController.init()
WeaponController.init()
AbilityController.init()
PoseController.init()
CostumeController.init()
CosmeticsController.init()
AngelController.init()
FieldController.init()
ZoneController.init()
MaskController.init()
EntryController.init()
RoleEffects.init()
SpectatorController.init()
HUDController.init()
SamuraiController.init()
HazardController.init()
GemController.init()
CatchController.init()
TradeController.init()
AdminRunController.init()
LocomotionController.init()
local buttons: { [string]: GuiButton } = {}
for name, action in HUDController.ui.actions do
	buttons[name] = action.button
end
InputController.init(buttons, {
	attack = WeaponController.request,
	release = WeaponController.release,
	sweep = WeaponController.sweep,
	scan = ScanController.request,
	ability = AbilityController.request,
	spectate = SpectatorController.request,
})

local snapshots = remotes:WaitForChild(NetNames.RoundSnapshot) :: RemoteEvent
snapshots.OnClientEvent:Connect(ClientState.apply)
-- Asking for a snapshot also tells the server this client is ready to play. Retry until answered.
task.spawn(function()
	repeat
		(remotes:WaitForChild(NetNames.RequestSnapshot) :: RemoteEvent):FireServer()
		task.wait(2)
	until ClientState.snapshot.revision >= 0
end)
