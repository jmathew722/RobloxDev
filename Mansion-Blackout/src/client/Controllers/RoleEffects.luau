--!strict
-- What the Taunt Roles, the Mini Beast, the Angel and the duel look like, for everyone who sees the
-- normal world. The Beast's own view is told only what it may know: a scream, a sting, a punch.
-- Looks only: nothing here decides anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage.Shared
local ActorRules = require(Shared.ActorRules)
local Config = require(Shared.Config)
local FlashToss = require(Shared.FlashToss)
local NetNames = require(Shared.NetNames)
local Syringe = require(Shared.Syringe)
local TauntRules = require(Shared.TauntRules)
local Types = require(Shared.Types)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Rig = require(script.Parent.Parent.Rig)
local Rings = require(script.Parent.Parent.Rings)
local Theme = require(script.Parent.Parent.UI.Theme)
local Quality = require(script.Parent.Parent.Quality)
local Wings = require(script.Parent.Parent.Wings)
local BulletController = require(script.Parent.BulletController)
local FieldController = require(script.Parent.FieldController)
local HUDController = require(script.Parent.HUDController)
local LocomotionController = require(script.Parent.LocomotionController)
local MaskController = require(script.Parent.MaskController)
local RoleController = require(script.Parent.RoleController)
local SoundController = require(script.Parent.SoundController)

local RoleEffects = {}

local CYAN_LINE = Color3.fromRGB(150, 236, 255)

local GOLD, GREEN, RED =
	Color3.fromRGB(255, 226, 150), Color3.fromRGB(120, 255, 170), Color3.fromRGB(255, 110, 100)
local PEARL = Color3.fromRGB(240, 244, 255)
local folder: Folder

local part, newRing = Rings.part, Rings.new

local function floorOf(root: BasePart): Vector3
	local humanoid = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	local legs = if humanoid and humanoid.HipHeight > 0 then humanoid.HipHeight else root.Size.Y
	return root.Position - Vector3.new(0, root.Size.Y / 2 + legs - 0.15, 0)
end

-- Runs `step` with 0 to 1 over `seconds`, then `done`.
local function animate(seconds: number, step: (number) -> (), done: () -> ())
	local began = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - began) / seconds
		if t >= 1 then
			connection:Disconnect()
			done()
		else
			step(t)
		end
	end)
end

local function burst(at: Vector3, color: Color3, count: number, toward: BasePart?)
	for _ = 1, if Theme.reducedFlashes then math.ceil(count / 3) else count do
		local size = math.random(2, 5) / 10
		local item = part(Vector3.one * size, color)
		local out = Vector3.new(math.random(-10, 10), math.random(-4, 12), math.random(-10, 10)) / 4
		item.Position = at
		item.Parent = folder
		animate(0.6, function(t)
			local spread = at + out * math.sin(t * math.pi / 2)
			item.Position = if toward and toward.Parent then spread:Lerp(toward.Position, t * t) else spread
			item.Transparency = t
		end, function()
			item:Destroy()
		end)
	end
end

-- ---------------------------------------------------------------- rings on the floor

type Ring = Rings.Ring

local function placeRing(ring: Ring, centre: Vector3?, turn: number)
	Rings.place(ring, centre, turn, folder)
end

-- ---------------------------------------------------------------- what each body is wearing

type Dressing = {
	body: Model,
	wings: Wings.Rig?,
	ring: Ring?,
	glow: Highlight?,
	trails: { Instance },
	clear: { BasePart | Decal },
}
local dressed: { [string]: Dressing } = {}

local function undress(key: string)
	local item = dressed[key]
	if not item then
		return
	end
	dressed[key] = nil
	if item.wings then
		item.wings.model:Destroy()
	end
	if item.ring then
		for _, piece in item.ring.parts do
			piece:Destroy()
		end
	end
	if item.glow then
		item.glow:Destroy()
	end
	for _, trail in item.trails do
		trail:Destroy()
	end
end

local function trail(
	root: BasePart,
	x: number,
	y: number,
	color: Color3,
	seconds: number,
	width: number
): { Instance }
	local top, low = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, low.Position = Vector3.new(x, y, 0.4), Vector3.new(x, y - width, 0.4)
	local streak = Instance.new("Trail")
	streak.Attachment0, streak.Attachment1 = top, low
	streak.Color = ColorSequence.new(color)
	streak.Transparency = NumberSequence.new(0.2, 1)
	streak.Lifetime = seconds
	streak.LightEmission = 0.7
	streak.FaceCamera = true
	top.Parent, low.Parent, streak.Parent = root, root, root
	return { top, low, streak }
end

