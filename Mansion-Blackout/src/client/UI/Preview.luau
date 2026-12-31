--!strict
-- Small 3D pictures for the store. Built from the same shared parts the game uses, so a preview can
-- never show something the round will not.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Outfits = require(ReplicatedStorage.Shared.Outfits)
local WeaponModels = require(ReplicatedStorage.Shared.WeaponModels)
local Gems = require(script.Parent.Gems)
local SamuraiArmor = require(script.Parent.Parent.SamuraiArmor)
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

-- A Hider with something that says what the role does.
local function plain(parent: Instance, id: string)
	local source = ReplicatedStorage:WaitForChild("Rig", 30)
	if not source then
		return
	end
	local rig = source:Clone() :: Model
	rig:PivotTo(CFrame.new(0, 3, 0) * CFrame.Angles(0, math.pi, 0))
	rig.Parent = parent
	if id == "GreatSamurai" then
		SamuraiArmor.draw(SamuraiArmor.new(rig, "High"), false, nil, parent)
		return
	end
	local neon = Enum.Material.Neon
	local gold, green = Color3.fromRGB(255, 226, 150), Color3.fromRGB(120, 255, 170)
	if id == "ShoutSlap" then
		for index = 1, 3 do
			for step = -2, 2 do
				local angle = step * 0.22
				local out = 1.2 + index * 0.7
				block(
					parent,
					Vector3.new(0.1, out * 0.24, 0.1),
					CFrame.new(math.cos(angle) * out + 0.6, 4.4 + math.sin(angle) * out, 0.6)
						* CFrame.Angles(0, 0, angle),
					gold,
					neon
				)
			end
		end
	elseif id == "Dash" then
		-- Coming through a broken line of wall, with streaks behind.
		for index = -1, 1, 2 do
			block(
				parent,
				Vector3.new(0.5, 6, 2.4),
				CFrame.new(-1.8, 3, index * 2.6),
				Color3.fromRGB(150, 135, 115)
			)
		end
		for index = 1, 4 do
			block(
				parent,
				Vector3.new(2.6, 0.1, 0.1),
				CFrame.new(-2.6, 1 + index, 0.2),
				Color3.fromRGB(150, 236, 255),
				neon
			)
		end
	elseif id == "Angel" then
		for _, side in { -1, 1 } do
			for index = 1, 5 do
				local length = 1.9 + math.sin(index / 5 * math.pi) * 1.5
				block(
					parent,
					Vector3.new(0.45, length, 0.08),
					CFrame.new(side * 0.4, 3.7, -0.7)
						* CFrame.Angles(0, 0, -side * (0.4 + index * 0.33))
						* CFrame.new(0, length / 2 + 0.2, 0),
					Color3.fromRGB(240, 244, 255),
					neon
				)
			end
		end
	elseif id == "Extractor" then
		block(
			parent,
			Vector3.new(2, 0.5, 0.5),
			CFrame.new(1.9, 3.2, 1.3) * CFrame.Angles(0, 0, 0.5),
			green,
			neon
		)
		block(
			parent,
			Vector3.new(1, 0.1, 0.1),
			CFrame.new(3, 3.8, 1.3) * CFrame.Angles(0, 0, 0.5),
			Theme.ivory
		)
		block(
			parent,
			Vector3.new(0.12, 0.8, 0.8),
			CFrame.new(1, 2.7, 1.3) * CFrame.Angles(0, 0, 0.5),
			Theme.muted
		)
	elseif id == "SelfDestruct" or id == "Flashbang" then
		-- The same rings as in a round: a broken amber one, or two cyan ones and the device.
		local bomb = id == "SelfDestruct"
		local color = if bomb then Color3.fromRGB(255, 170, 60) else Color3.fromRGB(120, 230, 255)
		for _, radius in if bomb then { 3.6 } else { 3.6, 3 } do
			for index = 1, 24 do
				local at = CFrame.Angles(0, index / 24 * 2 * math.pi, 0) * CFrame.new(0, 0.2, -radius)
				block(parent, Vector3.new(if bomb then 0.5 else 0.95, 0.15, 0.25), at, color, neon)
			end
		end
		if bomb then
			block(parent, Vector3.new(1.3, 1.3, 0.8), CFrame.new(0, 3.1, 0.9), Color3.fromRGB(50, 52, 60))
			block(parent, Vector3.new(0.5, 0.5, 0.1), CFrame.new(0, 3.1, 1.35), color, neon)
		else
			block(parent, Vector3.new(0.6, 1.2, 0.6), CFrame.new(1.9, 0.8, 1.2), Color3.fromRGB(70, 74, 84))
			block(parent, Vector3.new(0.66, 0.3, 0.66), CFrame.new(1.9, 1.1, 1.2), color, neon)
		end
	end
