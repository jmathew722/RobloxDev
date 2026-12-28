--!strict
-- The one authoritative state machine. Time, randomness, the ready list and all side effects are
-- injected, so it has no Roblox dependencies and runs unchanged in the offline tests.

export type Participant = {
	userId: number,
	role: "Seeker" | "Hider",
	status: "Active" | "Eliminated" | "Forfeited",
	eliminationTime: number?,
}

export type Rules = {
	canStart: (number, number) -> boolean,
	isExpired: (number, number) -> boolean,
	outcome: (number, number, number) -> string?,
}

export type Hooks = {
	prepare: () -> boolean, -- place players for the hide phase; false aborts the round
	huntStarted: () -> (),
	participantOut: (userId: number, status: string) -> (),
	roundEnded: () -> (),
	cleanup: () -> (),
	changed: () -> (),
}

export type Deps = {
	config: { [string]: any },
	rules: Rules,
	now: () -> number,
	pick: (count: number) -> number,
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
		roundNumber = 0,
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

local function finish(self: RoundMachine, outcome: string, reason: string)
	if not RoundMachine.isLive(self) then
		return -- already ended; a round only ends once
	end
	local now = self.deps.now()
	local tags, forfeits = 0, 0
	for _, participant in self.participants do
		if participant.role == "Hider" then
			if participant.status == "Eliminated" then
				tags += 1
			elseif participant.status == "Forfeited" then
				forfeits += 1
			end
		end
	end
	self.summary = {
		outcome = outcome,
		reason = reason,
		tags = tags,
		forfeits = forfeits,
		survivors = #RoundMachine.activeHiders(self),
		elapsed = if self.huntStartedAt > 0 then math.max(0, now - self.huntStartedAt) else 0,
	}
	setPhase(self, "RoundEnd", now + self.deps.config.ResultsSeconds)
	self.deps.hooks.roundEnded()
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
	self.roundNumber += 1
	self.roundId = `round-{self.roundNumber}-{math.floor(self.deps.now() * 1000)}`

	-- Everyone who is ready plays, up to the maximum.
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
	setPhase(self, "HidePhase", self.deps.now() + config.HideSeconds)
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
			deps.hooks.huntStarted()
		end
	elseif self.phase == "HuntPhase" then
		local outcome = rules.outcome(#RoundMachine.activeHiders(self), now, self.deadline)
		if outcome then
			finish(self, outcome, if outcome == "SeekerWins" then "No Hiders were left." else "Time ran out.")
		end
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
	if #RoundMachine.activeHiders(self) == 0 then
		finish(
			self,
			"SeekerWins",
			if status == "Eliminated" then "Every Hider was found." else "No Hiders were left."
		)
	else
		self.deps.hooks.changed()
	end
	return true
end

-- Returns true only for the first valid tag on a target, strictly before the deadline.
function RoundMachine.tag(self: RoundMachine, roundId: string, seekerId: number, targetId: number): boolean
	if self.phase ~= "HuntPhase" or roundId ~= self.roundId or seekerId ~= self.seekerId then
		return false
	end
	if self.deps.rules.isExpired(self.deps.now(), self.deadline) then
		return false
	end
	return takeOut(self, targetId, "Eliminated")
end

function RoundMachine.playerLeft(self: RoundMachine, userId: number)
	if not RoundMachine.isLive(self) or not self.participants[userId] then
		return
	end
	if userId == self.seekerId then
		finish(self, "Aborted", "The Seeker left the game.")
	elseif self.phase == "HuntPhase" then
		takeOut(self, userId, "Forfeited")
	elseif self.participants[userId].status == "Active" then
		finish(self, "Aborted", "A player left before the hunt began.")
	end
end

function RoundMachine.playerDied(self: RoundMachine, userId: number)
	if not RoundMachine.isLive(self) or not self.participants[userId] then
		return
	end
	if userId == self.seekerId then
		finish(self, "Aborted", "The Seeker was lost.")
	else
		takeOut(self, userId, "Forfeited")
	end
end

return RoundMachine
