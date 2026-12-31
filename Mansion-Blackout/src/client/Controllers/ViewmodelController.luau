--!strict
-- The Beast's weapon, or its bare fists, as its own player sees it: the real model in its real colours at the
-- right of the screen. Whoever watches through the Beast sees it too. It is only a picture: it touches
-- nothing, decides nothing and shows nothing that is not the Beast's own.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Materials = require(ReplicatedStorage.Shared.Visuals.Materials)
local Outfits = require(ReplicatedStorage.Shared.Outfits)
local WeaponModels = require(ReplicatedStorage.Shared.WeaponModels)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Quality = require(script.Parent.Parent.Quality)
local PunchMotion = require(script.Parent.Parent.PunchMotion)
local Theme = require(script.Parent.Parent.UI.Theme)
local VisionController = require(script.Parent.VisionController)

local ViewmodelController = {}

local STEP_NAME = "Mansion_Viewmodel"
local SCALE = 0.5 -- of the weapon in the Beast's hand
local RAISE = 0.28 -- seconds
local JAB, SWING, KICK = 0.34, 0.5, 0.22 -- seconds
-- The two fists of the Fist: three quarters of the size they had when they were last a pair, and a quarter
-- nearer the corners' own proportions, so the middle stays clear.
local FISTS = 0.72
local FIST_REST, FIST_REACH = Vector3.new(1.3, -1.03, -2.5), Vector3.new(-0.54, 0.41, -1.5)
-- Where each one rests: from the eye, looking along -Z.
local REST: { [string]: CFrame } = {
	Gun = CFrame.new(1.15, -0.6, -2.5) * CFrame.Angles(math.rad(3), math.rad(7), 0),
	Scythe = CFrame.new(2.05, -1.55, -2.8) * CFrame.Angles(math.rad(42), math.rad(8), math.pi),
	Flamethrower = CFrame.new(1.5, -0.82, -3.1) * CFrame.Angles(math.rad(2), math.rad(8), 0),
	FlashStep = CFrame.new(1.35, -1.05, -2.6) * CFrame.Angles(math.rad(12), math.rad(16), 0),
}

local LEATHER, STEEL = "skin.leather.charcoal", "mansion.metal.steel"

local model: Model? = nil
local accents: { [BasePart]: Color3 } = {} -- what glows a little, and its own colour
local fists: { { hand: Model, side: number } } = {} -- only for the Fist: the right one, then the left
local raisedAt = 0 -- when this one came up into view
local shown = "" -- which weapon, skin and round the model is for
local lastJab, lastSwing, lastKick, sweepUntil = -10, -10, -10, 0
local sway = Vector2.zero
local lastLook: CFrame? = nil

local function piece(parent: Model, size: Vector3, at: CFrame, color: Color3, surface: string?, name: string?)
	local part = Instance.new("Part")
	part.Size, part.CFrame, part.Color = size, at, color
	part.Material = if surface
		then (Enum.Material :: any)[Materials.BASE[surface]]
		else Enum.Material.SmoothPlastic
	Materials.apply(part, surface, color)
	if name then
		part.Name = name
	end
	part.Parent = parent
end

