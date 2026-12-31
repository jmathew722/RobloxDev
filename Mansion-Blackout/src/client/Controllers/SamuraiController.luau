--!strict
-- Draws every Samurai's armour and sword, and what its attacks look like, for those who see the normal world. The
-- server says what happened; the Beast's sight gets none of this, only its own words and the caltrops
-- (HazardController).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local Config = require(ReplicatedStorage.Shared.Config)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Quality = require(script.Parent.Parent.Quality)
local Rings = require(script.Parent.Parent.Rings)
local SamuraiArmor = require(script.Parent.Parent.SamuraiArmor)
local Theme = require(script.Parent.Parent.UI.Theme)
local HUDController = require(script.Parent.HUDController)
local RoleEffects = require(script.Parent.RoleEffects)
local SoundController = require(script.Parent.SoundController)

local SamuraiController = {}

SamuraiController.SLASH, SamuraiController.BLACK = 0.85, 1.15 -- seconds from hip to hip
local HOT, WHITE = Color3.fromRGB(255, 92, 70), Color3.fromRGB(255, 236, 226)

local folder: Folder
local suits: { [string]: SamuraiArmor.Suit } = {}
local drawn: { [string]: { kind: string, from: number, till: number } } = {} -- os.clock
type Effect = { began: number, seconds: number, parts: { BasePart }, draw: (number) -> () }
local effects: { Effect } = {}

local function start(seconds: number, parts: { BasePart }, draw: (number) -> ())
	draw(0)
	for _, item in parts do
		item.Parent = folder
	end
	table.insert(effects, { began = os.clock(), seconds = seconds, parts = parts, draw = draw })
end

local function drop(index: number)
	for _, item in (table.remove(effects, index) :: Effect).parts do
		item:Destroy()
	end
end

local function near(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude < 60
end

-- The blade's way through the air: a flat crescent that opens from one side to the other round the body.
local function crescent(root: BasePart, seconds: number)
	local count = if Quality.level() == "Low" then 7 else 13
	local parts: { BasePart } = {}
	for index = 1, count do
		parts[index] = Rings.part(Vector3.new(0.9, 0.07, 0.5), if index % 3 == 0 then WHITE else HOT, 0.2)
	end
	start(seconds, parts, function(t)
		local open = math.clamp(t / 0.45, 0, 1)
		local at = root.CFrame * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, 0.18)
		for index, item in parts do
			local share = (index - 0.5) / count
			local angle = -1.45 + share * 2.9
			local thick = math.sin(share * math.pi)
			item.Size = Vector3.new(0.95, 0.07, 0.12 + thick * 0.75)
			item.CFrame = at * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -4.2)
			item.Transparency = if share > open
				then 1
				else math.max(0.15, if Theme.reducedFlashes then 0.5 else 0, (t - 0.45) / 0.55)
		end
	end)
end

-- The Black Slash: a tall dark crescent with a pale edge, going exactly as fast and as far as the server says.
local function blackArc(from: Vector3, direction: Vector3, range: number)
	local count = if Quality.level() == "Low" then 7 else 11
	local travel, fade = range / Config.BlackSpeed, 0.25
	local parts: { BasePart } = {}
	for index = 1, count do
		parts[index] = Rings.part(Vector3.one, SamuraiArmor.BLACK)
		parts[index].Material = Enum.Material.SmoothPlastic
		parts[index + count] = Rings.part(Vector3.one, SamuraiArmor.EDGE)
	end
	local frame = CFrame.lookAt(from, from + direction) * CFrame.Angles(0, 0, 0.5)
	start(travel + fade, parts, function(t)
		local seconds = t * (travel + fade)
		local along = math.min(range, seconds * Config.BlackSpeed)
		local gone = math.clamp((seconds - travel) / fade, 0, 1)
		for index = 1, count do
			local share = (index - 0.5) / count
			local angle, thick = -1.2 + share * 2.4, math.sin(share * math.pi)
			local at = frame
				* CFrame.new(0, 0, -along + Config.BlackRadius)
				* CFrame.Angles(angle, 0, 0)
				* CFrame.new(0, 0, -Config.BlackRadius)
			parts[index].Size = Vector3.new(0.14, 0.62, 0.15 + thick * 0.9)
			parts[index].CFrame = at * CFrame.new(0, 0, thick * 0.4)
			parts[index].Transparency = gone
			parts[index + count].Size = Vector3.new(0.05, 0.62, 0.07)
			parts[index + count].CFrame = at * CFrame.new(0, 0, -0.1)
			parts[index + count].Transparency = math.max(0.15, gone)
		end
	end)
end

