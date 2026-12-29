--!strict
-- The King's Challenge: one person against one robot. Ten punches win, one shot loses, and so does running
-- out of time. Its own small ledger, nothing to do with the round next door.

local DuelRules = {}

export type Duel = {
	state: "Countdown" | "Fight" | "Won" | "Lost" | "Ended",
	startsAt: number,
	endsAt: number,
	health: number,
	punchReadyAt: number,
	reason: string,
}

function DuelRules.new(config: any, now: number): Duel
	local startsAt = now + config.DuelCountdownSeconds
	return {
		state = "Countdown",
		startsAt = startsAt,
		endsAt = startsAt + config.DuelSeconds,
		health = config.BeastHealth,
		punchReadyAt = 0,
		reason = "",
	}
end

function DuelRules.isOver(duel: Duel): boolean
	return duel.state ~= "Countdown" and duel.state ~= "Fight"
end

local function stop(duel: Duel, state: any, reason: string)
	duel.state, duel.reason = state, reason
end

-- True when the state changed.
function DuelRules.step(duel: Duel, now: number): boolean
	if duel.state == "Countdown" and now >= duel.startsAt then
		duel.state = "Fight"
		return true
	elseif duel.state == "Fight" and now >= duel.endsAt then
		stop(duel, "Lost", "Time ran out.")
		return true
	end
	return false
end

local function fighting(duel: Duel, now: number): boolean
	return duel.state == "Fight" and now < duel.endsAt
end

-- A swing. Misses cost the recovery and nothing else: there is no limit here.
function DuelRules.swing(config: any, duel: Duel, now: number): boolean
	if not fighting(duel, now) or now < duel.punchReadyAt then
		return false
	end
	duel.punchReadyAt = now + config.PunchRecoverySeconds
	return true
end

function DuelRules.land(duel: Duel, now: number): boolean
	if not fighting(duel, now) then
		return false
	end
	duel.health -= 1
	if duel.health <= 0 then
		stop(duel, "Won", "You beat the robot.")
	end
	return true
end

function DuelRules.shot(duel: Duel, now: number): boolean
	if not fighting(duel, now) then
		return false
	end
	stop(duel, "Lost", "The robot tagged you.")
	return true
end

function DuelRules.cancel(duel: Duel, reason: string)
	if not DuelRules.isOver(duel) then
		stop(duel, "Ended", reason)
	end
end

return DuelRules