-- A closed fist at the end of a forearm: knuckles forward (-Z), in the colours of the skin. `side` is 1 for
-- a right hand and -1 for a left one, which is its mirror image.
local function addHand(parent: Model, frame: CFrame, skin: any, side: number)
	local look = Outfits.arm(skin)
	-- The skins are nearly black, and so is everything round them: a little lighter, or it cannot be seen.
	local limb = look.limb:Lerp(Color3.new(1, 1, 1), 0.32)
	local metal = look.metal:Lerp(Color3.new(1, 1, 1), 0.1)
	local strap = look.limb:Lerp(Color3.new(1, 1, 1), 0.16)
	piece(parent, Vector3.new(0.6, 0.52, 0.56), frame, limb, LEATHER)
	for finger = 0, 3 do
		local x = -0.225 + finger * 0.15
		piece(parent, Vector3.new(0.135, 0.2, 0.2), frame * CFrame.new(x, 0.12, -0.33), limb, LEATHER)
		piece(parent, Vector3.new(0.135, 0.22, 0.16), frame * CFrame.new(x, -0.09, -0.32), limb, LEATHER)
		piece(parent, Vector3.new(0.11, 0.07, 0.13), frame * CFrame.new(x, 0.25, -0.27), metal, STEEL)
	end
	piece(
		parent,
		Vector3.new(0.17, 0.17, 0.42),
		frame * CFrame.new(-0.34 * side, -0.06, -0.12) * CFrame.Angles(0, -0.35 * side, 0),
		limb,
		LEATHER
	)
	-- A plate over the back of the hand with the skin's own mark in it.
	piece(parent, Vector3.new(0.46, 0.06, 0.34), frame * CFrame.new(0, 0.28, 0.04), metal, STEEL)
	piece(
		parent,
		Vector3.new(0.13, 0.04, 0.13),
		frame * CFrame.new(0, 0.32, 0.04) * CFrame.Angles(0, math.rad(45), 0),
		look.accent,
		nil,
		"Accent"
	)
	piece(parent, Vector3.new(0.5, 0.46, 0.5), frame * CFrame.new(0, -0.01, 0.5), limb, LEATHER)
	piece(parent, Vector3.new(0.68, 0.62, 0.12), frame * CFrame.new(0, 0, 0.58), look.accent, nil, "Accent")
	piece(parent, Vector3.new(0.7, 0.64, 0.1), frame * CFrame.new(0, 0, 0.7), strap, LEATHER)
	-- Cloth wound twice round the wrist, a seam along the back of the hand, and a scuffed edge on the plate.
	local wrap = look.cloth:Lerp(Color3.new(1, 1, 1), 0.22)
	for index = 0, 1 do
		piece(
			parent,
			Vector3.new(0.56, 0.5, 0.09),
			frame * CFrame.new(0, 0, 0.36 + index * 0.1) * CFrame.Angles(0, 0, side * (0.1 - index * 0.2)),
			wrap,
			"skin.cloth.wool"
		)
	end
	for _, edge in { -1, 1 } do
		piece(
			parent,
			Vector3.new(0.025, 0.07, 0.34),
			frame * CFrame.new(edge * 0.235, 0.285, 0.04),
			look.edge:Lerp(Color3.new(1, 1, 1), 0.15),
			STEEL
		)
		piece(parent, Vector3.new(0.03, 0.03, 0.4), frame * CFrame.new(edge * 0.28, 0.262, 0), wrap, nil)
	end
	-- The gauntlet: three plates that overlap towards the elbow, and the skin's own trim along the top.
	for index = 0, 2 do
		piece(
			parent,
			Vector3.new(0.7 + index * 0.02, 0.64 + index * 0.02, 0.48),
			frame * CFrame.new(0, 0, 0.98 + index * 0.4) * CFrame.Angles(math.rad(-3), 0, 0),
			metal:Lerp(look.limb, index * 0.22),
			STEEL
		)
	end
	piece(
		parent,
		Vector3.new(0.3, 0.1, 1.16),
		frame * CFrame.new(0, 0.35, 1.38),
		look.edge:Lerp(metal, 0.4),
		STEEL
	)
	if skin == "Fire" then -- embers between the plates
		for index = 0, 1 do
			local at = frame * CFrame.new(0, 0.02, 1.2 + index * 0.4)
			piece(parent, Vector3.new(0.745, 0.6, 0.045), at, look.accent, nil, "Accent")
		end
	elseif skin == "Ice" then -- three short spines
		for index = 0, 2 do
			piece(
				parent,
				Vector3.new(0.12, 0.3 - index * 0.05, 0.16),
				frame * CFrame.new(0.2 * side, 0.45, 1 + index * 0.36) * CFrame.Angles(math.rad(24), 0, 0),
				look.accent,
				"skin.ice"
			)
		end
	elseif skin == "Electric" then -- a strip down each side
		for _, edge in { -1, 1 } do
			local at = frame * CFrame.new(edge * 0.375, 0.08, 1.36)
			piece(parent, Vector3.new(0.03, 0.06, 1.1), at, look.accent, nil, "Accent")
		end
	elseif skin == "DarkLord" then
		local at = frame * CFrame.new(0, 0.42, 1.05) * CFrame.Angles(0, math.rad(45), 0)
		piece(parent, Vector3.new(0.17, 0.1, 0.17), at, look.accent, nil, "Accent")
	end
end

