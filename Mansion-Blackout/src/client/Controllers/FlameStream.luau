--!strict
-- Fire for the Beast's own view. That view is a flat picture which cannot show particles, so its flames are
-- soft balls that fly, swell, cool from yellow to smoke and go. They are made once and used again; they give no
-- light and stand behind whatever stands in front of them, so they show nothing that was dark before.
local Theme = require(script.Parent.Parent.UI.Theme)
local Registry = require(script.Parent.VisionProxyRegistry)

local FlameStream = {}

-- Heart: the thin white-hot middle. Lick: the body of the fire. Ember: a bright speck that outlives its lick.
-- Smoke: what is left at the far end.
type Kind = "Heart" | "Lick" | "Ember" | "Smoke"
type Puff = {
	part: Part,
	from: Vector3,
	move: Vector3,
	born: number,
	life: number,
	size: number,
	kind: Kind,
	seed: number,
}

local MOST = 150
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
local count = 0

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

function FlameStream.puff(
	world: Instance,
	from: Vector3,
	move: Vector3,
	life: number,
	size: number,
	kind: Kind?
)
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
	local which: Kind = kind or "Lick"
	ball.Size = Vector3.one * 0.05
	ball.Position = from
	ball.Parent = world
	table.insert(flying, {
		part = ball,
		from = from,
		move = move,
		born = os.clock(),
		life = life,
		size = size,
		kind = which,
		seed = math.random() * 6.3,
	})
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
	local rate, speed = if Theme.reducedFlashes then 34 else 150, 32
	owed = math.min(owed + dt * rate, 14)
	local frame = CFrame.lookAt(Vector3.zero, direction)
	while owed >= 1 do
		owed -= 1
		count += 1
		local kind: Kind = if count % 3 == 0
			then "Heart"
			elseif count % 7 == 0 then "Ember"
			elseif count % 8 == 0 then "Smoke"
			else "Lick"
		-- The heart stays in the middle third; everything else fills the cone that really burns.
		local open = math.tan(math.rad(spread)) * (if kind == "Heart" then 0.3 else 1)
		local angle, wide = math.random() * 2 * math.pi, math.sqrt(math.random()) * open
		local toward =
			frame:VectorToWorldSpace(Vector3.new(math.cos(angle) * wide, math.sin(angle) * wide, -1))
		-- The last of it dies a little before the wall, so no ball pokes through to the far side.
		local life = math.max(0.06, math.max(0.5, length - 1) / speed)
		local size = 0.9 + math.min(length, 20) * 0.12
		FlameStream.puff(
			world,
			from,
			toward * speed * (if kind == "Heart" then 0.8 elseif kind == "Ember" then 1 else 0.94),
			life,
			if kind == "Heart" then size * 0.55 elseif kind == "Ember" then 0.16 else size,
			kind
		)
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
			local kind = puff.kind
			-- It rolls more the farther it has got: small at the mouth, loose at the end.
			local roll = share
				* share
				* (if kind == "Heart" then 0.25 elseif kind == "Ember" then 1.1 else 0.7)
			local phase = puff.seed + clock * 9
			local sway = Vector3.new(math.sin(phase), math.cos(phase * 0.8) + share, math.cos(phase)) * roll
			puff.part.Position = puff.from + puff.move * (share * puff.life) + sway
			if kind == "Ember" then
				puff.part.Size = Vector3.one * puff.size * (1.2 - share * 0.6)
				puff.part.Color = colorAt(share * 0.5)
				puff.part.Transparency = share ^ 3
			elseif kind == "Smoke" then
				puff.part.Size = Vector3.one * (0.3 + puff.size * share)
				puff.part.Color = colorAt(1)
				puff.part.Transparency = 1 - math.sin(share * math.pi) * 0.35
			else
				puff.part.Size = Vector3.one * (0.22 + puff.size * share)
				puff.part.Color = colorAt(if kind == "Heart" then share * 0.4 else share)
				puff.part.Transparency = 0.15 + 0.85 * share ^ 2
			end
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