end

-- icon: fills its parent and comes closer, for the small tiles of the trade table.
return function(parent: GuiObject, slot: string, id: string, icon: boolean?)
	local view = Theme.make("ViewportFrame", {
		Name = "Preview",
		Position = if icon then UDim2.new() else UDim2.fromOffset(6, 6),
		Size = if icon
			then UDim2.fromScale(1, 1)
			else UDim2.new(1, -12, 0, if slot == "taunt" then 50 else 72),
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
		-- Close enough for the hood and shoulders, which is what tells them apart.
		if icon then
			camera.CFrame = CFrame.lookAt(Vector3.new(0, 0, 8), Vector3.zero)
			Gems.sign(world, id)
		else
			camera.CFrame = CFrame.lookAt(Vector3.new(-3.4, 5.4, 8.2), Vector3.new(0, 3.6, 0))
			figure(world, id)
		end
	elseif slot == "gem" then
		camera.CFrame = CFrame.lookAt(Vector3.new(-2.4, 1.6, 7.6), Vector3.new(0, 0.05, 0))
		Gems.icon(world, id)
	elseif slot == "weapon" then
		-- From the side the weapon is on, so its length shows.
		camera.CFrame = CFrame.lookAt(Vector3.new(-9.5, 4.6, 4.5), Vector3.new(0, 2.7, 1.2))
		if id == "FlashStep" then
			-- Two fading steps behind, and the wall it came out of.
			for index = 1, 3 do
				block(
					world,
					Vector3.new(0.12, 3.6 - index * 0.5, 1),
					CFrame.new(0.2, 2.6, -1 - index * 1.1),
					Color3.fromRGB(120, 132, 170):Lerp(Theme.ink, index * 0.22),
					Enum.Material.Neon
				)
			end
		end
		figure(world, "Default", id)
	elseif slot == "taunt" then
		camera.CFrame = CFrame.lookAt(Vector3.new(-3, 4.2, 9), Vector3.new(0, 2.9, 0))
		plain(world, id)
	elseif slot == "circle" then
		local color = if id == "Freeze"
			then Theme.ice
			elseif id == "DeadZone" then Color3.fromRGB(190, 50, 66)
			else Color3.fromRGB(176, 90, 220)
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 9, 11), Vector3.new(0, 1, 0))
		for index = 1, 28 do
			local at = CFrame.Angles(0, index / 28 * 2 * math.pi, 0) * CFrame.new(0, 0.2, -5)
			block(world, Vector3.new(0.8, 0.2, 0.3), at, color, Enum.Material.Neon)
		end
		figure(world, "Default")
	elseif id == "DownwardSmash" then
		-- Coming down through a floor, with the ring of the stomp under it.
		camera.CFrame = CFrame.lookAt(Vector3.new(-6, 7, 13), Vector3.new(0, 1.6, 0))
		for index = 1, 28 do
			local at = CFrame.Angles(0, index / 28 * 2 * math.pi, 0) * CFrame.new(0, -1.6, -5)
			block(world, Vector3.new(0.9, 0.2, 0.35), at, Color3.fromRGB(255, 96, 70), Enum.Material.Neon)
		end
		for index = -1, 1 do
			block(
				world,
				Vector3.new(0.12, 2.6, 0.12),
				CFrame.new(index * 1.2, 7.4 - math.abs(index) * 0.6, 0),
				Theme.ivory,
				Enum.Material.Neon
			)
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
