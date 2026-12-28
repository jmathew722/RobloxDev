--!strict
-- The tag blaster. The client only says which way it is looking; everything else is decided here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local WeaponRules = require(script.Parent.Parent.Logic.WeaponRules)
local NetworkService = require(script.Parent.NetworkService)
local SpawnService = require(script.Parent.SpawnService)
local Settings = require(script.Parent.Settings)

local WeaponService = {}

local config = Settings.values
local nextShotAt = 0
local sequence = 0
local blaster: Model? = nil

function WeaponService.nextShotAt(): number
	return nextShotAt
end

function WeaponService.clear()
	if blaster then
		blaster:Destroy()
		blaster = nil
	end
	nextShotAt = 0
end

-- A chunky toy-like light blaster welded to the hand, so Hiders can see who is hunting them.
function WeaponService.equip(player: Player)
	WeaponService.clear()
	local character = player.Character
	local hand = character
		and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if not character or not hand or not hand:IsA("BasePart") then
		return
	end
	local model = Instance.new("Model")
	model.Name = "TagBlaster"
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	local function piece(size: Vector3, offset: Vector3, color: Color3, material: Enum.Material)
		local part = Instance.new("Part")
		part.Size = size
		part.Color = color
		part.Material = material
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.CFrame = grip * CFrame.new(offset)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = part
		weld.Parent = part
		part.Parent = model
		return part
	end
	piece(
		Vector3.new(0.6, 0.8, 2.2),
		Vector3.new(0, 0, -0.8),
		Color3.fromRGB(232, 228, 218),
		Enum.Material.SmoothPlastic
	)
	piece(
		Vector3.new(0.9, 0.5, 0.9),
		Vector3.new(0, 0.4, -0.4),
		Color3.fromRGB(52, 58, 84),
		Enum.Material.SmoothPlastic
	)
	local tip = piece(
		Vector3.new(0.8, 0.8, 0.4),
		Vector3.new(0, 0, -2),
		Color3.fromRGB(150, 200, 255),
		Enum.Material.Neon
	)
	local glow = Instance.new("PointLight")
	glow.Color = tip.Color
	glow.Range = 10
	glow.Brightness = 1.5
	glow.Parent = tip
	model.Parent = character
	blaster = model
end

local function playerFromPart(part: Instance?): Player?
	local current = part
	while current and current ~= workspace do
		local player = if current:IsA("Model") then Players:GetPlayerFromCharacter(current) else nil
		if player then
			return player
		end
		current = current.Parent
	end
	return nil
end

function WeaponService.start(round: any, onTagged: (Player) -> number?)
	NetworkService.on(NetNames.RequestFire, function(player: Player, roundId: any, aim: any)
		if typeof(aim) ~= "Vector3" or not round.canAct(player, roundId) then
			return
		end
		local x, y, z = WeaponRules.normalizeAim(aim.X, aim.Y, aim.Z)
		local context = round.context()
		if not (x and y and z) or not WeaponRules.canFire(context.now, nextShotAt, context.deadline) then
			return
		end
		local character = player.Character
		local root = SpawnService.livingRoot(player)
		local head = character and character:FindFirstChild("Head")
		if not character or not root or not head or not head:IsA("BasePart") then
			return
		end
		local direction = Vector3.new(x, y, z)
		-- No check on which way the avatar faces: it lags behind quick turns, and the client controls it anyway.

		nextShotAt = context.now + config.FireCooldownSeconds
		sequence += 1

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character }
		local origin = head.Position
		local result, finish = "Miss", origin + direction * config.MaxShotDistance
		local tagged: Player? = nil
		-- A head pushed through a wall must not shoot from the far side.
		local neck = workspace:Raycast(root.Position, origin - root.Position, params)
		local hit = neck or workspace:Raycast(origin, direction * config.MaxShotDistance, params)
		if hit then
			finish = hit.Position
			local target = playerFromPart(hit.Instance)
			if target and not neck and round.isActiveHider(target) then
				tagged = target
			else
				result = "Blocked"
			end
		end

		local viewers = round.activeHiders()
		local marker: number? = nil
		if tagged and round.tag(player, tagged) then
			result = "Hit"
			marker = onTagged(tagged)
		end
		NetworkService.send(NetNames.ShotFeedback, player, {
			roundId = context.roundId,
			sequence = sequence,
			nextShotAt = nextShotAt,
			result = result,
			clearMarker = marker,
		})
		for _, viewer in viewers do
			NetworkService.send(NetNames.ShotEffect, viewer, { from = origin, to = finish })
		end
	end)
end

return WeaponService
