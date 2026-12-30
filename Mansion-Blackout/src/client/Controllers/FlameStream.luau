--!strict
-- Fire for the Beast's own view. That view is a flat picture which cannot show particles, so its flames are
-- soft balls that fly, swell, cool from yellow to smoke and go. They are made once and used again; they give no
-- light and stand behind whatever stands in front of them, so they show nothing that was dark before.
local Theme = require(script.Parent.Parent.UI.Theme)
local Registry = require(script.Parent.VisionProxyRegistry)

local FlameStream = {}

type Puff = { part: Part, from: Vector3, move: Vector3, born: number, life: number, size: number }

local MOST = 110
local COLORS = {
	{ 0, Color3.fromRGB(255, 244, 190) },
	{ 0.18, Color3.fromRGB(255, 206, 84) },
	{ 0.45, Color3.fromRGB(255, 128, 36) },
	{ 0.75, Color3.fromRGB(206, 52, 24) },
	{ 1, Color3.fromRGB(52, 40, 40) },
}
local free: { Part } = {}
local flying: { Puff } = {}
local made = 0
local owed = 0

local function colorAt(share: number): Color3
	for index = 2, #COLORS do
		local a, b = COLORS[index - 1], COLORS[index]
		if share <= (b[1] :: number) then
			local t = (share - (a[1] :: number)) / ((b[1] :: number) - (a[1] :: number))
			return (a[2] :: Color3):Lerp(b[2] :: Color3, t)
		end
	end
	return COLORS[#COLORS][2] :: Color3
end

function FlameStream.puff(world: Instance, from: Vector3, move: Vector3, life: number, size: number)
	local part = table.remove(free)
	if not part then
		if made >= MOST then
			return
		end
		made += 1
		local fresh = Registry.newPart(Vector3.one, Vector3.zero, Color3.new())
		fresh.Name = "Flame"
		fresh.Shape = Enum.PartType.Ball
		part = fresh
	end
	local ball = part :: Part
	ball.Size = Vector3.one * 0.05
	ball.Position = from
	ball.Parent = world
	table.insert(
		flying,
		{ part = ball, from = from, move = move, born = os.clock(), life = life, size = size }
	)
end

-- One frame of the stream itself. `length` is how far it gets before something solid.
function FlameStream.pour(
	world: Instance,
	from: Vector3,
	direction: Vector3,
	length: number,
	spread: number,
	dt: number
)
	local rate, speed = if Theme.reducedFlashes then 34 else 130, 32
	owed = math.min(owed + dt * rate, 14)
	local frame = CFrame.lookAt(Vector3.zero, direction)
	while owed >= 1 do
		owed -= 1
		local angle, wide = math.random() * 2 * math.pi, math.sqrt(math.random()) * math.tan(math.rad(spread))
		local toward =
			frame:VectorToWorldSpace(Vector3.new(math.cos(angle) * wide, math.sin(angle) * wide, -1))
		-- The last of it dies a little before the wall, so no ball pokes through to the far side.
		local life = math.max(0.06, math.max(0.5, length - 1) / speed)
		FlameStream.puff(world, from, toward * speed, life, 0.9 + math.min(length, 20) * 0.12)
	end
end

function FlameStream.step()
	local clock = os.clock()
	for index = #flying, 1, -1 do
		local puff = flying[index]
		local share = (clock - puff.born) / puff.life
		if share >= 1 then
			puff.part.Parent = nil
			table.insert(free, puff.part)
			flying[index] = flying[#flying]
			flying[#flying] = nil
		else
			puff.part.Size = Vector3.one * (0.22 + puff.size * share)
			puff.part.Position = puff.from + puff.move * (share * puff.life)
			puff.part.Color = colorAt(share)
			puff.part.Transparency = 0.15 + 0.85 * share ^ 2
		end
	end
end

-- Everything out, now.
function FlameStream.clear()
	for _, puff in flying do
		puff.part.Parent = nil
		table.insert(free, puff.part)
	end
	flying, owed = {}, 0
end

function FlameStream.count(): number
	return #flying
end

return FlameStream
