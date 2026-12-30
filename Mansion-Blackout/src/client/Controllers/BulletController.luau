--!strict
-- What a bullet looks like on its way. It flies at the server's speed and stops at the first solid thing on
-- this screen, or where the server says it ended, whichever comes first. It never decides a hit.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BulletRules = require(ReplicatedStorage.Shared.BulletRules)
local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.Parent.ClientState)
local Theme = require(script.Parent.Parent.UI.Theme)

local BulletController = {}

type Bullet = {
	from: Vector3,
	direction: Vector3,
	shown: Vector3, -- where the picture starts: beside the camera for whoever is shooting
	firedAt: number,
	stop: number,
	body: Part,
}

local LENGTH, MERGE = 5, 14
local flying: { [string]: Bullet } = {}

local function part(size: Vector3, color: Color3, parent: Instance): Part
	local item = Instance.new("Part")
	item.Anchored = true
	item.CanCollide = false
	item.CanQuery = false
	item.CanTouch = false
	item.CastShadow = false
	item.Material = Enum.Material.Neon
	item.Color = color
	item.Size = size
	item.Parent = parent
	return item
end

-- The house only: no figure ever stops the picture.
function BulletController.houseOnly(): RaycastParams
	local params = RaycastParams.new()
	local list: { Instance } = {}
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

local function spark(at: Vector3, color: Color3, parent: Instance)
	local item = part(Vector3.one * 0.35, color, parent)
	item.Shape = Enum.PartType.Ball
	item.Position = at
	local began = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - began) / 0.14
		if t >= 1 then
			connection:Disconnect()
			item:Destroy()
			return
		end
		item.Size = Vector3.one * (0.35 + t * (if Theme.reducedFlashes then 0.2 else 0.7))
		item.Transparency = t
	end)
end

function BulletController.fire(
	id: string,
	from: Vector3,
	direction: Vector3,
	parent: Instance,
	color: Color3,
	shown: Vector3?
)
	if flying[id] then
		return
	end
	local wall = workspace:Raycast(from, direction * Config.MaxShotDistance, BulletController.houseOnly())
	flying[id] = {
		from = from,
		direction = direction,
		shown = shown or from,
		firedAt = os.clock(),
		stop = if wall then wall.Distance else Config.MaxShotDistance,
		body = part(Vector3.new(0.16, 0.16, 0.1), color, parent),
	}
end

-- The server says where it ended.
function BulletController.finish(id: string, at: Vector3)
	local bullet = flying[id]
	if bullet then
		bullet.stop = math.min(bullet.stop, (at - bullet.from).Magnitude)
	end
end

function BulletController.count(): number
	local count = 0
	for _ in flying do
		count += 1
	end
	return count
end

local function draw()
	for id, bullet in flying do
		local gone =
			BulletRules.travelled(Config.GunBulletSpeed, Config.MaxShotDistance, os.clock() - bullet.firedAt)
		local over = gone >= bullet.stop
		gone = math.min(gone, bullet.stop)
		local function at(distance: number): Vector3
			local real = bullet.from + bullet.direction * distance
			return (bullet.shown + bullet.direction * distance):Lerp(real, math.min(1, distance / MERGE))
		end
		local head, tail = at(gone), at(math.max(0, gone - LENGTH))
		local length = (head - tail).Magnitude
		if length > 0.05 then
			bullet.body.Size = Vector3.new(0.16, 0.16, length)
			bullet.body.CFrame = CFrame.lookAt((head + tail) / 2, head)
		end
		if over then
			flying[id] = nil
			if bullet.stop < Config.MaxShotDistance and bullet.body.Parent then
				spark(head, bullet.body.Color, bullet.body.Parent)
			end
			bullet.body:Destroy()
		end
	end
end

function BulletController.clear()
	for id, bullet in flying do
		bullet.body:Destroy()
		flying[id] = nil
	end
end

function BulletController.init()
	RunService.RenderStepped:Connect(draw)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId or (new.phase ~= "HuntPhase" and old.phase == "HuntPhase") then
			BulletController.clear()
		end
	end)
end

return BulletController