local function dress(key: string, body: Model, root: BasePart)
	local item: Dressing = { body = body, wings = nil, ring = nil, glow = nil, trails = {}, clear = {} }
	if body:GetAttribute("Angel") then
		item.wings = Wings.new(Quality.level())
		local glow = Instance.new("Highlight")
		glow.Adornee = body
		glow.FillColor, glow.OutlineColor = PEARL, GOLD
		glow.FillTransparency, glow.OutlineTransparency = 0.75, 0.35
		glow.DepthMode = Enum.HighlightDepthMode.Occluded
		glow.Parent = folder
		item.glow = glow
		for _, piece in body:GetDescendants() do
			if piece:IsA("BasePart") or piece:IsA("Decal") then
				table.insert(item.clear, piece)
			end
		end
	else
		item.ring = newRing(Config.AlertRadius, 24, 0.5, Color3.fromRGB(255, 120, 60), 0.35)
		for _, side in { -1, 1 } do
			for _, piece in trail(root, side * 0.55, 0.6, Color3.fromRGB(255, 120, 60), 0.35, 0.35) do
				table.insert(item.trails, piece)
			end
		end
	end
	dressed[key] = item
end

local function drawBodies(dt: number)
	local hidden = ClientState.viewingHunter() -- the Beast sees black; do not waste the work
	local live = {}
	if not hidden and ClientState.snapshot.phase == "HuntPhase" then
		for _, player in Players:GetPlayers() do
			local body = player.Character
			if body and (body:GetAttribute("Angel") or body:GetAttribute("Mini")) then
				live[ActorRules.humanKey(player.UserId)] = body
			end
		end
		local bots = workspace:FindFirstChild("Bots")
		for _, body in if bots then bots:GetChildren() else {} do
			if body:IsA("Model") and (body:GetAttribute("Angel") or body:GetAttribute("Mini")) then
				live[body.Name] = body
			end
		end
	end
	for key, item in dressed do
		if live[key] ~= item.body then
			undress(key)
		end
	end
	for key, body in live do
		local root = body:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			continue
		end
		if not dressed[key] then
			dress(key, body, root)
		end
		local item = dressed[key]
		if item.wings then
			Wings.draw(item.wings, body, root, dt, folder)
			for _, piece in item.clear do
				piece.LocalTransparencyModifier = math.max(piece.LocalTransparencyModifier, 0.45)
			end
		elseif item.ring then
			placeRing(item.ring, floorOf(root), if Theme.reducedFlashes then 0 else os.clock() * 0.35)
		end
	end
end

-- ---------------------------------------------------------------- shields

type Shield = { bubble: Part, wings: { Part }, untilTime: number, key: string }
local shields: { [string]: Shield } = {}

local function dropShield(key: string)
	local shield = shields[key]
	if shield then
		shields[key] = nil
		shield.bubble:Destroy()
		for _, item in shield.wings do
			item:Destroy()
		end
	end
end

local function raiseShield(key: string, untilTime: number)
	dropShield(key)
	local bubble = part(Vector3.new(6.4, 7.4, 6.4), GOLD, 0.35)
	bubble.Shape = Enum.PartType.Ball
	bubble.Size = Vector3.one * 7.4
	bubble.Material = Enum.Material.ForceField
	local wings = {}
	for _ = 1, 6 do
		table.insert(wings, part(Vector3.new(0.45, 3, 0.08), GOLD, 0.3))
	end
	shields[key] = { bubble = bubble, wings = wings, untilTime = untilTime, key = key }
end

local function drawShields()
	local now = ClientState.now()
	for key, shield in shields do
		local root = Actors.root(key)
		if now >= shield.untilTime or not root or ClientState.snapshot.phase ~= "HuntPhase" then
			dropShield(key)
			continue
		end
		shield.bubble.CFrame = root.CFrame
		shield.bubble.Parent = folder
		-- Two wings folded round whoever is inside.
		for index, item in shield.wings do
			local side = if index <= 3 then -1 else 1
			local step = (index - 1) % 3
			item.CFrame = root.CFrame
				* CFrame.Angles(0, side * (0.7 + step * 0.45), 0)
				* CFrame.new(0, 0.3, 2.3)
				* CFrame.Angles(0, 0, side * (0.2 + step * 0.12))
			item.Parent = folder
		end
	end
end

-- ---------------------------------------------------------------- poses

type Act = { name: string, began: number, seconds: number }
local acts: { [string]: Act } = {}
local bodies: { [string]: Rig.Body } = {}

local function act(key: string, name: string, seconds: number)
	acts[key] = { name = name, began = os.clock(), seconds = seconds }
end
RoleEffects.acts = acts -- the Studio tests read this
RoleEffects.act = act

