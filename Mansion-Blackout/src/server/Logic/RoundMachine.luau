--!strict
-- The one authoritative state machine. Time, randomness, the ready list and all side effects are
-- injected, so it has no Roblox dependencies and runs unchanged in the offline tests.

export type Participant = {
	userId: number,
	role: "Seeker" | "Hider",
	status: "Active" | "Eliminated" | "Forfeited",
	eliminationTime: number?,
}

export type Award = { userId: number, reason: string }

export type Rules = {
	canStart: (number, number) -> boolean,
	isExpired: (number, number) -> boolean,
	outcome: (number, number, number, number, number) -> string?,
}

export type Hooks = {
	prepare: () -> boolean, -- lock loadout, build the map, place players; false aborts the round
	huntStarted: () -> boolean, -- release the Hunter; false aborts the round
	participantOut: (userId: number, status: string) -> (),
	roundEnded: () -> (),
	award: (roundId: string, awards: { Award }, completedAt: number) -> (),
	cleanup: () -> (),
	changed: () -> (),
}

export type Deps = {
	config: { [string]: any },
	rules: Rules,
	now: () -> number,
	pick: (count: number) -> number,
	newId: () -> string,
	readyIds: () -> { number },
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
		roster = {} :: { number },
		participants = {} :: { [number]: Participant },
		seekerId = nil :: number?,
		huntStartedAt = 0,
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

function RoundMachine.activeHiders(self: RoundMachine): { number }
	local ids = {}
	for _, userId in self.roster do
		local participant = self.participants[userId]
		if participant and participant.role == "Hider" and participant.status == "Active" then
			table.insert(ids, userId)
		end
	end
	return ids
end

function RoundMachine.hiderTotal(self: RoundMachine): number
	return math.max(0, #self.roster - 1)
end

function RoundMachine.isActive(self: RoundMachine, userId: number, role: string): boolean
	local participant = self.participants[userId]
	return participant ~= nil and participant.role == role and participant.status == "Active"
end

local function count(self: RoundMachine, status: string): number
	local total = 0
	for _, participant in self.participants do
		if participant.role == "Hider" and participant.status == status then
			total += 1
		end
	end
	return total
end

-- Freezes the result and works out who won, once, without yielding.
local function finish(self: RoundMachine, outcome: string, reason: string)
	if not RoundMachine.isLive(self) then
		return -- already ended; a round only ends once
	end
	local now = self.deps.now()
	local survivors = RoundMachine.activeHiders(self)
	local awards: { Award } = {}
	if outcome == "SeekerWins" and self.seekerId then
		table.insert(awards, { userId = self.seekerId, reason = "HunterAllTags" })
	elseif outcome == "HidersSurvive" then
		for _, userId in survivors do
			table.insert(awards, { userId = userId, reason = "HiderSurvived" })
		end
	end
	local winners = {}
	for _, award in awards do
		winners[tostring(award.userId)] = true
	end
	self.summary = {
		outcome = outcome,
		reason = reason,
		tags = count(self, "Eliminated"),
		forfeits = count(self, "Forfeited"),
		survivors = #survivors,
		elapsed = if self.huntStartedAt > 0 then math.max(0, now - self.huntStartedAt) else 0,
		winners = winners,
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
	self.summary = nil
end

local function startRound(self: RoundMachine, ready: { number })
	local config = self.deps.config
	clearRound(self)
	self.roundId = self.deps.newId()

	-- Everyone who is ready plays, up to the maximum. The roster is now fixed.
	local size = math.min(#ready, config.MaxPlayers)
	for index = 1, size do
		self.roster[index] = ready[index]
	end
	local seekerId = self.roster[self.deps.pick(size)]
	self.seekerId = seekerId
	for _, userId in self.roster do
		self.participants[userId] = {
			userId = userId,
			role = if userId == seekerId then "Seeker" else "Hider",
			status = "Active",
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
		count(self, "Eliminated"),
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
				finish(self, "Aborted", "The Hunter could not be released.")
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

local function takeOut(self: RoundMachine, userId: number, status: "Eliminated" | "Forfeited"): boolean
	local participant = self.participants[userId]
	if not participant or participant.role ~= "Hider" or participant.status ~= "Active" then
		return false
	end
	participant.status = status
	participant.eliminationTime = self.deps.now()
	self.revision += 1
	self.deps.hooks.participantOut(userId, status)
	return true
end

local function afterRemoval(self: RoundMachine)
	if #RoundMachine.activeHiders(self) == 0 then
		resolve(self)
	else
		self.deps.hooks.changed()
	end
end

-- Tags several Hiders at once (the room sweep) so the result is judged only after all of them.
-- Returns the ids actually tagged. Only valid strictly before the deadline.
function RoundMachine.tagMany(
	self: RoundMachine,
	roundId: string,
	seekerId: number,
	targetIds: { number }
): { number }
	local tagged = {}
	if self.phase ~= "HuntPhase" or roundId ~= self.roundId or seekerId ~= self.seekerId then
		return tagged
	end
	if self.deps.rules.isExpired(self.deps.now(), self.deadline) then
		return tagged
	end
	for _, userId in targetIds do
		if takeOut(self, userId, "Eliminated") then
			table.insert(tagged, userId)
		end
	end
	if #tagged > 0 then
		afterRemoval(self)
	end
	return tagged
end

function RoundMachine.tag(self: RoundMachine, roundId: string, seekerId: number, targetId: number): boolean
	return #RoundMachine.tagMany(self, roundId, seekerId, { targetId }) == 1
end

local function lost(self: RoundMachine, userId: number, verb: string)
	local participant = self.participants[userId]
	if not RoundMachine.isLive(self) or not participant then
		return
	end
	if userId == self.seekerId then
		finish(self, "Aborted", `The Hunter {verb}.`)
	elseif self.phase == "HuntPhase" then
		-- Time is judged first: a Hider who leaves at or after the deadline has already survived.
		if self.deps.rules.isExpired(self.deps.now(), self.deadline) then
			resolve(self)
		elseif takeOut(self, userId, "Forfeited") then
			afterRemoval(self)
		end
	elseif participant.status == "Active" then
		finish(self, "Aborted", "A player was lost before the hunt began.")
	end
end

function RoundMachine.playerLeft(self: RoundMachine, userId: number)
	lost(self, userId, "left the game")
end

function RoundMachine.playerDied(self: RoundMachine, userId: number)
	lost(self, userId, "was lost")
end

return RoundMachine
