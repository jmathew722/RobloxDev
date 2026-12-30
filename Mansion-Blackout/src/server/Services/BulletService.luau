--!strict
-- Bullets that take time to arrive. Nothing is hit when the trigger is pulled: every frame each bullet is
-- swept over the stretch it has covered since the last one, against the house as it stands at that moment
-- and the bodies where they are by then. The first thing it meets ends it. Used by the Beast's gun, by bots
-- and by the robot in the King's Challenge.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BulletRules = require(ReplicatedStorage.Shared.BulletRules)
local WeaponRules = require(ReplicatedStorage.Shared.WeaponRules)
local ActorService = require(script.Parent.ActorService)
local Settings = require(script.Parent.Settings)

local BulletService = {}

type Actor = ActorService.Actor
export type Shot = {
	origin: Vector3,
	direction: Vector3, -- unit
	half: Vector3, -- of the box a body is caught in
	lateral: number, -- an open part of the body must be this close to the line
	targets: () -> { Actor },
	valid: () -> boolean, -- false drops the bullet without a word
	ended: (at: Vector3, target: Actor?, moment: number) -> (),
	-- worked out here
	launchedAt: number,
	gone: number,
	frames: { [Actor]: CFrame },
}

local MAX_STEP = 12 -- a body that moved farther than this between two frames was put there
local config = Settings.values
local flying: { [string]: Shot } = {}

-- The body's own box, upright and turned the way it faces.
local function frameOf(root: BasePart): CFrame
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local centre = root.Position - Vector3.new(0, 0.25, 0)
	return CFrame.lookAt(centre, centre + if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis)
end

-- The box is wider than the body, so it could stick out past a corner. Some real part of the body has to be
-- in the open, near the line, with no wall on the line before it.
local function exposed(
	shot: Shot,
	root: BasePart,
	frame: CFrame,
	from: Vector3,
	params: RaycastParams
): boolean
	local side = frame.RightVector * 0.85
	for _, offset in { Vector3.zero, Vector3.new(0, 1.6, 0), side, -side, Vector3.new(0, -2, 0) } do
		local rel = root.Position + offset - from
		local d = shot.direction
		local along = rel:Dot(d)
		if
			WeaponRules.lateral(rel.X, rel.Y, rel.Z, d.X, d.Y, d.Z) <= shot.lateral
			and workspace:Raycast(from, rel, params) == nil
			and (along <= 0 or workspace:Raycast(from, d * along, params) == nil)
		then
			return true
		end
	end
	return false
end

local function step(id: string, shot: Shot, now: number)
	if not shot.valid() then
		flying[id] = nil
		return
	end
	local speed = config.GunBulletSpeed
	local gone = BulletRules.travelled(speed, config.MaxShotDistance, now - shot.launchedAt)
	local length = gone - shot.gone
	if length <= 0 then
		return
	end
	local from = shot.origin + shot.direction * shot.gone
	local to = shot.origin + shot.direction * gone
	local params = ActorService.worldParams()
	local wall = workspace:Raycast(from, to - from, params)
	local wallAt = if wall then wall.Distance else nil
	local best: Actor?, bestAt = nil, math.huge
	local seen: { [Actor]: CFrame } = {}
	for _, target in shot.targets() do
		local root = ActorService.root(target)
		if not root then
			continue
		end
		local frame = frameOf(root)
		seen[target] = frame
		local before = shot.frames[target] or frame
		if (before.Position - frame.Position).Magnitude > MAX_STEP then
			before = frame
		end
		-- In the body's own space both ends of the stretch, each at its own moment.
		local o, e = before:PointToObjectSpace(from), frame:PointToObjectSpace(to)
		local across = e - o
		if across.Magnitude < 1e-4 then
			continue
		end
		local d = across.Unit
		local hit = WeaponRules.rayBox(o.X, o.Y, o.Z, d.X, d.Y, d.Z, shot.half.X, shot.half.Y, shot.half.Z)
		if hit and hit <= across.Magnitude then
			local at = hit / across.Magnitude * length
			if
				at < bestAt
				and BulletRules.impact(wallAt, at, length) == "Body"
				and exposed(shot, root, frame, from + shot.direction * at, params)
			then
				best, bestAt = target, at
			end
		end
	end
	shot.frames, shot.gone = seen, gone
	local what = BulletRules.impact(wallAt, if best then bestAt else nil, length)
	if what == "Flight" and gone < config.MaxShotDistance then
		return
	end
	flying[id] = nil
	local at = if what == "Body" then bestAt elseif what == "Cover" then wallAt :: number else length
	shot.ended(
		from + shot.direction * at,
		if what == "Body" then best else nil,
		shot.launchedAt + (gone - length + at) / speed
	)
end

-- Lets one go. Returns its name, for the pictures.
function BulletService.launch(shot: any): string
	local id = HttpService:GenerateGUID(false)
	shot.launchedAt, shot.gone, shot.frames = workspace:GetServerTimeNow(), 0, {}
	for _, target in shot.targets() do
		local root = ActorService.root(target)
		if root then
			shot.frames[target] = frameOf(root)
		end
	end
	flying[id] = shot
	return id
end

function BulletService.count(): number
	local count = 0
	for _ in flying do
		count += 1
	end
	return count
end

-- Brings every bullet up to now.
function BulletService.step()
	local now = workspace:GetServerTimeNow()
	for id, shot in table.clone(flying) do
		if flying[id] == shot then
			step(id, shot, now)
		end
	end
end

function BulletService.start()
	RunService.Heartbeat:Connect(BulletService.step)
end

return BulletService
