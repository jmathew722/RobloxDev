--!strict
-- The one authoritative state machine. Time, randomness, the ready list and all side effects are
-- injected, so it has no Roblox dependencies and runs unchanged in the offline tests.
-- Everyone is an actor key (see ActorRules): people and bots play by exactly the same rules.
--
-- A round is "Qualifying" (people only, wins are saved) or "Practice" (a bot or a developer preview is
-- in it, nothing is saved). That is fixed when the roster locks and never changes.

-- Two Hiders can change what they are in the middle of a round, and stay in it:
--   "Mini"  - the first to land three syringes joins the Beast. Only one per round, ever.
--   "Angel" - tagged while armed. Still on the Hiders' side, but no longer a living Hider.
export type Role = "Seeker" | "Hider" | "Mini" | "Angel"
export type Cause = "Tag" | "Conversion" | "Forfeit"
-- What someone had earned before the round locked. Nothing gained later counts for this round.
export type Perks = { king: boolean?, skull: boolean?, wild: number? }

export type Participant = {
	id: string,
	initialRole: "Seeker" | "Hider",
	role: Role,
	status: "Active" | "Eliminated" | "Forfeited",
	cause: Cause?, -- why they stopped being a living Hider; never changes once set
	left: boolean, -- gone for good: no bonus, no win
	revision: number, -- goes up with every change of role, so an old request cannot use a new power
	punches: number, -- that landed
	perks: Perks,
	eliminationTime: number?,
}

-- One per person in a finished qualifying round who gets or loses something.
export type Award = {
	id: string,
	reason: string,
	amount: number, -- 0 without a win
	candidate: string,
	bonus: number,
	wild: { attempt: number, decision: string }?,
}

export type Rules = {
	canStart: (number, number) -> boolean,
	isExpired: (number, number) -> boolean,
	outcome: (number, number, number, number, number) -> string?,
	isWheelRound: (number, number) -> boolean,
	multiplier: (number) -> number,
	candidate: (number) -> string,
	isHuman: (string) -> boolean,
}

export type Hooks = {
	prepare: () -> boolean, -- lock loadout, build the map, place players; false aborts the round
	huntStarted: () -> boolean, -- release the Hunter; false aborts the round
	participantOut: (id: string, status: string) -> (),
	roleChanged: ((id: string, role: string) -> ())?, -- to Mini or Angel
	quit: ((roundId: string, id: string, attempt: number) -> ())?, -- walked out of Call of the Wild
	roundEnded: () -> (),
	award: (roundId: string, awards: { Award }, completedAt: number) -> (),
	cleanup: () -> (),
	changed: () -> (),
}

export type Deps = {
	config: { [string]: any },
	rules: Rules,
	now: () -> number,
	pick: (roster: { string }) -> number,
	mode: (roster: { string }) -> string,
	draw: () -> number, -- a whole number from 1 to 100, for the wheel
	rareDraw: () -> number, -- a whole number from 1 to 200, once for each winner
	newId: () -> string,
	readyIds: () -> { string }, -- people first, then bots
	perks: ((id: string) -> Perks)?,
	verdict: ((id: string) -> string)?, -- "Protected", "Angel" or "Eliminated", for a confirmed hit
	closing: (() -> boolean)?, -- the server is shutting down: nobody is quitting
	hooks: Hooks,
}

local RoundMachine = {}
RoundMachine.__index = RoundMachine

function RoundMachine.new(deps: Deps)
	return setmetatable({
		deps = deps,
		phase = "WaitingForPlayers",
		deadline = 0,
		roundId = "",
		revision = 0,
		mode = "Qualifying",
		completed = { Qualifying = 0, Practice = 0 } :: { [string]: number }, -- this server only
		roster = {} :: { string },
		participants = {} :: { [string]: Participant },
		seekerId = nil :: string?,
		huntStartedAt = 0,
		beastHealth = deps.config.BeastHealth :: number,
		miniClaimedBy = nil :: string?, -- stays set even if they leave: the seat is used up
		summary = nil :: any,
	}, RoundMachine)
end

export type RoundMachine = typeof(RoundMachine.new(nil :: any))

local function setPhase(self: RoundMachine, phase: string, deadline: number)
	self.phase = phase
	self.deadline = deadline
	self.revision += 1
	self.deps.hooks.changed()
end

