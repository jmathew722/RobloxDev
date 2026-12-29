--!strict
-- Do two standard bodies really touch? Bodies are upright boxes turned only around the vertical.
-- Plain numbers, so it runs offline.

local ContactRules = {}

-- Half sizes of the blocky rig: arms included across, torso deep, head to foot.
ContactRules.HALF_WIDTH = 2
ContactRules.HALF_DEPTH = 0.5
ContactRules.HALF_HEIGHT = 2.5

-- The half width that makes the Beast's whole reach to the side `width` times as wide. Forwards nothing
-- changes.
function ContactRules.widen(tolerance: number, width: number): number
	return (ContactRules.HALF_WIDTH + tolerance) * width - tolerance
end

export type Body = { x: number, y: number, z: number, yaw: number, half: number? } -- half: its own half width

function ContactRules.touching(a: Body, b: Body, tolerance: number): boolean
	if math.abs(a.y - b.y) > ContactRules.HALF_HEIGHT * 2 + tolerance then
		return false
	end
	local dx, dz = b.x - a.x, b.z - a.z
	-- Separating axis test on the floor plan: two axes from each box.
	for _, yaw in { a.yaw, a.yaw + math.pi / 2, b.yaw, b.yaw + math.pi / 2 } do
		local ax, az = math.cos(yaw), -math.sin(yaw)
		local function reach(body: Body): number
			local c, s = math.cos(body.yaw), math.sin(body.yaw)
			return (body.half or ContactRules.HALF_WIDTH) * math.abs(c * ax - s * az)
				+ ContactRules.HALF_DEPTH * math.abs(s * ax + c * az)
		end
		if math.abs(dx * ax + dz * az) > reach(a) + reach(b) + tolerance then
			return false
		end
	end
	return true
end

local function lerp(a: Body, b: Body, t: number): Body
	return {
		x = a.x + (b.x - a.x) * t,
		y = a.y + (b.y - a.y) * t,
		z = a.z + (b.z - a.z) * t,
		yaw = b.yaw,
		half = b.half,
	}
end

-- Did the bodies touch at any moment between two samples? A jump longer than maxStep is a teleport, so
-- only its end point counts. Returns how far through the step they touched.
function ContactRules.swept(
	a0: Body,
	a1: Body,
	b0: Body,
	b1: Body,
	tolerance: number,
	maxStep: number
): number?
	local function travel(p: Body, q: Body): number
		return math.sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2)
	end
	if travel(a0, a1) > maxStep or travel(b0, b1) > maxStep then
		return if ContactRules.touching(a1, b1, tolerance) then 1 else nil
	end
	local steps = math.max(1, math.ceil((travel(a0, a1) + travel(b0, b1)) / 0.5))
	for step = steps, 0, -1 do
		local t = step / steps
		if ContactRules.touching(lerp(a0, a1, t), lerp(b0, b1, t), tolerance) then
			return t
		end
	end
	return nil
end

return ContactRules
