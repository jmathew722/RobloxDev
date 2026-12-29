--!strict
-- The Beast's and the Mini's bodies are put on by the server in the middle of play, so they come without
-- Roblox's own Animate script and the camera does not know them. Their owner's client supplies both.
local Players = game:GetService("Players")

local CostumeController = {}

local IDLE, WALK, JUMP = "rbxassetid://180435571", "rbxassetid://180426354", "rbxassetid://125750702" -- Roblox's classics

local function animate(humanoid: Humanoid)
	local animator = humanoid:WaitForChild("Animator", 10)
	if not animator or not animator:IsA("Animator") then
		return
	end
	local function track(id: string, looped: boolean): AnimationTrack
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local loaded = animator:LoadAnimation(animation)
		loaded.Looped = looped
		return loaded
	end
	local idle, walk, jump = track(IDLE, true), track(WALK, true), track(JUMP, false)
	idle:Play()
	humanoid.Running:Connect(function(speed)
		if speed > 0.5 then
			if not walk.IsPlaying then
				walk:Play(0.1)
			end
			walk:AdjustSpeed(speed / 14.5)
		else
			walk:Stop(0.15)
		end
	end)
	humanoid.Jumping:Connect(function(active)
		if active then
			jump:Play(0.1)
		end
	end)
end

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
		animate(humanoid)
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
