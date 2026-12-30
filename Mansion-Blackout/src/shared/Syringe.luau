--!strict
-- The flight of a Beast Cell Extractor syringe. The server throws with this and the thrower's own screen
-- draws its guide with it, so the guide ends where the throw does.
local ContactRules = require(script.Parent.ContactRules)
local TauntRules = require(script.Parent.TauntRules)
local WeaponRules = require(script.Parent.WeaponRules)

local Syringe = {}

local STEP = 1 / 60

export type Flight = {
	origin: Vector3,
	direction: Vector3,
	width: number, -- Skull
	life: number,
	at: Vector3,
	time: number,
	thrown: boolean, -- false until the way from the body to the hand has been checked
}
export type Contact = { kind: "Beast" | "Wall" | "Range", time: number, position: Vector3, normal: Vector3 }

-- `root` is where the thrower stands and `aim` a unit direction.
function Syringe.launch(config: any, root: Vector3, aim: Vector3, width: number): Flight
	local direction = Vector3.new(TauntRules.clampPitch(aim.X, aim.Y, aim.Z, config.InjectorMaxPitch))
	return {
		origin = root + Vector3.new(0, 1.2, 0) + direction * 0.8,
		direction = direction,
		width = width,
		life = TauntRules.flightTime(config, direction.X, direction.Z),
		at = root,
		time = 0,
		thrown = false,
	}
end

-- Moves it on to `target` seconds after the throw and says what it met first, if anything.
function Syringe.advance(
	config: any,
	flight: Flight,
	target: number,
	beast: BasePart?,
	params: RaycastParams
): Contact?
	target = math.min(target, flight.life)
	while flight.time < target do
		local before = flight.time
		-- First the arm, by itself and in no time: were it part of the first step, where a syringe meets a wall
		-- right in front of the thrower would depend on how long that step happened to be.
		local after = if flight.thrown then math.min(before + STEP, target) else before
		flight.thrown = true
		local start, aim = flight.origin, flight.direction
		local x, y, z = TauntRules.flight(config, start.X, start.Y, start.Z, aim.X, aim.Y, aim.Z, after)
		local from, to = flight.at, Vector3.new(x, y, z)
		local step = to - from
		local length = step.Magnitude
		flight.at, flight.time = to, after
		if length < 1e-4 then
			continue
		end
		local wall = workspace:Raycast(from, step, params)
		local reach = if wall then wall.Distance else length
		if beast then
			local frame = CFrame.lookAt(
				beast.Position,
				beast.Position
					+ (beast.CFrame.LookVector * Vector3.new(1, 0, 1) + Vector3.new(0, 0, 1e-5)).Unit
			)
			local o, d = frame:PointToObjectSpace(from), frame:VectorToObjectSpace(step / length)
			local radius, width = config.InjectorRadius, flight.width
			local hit = WeaponRules.rayBox(
				o.X,
				o.Y,
				o.Z,
				d.X,
				d.Y,
				d.Z,
				(ContactRules.HALF_WIDTH + radius) * width,
				ContactRules.HALF_HEIGHT + radius,
				(ContactRules.HALF_DEPTH + radius) * width
			)
			-- The widened edge must not reach round a corner: something of the body has to be in the open.
			-- A wall at the very same point wins.
			if hit and hit <= reach and not (wall and wall.Distance <= hit) then
				local point = from + step / length * hit
				if workspace:Raycast(point, beast.Position - point, params) == nil then
					local moment = before + (after - before) * hit / length
					return { kind = "Beast", time = moment, position = point, normal = -step.Unit }
				end
			end
		end
		if wall then
			local moment = before + (after - before) * wall.Distance / length
			return { kind = "Wall", time = moment, position = wall.Position, normal = wall.Normal }
		end
	end
	if flight.time >= flight.life then
		return { kind = "Range", time = flight.life, position = flight.at, normal = Vector3.yAxis }
	end
	return nil
end

-- The whole throw as it would go now: the path and how it ends.
function Syringe.trace(
	config: any,
	flight: Flight,
	beast: BasePart?,
	params: RaycastParams
): ({ Vector3 }, Contact)
	local points: { Vector3 } = {}
	while true do
		local contact = Syringe.advance(config, flight, flight.time + STEP, beast, params)
		if contact then
			return points, contact
		end
		table.insert(points, flight.at)
	end
end

return Syringe