local POSES: { [string]: (number) -> Rig.Pose } = {
	Scream = function(t)
		local open = math.sin(math.min(1, t * 3) * math.pi / 2)
		return {
			right = { raise = -0.5, out = 0.9 * open },
			left = { raise = -0.5, out = 0.9 * open },
			lean = -0.3 * open,
		}
	end,
	Punch = function(t)
		-- Back, then through, then home: the palm lands about a third of the way in.
		local out = if t < 0.15
			then -t / 0.15 * 0.6
			elseif t < 0.4 then (t - 0.15) / 0.25 * 1.6 - 0.6
			else 1 - (t - 0.4) / 0.6
		return {
			right = { raise = 1.45 + out * 0.15, reach = math.max(0, out) * 0.6 - 0.1 },
			left = { raise = -0.35 },
			twist = 0.45 * out,
			lean = 0.15 * out,
		}
	end,
	Aim = function(_t)
		return { right = { raise = 1.6 }, left = { raise = 1.1, out = -0.2 }, twist = 0.1 }
	end,
	Throw = function(t)
		return {
			right = { raise = 2.7 - math.min(1, t * 2.2) * 1.9, reach = 0.2 },
			lean = 0.25 * (1 - t),
			twist = -0.3 * t,
		}
	end,
	Alert = function(t)
		return {
			right = { raise = 2.8 },
			left = { raise = 0.3, out = 0.4 },
			lean = -0.1 * math.sin(t * math.pi),
		}
	end,
	Born = function(t)
		return {
			right = { raise = 0.4, out = 1.2 * math.sin(t * math.pi) },
			left = { raise = 0.4, out = 1.2 * math.sin(t * math.pi) },
			lean = -0.2,
		}
	end,
	-- Arms wrapped tight round something, and shaking harder as it runs out.
	Brace = function(t)
		local shake = if Theme.reducedFlashes then 0 else math.sin(os.clock() * 24) * 0.05 * t
		return {
			right = { raise = 1.15 + shake, out = -0.45 },
			left = { raise = 1.15 - shake, out = -0.45 },
			lean = 0.3,
		}
	end,
	-- The Samurai: hand to the hip, out and across in one cut, and the sword goes home.
	Katana = function(t)
		if t < 0.12 then
			return { right = { raise = 0.7, out = -0.75 }, left = { raise = 0.35 }, twist = 0.5, lean = 0.2 }
		elseif t < 0.6 then
			local cut = math.sin(math.min(1, (t - 0.12) / 0.26) * math.pi / 2)
			return {
				right = { raise = 1.5, out = -0.9 + cut * 2, reach = 0.15 },
				left = { raise = -0.4, out = 0.3 },
				twist = 0.5 - cut * 1.1,
				lean = 0.3,
			}
		end
		local home = (t - 0.6) / 0.4
		return {
			right = { raise = 1.5 - home * 0.8, out = 1.1 - home * 1.8 },
			left = { raise = 0.35 * home },
			twist = -0.6 + home * 0.9,
			lean = 0.2 * (1 - home),
		}
	end,
	Scatter = function(t)
		local throw = math.sin(math.min(1, t * 1.6) * math.pi / 2)
		return {
			right = { raise = -0.5 + throw * 1.5, out = 0.5 * throw },
			left = { raise = 0.3 },
			lean = 0.25,
			twist = -0.3 + throw * 0.6,
		}
	end,
	-- Slower and higher: drawn, both hands over the head, and straight down.
	BlackKatana = function(t)
		if t < 0.14 then
			return { right = { raise = 0.7, out = -0.75 }, left = { raise = 0.4 }, twist = 0.45, lean = 0.15 }
		elseif t < 0.27 then
			local up = (t - 0.14) / 0.13
			return {
				right = { raise = 0.7 + up * 2.2, out = -0.75 + up * 0.55 },
				left = { raise = 0.4 + up * 2.4, out = -0.3 },
				lean = 0.15 - up * 0.35,
			}
		elseif t < 0.7 then
			local down = math.sin(math.min(1, (t - 0.27) / 0.12) * math.pi / 2)
			return {
				right = { raise = 2.9 - down * 2.1, out = -0.2 },
				left = { raise = 2.8 - down * 2.1, out = -0.3 },
				lean = -0.2 + down * 0.7,
			}
		end
		local home = (t - 0.7) / 0.3
		return {
			right = { raise = 0.8, out = -0.2 - home * 0.5 },
			left = { raise = 0.7 - home * 0.3 },
			lean = 0.5 * (1 - home),
			twist = 0.4 * home,
		}
	end,
	Hover = function(_t)
		local sway = math.sin(os.clock() * 1.8) * 0.08
		return {
			right = { raise = 0.15, out = 0.45 + sway },
			left = { raise = 0.15, out = 0.45 + sway },
			lean = 0.08,
		}
	end,
}

