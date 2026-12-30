--!strict
-- How much spare decoration this device should be given: Low, Medium or High. The player may choose in
-- Options, for this visit; on Auto, Roblox's own graphics setting decides, and where that is automatic too a
-- phone or tablet counts as small. Only decoration ever depends on it: flames, alerts, burning furniture,
-- attacks and who may be seen are the same on every level. Picture sizes are left to Roblox, which already
-- loads smaller ones on smaller devices; keeping sets of our own would only cost memory.
local UserInputService = game:GetService("UserInputService")

local Quality = {}

export type Level = "Low" | "Medium" | "High"
Quality.CHOICES = { "Auto", "Low", "Medium", "High" }
Quality.choice = "Auto"
Quality.force = nil :: boolean? -- the Studio tests set it

local listeners: { () -> () } = {}

local function automatic(): Level
	local ok, level = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	if ok and level ~= Enum.SavedQualitySetting.Automatic then
		return if level.Value >= 8 then "High" elseif level.Value >= 4 then "Medium" else "Low"
	end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Low" else "Medium"
end

function Quality.level(): Level
	if Quality.force ~= nil then
		return if Quality.force then "Medium" else "Low"
	end
	return if Quality.choice == "Auto" then automatic() else Quality.choice :: Level
end

function Quality.rich(): boolean
	return Quality.level() ~= "Low"
end

-- For things made once and kept: make them again when the player chooses another level.
function Quality.onChange(listener: () -> ())
	table.insert(listeners, listener)
end

function Quality.choose(choice: string)
	if choice ~= Quality.choice and table.find(Quality.CHOICES, choice) then
		Quality.choice = choice
		for _, listener in listeners do
			listener()
		end
	end
end

function Quality.next()
	local at = table.find(Quality.CHOICES, Quality.choice) or 1
	Quality.choose(Quality.CHOICES[at % #Quality.CHOICES + 1])
end

return Quality