-- Splinters: of lacquer when the armour goes, of darkness when the Black Slash lands.
local function splinters(at: Vector3, colors: { Color3 }, count: number)
	if Theme.reducedFlashes then
		count = math.ceil(count / 3)
	end
	local parts: { BasePart } = {}
	for index = 1, count do
		local item = Rings.part(Vector3.new(0.12, 0.3 + index % 3 * 0.12, 0.26), colors[index % #colors + 1])
		item.Material = Enum.Material.SmoothPlastic
		parts[index] = item
	end
	start(0.7, parts, function(t)
		for index, item in parts do
			local angle = index * 2.4
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (1 + index % 4 * 0.7)
			item.CFrame = CFrame.new(at + out * (0.4 + t * 1.5) + Vector3.new(0, 2.4 * t - 6 * t * t, 0))
				* CFrame.Angles(index + t * 6, angle, t * 4)
			item.Transparency = math.max(0, (t - 0.5) / 0.5)
		end
	end)
end

local function hears(data: any)
	if data.roundId ~= ClientState.snapshot.roundId then
		return
	end
	local kind = data.kind
	if kind == "Blocked" then
		SoundController.play("ArmorCrack")
		HUDController.feedback("BLOCKED", Theme.muted, 1.4)
		return
	elseif kind == "Slowed" then
		SoundController.play("BlackHit")
		HUDController.feedback("SLOWED", Theme.muted, 2)
		return
	elseif ClientState.viewingHunter() then
		return
	end
	local root = Actors.root(data.key)
	local now = os.clock()
	if not root then
		return
	end
	local close = near(root.Position)
	if kind == "Slash" then
		RoleEffects.act(data.key, "Katana", SamuraiController.SLASH)
		drawn[data.key] = { kind = "Steel", from = now + 0.06, till = now + SamuraiController.SLASH * 0.8 }
		crescent(root, 0.5)
		if close then
			SoundController.play("Katana")
		end
	elseif kind == "Scatter" then
		RoleEffects.act(data.key, "Scatter", 0.5)
		if close then
			SoundController.play("Throw")
		end
	elseif kind == "BlackDraw" then
		RoleEffects.act(data.key, "BlackKatana", SamuraiController.BLACK)
		drawn[data.key] = { kind = "Black", from = now + 0.08, till = now + SamuraiController.BLACK * 0.85 }
	elseif kind == "BlackSlash" then
		blackArc(data.from, data.direction, data.range)
		if close then
			SoundController.play("BlackSlash")
		end
	elseif kind == "BlackHit" then
		splinters(data.at, { SamuraiArmor.BLACK, SamuraiArmor.EDGE }, 14)
		SoundController.play("BlackHit")
		if data.key == ActorRules.humanKey(Players.LocalPlayer.UserId) then
			HUDController.feedback(`BEAST SLOWED {Config.BlackSlowSeconds}s`, Theme.brass, 2)
		end
	elseif kind == "Crack" then
		splinters(root.Position + Vector3.new(0, 0.6, 0), { Color3.fromRGB(158, 24, 30), Theme.brass }, 14)
		if close then
			SoundController.play("ArmorCrack")
		end
	end
end

local function bodies(): { [string]: Model }
	local list: { [string]: Model } = {}
	local phase = ClientState.snapshot.phase
	if ClientState.viewingHunter() or phase == "WaitingForPlayers" or phase == "Intermission" then
		return list -- the Beast sees black: nothing to draw, and nothing to give away
	end
	for _, player in Players:GetPlayers() do
		local body = player.Character
		if body and body:GetAttribute("Samurai") then
			list[ActorRules.humanKey(player.UserId)] = body
		end
	end
	local bots = workspace:FindFirstChild("Bots") -- the Studio tests dress one
	for _, body in if bots then bots:GetChildren() else {} do
		if body:IsA("Model") and body:GetAttribute("Samurai") then
			list[body.Name] = body
		end
	end
	return list
end

function SamuraiController.count(): (number, number)
	local worn, cracked = 0, 0
	for _, suit in suits do
		worn += 1
		cracked += if suit.body:GetAttribute("Samurai") == "Cracked" then 1 else 0
	end
	return worn, cracked
end

local function undress(key: string)
	SamuraiArmor.destroy(suits[key])
	suits[key], drawn[key] = nil, nil
end

local function draw()
	local live, now = bodies(), os.clock()
	for key, suit in suits do
		if live[key] ~= suit.body then
			undress(key)
		end
	end
	for key, body in live do
		if not body:FindFirstChild("Head") then
			continue
		end
		suits[key] = suits[key] or SamuraiArmor.new(body, Quality.level())
		local sword = drawn[key]
		if sword and now >= sword.till then
			drawn[key], sword = nil, nil :: any
		end
		SamuraiArmor.draw(
			suits[key],
			body:GetAttribute("Samurai") == "Cracked",
			if sword and now >= sword.from then sword.kind else nil,
			folder
		)
	end
	for index = #effects, 1, -1 do
		local effect = effects[index]
		local t = (now - effect.began) / effect.seconds
		if t >= 1 or ClientState.viewingHunter() then
			drop(index)
		else
			effect.draw(t)
		end
	end
end

function SamuraiController.init()
	folder = Instance.new("Folder")
	folder.Name = "Samurai"
	folder.Parent = workspace
	Quality.onChange(function()
		for key in table.clone(suits) do
			undress(key) -- made again for the new level on the next frame
		end
	end)
	remote(NetNames.RoleCue).OnClientEvent:Connect(hears)
	RunService.RenderStepped:Connect(draw)
end

return SamuraiController