local function drawPoses()
	local keys: { [string]: boolean } = {}
	for key in acts do
		keys[key] = true
	end
	for key, item in dressed do
		if item.wings then
			keys[key] = true
		end
	end
	for key in bodies do
		keys[key] = true
	end
	for key in keys do
		local model = Actors.character(key)
		local body = bodies[key]
		if not model or not model.Parent then
			bodies[key], acts[key] = nil, nil
			continue
		end
		if not body or body.model ~= model then
			body = Rig.of(model)
			bodies[key] = body
		end
		local current = acts[key]
		local t = if current then (os.clock() - current.began) / current.seconds else 1
		if current and t >= 1 then
			acts[key], current = nil, nil
		end
		local item = dressed[key]
		if current then
			local ease = math.min(1, (os.clock() - current.began) * 14, (1 - t) * current.seconds * 8)
			Rig.apply(body, POSES[current.name](t), ease)
		elseif item and item.wings then
			Rig.apply(body, POSES.Hover(0), 1)
		else
			Rig.apply(body, nil, 0)
			bodies[key] = nil
		end
	end
end

-- ---------------------------------------------------------------- the syringe

local function newSyringe(): Model
	local model = Instance.new("Model")
	model.Name = "Syringe"
	local barrel = part(Vector3.new(0.28, 0.28, 1), Color3.fromRGB(225, 235, 240), 0.35)
	barrel.Material = Enum.Material.Glass
	local cells = part(Vector3.new(0.2, 0.2, 0.7), GREEN)
	local needle = part(Vector3.new(0.05, 0.05, 0.6), Color3.fromRGB(220, 225, 230))
	needle.Material = Enum.Material.Metal
	local plunger = part(Vector3.new(0.36, 0.36, 0.08), Color3.fromRGB(50, 52, 60))
	plunger.Material = Enum.Material.SmoothPlastic
	needle.CFrame = CFrame.new(0, 0, -0.8)
	plunger.CFrame = CFrame.new(0, 0, 0.62)
	for _, item in { barrel, cells, needle, plunger } do
		item.Parent = model
	end
	model.PrimaryPart = barrel
	return model
end

-- A ribbed canister with a cyan band, a lever down its side and a ring on top.
local function newFlashbang(): Model
	local model = Instance.new("Model")
	model.Name = "Flashbang"
	local steel, dark = Color3.fromRGB(96, 104, 114), Color3.fromRGB(38, 42, 50)
	local body = part(Vector3.new(0.42, 0.42, 0.8), steel)
	body.Material = Enum.Material.Metal
	body.Parent = model
	local function add(size: Vector3, at: CFrame, color: Color3, material: Enum.Material)
		local item = part(size, color)
		item.Material = material
		item.CFrame = at
		item.Parent = model
	end
	add(Vector3.new(0.47, 0.47, 0.14), CFrame.new(0, 0, 0.08), CYAN_LINE, Enum.Material.Neon)
	for _, z in { -0.3, -0.14, 0.32 } do
		add(Vector3.new(0.48, 0.48, 0.06), CFrame.new(0, 0, z), dark, Enum.Material.Metal)
	end
	add(Vector3.new(0.24, 0.24, 0.2), CFrame.new(0, 0, -0.5), dark, Enum.Material.Metal)
	add(
		Vector3.new(0.1, 0.06, 0.72),
		CFrame.new(0, 0.29, -0.2) * CFrame.Angles(0.12, 0, 0),
		steel,
		Enum.Material.Metal
	)
	add(Vector3.new(0.05, 0.26, 0.26), CFrame.new(-0.2, 0.08, -0.56), GOLD, Enum.Material.Metal)
	model.PrimaryPart = body
	return model
end

local held: { [string]: Model } = {}

local function stow(key: string)
	if held[key] then
		held[key]:Destroy()
		held[key] = nil
	end
	if acts[key] and acts[key].name == "Aim" then
		acts[key] = nil
	end
end

local function drawHeld()
	for key, model in held do
		local body = Actors.character(key)
		local hand = body and (body:FindFirstChild("RightHand") or body:FindFirstChild("Right Arm"))
		if not body or not hand or not hand:IsA("BasePart") or not acts[key] or acts[key].name ~= "Aim" then
			stow(key)
			continue
		end
		local root = Actors.root(key)
		local grip = hand.Position - hand.CFrame.UpVector * hand.Size.Y * 0.5
		model:PivotTo(CFrame.lookAt(grip, grip + (if root then root.CFrame.LookVector else Vector3.zAxis)))
		model.Parent = folder
	end
end

local function pointOn(numbers: any, from: Vector3, direction: Vector3, t: number): Vector3
	return Vector3.new(
		TauntRules.flight(numbers, from.X, from.Y, from.Z, direction.X, direction.Y, direction.Z, t)
	)
