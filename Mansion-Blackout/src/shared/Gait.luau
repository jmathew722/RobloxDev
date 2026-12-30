--!strict
-- How a body moves its limbs, worked out from how it really travels: original, and nothing but angles. The
-- client's LocomotionController measures and draws; here is only the arithmetic, so it can be tested.
--   forward, right: studs per second as the body sees it.   phase: how far through a stride, in radians.
-- Angles are in radians and mean the same for every rig: positive swings a limb forwards or outwards.

local Gait = {}

export type Style = "Hider" | "Beast" | "Mini"
export type Limb = { swing: number, out: number, bend: number } -- bend is for knees and elbows
export type Pose = {
	rightLeg: Limb,
	leftLeg: Limb,
	rightArm: Limb,
	leftArm: Limb,
	lean: number, -- forwards
	roll: number, -- to the right
	twist: number, -- shoulders, to the left
	drop: number, -- studs the hips come down
}
export type Motion = {
	forward: number,
	right: number,
	phase: number,
	clock: number,
	style: Style,
	calm: boolean, -- somebody asked for less movement
	turn: number, -- how fast it turns, radians per second
	climb: number, -- up (or down) while on the ground: stairs
	air: number, -- 0 on the ground, 1 fully in the air
	rising: number, -- vertical speed in the air
	landed: number, -- 1 at the moment of landing, falling to 0
	leg: number, -- length of a leg in studs
}

type Numbers = {
	least: number,
	most: number,
	arms: number,
	lean: number,
	out: number,
	guard: number,
	breath: number,
}
local STYLES: { [Style]: Numbers } = {
	Hider = { least = 0.3, most = 0.92, arms = 0.8, lean = 0.1, out = 0.06, guard = 0, breath = 1.9 },
	-- Heavy: longer steps, arms held ready, the weight forward.
	Beast = { least = 0.34, most = 1, arms = 0.45, lean = 0.2, out = 0.22, guard = 0.3, breath = 1.5 },
	-- Short and quick.
	Mini = { least = 0.26, most = 0.72, arms = 0.95, lean = 0.13, out = 0.14, guard = 0.1, breath = 2.6 },
}

-- How far the legs swing at a speed.
function Gait.reach(style: Style, speed: number): number
	local s = STYLES[style]
	return s.least + (s.most - s.least) * math.clamp(speed / 20, 0, 1)
end

-- How far the stride moves on while the body covers `speed * dt`: the foot on the floor stays where it is.
function Gait.advance(style: Style, speed: number, leg: number, dt: number): number
	if speed < 0.4 then
		return 0
	end
	local stride = 4 * leg * math.sin(Gait.reach(style, speed)) -- floor covered by a left and a right step
	return math.min(speed * dt / stride * 2 * math.pi, 1.2)
end

function Gait.pose(m: Motion): Pose
	local s = STYLES[m.style]
	local speed = math.sqrt(m.forward * m.forward + m.right * m.right)
	local moving = math.clamp(speed / 4, 0, 1) * (1 - m.air)
	local along = if speed > 0.01 then m.forward / speed else 0
	local across = if speed > 0.01 then m.right / speed else 0
	local ease = if m.calm then 0.4 else 1

	local step, lift = math.sin(m.phase), math.cos(m.phase)
	local reach = Gait.reach(m.style, speed) * moving
	-- On stairs the knee comes up higher and the foot is set down flatter.
	local stairs = math.clamp(math.abs(m.climb) / 8, 0, 1) * moving
	local breath = math.sin(m.clock * s.breath) * (1 - moving) * ease

	local function leg(side: number): Limb
		local at, up = step * side, math.max(0, lift * side) -- up: this foot is in the air, on its way
		return {
			swing = at * reach * along + up * (0.25 + 0.4 * stairs) * moving,
			out = 0.03 + side * at * reach * 0.55 * across,
			bend = up * (0.75 * reach + 0.5 * stairs) + 0.05 * moving,
		}
	end
	local function arm(side: number): Limb
		return {
			swing = -step * side * reach * s.arms * (if along < -0.3
				then -0.5
				else math.abs(along) * 0.7 + 0.3) + s.guard + breath * 0.03,
			out = s.out + breath * 0.025 + math.abs(across) * 0.12 * moving,
			bend = 0.12 + s.guard * 0.8 + 0.45 * moving * math.clamp(speed / 16, 0, 1),
		}
	end
	local pose: Pose = {
		rightLeg = leg(1),
		leftLeg = leg(-1),
		rightArm = arm(1),
		leftArm = arm(-1),
		lean = s.lean * along * math.clamp(speed / 16, 0, 1.4) * moving + (if m.style == "Beast"
			then 0.06
			else 0) + math.clamp(m.climb, -8, 8) / 8 * 0.08 * moving + breath * 0.015,
		-- Into a sidestep, and into a turn taken at speed.
		roll = (across * 0.07 * moving - math.clamp(m.turn, -6, 6) / 6 * 0.1 * moving) * ease,
		twist = step * 0.1 * moving * along * ease,
		drop = math.abs(step) * reach * 0.12 * m.leg / 2,
	}

	if m.air > 0 then
		-- Knees up on the way up, arms out and legs reaching for the floor on the way down.
		local up = math.clamp(m.rising / 25, -1, 1)
		local rise, fall = math.max(0, up), math.max(0, -up)
		local a = m.air
		for side, limb in { [1] = pose.rightLeg, [-1] = pose.leftLeg } do
			limb.swing += a * (0.25 * rise + side * (0.3 * rise + 0.18 * fall))
			limb.bend += a * (0.7 * rise + 0.25 * fall)
			limb.out += a * 0.1 * fall
		end
		for _, limb in { pose.rightArm, pose.leftArm } do
			limb.swing += a * (0.5 * rise - 0.1 * fall)
			limb.out += a * (0.25 * rise + 0.75 * fall) * ease
		end
		pose.lean += a * 0.08 * rise
	end
	if m.landed > 0 then
		local soft = m.landed * ease
		pose.drop += 0.32 * soft * m.leg / 2
		pose.lean += 0.16 * soft
		for _, limb in { pose.rightLeg, pose.leftLeg } do
			limb.bend += 0.7 * soft
			limb.swing += 0.35 * soft
		end
		for _, limb in { pose.rightArm, pose.leftArm } do
			limb.out += 0.25 * soft
		end
	end
	return pose
end

return Gait
