--!strict
-- How a Flashbang flies and where it comes to rest. The server throws with this and the thrower's own screen
-- draws its guide with it, so the guide ends where the device will lie. The flight itself is the syringe's,
-- with numbers of its own.
local Syringe = require(script.Parent.Syringe)

local FlashToss = {}

local DROP = 40 -- the most it can fall after it has met a wall or run out of reach

export type Landing = { at: Vector3, time: number, bounced: Vector3? }

local cached: { [any]: any } = {}

-- The syringe's numbers, but the Flashbang's.
function FlashToss.profile(config: any): any
	local profile = cached[config]
	if not profile or profile.InjectorRange ~= config.FlashRange then
		profile = {
			InjectorSpeed = config.FlashThrowSpeed,
			InjectorGravity = config.FlashThrowGravity,
			InjectorLife = config.FlashThrowLife,
			InjectorRange = config.FlashRange,
			InjectorMaxPitch = config.InjectorMaxPitch,
			InjectorRadius = 0.35,
		}
		cached[config] = profile
	end
	return profile
end

function FlashToss.launch(config: any, root: Vector3, aim: Vector3): Syringe.Flight
	return Syringe.launch(FlashToss.profile(config), root, aim, 1)
end

-- The floor under a point. It may not lie on anything that can break away, so it falls past furniture.
local function floorUnder(from: Vector3, params: RaycastParams): Vector3?
	local at, left = from, DROP
	while left > 0 do
		local hit = workspace:Raycast(at, Vector3.new(0, -left, 0), params)
		if not hit then
			return nil
		elseif hit.Normal.Y >= 0.5 and not hit.Instance:GetAttribute("BreakableGroupId") then
			return hit.Position
		end
		left -= at.Y - hit.Position.Y + 0.05
		at = hit.Position - Vector3.new(0, 0.05, 0)
	end
	return nil
end

-- Where it lies once this contact has stopped it: right there on a floor, or straight down from there.
function FlashToss.settle(contact: Syringe.Contact, params: RaycastParams): Vector3?
	local off = if contact.kind == "Wall" then contact.normal * 0.4 else Vector3.zero
	return floorUnder(contact.position + off + Vector3.new(0, 0.1, 0), params)
end

return FlashToss