end

local function solid(): RaycastParams
	local params = RaycastParams.new()
	local list: { Instance } = { folder }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	local bots = workspace:FindFirstChild("Bots")
	if bots then
		table.insert(list, bots)
	end
	params.FilterDescendantsInstances = list
	return params
end

local function fly(key: string, from: Vector3, direction: Vector3, flash: boolean)
	stow(key)
	local numbers = if flash then FlashToss.profile(Config) else Config
	act(key, "Throw", 0.45)
	local model, params = if flash then newFlashbang() else newSyringe(), solid()
	model.Parent = folder
	local life, stopped = TauntRules.flightTime(numbers, direction.X, direction.Z), false
	local at: Vector3 = from
	animate(life, function(t)
		if stopped then
			return
		end
		local next_ = pointOn(numbers, from, direction, t * life)
		local hit = workspace:Raycast(at, next_ - at, params)
		if hit then
			stopped = true
			model:PivotTo(CFrame.lookAt(hit.Position, hit.Position + (next_ - at)))
		elseif (next_ - at).Magnitude > 0.01 then
			local tumble = if flash then CFrame.Angles(-t * life * 14, 0, 0) else CFrame.identity
			model:PivotTo(CFrame.lookAt(next_, next_ + (next_ - at)) * tumble)
			at = next_
		end
	end, function()
		model:Destroy()
	end)
end

local AMBER = Color3.fromRGB(255, 190, 90)
local dots: { Part } = {}
-- How the guide ends: a ring where it lands, a cross when something is right in the way, four corners
-- round nothing where it runs out of reach.
local endings: { [string]: { { part: Part, at: CFrame } } } = {}
RoleEffects.guide = nil :: { kind: string, at: Vector3, reaches: boolean }? -- for the Studio tests

local function buildGuide()
	for index = 1, 18 do
		dots[index] = part(Vector3.one * 0.16, GREEN)
		dots[index].Shape = Enum.PartType.Ball
	end
	local function add(kind: string, size: Vector3, at: CFrame)
		endings[kind] = endings[kind] or {}
		table.insert(endings[kind], { part = part(size, GREEN, 0.25), at = at })
	end
	for index = 0, 11 do
		local turn = CFrame.Angles(0, 0, index * math.pi / 6)
		add("Ring", Vector3.new(0.34, 0.09, 0.05), turn * CFrame.new(0, 0.62, 0))
	end
	for _, side in { -1, 1 } do
		add("Cross", Vector3.new(1.1, 0.12, 0.05), CFrame.Angles(0, 0, side * math.pi / 4))
		for _, up in { -1, 1 } do
			add("Bracket", Vector3.new(0.34, 0.08, 0.05), CFrame.new(side * 0.5, up * 0.62, 0))
			add("Bracket", Vector3.new(0.08, 0.34, 0.05), CFrame.new(side * 0.63, up * 0.49, 0))
		end
	end
end

-- The path of the throw, on the thrower's own screen only: the very flight the server would work out.
local function drawArc()
	local role = RoleController.current()
	local from, aim, reaches = RoleController.aim()
	local shown = role ~= nil
		and RoleController.isAiming()
		and from ~= nil
		and aim ~= nil
		and not MaskController.isOn()
	local kind, at, normal = "", Vector3.zero, Vector3.yAxis
	local points: { Vector3 } = {}
	if shown and role and from and aim then
		local flash, params = RoleController.isFlash(), solid()
		local flight = if flash
			then FlashToss.launch(Config, from, aim)
			else Syringe.launch(Config, from, aim, role.width)
		local start = flight.origin
		local contact
		points, contact = Syringe.trace(
			if flash then FlashToss.profile(Config) else Config,
			flight,
			if flash then nil else Actors.root(ClientState.snapshot.hunterKey),
			params
		)
		at, normal = contact.position, contact.normal
		local rest = if flash then FlashToss.settle(contact, params) else nil
		if rest then
			-- It drops from whatever stopped it: the ring lies on the floor where the device will.
			at, normal = rest, Vector3.yAxis
			contact = { kind = "Wall", time = contact.time + 1, position = rest, normal = normal }
		end
		kind = if contact.kind == "Range"
			then "Bracket"
			elseif contact.kind == "Wall" and contact.time <= 1 / 60 + 1e-6 then "Cross"
			else "Ring"
		RoleController.reach = ((at - start) * Vector3.new(1, 0, 1)).Magnitude
		RoleEffects.guide = { kind = kind, at = at, reaches = reaches }
	else
		RoleEffects.guide = nil
	end
	local color = if reaches or kind == "Ring" and #points < 6 then GREEN else AMBER
	for index, dot in dots do
		local point = points[index * 3]
		dot.Parent = if point then folder else nil
		if point then
			dot.Position = point
			dot.Color = color
			dot.Transparency = 0.2 + index / #dots * 0.45
		end
	end
	local camera = workspace.CurrentCamera
	for name, pieces in endings do
		local on = name == kind
		-- Rings and crosses lie on what they met; the corners face the thrower.
		local face = if name == "Bracket" and camera then -camera.CFrame.LookVector else normal
		local frame = CFrame.lookAt(at + normal * 0.04, at + normal * 0.04 + face)
		for _, piece in pieces do
			piece.part.Parent = if on then folder else nil
			if on then
				piece.part.CFrame = frame * piece.at
				piece.part.Color = color
			end
		end
	end
