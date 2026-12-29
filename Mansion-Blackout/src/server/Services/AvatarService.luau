--!strict
-- Makes the one blocky figure everybody wears. It becomes StarterCharacter, so nobody's own avatar is
-- ever loaded, and bots are copies of the very same model.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Outfits = require(ReplicatedStorage.Shared.Outfits)

local AvatarService = {}

local rig: Model

-- Yields. Must finish before the first character loads.
function AvatarService.init()
	local delay = 1
	while true do
		local ok, result = pcall(function()
			return Players:CreateHumanoidModelFromDescriptionAsync(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R6
			)
		end)
		if ok and result then
			rig = result
			break
		end
		warn(`[Avatar] could not make the figure, retrying: {result}`)
		task.wait(delay)
		delay = math.min(10, delay * 2)
	end
	for _, item in rig:GetDescendants() do
		if
			item:IsA("Accessory")
			or item:IsA("Clothing")
			or item:IsA("ShirtGraphic")
			or item:IsA("BaseScript")
		then
			item:Destroy()
		end
	end
	local head = rig:FindFirstChild("Head") :: BasePart
	if not head:FindFirstChildOfClass("Decal") then
		local face = Instance.new("Decal")
		face.Name = "face"
		face.Texture = "rbxasset://textures/face.png"
		face.Face = Enum.NormalId.Front
		face.Parent = head
	end
	local humanoid = rig:FindFirstChildOfClass("Humanoid") :: Humanoid
	-- Names or health bars above heads would give Hiders away.
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	Outfits.plain(rig)
	rig.Name = "StarterCharacter"
	rig.Parent = StarterPlayer
	local shown = rig:Clone() -- for the previews in the shop
	shown.Name = "Rig"
	shown.Parent = ReplicatedStorage
end

function AvatarService.new(name: string): Model
	local model = rig:Clone()
	model.Name = name
	return model
end

return AvatarService
