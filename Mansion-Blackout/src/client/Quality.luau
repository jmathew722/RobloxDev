--!strict
-- How much spare decoration this device should be given. Roblox's own graphics setting decides; on
-- Automatic, a phone or tablet counts as small.
local UserInputService = game:GetService("UserInputService")

local Quality = {}

Quality.force = nil :: boolean? -- the Studio tests set it

function Quality.rich(): boolean
	if Quality.force ~= nil then
		return Quality.force
	end
	local ok, level = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	if ok and level ~= Enum.SavedQualitySetting.Automatic then
		return level.Value >= 4
	end
	return not UserInputService.TouchEnabled or UserInputService.KeyboardEnabled
end

return Quality
