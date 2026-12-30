--!strict
-- What the Flamethrower's one bar says: how full it is and the words on it. Worked out from the server's own
-- times every frame, so hiding the screen or a late message never leaves it wrong. Runs offline.

local ChargeRules = {}

export type Look = { state: string, text: string, fill: number }

function ChargeRules.look(
	config: any,
	state: string?,
	chargeEndsAt: number,
	fireEndsAt: number,
	now: number
): Look
	if state == "Charging" and now < chargeEndsAt then
		local left = chargeEndsAt - now
		return {
			state = "Charging",
			text = "CHARGING",
			fill = math.clamp(1 - left / config.FlameChargeSeconds, 0, 1),
		}
	elseif (state == "Charging" or state == "Firing") and now < fireEndsAt then
		local left = math.min(fireEndsAt - now, config.FlameFireSeconds)
		return {
			state = "Firing",
			text = string.format("FIRE  %.1fs", left),
			fill = math.clamp(left / config.FlameFireSeconds, 0, 1),
		}
	elseif state == "Charging" or state == "Firing" or state == "Spent" then
		return { state = "Spent", text = "RELEASE TO RECHARGE", fill = 0 }
	end
	return { state = "Ready", text = "HOLD TO CHARGE", fill = 0 }
end

return ChargeRules