local function build(weapon: string, skin: any): Model
	local result = Instance.new("Model")
	result.Name = "Viewmodel"
	result:SetAttribute("Weapon", weapon)
	result:SetAttribute("Skin", skin)
	-- The model is built on a hand; put that hand where the grip ends up at the origin, pointing along -Z.
	local hand = Instance.new("Part")
	hand.Size = Vector3.new(1, 2, 1)
	local grip = CFrame.new(0, -1, 0)
	if weapon == "Flamethrower" then
		grip *= CFrame.Angles(-math.pi / 2, 0, 0)
	end
	hand.CFrame = grip:Inverse()
	local tool = WeaponModels.build(hand, weapon, skin)
	if tool then
		for _, item in tool:GetDescendants() do
			if item:IsA("WeldConstraint") or item:IsA("Light") then
				item:Destroy()
			end
		end
		tool.Parent = result
		-- Under the barrel, or round the shaft.
		local under = if weapon == "Scythe" then CFrame.new(0, 0, 0.1) else CFrame.new(-0.12, -0.62, -0.25)
		-- The wrist goes down and back from the grip.
		local wrist = if weapon == "Scythe"
			then CFrame.Angles(math.rad(-14), math.rad(-6), 0)
			else CFrame.Angles(math.rad(34), math.rad(14), 0)
		addHand(result, under * wrist, skin, 1)
	elseif weapon == "Fist" then
		for _, side in { 1, -1 } do
			local fist = Instance.new("Model")
			fist.Name = if side > 0 then "Right" else "Left"
			addHand(fist, CFrame.identity, skin, side)
			fist.WorldPivot = CFrame.identity
			fist:ScaleTo(FISTS)
			fist.Parent = result
			table.insert(fists, { hand = fist, side = side })
		end
	else
		addHand(result, CFrame.identity, skin, 1)
	end
	hand:Destroy()
	for _, item in result:GetDescendants() do
		if item:IsA("BasePart") then
			if item.Name == "Accent" or item.Name == "Nozzle" then
				accents[item] = item.Color
			end
			item.Anchored = true
			if item.Material == Enum.Material.Neon then
				item.Material = Enum.Material.SmoothPlastic -- in this picture a glow only bleaches the colour
			end
			item.CanCollide, item.CanQuery, item.CanTouch, item.CastShadow = false, false, false, false
			item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		end
	end
	if weapon ~= "Fist" then
		result.WorldPivot = CFrame.identity
		-- A bare hand is drawn at full size, as there is nothing else to look at.
		result:ScaleTo(if tool then SCALE else 0.95)
	end
	return result
end

-- 0 at rest, 1 fully out: fast there, slower back.
local function thrust(share: number): number
	return if share <= 0 or share >= 1
		then 0
		elseif share < 0.35 then math.sin(share / 0.35 * math.pi / 2)
		else 1 - (share - 0.35) / 0.65
end

-- Right, left, right, left for as long as the Fist is out, which is as long as it can hit: in step with the
-- arms everybody else sees.
local function punch(clock: number, trail: CFrame)
	for _, item in fists do
		local side = item.side
		local out = PunchMotion.reach(clock, side)
		local at = FIST_REST + FIST_REACH * out
		item.hand:PivotTo(
			trail
				* CFrame.new(at.X * side, at.Y, at.Z)
				* CFrame.Angles(math.rad(12), side * 0.25, 0)
				* CFrame.Angles(math.rad(-8) * out, 0, math.rad(-14) * out * side)
		)
	end
end

local function pose(weapon: string, action: any, clock: number): CFrame
	local rest = REST[weapon] or REST.FlashStep
	local calm = Theme.reducedFlashes
	local breath = CFrame.new(0, math.sin(clock * 1.7) * 0.02, 0)
	if weapon == "FlashStep" then
		local out = thrust((clock - lastJab) / JAB)
		return breath
			* CFrame.new(-0.75 * out, 0.42 * out, -1.1 * out)
			* rest
			* CFrame.Angles(math.rad(-8) * out, math.rad(6) * out, math.rad(-22) * out)
	elseif weapon == "Scythe" then
		local since = (clock - lastSwing) / SWING
		if since >= 0 and since < 1 then
			-- Back over the shoulder, then right across.
			local back, cut = math.clamp(since / 0.25, 0, 1), math.clamp((since - 0.25) / 0.45, 0, 1)
			local home = math.clamp((since - 0.75) / 0.25, 0, 1)
			local turn = (0.5 * back - 1.5 * cut) * (1 - home)
			return breath
				* CFrame.new(turn * 0.35, -0.1 * cut * (1 - home), 0)
				* rest
				* CFrame.Angles(turn, 0, 0)
		elseif clock < sweepUntil then
			local shake = if calm then 0 else math.sin(clock * 40) * 0.02
			return CFrame.new(shake, 0.35, 0) * rest * CFrame.Angles(0.35, 0, 0)
		end
	elseif weapon == "Gun" then
		local kick = thrust((clock - lastKick) / KICK)
		return breath * CFrame.new(0, 0.05 * kick, 0.32 * kick) * rest * CFrame.Angles(0.16 * kick, 0, 0)
	elseif weapon == "Flamethrower" then
		local shake = if calm or (action ~= "Charging" and action ~= "Firing")
			then 0
			else math.sin(clock * 38) * (if action == "Firing" then 0.018 else 0.01)
		if action == "Spent" then
			return breath * CFrame.new(0, -0.22, 0.1) * rest * CFrame.Angles(-0.22, 0, 0)
		elseif action == "Firing" then
			return CFrame.new(shake, -shake, 0.12) * rest
		end
		return breath * CFrame.new(shake, 0, 0) * rest
	end
	return breath * rest
