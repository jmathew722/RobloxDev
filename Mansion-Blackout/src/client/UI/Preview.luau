--!strict
-- Small 3D pictures for the store. Built from the same shared parts the game uses, so a preview can
-- never show something the round will not.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Outfits = require(ReplicatedStorage.Shared.Outfits)
local WeaponModels = require(ReplicatedStorage.Shared.WeaponModels)
local Theme = require(script.Parent.Theme)

local function block(parent: Instance, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
	local part = Instance.new("Part")
	part.Anchored = true
	part.Size = size
	part.CFrame = at
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Parent = parent
end

local function figure(parent: Instance, skin: string, weapon: string?)
	local source = ReplicatedStorage:WaitForChild("Rig", 30)
	if not source then
		return
	end
	local rig = source:Clone() :: Model
	rig:PivotTo(CFrame.new(0, 3, 0) * CFrame.Angles(0, math.pi, 0))
	local hand = rig:FindFirstChild("Right Arm")
	if weapon == "Flamethrower" and hand and hand:IsA("BasePart") then
		-- Held out in front, as it is in a round.
		local joint = rig:FindFirstChild("Right Shoulder", true)
		if joint then
			joint:Destroy()
		end
		local shoulder = hand.CFrame * CFrame.new(0, hand.Size.Y / 4, 0)
		hand.CFrame = shoulder * CFrame.Angles(math.pi / 2, 0, 0) * shoulder:ToObjectSpace(hand.CFrame)
	end
	Outfits.beast(rig, skin)
	for _, item in rig:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			item:Destroy()
		end
	end
	if weapon and hand and hand:IsA("BasePart") then
		local model = WeaponModels.build(hand, weapon)
		if model then
			model.Parent = rig
		end
	end
	rig.Parent = parent
end

return function(parent: GuiObject, slot: string, id: string)
	local view = Theme.make("ViewportFrame", {
		Name = "Preview",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 0, 72),
		BackgroundColor3 = Theme.ink,
		BorderSizePixel = 0,
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 245, 230),
		LightDirection = Vector3.new(-1, -1.4, -1),
		Parent = parent,
	}) :: ViewportFrame
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(-4, 5, 8.5), Vector3.new(0, 2.7, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	local world = Instance.new("WorldModel")
	world.Parent = view

	if slot == "skin" then
		figure(world, id)
	elseif slot == "weapon" then
		-- From the side the weapon is on, so its length shows.
		camera.CFrame = CFrame.lookAt(Vector3.new(-9.5, 4.6, 4.5), Vector3.new(0, 2.7, 1.2))
		figure(world, "Default", id)
	elseif slot == "circle" then
		local color = if id == "Freeze" then Theme.ice else Color3.fromRGB(176, 90, 220)
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 9, 11), Vector3.new(0, 1, 0))
		for index = 1, 28 do
			local at = CFrame.Angles(0, index / 28 * 2 * math.pi, 0) * CFrame.new(0, 0.2, -5)
			block(world, Vector3.new(0.8, 0.2, 0.3), at, color, Enum.Material.Neon)
		end
		figure(world, "Default")
	elseif id == "Wallbreaker" then
		camera.CFrame = CFrame.lookAt(Vector3.new(-5, 5, 11), Vector3.new(0, 2.7, 0))
		for _, spec in
			{
				{ -3.6, 3, 2 },
				{ 3.6, 3, 2 },
				{ -2, 0.8, 1.2 },
				{ 2.1, 5.4, 1 },
				{ -2.2, 5, 1.1 },
				{ 1.9, 0.5, 1 },
			}
		do
			block(
				world,
				Vector3.new(spec[3], if math.abs(spec[1]) > 3 then 6 else 1, 0.8),
				CFrame.new(spec[1], spec[2], 1) * CFrame.Angles(0, 0, spec[1] * 0.06),
				Color3.fromRGB(150, 135, 115)
			)
		end
		figure(world, "Default")
	else
		figure(world, "Default")
	end
end