end

-- ---------------------------------------------------------------- markers only some may see

local PEOPLE: { [string]: { text: string, color: Color3 } } = {
	Seeker = { text = "BEAST", color = RED },
	Mini = { text = "MINI", color = Color3.fromRGB(255, 150, 80) },
	Hider = { text = "HIDER", color = GREEN },
	Angel = { text = "ANGEL", color = PEARL },
}
type Marker = { glow: Highlight, sign: BillboardGui, label: TextLabel }
local markers: { [string]: Marker } = {}
local target: { key: string, untilTime: number }? = nil -- the Mini's
local protectRing: Ring
RoleEffects.candidate = nil :: string? -- who an Angel's next Protect goes to

local function unmark(key: string)
	local marker = markers[key]
	if marker then
		markers[key] = nil
		marker.glow:Destroy()
		marker.sign:Destroy()
	end
end

function RoleEffects.markers(): number
	local count = 0
	for _ in markers do
		count += 1
	end
	return count
end

local function mark(key: string, text: string, color: Color3)
	local body, root = Actors.character(key), Actors.root(key)
	if not body or not root then
		unmark(key)
		return
	end
	local marker = markers[key]
	if not marker or not marker.glow.Parent then
		unmark(key)
		local glow = Instance.new("Highlight")
		glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		glow.FillTransparency = 0.7
		glow.Parent = folder
		local sign = Instance.new("BillboardGui")
		sign.Name = "Marker"
		sign.AlwaysOnTop = true
		sign.Size = UDim2.fromOffset(90, 18)
		sign.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
		local label = Theme.label(sign, "", 13, {
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.GothamBold,
			TextStrokeTransparency = 0.3,
		})
		sign.Parent = folder
		marker = { glow = glow, sign = sign, label = label }
		markers[key] = marker
	end
	marker.glow.Adornee, marker.sign.Adornee = body, root
	marker.glow.FillColor, marker.glow.OutlineColor = color, color
	marker.label.Text, marker.label.TextColor3 = text, color
end

local function drawMarkers()
	local s, now = ClientState.snapshot, ClientState.now()
	local wanted: { [string]: boolean } = {}
	local angel = s.role == "Angel" and s.status == "Active" and s.phase == "HuntPhase"
	local mine = Actors.root(ActorRules.humanKey(Players.LocalPlayer.UserId))
	RoleEffects.candidate = nil
	if angel then
		local best = Config.ProtectRadius
		for _, person in s.marks or {} do
			local root = Actors.root(person.key)
			if
				person.role == "Hider"
				and root
				and mine
				and not shields[person.key]
				and person.key ~= FieldController.planter() -- nothing can save them now
			then
				local distance = (root.Position - mine.Position).Magnitude
				if distance <= best then
					best, RoleEffects.candidate = distance, person.key
				end
			end
		end
		for _, person in s.marks or {} do
			local look = PEOPLE[person.role]
			if look then
				local chosen = person.key == RoleEffects.candidate
				wanted[person.key] = true
				mark(person.key, if chosen then "PROTECT" else look.text, if chosen then GOLD else look.color)
			end
		end
	end
	placeRing(protectRing, if angel and mine then floorOf(mine) else nil, 0)
	if target and (now >= target.untilTime or s.role ~= "Mini" or s.phase ~= "HuntPhase") then
		target = nil
	end
	if target then
		wanted[target.key] = true
		mark(target.key, "FOUND", RED)
	end
	for key in markers do
		if not wanted[key] then
			unmark(key)
		end
	end
end

-- ---------------------------------------------------------------- what the server says happened

-- A dot for every tenth. A caltrop takes less than one, so then the share is written out as well.
local function hitPoints(health: number): string
	local full = math.ceil(math.max(0, health))
	local text = string.rep("●", full) .. string.rep("○", math.max(0, Config.BeastHealth - full))
	return if health % 1 == 0 then text else `{text} {math.floor(health / Config.BeastHealth * 100 + 0.5)}%`
end