end

-- The mouth of the Flamethrower, as a point in the world in front of this camera: where on the screen the
-- weapon's own picture has it.
function ViewmodelController.muzzle(camera: Camera): Vector3
	local mouth = REST.Flamethrower * Vector3.new(0, 0, -2.6 * SCALE)
	local widen = math.tan(math.rad(camera.FieldOfView) / 2)
		/ math.tan(math.rad(VisionController.HANDS_VIEW) / 2)
	return camera.CFrame * Vector3.new(mouth.X * widen, mouth.Y * widen, mouth.Z)
end

function ViewmodelController.current(): Model?
	return model
end

local function clear()
	if model then
		model:Destroy()
		model = nil
	end
	table.clear(fists)
	table.clear(accents)
	shown = ""
	lastLook, sway = nil, Vector2.zero
end

local function draw(dt: number)
	local s = ClientState.snapshot
	local character = if VisionController.isActive() and s.phase == "HuntPhase"
		then Actors.character(s.hunterKey)
		else nil
	local weapon = character and character:GetAttribute("BeastWeapon")
	if not character or type(weapon) ~= "string" then
		if model then
			clear()
		end
		return
	end
	local outfit = character:FindFirstChild("Outfit")
	local skin = outfit and outfit:GetAttribute("Skin")
	local key = `{s.roundId} {weapon} {skin}`
	if key ~= shown or not model then
		clear()
		shown = key
		model = build(weapon, skin)
		raisedAt = os.clock()
	end
	local current = model :: Model
	-- It trails a little behind a turn, never by enough to hide the aim.
	local camera = workspace.CurrentCamera
	if camera then
		local look = camera.CFrame.Rotation
		if lastLook then
			local x, y = lastLook:ToObjectSpace(look):ToOrientation()
			sway += Vector2.new(y, -x) * 0.35
		end
		lastLook = look
		sway *= math.exp(-dt * 10)
		sway = Vector2.new(math.clamp(sway.X, -0.12, 0.12), math.clamp(sway.Y, -0.08, 0.08))
	end
	-- Up from below when it is first taken in hand.
	local rise = math.max(0, 1 - (os.clock() - raisedAt) / RAISE) ^ 2
	local trail = CFrame.new(sway.X, sway.Y - 0.9 * rise, 0)
	if weapon == "Fist" then
		punch(os.clock(), trail)
	else
		current:PivotTo(trail * pose(weapon, character:GetAttribute("BeastAction"), os.clock()))
	end
	-- The skin's lights breathe slowly. One rate for everything: it says nothing about anybody.
	local breath = if Theme.reducedFlashes or not Quality.rich() then 0 else math.sin(os.clock() * 1.9) * 0.1
	for item, color in accents do
		item.Color = color:Lerp(if breath > 0 then Color3.new(1, 1, 1) else Color3.new(), math.abs(breath))
	end
	if current.Parent ~= VisionController.hands() then
		current.Parent = VisionController.hands()
	end
end

function ViewmodelController.init()
	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.roundId ~= ClientState.snapshot.roundId then
			return
		elseif data.kind == "Shot" then
			lastKick = os.clock()
		elseif data.kind == "Dash" then
			lastSwing = os.clock()
		elseif data.kind == "SweepWindup" then
			sweepUntil = os.clock() + data.seconds
			lastSwing = sweepUntil - SWING * 0.25
		end
	end)
	remote(NetNames.AttackFeedback).OnClientEvent:Connect(function(data)
		if data.attack == "Contact" and data.result == "Hit" then
			lastJab = os.clock()
		end
	end)
	-- One step for the whole life of the game: nothing to connect again for a new round or a new body.
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 2, draw)
end

return ViewmodelController
