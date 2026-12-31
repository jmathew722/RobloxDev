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
	hips: number, -- turned to the right, under shoulders that stay on the aim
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
	push: number?, -- how hard it speeds up (or brakes), -1 to 1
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
	return s.least + (s.most - s.least) * math.clamp(speed / 24, 0, 1)
end

-- How far the stride moves on while the body covers `speed * dt`: the foot on the floor stays where it is.
function Gait.advance(style: Style, speed: number, leg: number, dt: number): number
	if speed < 0.4 then
		return 0
	end
	local stride = 4 * leg * math.sin(Gait.reach(style, speed)) -- floor covered by a left and a right step
	return math.min(speed * dt / stride * 2 * math.pi, 1.2)
end

function Gait.newPose(): Pose
	local function limb(): Limb
		return { swing = 0, out = 0, bend = 0 }
	end
	return {
		rightLeg = limb(),
		leftLeg = limb(),
		rightArm = limb(),
		leftArm = limb(),
		lean = 0,
		roll = 0,
		twist = 0,
		drop = 0,
		hips = 0,
	}
end

local function setLeg(
	leg: Limb,
	side: number,
	step: number,
	lift: number,
	reach: number,
	along: number,
	across: number,
	moving: number,
	stairs: number
)
	local at, up = step * side, math.max(0, lift * side) -- up: this foot is in the air, on its way
	leg.swing = at * reach * along + up * (0.25 + 0.4 * stairs) * moving
	leg.out = 0.03 + side * at * reach * 0.55 * across
	leg.bend = up * (0.75 * reach + 0.5 * stairs) + 0.05 * moving
end
local function setArm(
	arm: Limb,
	s: Numbers,
	swing: number,
	along: number,
	across: number,
	moving: number,
	speed: number,
	breath: number
)
	local much = if along < -0.3 then -0.5 else math.abs(along) * 0.7 + 0.3
	arm.swing = swing * s.arms * much + s.guard + breath * 0.03
	arm.out = s.out + breath * 0.025 + math.abs(across) * 0.12 * moving
	arm.bend = 0.12 + s.guard * 0.8 + 0.45 * moving * math.clamp(speed / 16, 0, 1)
end

local function loosen(limb: Limb, a: number, side: number, rise: number, fall: number)
	limb.swing += a * (0.35 * rise + side * (0.42 * rise + 0.24 * fall))
	limb.bend += a * ((0.8 + 0.3 * side) * rise + 0.3 * fall)
	limb.out += a * 0.1 * fall
end
local function spread(limb: Limb, a: number, rise: number, fall: number, ease: number)
	limb.swing += a * (0.5 * rise - 0.1 * fall)
	limb.out += a * (0.25 * rise + 0.75 * fall) * ease
end

-- Fills `into` when given one, so that a body in motion makes no garbage.
function Gait.pose(m: Motion, into: Pose?): Pose
	local pose = into or Gait.newPose()
	local s = STYLES[m.style]
	local speed = math.sqrt(m.forward * m.forward + m.right * m.right)
	local moving = math.clamp(speed / 4, 0, 1) * (1 - m.air)
	local along = if speed > 0.01 then m.forward / speed else 0
	local across = if speed > 0.01 then m.right / speed else 0
	local ease = if m.calm then 0.4 else 1
	-- A sidestep is run, not shuffled: the hips turn towards where the body goes, or away from it going
	-- backwards, with no jump in between. The legs then swing along the hips.
	pose.hips = 0.7 * across * math.clamp(along * 3 + 1, -1, 1) * moving
	local c, h = math.cos(pose.hips), math.sin(pose.hips)
	local legAlong, legAcross = along * c + across * h, across * c - along * h

	local step, lift = math.sin(m.phase), math.cos(m.phase)
	local reach = Gait.reach(m.style, speed) * moving
	-- On stairs the knee comes up higher and the foot is set down flatter.
	local stairs = math.clamp(math.abs(m.climb) / 8, 0, 1) * moving
	local breath = math.sin(m.clock * s.breath) * (1 - moving) * ease

	setLeg(pose.rightLeg, 1, step, lift, reach, legAlong, legAcross, moving, stairs)
	setLeg(pose.leftLeg, -1, step, lift, reach, legAlong, legAcross, moving, stairs)
	setArm(pose.rightArm, s, -step * reach, along, across, moving, speed, breath)
	setArm(pose.leftArm, s, step * reach, along, across, moving, speed, breath)
	pose.lean = s.lean * along * math.clamp(speed / 16, 0, 1.4) * moving
		+ (if m.style == "Beast" then 0.06 else 0)
		+ math.clamp(m.climb, -8, 8) / 8 * 0.08 * moving
		+ breath * 0.015
		-- Into the first step, and back on the heels to stop.
		+ math.clamp(m.push or 0, -1, 1) * 0.17 * (1 - m.air) * ease
	-- Into a sidestep, and into a turn taken at speed.
	pose.roll = (across * 0.1 * moving - math.clamp(m.turn, -6, 6) / 6 * 0.1 * moving) * ease
	pose.twist = step * 0.1 * moving * along * ease
	pose.drop = (math.abs(step) * reach * 0.12 + math.abs(math.min(m.push or 0, 0)) * 0.08 * ease) * m.leg / 2

	if m.air > 0 then
		-- Knees up on the way up, arms out and legs reaching for the floor on the way down.
		local up = math.clamp(m.rising / 25, -1, 1)
		local rise, fall = math.max(0, up), math.max(0, -up)
		loosen(pose.rightLeg, m.air, 1, rise, fall)
		loosen(pose.leftLeg, m.air, -1, rise, fall)
		spread(pose.rightArm, m.air, rise, fall, ease)
		spread(pose.leftArm, m.air, rise, fall, ease)
		pose.lean += m.air * (0.1 * rise - 0.05 * fall)
	end
	if m.landed > 0 then
		local soft = m.landed * ease
		pose.drop += 0.32 * soft * m.leg / 2
		pose.lean += 0.16 * soft
		pose.rightLeg.bend += 0.7 * soft
		pose.leftLeg.bend += 0.7 * soft
		pose.rightLeg.swing += 0.35 * soft
		pose.leftLeg.swing += 0.35 * soft
		pose.rightArm.out += 0.25 * soft
		pose.leftArm.out += 0.25 * soft
	end
	return pose
end

return Gait
