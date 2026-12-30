--!strict
-- The Beast's and the Mini's bodies are put on by the server in the middle of play, so the camera does not
-- know them. Their owner's client tells it. How they move is LocomotionController's.
local Players = game:GetService("Players")

local CostumeController = {}

local function wear(character: Model)
	if not character:GetAttribute("Costume") then
		return
	end
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") and Players.LocalPlayer.Character == character then
		local camera = workspace.CurrentCamera
		if camera then
			camera.CameraSubject = humanoid
		end
	end
end

function CostumeController.init()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(wear)
	if player.Character then
		task.spawn(wear, player.Character)
	end
end

return CostumeController
