--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NetNames"))

local root = script.Parent
local remotes = ReplicatedStorage:WaitForChild(NetNames.Folder, 60)
if not remotes then
	error("[BTA] the server did not start; no remotes found")
end

local ClientState = require(root.ClientState)
local Controllers = root.Controllers
local HUDController = require(Controllers.HUDController)
local ScanController = require(Controllers.ScanController)
local SoundController = require(Controllers.SoundController)
local WeaponController = require(Controllers.WeaponController)
local InputController = require(Controllers.InputController)

-- The curtain goes first, so the Seeker is never shown the normal world.
require(Controllers.VisionController).init()
require(Controllers.CameraController).init()
SoundController.init()
ScanController.init()
WeaponController.init()
HUDController.init()
InputController.init(
	HUDController.ui.fireButton,
	HUDController.ui.scanButton,
	WeaponController.request,
	ScanController.request
);

(remotes:WaitForChild(NetNames.RoundSnapshot) :: RemoteEvent).OnClientEvent:Connect(ClientState.apply)
-- Asking for a snapshot also tells the server this client is ready to play. Retry until answered.
task.spawn(function()
	repeat
		(remotes:WaitForChild(NetNames.RequestSnapshot) :: RemoteEvent):FireServer()
		task.wait(2)
	until ClientState.snapshot.revision >= 0
end)