local function waves(root: BasePart)
	for index = 0, if Theme.reducedFlashes then 0 else 2 do
		task.delay(index * 0.14, function()
			local ring = newRing(1, 20, 0.9, GOLD, 0.16)
			animate(0.5, function(t)
				ring.radius = 1 + t * 7
				placeRing(ring, root.Position + Vector3.new(0, 1.2, 0), 0)
				for _, item in ring.parts do
					item.Transparency = 0.2 + t * 0.8
				end
			end, function()
				for _, item in ring.parts do
					item:Destroy()
				end
			end)
		end)
	end
end

local function near(key: string?): boolean
	local root, camera = Actors.root(key), workspace.CurrentCamera
	return root ~= nil and camera ~= nil and (root.Position - camera.CFrame.Position).Magnitude < 60
end

local function robotAims(seconds: number)
	local duel = ClientState.duel
	local robot = if duel then Actors.root(duel.robotKey) else nil
	local mine = Actors.root(ActorRules.humanKey(Players.LocalPlayer.UserId))
	if not robot or not mine then
		return
	end
	-- A thin line to where it is aiming: it does not follow, so stepping aside works.
	local from, to = robot.Position + Vector3.new(0, 1.5, 0), mine.Position
	local line = part(Vector3.new(0.07, 0.07, (to - from).Magnitude), RED, 0.5)
	line.CFrame = CFrame.lookAt((from + to) / 2, to)
	line.Parent = folder
	animate(seconds, function(t)
		line.Transparency = 0.6 - t * 0.5
	end, function()
		line:Destroy()
	end)
end

-- Where a Dash went: a few pale lines and a fading shape at the start. Never drawn in the Beast's sight.
local function dashLines(from: Vector3, to: Vector3)
	local along = to - from
	if along.Magnitude < 0.3 then
		return
	end
	local side = along.Unit:Cross(Vector3.yAxis)
	local items = {}
	for index = 1, if Theme.reducedFlashes then 3 else 7 do
		local offset = side * ((index % 3 - 1) * 0.7) + Vector3.new(0, index * 0.55 - 2.3, 0)
		local line = part(Vector3.new(0.09, 0.09, along.Magnitude), CYAN_LINE, 0.25)
		line.CFrame = CFrame.lookAt((from + to) / 2 + offset, to + offset)
		line.Parent = folder
		table.insert(items, line)
	end
	local shadow = part(Vector3.new(1.8, 4.6, 0.9), CYAN_LINE, 0.55)
	shadow.Material = Enum.Material.ForceField
	shadow.CFrame = CFrame.lookAt(from, to)
	shadow.Parent = folder
	table.insert(items, shadow)
	for _, item in items do
		local fade = TweenService:Create(item, TweenInfo.new(0.35), { Transparency = 1 })
		fade.Completed:Connect(function()
			item:Destroy()
		end)
		fade:Play()
	end
end

