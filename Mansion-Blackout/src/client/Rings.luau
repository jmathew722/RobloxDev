--!strict
-- Rings drawn on the floor out of short flat pieces. Looks only: nothing collides with them or finds them.
local Rings = {}

export type Ring = { parts: { Part }, radius: number }

function Rings.part(size: Vector3, color: Color3, transparency: number?): Part
	local item = Instance.new("Part")
	item.Anchored = true
	item.CanCollide, item.CanQuery, item.CanTouch, item.CastShadow = false, false, false, false
	item.Material = Enum.Material.Neon
	item.Color = color
	item.Size = size
	item.Transparency = transparency or 0
	return item
end

-- `cover` is how much of the circle the pieces fill: below 1 leaves gaps.
function Rings.new(radius: number, count: number, cover: number, color: Color3, thickness: number): Ring
	local parts = {}
	for index = 1, count do
		parts[index] =
			Rings.part(Vector3.new(2 * math.pi * radius / count * cover, 0.08, thickness), color, 0.15)
	end
	return { parts = parts, radius = radius }
end

function Rings.offset(ring: Ring, index: number, turn: number): Vector3
	local angle = index / #ring.parts * 2 * math.pi + turn
	return Vector3.new(math.cos(angle), 0, math.sin(angle)) * ring.radius
end

-- Puts the ring round a point, or away without one.
function Rings.place(ring: Ring, centre: Vector3?, turn: number, parent: Instance)
	for index, item in ring.parts do
		if centre then
			item.CFrame = CFrame.lookAt(centre + Rings.offset(ring, index, turn), centre)
		end
		item.Parent = if centre then parent else nil
	end
end

function Rings.destroy(ring: Ring)
	for _, item in ring.parts do
		item:Destroy()
	end
end

return Rings