function RoundMachine.isLive(self: RoundMachine): boolean
	return self.phase == "AssignRoles" or self.phase == "HidePhase" or self.phase == "HuntPhase"
end

function RoundMachine.activeHiders(self: RoundMachine): { string }
	local ids = {}
	for _, id in self.roster do
		local participant = self.participants[id]
		if participant and participant.role == "Hider" and participant.status == "Active" then
			table.insert(ids, id)
		end
	end
	return ids
end

function RoundMachine.hiderTotal(self: RoundMachine): number
	return math.max(0, #self.roster - 1)
end

function RoundMachine.isActive(self: RoundMachine, id: string, role: string): boolean
	local participant = self.participants[id]
	return participant ~= nil and participant.role == role and participant.status == "Active"
end

local function count(self: RoundMachine, cause: Cause): number
	local total = 0
	for _, participant in self.participants do
		if participant.cause == cause then
			total += 1
		end
	end
	return total
end

-- Freezes the result and works out who won, once, without yielding.
local function finish(self: RoundMachine, outcome: string, reason: string, knockout: boolean?)
	if not RoundMachine.isLive(self) then
		return -- already ended; a round only ends once
	end
	local now = self.deps.now()
	local survivors = RoundMachine.activeHiders(self)
	-- Only a round somebody really won counts towards the wheel, once, in its own mode's count.
	local rules = self.deps.rules
	local wheel, multiplier = false, 1
	if outcome == "SeekerWins" or outcome == "HidersSurvive" then
		self.completed[self.mode] += 1
		wheel = rules.isWheelRound(self.completed[self.mode], self.deps.config.WheelEvery)
		if wheel then
			multiplier = rules.multiplier(self.deps.draw())
		end
	end
	local winners: { [string]: number } = {}
	local reasons: { [string]: string } = if outcome == "SeekerWins"
		then { Seeker = "BeastAllTags", Mini = "MiniWithBeast" }
		elseif outcome == "HidersSurvive" then { Hider = "HiderSurvived", Angel = "AngelWithHiders" }
		else {}
	local awards: { Award } = {}
	for _, id in self.roster do
		local participant = self.participants[id]
		if not participant or participant.left then
			continue
		end
		local why = if participant.status == "Active" then reasons[participant.role] else nil
		if why then
			winners[id] = multiplier
		end
		if self.mode ~= "Qualifying" or next(reasons) == nil or not rules.isHuman(id) then
			continue
		end
		local perks = participant.perks
		local bonus = if perks.king and participant.initialRole == "Hider" then 1 else 0
		if why or bonus > 0 or perks.wild then
			table.insert(awards, {
				id = id,
				reason = why or "Lost",
				amount = if why then multiplier else 0,
				-- The rare drop is fixed here, with the result. Saving it later can never draw again.
				candidate = if why then rules.candidate(self.deps.rareDraw()) else "Trophies",
				bonus = bonus,
				wild = if perks.wild
					then { attempt = perks.wild, decision = if why then "Win" else "Loss" }
					else nil,
			})
		end
	end
	self.summary = {
		outcome = outcome,
		reason = reason,
		knockout = knockout == true,
		tags = count(self, "Tag"),
		conversions = count(self, "Conversion"),
		forfeits = count(self, "Forfeit"),
		survivors = #survivors,
		elapsed = if self.huntStartedAt > 0 then math.max(0, now - self.huntStartedAt) else 0,
		winners = winners,
		mode = self.mode,
		wheel = wheel,
		multiplier = multiplier,
		completed = self.completed[self.mode],
	}
	local roundId = self.roundId
	setPhase(self, "RoundEnd", now + self.deps.config.ResultsSeconds)
	self.deps.hooks.roundEnded()
	if #awards > 0 then
		self.deps.hooks.award(roundId, awards, now)
	end
end

local function clearRound(self: RoundMachine)
	self.roster = {}
	self.participants = {}
	self.seekerId = nil
	self.roundId = ""
	self.huntStartedAt = 0
	self.beastHealth = self.deps.config.BeastHealth
	self.miniClaimedBy = nil
	self.summary = nil
end

local function startRound(self: RoundMachine, ready: { string })
	local config = self.deps.config
	clearRound(self)
	self.roundId = self.deps.newId()

	-- Everyone who is ready plays, up to the maximum. The roster is now fixed.
	local size = math.min(#ready, config.MaxPlayers)
	for index = 1, size do
		self.roster[index] = ready[index]
	end
	self.mode = self.deps.mode(self.roster)
	local seekerId = self.roster[self.deps.pick(self.roster)]
	self.seekerId = seekerId
	for _, id in self.roster do
		self.participants[id] = {
			id = id,
			initialRole = if id == seekerId then "Seeker" else "Hider",
			role = if id == seekerId then "Seeker" else "Hider",
			status = "Active",
			left = false,
			revision = 1,
			punches = 0,
			perks = if self.deps.perks then self.deps.perks(id) else {},
		}
	end

	setPhase(self, "AssignRoles", self.deps.now())
	if not self.deps.hooks.prepare() then
		finish(self, "Aborted", "The round could not be set up.")
		return
	end
	if self.phase == "AssignRoles" then
		setPhase(self, "HidePhase", self.deps.now() + config.HideSeconds)
	end
end

local function resolve(self: RoundMachine)
	local outcome = self.deps.rules.outcome(
		#RoundMachine.activeHiders(self),
		count(self, "Tag") + count(self, "Conversion"),
		RoundMachine.hiderTotal(self),
		self.deps.now(),
		self.deadline
	)
	if outcome then
		local reasons = {
			SeekerWins = "Every Hider was found.",
			HidersSurvive = "Time ran out.",
			NoContest = "No Hiders were left.",
		}
		finish(self, outcome, (reasons :: any)[outcome])
	end
end

-- Call often. Advances the machine at most one step per call.
function RoundMachine.step(self: RoundMachine)
	local deps = self.deps
	local config, rules, now = deps.config, deps.rules, deps.now()

	if self.phase == "WaitingForPlayers" then
		if rules.canStart(#deps.readyIds(), config.MinPlayers) then
			setPhase(self, "Intermission", now + config.IntermissionSeconds)
		end
	elseif self.phase == "Intermission" then
		local ready = deps.readyIds()
		if not rules.canStart(#ready, config.MinPlayers) then
			setPhase(self, "WaitingForPlayers", 0)
		elseif rules.isExpired(now, self.deadline) then
			startRound(self, ready)
		end
	elseif self.phase == "HidePhase" then
		if rules.isExpired(now, self.deadline) then
			self.huntStartedAt = now
			setPhase(self, "HuntPhase", now + config.HuntSeconds)
			if not deps.hooks.huntStarted() then
				finish(self, "Aborted", "The Beast could not be released.")
			end
		end
	elseif self.phase == "HuntPhase" then
		resolve(self)
	elseif self.phase == "RoundEnd" then
		if rules.isExpired(now, self.deadline) then
			setPhase(self, "Cleanup", now)
			deps.hooks.cleanup()
			clearRound(self)
			setPhase(self, "WaitingForPlayers", 0)
		end
	end
end

local function takeOut(self: RoundMachine, id: string, status: "Eliminated" | "Forfeited"): boolean
	local participant = self.participants[id]
	if not participant or participant.role ~= "Hider" or participant.status ~= "Active" then
		return false
	end
	participant.status = status
	participant.cause = if status == "Eliminated" then "Tag" else "Forfeit"
	participant.left = status == "Forfeited"
	participant.eliminationTime = self.deps.now()
	self.revision += 1
	self.deps.hooks.participantOut(id, status)
	return true
end

-- A living Hider becomes something else and stays in the round.
local function transform(self: RoundMachine, id: string, role: Role, cause: Cause): boolean
	local participant = self.participants[id]
	if not participant or participant.role ~= "Hider" or participant.status ~= "Active" then
		return false
	end
	participant.role = role
	participant.cause = cause
	participant.revision += 1
	participant.eliminationTime = self.deps.now()
	self.revision += 1
	if self.deps.hooks.roleChanged then
		self.deps.hooks.roleChanged(id, role)
	end
	return true
end

local function afterRemoval(self: RoundMachine)
	if #RoundMachine.activeHiders(self) == 0 then
		resolve(self)
	else
		self.deps.hooks.changed()
	end
end

-- May a Hider's action still change this round?
local function open(self: RoundMachine, roundId: string): boolean
	return self.phase == "HuntPhase"
		and roundId == self.roundId
		and not self.deps.rules.isExpired(self.deps.now(), self.deadline)
end

-- The only way a Beast's hit takes effect, whatever the weapon. Several Hiders at once (the room sweep) are
-- judged together, and the result only after all of them. A protected Hider is simply not tagged.
-- Returns the ids actually tagged, including any who became Angels. Only valid strictly before the deadline.
function RoundMachine.tagMany(
	self: RoundMachine,
	roundId: string,
	seekerId: string,
	targetIds: { string }
): { string }
	local tagged = {}
	if not open(self, roundId) or seekerId ~= self.seekerId then
		return tagged
	end
	for _, id in targetIds do
		if not RoundMachine.isActive(self, id, "Hider") then
			continue
		end
		local verdict = if self.deps.verdict then self.deps.verdict(id) else "Eliminated"
		if
			(verdict == "Angel" and transform(self, id, "Angel", "Tag"))
			or (verdict == "Eliminated" and takeOut(self, id, "Eliminated"))
		then
			table.insert(tagged, id)
		end
	end
	if #tagged > 0 then
		afterRemoval(self)
	end
	return tagged
end

function RoundMachine.tag(self: RoundMachine, roundId: string, seekerId: string, targetId: string): boolean
	return #RoundMachine.tagMany(self, roundId, seekerId, { targetId }) == 1
end

-- One punch that landed. The tenth ends the round for the Hiders, before anything else can happen.
-- Returns whether it counted.
function RoundMachine.punch(self: RoundMachine, roundId: string, id: string): boolean
	local participant = self.participants[id]
	if
		not open(self, roundId)
		or not RoundMachine.isActive(self, id, "Hider")
		or participant.punches >= self.deps.config.PunchesEach
		or self.beastHealth <= 0
	then
		return false
	end
	participant.punches += 1
	self.beastHealth -= 1
	self.revision += 1
	if self.beastHealth == 0 then
		finish(self, "HidersSurvive", "The Beast was knocked out.", true)
	end
	return true
end

-- Third syringe: the first Hider to get here takes the one Mini Beast seat.
function RoundMachine.convert(self: RoundMachine, roundId: string, id: string): boolean
	if not open(self, roundId) or self.miniClaimedBy or not RoundMachine.isActive(self, id, "Hider") then
		return false
	end
	self.miniClaimedBy = id
	transform(self, id, "Mini", "Conversion")
	afterRemoval(self)
	return true
end

-- Someone walked out of a round they were committed to.
local function walkedOut(self: RoundMachine, participant: Participant)
	participant.left = true
	local quit = self.deps.hooks.quit
	if
		quit
		and participant.perks.wild
		and self.mode == "Qualifying"
		and not (self.deps.closing and self.deps.closing())
	then
		quit(self.roundId, participant.id, participant.perks.wild)
	end
end

local function lost(self: RoundMachine, id: string, verb: string, gone: boolean)
	local participant = self.participants[id]
	if not RoundMachine.isLive(self) or not participant or participant.left then
		return
	end
	-- Time is judged first: whoever leaves at or after the deadline has already played it out.
	if self.phase == "HuntPhase" and self.deps.rules.isExpired(self.deps.now(), self.deadline) then
		resolve(self)
		return
	end
	-- Someone already tagged and back in the lobby may reset there; only leaving the game counts.
	if participant.status ~= "Active" and not gone then
		return
	end
	walkedOut(self, participant)
	if participant.role == "Mini" or participant.role == "Angel" then
		participant.status = "Forfeited" -- the cause stays: they were tagged or converted, fairly
		participant.revision += 1
		self.revision += 1
		self.deps.hooks.participantOut(id, "Forfeited")
		self.deps.hooks.changed()
	elseif id == self.seekerId then
		finish(self, "Aborted", `The Beast {verb}.`)
	elseif self.phase == "HuntPhase" then
		if takeOut(self, id, "Forfeited") then
			afterRemoval(self)
		end
	elseif participant.status == "Active" then
		finish(self, "Aborted", "A player was lost before the hunt began.")
	end
end

-- Ends a running round with no winner, for reasons outside the game such as nobody being left.
function RoundMachine.abort(self: RoundMachine, reason: string)
	finish(self, "Aborted", reason)
end

function RoundMachine.playerLeft(self: RoundMachine, id: string)
	lost(self, id, "left the game", true)
end

function RoundMachine.playerDied(self: RoundMachine, id: string)
	lost(self, id, "was lost", false)
end

return RoundMachine