local function hears(data: any)
	local s = ClientState.snapshot
	local kind = data.kind
	if data.duel then
		if not ClientState.duel or data.duel ~= ClientState.duel.id then
			return
		end
	elseif data.roundId ~= s.roundId then
		return
	end
	local me = ActorRules.humanKey(Players.LocalPlayer.UserId)
	local root = Actors.root(data.key)
	local blind = ClientState.viewingHunter() and not data.duel
	if kind == "Scream" then
		if blind or near(data.key) then
			SoundController.play("Scream")
		end
		if root and not blind then
			act(data.key, "Scream", 0.9)
			waves(root)
			local streaks = trail(root, 0, 0.5, GOLD, 0.4, 1.6)
			task.delay(Config.ScreamSeconds, function()
				for _, item in streaks do
					item:Destroy()
				end
			end)
		end
	elseif kind == "Hurt" then
		SoundController.play("Hurt")
		HUDController.feedback(`HIT  {hitPoints(data.health)}`, RED, 1.6)
	elseif kind == "Jab" then
		SoundController.play("Jab")
		HUDController.feedback("SOMETHING STUNG YOU", GREEN, 1.4)
	elseif kind == "MiniJoined" then
		SoundController.play("MiniBorn")
		HUDController.feedback("A MINI BEAST IS ON YOUR SIDE", RED, 3)
	elseif blind then
		return
	elseif kind == "Punch" then
		act(data.key, "Punch", 0.42)
		if near(data.key) then
			SoundController.play("Punch")
		end
	elseif kind == "Struck" then
		local beast = Actors.root(if ClientState.duel then ClientState.duel.robotKey else s.hunterKey)
		if beast then
			burst(beast.Position + Vector3.new(0, 1, 0), GOLD, 10)
		end
		if data.by == me or near(data.by) then
			SoundController.play("PunchHit")
		end
		HUDController.feedback(
			`{if data.by == me then "HIT" else "BEAST"}  {hitPoints(data.health)}`,
			if data.by == me then GOLD else Theme.muted,
			1.5
		)
	elseif kind == "Aim" then
		stow(data.key)
		held[data.key] = if data.flash then newFlashbang() else newSyringe()
		act(data.key, "Aim", Config.InjectorAimSeconds + 1)
	elseif kind == "Stow" then
		stow(data.key)
	elseif kind == "Throw" then
		if near(data.key) then
			SoundController.play("Throw")
		end
		fly(data.key, data.from, data.direction, data.flash == true)
	elseif kind == "Extract" then
		burst(data.at, GREEN, 12, root)
		if data.key == me then
			SoundController.play("Jab")
			HUDController.feedback(`CELLS {data.hits}/{Config.InjectorHits}`, GREEN, 1.5)
		end
	elseif kind == "MiniBorn" then
		if root then
			burst(root.Position, Color3.fromRGB(255, 120, 60), 18)
			act(data.key, "Born", 1)
		end
		if data.key == me or near(data.key) then
			SoundController.play("MiniBorn")
		end
		if data.key ~= me then
			HUDController.feedback("A HIDER HAS TURNED INTO THE MINI BEAST", RED, 3)
		end
	elseif kind == "Alert" then
		act(data.key, "Alert", 0.7)
		if near(data.key) then
			SoundController.play("Alert")
		end
		if root then
			burst(root.Position, RED, 8)
		end
	elseif kind == "Plant" then
		act(data.key, "Brace", Config.BombFuseSeconds)
	elseif kind == "Burst" then
		act(data.key, "Alert", 0.35)
		if data.key == me or near(data.key) then
			SoundController.play("Dash")
		end
		dashLines(data.from, data.to)
	elseif kind == "Armed" then
		if root then
			burst(root.Position + Vector3.new(0, 1, 0), PEARL, 8)
		end
		if data.key == me then
			SoundController.play("Shield")
		end
	elseif kind == "AngelBorn" then
		if root then
			burst(root.Position, PEARL, 22)
			act(data.key, "Born", 1.1)
		end
		if data.key == me or near(data.key) then
			SoundController.play("AngelBorn")
		end
	elseif kind == "Shield" then
		raiseShield(data.key, data.untilTime)
		if data.key == me or data.by == me or near(data.key) then
			SoundController.play("Shield")
		end
		act(data.by, "Alert", 0.6)
	elseif kind == "RobotAim" then
		robotAims(data.seconds)
		SoundController.play("RobotAim")
	elseif kind == "RobotShot" then
		BulletController.fire(data.id, data.from, data.direction, folder, Color3.fromRGB(176, 140, 255))
		SoundController.play("Shot")
	elseif kind == "RobotShotEnd" then
		BulletController.finish(data.id, data.at)
	end
end

function RoleEffects.init()
	-- Wings are made for one level: another one means making them again, on the next frame.
	Quality.onChange(function()
		for key, item in table.clone(dressed) do
			if item.wings then
				undress(key)
			end
		end
	end)
	folder = Instance.new("Folder")
	folder.Name = "RoleEffects"
	folder.Parent = workspace
	buildGuide()
	protectRing = newRing(Config.ProtectRadius, 40, 0.7, GOLD, 0.16)
	RoleController.candidate = function()
		return RoleEffects.candidate
	end
	remote(NetNames.RoleCue).OnClientEvent:Connect(hears)
	remote(NetNames.FieldState).OnClientEvent:Connect(function(state: Types.FieldState)
		local key = state.planter
		if key and state.state ~= "Placed" and acts[key] and acts[key].name == "Brace" then
			acts[key] = nil
		end
	end)
	-- The Mini is sent the one Hider its alert found. The Beast's copy is drawn by ScanController.
	remote(NetNames.ScanStart).OnClientEvent:Connect(function(grant: Types.ScanStart)
		local s = ClientState.snapshot
		if grant.roundId == s.roundId and s.role == "Mini" and grant.targets[1] then
			target = { key = grant.targets[1].key, untilTime = grant.expiresAt }
		end
	end)
	remote(NetNames.ScanRemove).OnClientEvent:Connect(function(data)
		if target and target.key == data.key then
			target = nil
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or new.phase ~= "HuntPhase" then
			target = nil
			for key in shields do
				dropShield(key)
			end
		end
		-- Somebody who is no longer hiding cannot still be holding a syringe.
		for key in held do
			if new.phase ~= "HuntPhase" then
				stow(key)
			end
		end
	end)
	LocomotionController.over(drawPoses)
	RunService.RenderStepped:Connect(function(dt)
		drawBodies(dt)
		drawShields()
		drawHeld()
		drawArc()
		drawMarkers()
	end)
end

return RoleEffects
