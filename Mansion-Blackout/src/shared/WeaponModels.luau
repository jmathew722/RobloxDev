--!strict
-- The weapons as plain parts welded to a hand. Used on the Beast and in the shop previews.

local WeaponModels = {}

local function build(hand: BasePart, name: string): (Model, (Vector3, CFrame, Color3, Enum.Material) -> Part)
	local model = Instance.new("Model")
	model.Name = name
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	if name == "Flamethrower" then
		grip *= CFrame.Angles(-math.pi / 2, 0, 0) -- runs along the arm, which is held out to use it
	end
	return model,
		function(size: Vector3, offset: CFrame, color: Color3, material: Enum.Material): Part
			local part = Instance.new("Part")
			part.Size = size
			part.Color = color
			part.Material = material
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			part.CFrame = grip * offset
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
			part.Parent = model
			return part
		end
end

-- nil for the Fist and Flash Step: bare hands need no model.
function WeaponModels.build(hand: BasePart, weapon: string): Model?
	if weapon == "Fist" or weapon == "FlashStep" then
		return nil
	end
	local ivory, black = Color3.fromRGB(232, 228, 218), Color3.fromRGB(24, 22, 28)
	local plastic = Enum.Material.SmoothPlastic
	local model, piece = build(hand, if weapon == "Gun" then "TagBlaster" else weapon)
	if weapon == "Scythe" then
		piece(Vector3.new(0.28, 0.28, 5.2), CFrame.new(0, 0, -1.2), black, plastic)
		piece(Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 0, -3.8), ivory, plastic)
		for index, spec in { { 0.8, 0 }, { 1.7, 0.18 }, { 2.5, 0.55 } } do
			piece(
				Vector3.new(1, 0.14, 0.75 - index * 0.14),
				CFrame.new(spec[1], 0, -3.8 + spec[2]) * CFrame.Angles(0, -math.rad(index * 11), 0),
				ivory,
				plastic
			)
		end
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(190, 120, 255)
		glow.Range = 9
		glow.Parent =
			piece(Vector3.new(0.2, 0.2, 0.2), CFrame.new(1.6, 0, -3.6), glow.Color, Enum.Material.Neon)
	elseif weapon == "Flamethrower" then
		-- A lantern-like toy: a dark barrel, three glowing coils and a wide brass mouth.
		local ember, brass = Color3.fromRGB(255, 140, 50), Color3.fromRGB(180, 134, 70)
		piece(Vector3.new(0.7, 0.7, 2.4), CFrame.new(0, 0, -0.9), black, plastic)
		piece(Vector3.new(1, 1.2, 1), CFrame.new(0, 0.15, 0.5), brass, plastic)
		piece(Vector3.new(0.6, 0.8, 0.3), CFrame.new(0, 0.15, 1.05), ember, Enum.Material.Neon)
		for index = 0, 2 do
			piece(
				Vector3.new(0.86, 0.86, 0.16),
				CFrame.new(0, 0, -0.4 - index * 0.55),
				ember,
				Enum.Material.Neon
			)
		end
		piece(Vector3.new(1.1, 1.1, 0.5), CFrame.new(0, 0, -2.2), brass, plastic)
		local nozzle = piece(Vector3.new(0.7, 0.7, 0.2), CFrame.new(0, 0, -2.5), ember, Enum.Material.Neon)
		nozzle.Name = "Nozzle"
		local glow = Instance.new("PointLight")
		glow.Color = ember
		glow.Range = 9
		glow.Parent = nozzle
	else
		piece(Vector3.new(0.6, 0.8, 2.2), CFrame.new(0, 0, -0.8), ivory, plastic)
		piece(Vector3.new(0.9, 0.5, 0.9), CFrame.new(0, 0.4, -0.4), Color3.fromRGB(52, 58, 84), plastic)
		local tip = piece(
			Vector3.new(0.8, 0.8, 0.4),
			CFrame.new(0, 0, -2),
			Color3.fromRGB(150, 200, 255),
			Enum.Material.Neon
		)
		local glow = Instance.new("PointLight")
		glow.Color = tip.Color
		glow.Range = 10
		glow.Brightness = 1.5
		glow.Parent = tip
	end
	return model
end

return WeaponModels
