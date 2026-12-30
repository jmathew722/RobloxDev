--!strict
-- Sizes and turns a Part for a layout box. Used for the real map and for the Seeker's view, so round
-- things are equally round in both. A cylinder Part's axis is its x. "leaf:<yaw>:<tilt>", in degrees, is a flat
-- oval on the end of a stalk; only decoration uses it.
return function(part: Part, box: any)
	local position = CFrame.new(box.x, box.y, box.z)
	if box.shape == "cylinder" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(box.sy, box.sx, box.sz)
		part.CFrame = position * CFrame.Angles(0, 0, math.pi / 2)
	elseif box.shape == "rollx" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(box.sx, box.sy, box.sz)
		part.CFrame = position
	elseif box.shape == "rollz" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(box.sz, box.sy, box.sx)
		part.CFrame = position * CFrame.Angles(0, math.pi / 2, 0)
	elseif box.shape and string.sub(box.shape, 1, 5) == "leaf:" then
		local yaw, tilt = string.match(box.shape, "^leaf:(-?%d+):(-?%d+)$")
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
		part.Size = Vector3.new(box.sx, box.sy, box.sz)
		part.CFrame = position
			* CFrame.Angles(0, math.rad(tonumber(yaw) :: number), 0)
			* CFrame.Angles(math.rad(tonumber(tilt) :: number), 0, 0)
	else
		if box.shape == "ball" then
			part.Shape = Enum.PartType.Ball
		end
		part.Size = Vector3.new(box.sx, box.sy, box.sz)
		part.CFrame = position
	end
end
