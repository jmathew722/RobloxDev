--!strict
-- Two people at one table. Every change to what lies on it makes a new revision and throws away every "yes"
-- that was given to an older one. Nobody can say yes before both have locked the same table and three seconds
-- have passed. Pure: the times are handed in.

local TradeSession = {}

TradeSession.MAX_ITEMS = 4
TradeSession.IDLE_SECONDS = 90
TradeSession.REVIEW_SECONDS = 3

export type Side = "a" | "b"
export type State = "Editing" | "Review" | "Settling" | "Ended"
export type Session = {
	id: string,
	a: number, -- user ids
	b: number,
	revision: number,
	offers: { [string]: { string } }, -- copy ids, by side
	locked: { [string]: boolean },
	confirmed: { [string]: boolean },
	state: State,
	reviewAt: number, -- from then on a yes counts
	idleAt: number,
	reason: string,
}

function TradeSession.new(id: string, a: number, b: number, now: number): Session
	assert(a ~= b, "nobody trades with themselves")
	return {
		id = id,
		a = a,
		b = b,
		revision = 1,
		offers = { a = {}, b = {} },
		locked = {},
		confirmed = {},
		state = "Editing",
		reviewAt = 0,
		idleAt = now + TradeSession.IDLE_SECONDS,
		reason = "",
	}
end

function TradeSession.sideOf(session: Session, userId: number): Side?
	return if userId == session.a then "a" elseif userId == session.b then "b" else nil
end

function TradeSession.other(side: Side): Side
	return if side == "a" then "b" else "a"
end

local function open(session: Session, revision: any): boolean
	return (session.state == "Editing" or session.state == "Review") and revision == session.revision
end

local function changed(session: Session, now: number)
	session.revision += 1
	session.locked, session.confirmed = {}, {}
	session.state, session.reviewAt = "Editing", 0
	session.idleAt = now + TradeSession.IDLE_SECONDS
end

-- Lays one copy on the table or takes it back. The caller has made sure it is theirs and may be traded.
function TradeSession.toggle(
	session: Session,
	side: Side,
	revision: any,
	copyId: string,
	on: boolean,
	now: number
): boolean
	if not open(session, revision) or session.locked[side] then
		return false
	end
	local offer = session.offers[side]
	local at = table.find(offer, copyId)
	if on == (at ~= nil) or (on and #offer >= TradeSession.MAX_ITEMS) then
		return false
	end
	if at then
		table.remove(offer, at)
	else
		table.insert(offer, copyId)
	end
	changed(session, now)
	return true
end

function TradeSession.lock(session: Session, side: Side, revision: any, now: number): boolean
	if not open(session, revision) or session.locked[side] then
		return false
	elseif #session.offers.a == 0 or #session.offers.b == 0 then
		return false
	end
	session.locked[side] = true
	session.idleAt = now + TradeSession.IDLE_SECONDS
	if session.locked.a and session.locked.b then
		session.state, session.reviewAt = "Review", now + TradeSession.REVIEW_SECONDS
	end
	return true
end

-- Back to choosing. The other side's lock and yes go too: they were given to something else.
function TradeSession.unlock(session: Session, side: Side, revision: any, now: number): boolean
	if not open(session, revision) or not session.locked[side] then
		return false
	end
	changed(session, now)
	return true
end

-- True when this was the second yes to the very same table: settle it now.
function TradeSession.confirm(session: Session, side: Side, revision: any, now: number): (boolean, boolean)
	if session.state ~= "Review" or revision ~= session.revision or now < session.reviewAt then
		return false, false
	elseif session.confirmed[side] then
		return false, false
	end
	session.confirmed[side] = true
	session.idleAt = now + TradeSession.IDLE_SECONDS
	if session.confirmed.a and session.confirmed.b then
		session.state = "Settling"
		return true, true
	end
	return true, false
end

-- Too late once it is being settled: from there the journal decides.
function TradeSession.cancel(session: Session, reason: string): boolean
	if session.state == "Settling" or session.state == "Ended" then
		return false
	end
	session.state, session.reason = "Ended", reason
	return true
end

function TradeSession.expire(session: Session, now: number): boolean
	return now >= session.idleAt and TradeSession.cancel(session, "Expired")
end

return TradeSession
