--!strict
-- What lies or lands on the floor and everybody may see, the Beast too: caltrops, and the ring of a Downward
-- Smash. In the Beast's dark world both are drawn in white lines. Neither ever says whose or who is near.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Quality = require(script.Parent.Parent.Quality)
local Rings = require(script.Parent.Parent.Rings)
local Theme = require(script.Parent.Parent.UI.Theme)
local SoundController = require(script.Parent.SoundController)
local VisionController = require(script.Parent.VisionController)

local HazardController = {}

local WHITE, IRON, AMBER, RED =
	Color3.new(1, 1, 1),
	Color3.fromRGB(92, 94, 104),
	Color3.fromRGB(255, 176, 70),
	Color3.fromRGB(255, 96, 70)
local FALL = 0.35 -- seconds a caltrop takes to come down

type Trap = { state: Types.HazardState, spikes: { Part }, ring: Rings.Ring, began: number, spin: number }
type Wave = {
	at: Vector3,
	radius: number,
	began: number,
	seconds: number,
	land: boolean,
	ring: Rings.Ring,
	inner: Rings.Ring,
	dust: { Part },
}

local folder: Folder
local traps: { [number]: Trap } = {}
local waves: { Wave } = {}
HazardController.smashes = 0 -- the Studio tests read this

local function parent(): Instance
	return if VisionController.isActive() then VisionController.world() else folder
end

local function dropTrap(id: number)
	local trap = traps[id]
	if trap then
		traps[id] = nil
		Rings.destroy(trap.ring)
		for _, item in trap.spikes do
			item:Destroy()
		end
	end
end

local function dropWave(index: number)
	local wave = table.remove(waves, index) :: Wave
	Rings.destroy(wave.ring)
	Rings.destroy(wave.inner)
	for _, item in wave.dust do
		item:Destroy()
	end
end

local function clear()
	for id in table.clone(traps) do
		dropTrap(id)
	end
	for index = #waves, 1, -1 do
		dropWave(index)
	end
end

function HazardController.count(): (number, Instance?)
	local count, where = 0, nil :: Instance?
	for _, trap in traps do
		count += 1
		where = trap.spikes[1].Parent
	end
	return count, where
end

local function addTrap(state: Types.HazardState)
	dropTrap(state.id)
	local spikes = {}
	for index = 1, 4 do
		spikes[index] = Rings.part(Vector3.new(0.14, 0.95, 0.14), IRON)
	end
	traps[state.id] = {
		state = state,
		spikes = spikes,
		ring = Rings.new(Config.CaltropRadius, 18, 0.55, AMBER, 0.1),
		began = os.clock(),
		spin = state.id * 1.3,
	}
end

local function addWave(at: Vector3, radius: number, seconds: number, land: boolean)
	local dust = {}
	if land then
		for index = 1, if Theme.reducedFlashes then 0 elseif Quality.level() == "Low" then 8 else 20 do
			local item = Rings.part(Vector3.one * (0.35 + index % 4 * 0.15), Theme.muted, 0.2)
			item.Material = Enum.Material.SmoothPlastic
			dust[index] = item
		end
	end
	table.insert(waves, {
		at = at + Vector3.new(0, 0.12, 0),
		radius = radius,
		began = os.clock(),
		seconds = seconds,
		land = land,
		ring = Rings.new(radius, 48, if land then 1 else 0.6, RED, if land then 0.6 else 0.3),
		inner = Rings.new(radius, 48, 1, RED, 0.2),
		dust = dust,
	})
end

local function resize(ring: Rings.Ring, radius: number)
	ring.radius = radius
	for _, item in ring.parts do
		item.Size = Vector3.new(2 * math.pi * radius / #ring.parts, item.Size.Y, item.Size.Z)
	end
end

local function draw()
	local now, dark, where = os.clock(), VisionController.isActive(), parent()
	for id, trap in traps do
		if ClientState.now() > trap.state.untilAt + 1 then
			dropTrap(id)
			continue
		end
		local down = math.clamp((now - trap.began) / FALL, 0, 1)
		local height = (1 - down * down) * 3 + 0.3
		local at = CFrame.new(trap.state.at + Vector3.new(0, height, 0))
			* CFrame.Angles((1 - down) * 5, trap.spin, 0)
		for index, item in trap.spikes do
			-- Four points, as far apart as four can be: one always stands up.
			local tip = if index == 1
				then CFrame.new()
				else CFrame.Angles(0, index * 2 * math.pi / 3, 0) * CFrame.Angles(1.91, 0, 0)
			item.CFrame = at * tip * CFrame.new(0, 0.42, 0)
			item.Color = if dark then WHITE else IRON
			item.Material = if dark then Enum.Material.Neon else Enum.Material.Metal
			item.Parent = where
		end
		Rings.place(trap.ring, trap.state.at + Vector3.new(0, 0.08, 0), 0, where)
		for _, item in trap.ring.parts do
			item.Color = if dark then WHITE else AMBER
			item.Transparency = 1 - down * 0.75
		end
	end
	for index = #waves, 1, -1 do
		local wave = waves[index]
		local t = (now - wave.began) / wave.seconds
		if t >= 1 then
			dropWave(index)
			continue
		end
		-- The warning is a broken ring with a line closing in on it; the stomp is the same line running out.
		resize(
			wave.inner,
			math.max(0.3, wave.radius * (if wave.land then math.sin(t * math.pi / 2) else 1 - t))
		)
		Rings.place(wave.inner, wave.at, 0, where)
		Rings.place(wave.ring, wave.at, 0, where)
		for _, ring in { wave.ring, wave.inner } do
			for _, item in ring.parts do
				item.Color = if dark then WHITE else RED
				item.Transparency = if wave.land then 0.15 + t * 0.85 else 0.25
			end
		end
		for number, item in wave.dust do
			local angle = number * 2.4
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (2 + number % 5 * 2) * math.sqrt(t)
			item.Position = wave.at + out + Vector3.new(0, 4 * t * (1 - t) * 2, 0)
			item.Color = if dark then WHITE else Theme.muted
			item.Transparency = 0.3 + t * 0.7
			item.Parent = where
		end
	end
end

local function near(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude < 70
end

function HazardController.init()
	folder = Instance.new("Folder")
	folder.Name = "Hazards"
	folder.Parent = workspace
	remote(NetNames.HazardState).OnClientEvent:Connect(function(state: Types.HazardState)
		if state.roundId ~= ClientState.snapshot.roundId then
			return
		elseif state.state == "Placed" then
			addTrap(state)
			return
		end
		if state.state == "Sprung" and traps[state.id] then
			addWave(state.at, Config.CaltropRadius, 0.35, true)
			if near(state.at) then
				SoundController.play("Caltrop")
			end
		end
		dropTrap(state.id)
	end)
	remote(NetNames.CombatCue).OnClientEvent:Connect(function(data)
		if data.roundId ~= ClientState.snapshot.roundId then
			return
		elseif data.kind == "SmashWindup" then
			addWave(data.at, data.radius, data.seconds, false)
			if near(data.at) then
				SoundController.play("SweepCharge")
			end
		elseif data.kind == "SmashImpact" then
			HazardController.smashes += 1
			addWave(data.at, data.radius, 0.5, true)
			if near(data.at) then
				SoundController.play("Stomp")
			end
		end
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or new.phase ~= "HuntPhase" then
			clear()
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return HazardController
