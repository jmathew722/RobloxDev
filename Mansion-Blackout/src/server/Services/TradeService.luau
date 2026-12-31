--!strict
-- Trading Beast skins and gemstones between two people in this lobby. The table is a TradeSession, the
-- handing over is a Settlement; this file checks who may sit down, tells both the same thing and never
-- believes anything about ownership that a client says. Nobody at a table is drawn into a round.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local Collection = require(Shared.Collection)
local NetNames = require(Shared.NetNames)
local Settlement = require(Shared.Settlement)
local TradeSession = require(script.Parent.Parent.Logic.TradeSession)
local ActorService = require(script.Parent.ActorService)
local DevService = require(script.Parent.DevService)
local NetworkService = require(script.Parent.NetworkService)
local ProfileService = require(script.Parent.ProfileService)
local Settings = require(script.Parent.Settings)
local SpawnService = require(script.Parent.SpawnService)

local TradeService = {}

type Session = TradeSession.Session
type Invite = { id: string, from: Player, to: Player, expiresAt: number }

local STORE_NAME = "MansionBlackout_Trades_v1"
local INVITE_SECONDS, INVITE_EVERY, REFUSED_SECONDS = 30, 3, 20

local config = Settings.values
local isFree: (Player) -> boolean = function(_player)
	return false
end
local store: DataStore? = nil
local memory: { [string]: any } = {}
local sessions: { [Player]: Session } = {} -- the same one for both
local invites: { [Player]: Invite } = {} -- by who was asked
local closed: { [Player]: boolean } = {} -- does not want to be asked
local askedAt: { [Player]: number } = {}
local refused: { [string]: number } = {} -- "from>to": not again before
local paidOk: { [Player]: boolean } = {}
local settling = 0
local recovering: { [string]: boolean } = {}
TradeService.testPolicy = nil :: { [string]: boolean }? -- by name, for the Studio tests
TradeService.testCut = nil :: ((string) -> boolean)? -- true loses that write

local function now(): number
	return workspace:GetServerTimeNow()
end

-- ---------------------------------------------------------------- the journal

local function journal(id: string, change: (any) -> any): (boolean, any)
	if RunService:IsStudio() and TradeService.testCut and TradeService.testCut("journal") then
		return false, nil
	end
	if not store then
		local value = change(memory[id])
		if value ~= nil then
			memory[id] = value
		end
		return true, memory[id]
	end
	local last: any = nil
	local ok, problem = pcall(function()
		(store :: DataStore):UpdateAsync(id, function(old)
			local value = change(old)
			last = if value ~= nil then value else old
			if value == nil or value == old then
				return nil -- only looked at
			end
			return value, { value.a.userId, value.b.userId }
		end)
	end)
	if not ok then
		warn(`[Trade] {id}: the journal did not answer: {problem}`)
	end
	return ok, last
end

local ports: Settlement.Ports = {
	journal = journal,
	profile = function(userId, change)
		if RunService:IsStudio() and TradeService.testCut and TradeService.testCut("profile") then
			return false, nil
		end
		return ProfileService.change(userId, change)
	end,
	now = function()
		return os.time() -- compared between servers
	end,
}

-- ---------------------------------------------------------------- who may trade

-- Asks Roblox whether this person may trade things that came from a purchase. No answer means no.
local function askPolicy(player: Player): boolean
	local test = TradeService.testPolicy
	if RunService:IsStudio() and test then
		local yes = if test[player.Name] then true else false
		paidOk[player] = yes
		return yes
	end
	local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
	local allowed = ok and type(info) == "table" and info.IsPaidItemTradingAllowed == true
	if player.Parent == Players then
		paidOk[player] = allowed
	end
	return allowed
end

function TradeService.isTrading(player: Player): boolean
	return sessions[player] ~= nil
end

-- Nothing to say about why somebody else cannot trade: only that they cannot now.
local function canSit(player: Player): boolean
	return config.TradingEnabled == true
		and player.Parent == Players
		and ProfileService.isReady(player)
		and not ProfileService.isTradePending(player)
		and isFree(player)
		and SpawnService.isReady(ActorService.ofPlayer(player))
		and not DevService.isPreviewing(player)
end

local function sendRoster(player: Player)
	local people = {}
	for _, other in Players:GetPlayers() do
		if other ~= player then
			table.insert(people, {
				userId = other.UserId,
				name = other.Name,
				display = other.DisplayName,
				free = canSit(other) and not closed[other] and not sessions[other],
			})
		end
	end
	table.sort(people, function(a: any, b: any)
		return a.name < b.name
	end)
	NetworkService.send(NetNames.TradeState, player, {
		kind = "Roster",
		people = people,
		open = not closed[player],
		able = canSit(player),
		enabled = config.TradingEnabled,
	})
end

local function note(player: Player, text: string)
	NetworkService.send(NetNames.Notice, player, { text = text })
end

-- ---------------------------------------------------------------- the table

local function personOf(session: Session, side: TradeSession.Side): Player?
	return Players:GetPlayerByUserId((session :: any)[side])
end

local function itemsOf(session: Session, side: TradeSession.Side): { any }
	local player = personOf(session, side)
	local copies = if player then ProfileService.copies(player) else {}
	local list = {}
	for _, id in session.offers[side] do
		local copy = copies[id]
		if copy then
			table.insert(list, { id = id, kind = copy.kind, item = copy.item, origin = copy.origin })
		end
	end
	return list
end

-- Both get the very same lists, each told which half is theirs.
local function publish(session: Session)
	local offers = { a = itemsOf(session, "a"), b = itemsOf(session, "b") }
	local paid = true
	for _, side: TradeSession.Side in { "a", "b" } :: { any } do
		local player = personOf(session, side)
		paid = paid and player ~= nil and paidOk[player] == true
	end
	for _, side: TradeSession.Side in { "a", "b" } :: { any } do
		local other = TradeSession.other(side)
		local partner = personOf(session, other)
		NetworkService.send(NetNames.TradeState, personOf(session, side), {
			kind = "Session",
			id = session.id,
			revision = session.revision,
			state = session.state,
			partner = if partner
				then { userId = partner.UserId, name = partner.Name, display = partner.DisplayName }
				else nil,
			give = offers[side],
			get = offers[other],
			locked = session.locked[side] == true,
			otherLocked = session.locked[other] == true,
			confirmed = session.confirmed[side] == true,
			otherConfirmed = session.confirmed[other] == true,
			reviewAt = session.reviewAt,
			idleAt = session.idleAt,
			paidOk = paid,
		})
	end
end

local function leaveTable(session: Session, message: any)
	for _, side: TradeSession.Side in { "a", "b" } :: { any } do
		local player = personOf(session, side)
		if player and sessions[player] == session then
			sessions[player] = nil
			NetworkService.send(NetNames.TradeState, player, message)
			ProfileService.send(player)
		end
	end
end

local ENDINGS: { [string]: string } = {
	Cancelled = "The trade was cancelled. Nothing changed hands.",
	Left = "The other player left. Nothing changed hands.",
	Expired = "The trade ran out of time. Nothing changed hands.",
	Moved = "Somebody left the lobby. Nothing changed hands.",
	Closed = "Trading is switched off. Nothing changed hands.",
}

local function cancel(session: Session, reason: string)
	if TradeSession.cancel(session, reason) then
		leaveTable(session, { kind = "Ended", id = session.id, done = false, text = ENDINGS[reason] })
	end
end

-- Finishes a deal somebody left in the middle, as often as it takes. Needs neither of them to be here.
function TradeService.recover(id: string)
	if recovering[id] then
		return
	end
	recovering[id] = true
	task.spawn(function()
		local delay = 2
		for _ = 1, 40 do
			local state = Settlement.finish(ports, id)
			if state then
				print(`[Trade] {id}: settled later as {state}`)
				break
			end
			task.wait(delay)
			delay = math.min(60, delay * 1.6)
		end
		recovering[id] = nil
	end)
end

local function settle(session: Session)
	settling += 1
	publish(session)
	task.spawn(function()
		local people = { a = personOf(session, "a"), b = personOf(session, "b") }
		local parties: { [string]: Settlement.Party } = {}
		local paid, whole = false, true
		for _, side: TradeSession.Side in { "a", "b" } :: { any } do
			local player = (people :: any)[side] :: Player?
			local copies = if player then ProfileService.copies(player) else {}
			local items: Collection.Copies = {}
			for _, id in session.offers[side] do
				local copy = copies[id]
				if not copy or Collection.refusal(copy, true) then
					whole = false
				else
					items[id] = table.clone(copy)
					paid = paid or Collection.isPaid(copy)
				end
			end
			parties[side] =
				{ userId = (session :: any)[side], out = table.clone(session.offers[side]), items = items }
		end
		local state: string?, why = "ABORTED", "Gone"
		local ok, problem = pcall(function()
			if whole then
				local deal = Settlement.deal(session.id, parties.a, parties.b, os.time())
				state, why = Settlement.run(ports, deal, function(): boolean
					if not config.TradingEnabled then
						return false
					end
					-- Asked again now, not remembered from the beginning.
					for _, side in { "a", "b" } do
						local player = (people :: any)[side] :: Player?
						if not player or player.Parent ~= Players or (paid and not askPolicy(player)) then
							return false
						end
					end
					return true
				end)
			end
		end)
		if not ok then
			warn(`[Trade] {session.id}: {problem}`)
			state = nil
		end
		settling -= 1
		session.state = "Ended"
		if not state then
			TradeService.recover(session.id)
		end
		print(`[Trade] {session.id} {session.a} and {session.b}: {state or "pending"} {why}`)
		for _, side: TradeSession.Side in { "a", "b" } :: { any } do
			local player = (people :: any)[side] :: Player?
			local other = (people :: any)[TradeSession.other(side)] :: Player?
			if player and sessions[player] == session then
				sessions[player] = nil
				local function names(party: Settlement.Party): { string }
					local list = {}
					for _, id in party.out do
						table.insert(list, if party.items[id] then party.items[id].item else "")
					end
					return list
				end
				NetworkService.send(NetNames.TradeState, player, {
					kind = "Ended",
					id = session.id,
					done = state == "COMMITTED",
					pending = state == nil,
					partner = if other then other.Name else nil,
					gave = names(parties[side]),
					got = names(parties[TradeSession.other(side)]),
					text = if state == "COMMITTED"
						then ""
						elseif
							state == nil
						then "Roblox's storage is not answering. The items are kept safe and nobody can use them until this is settled."
						elseif
							why == "Policy"
						then "These items can't be traded by one of the two accounts. Nothing changed hands."
						else "Something on the table had changed. Nothing changed hands.",
				})
				ProfileService.send(player)
			end
		end
	end)
end

-- ---------------------------------------------------------------- what people ask for

local function invite(player: Player, userId: any)
	local other = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	if not other or other == player then
		return
	elseif not canSit(player) or sessions[player] then
		return note(player, "Trading works from the lobby, once your save has loaded.")
	elseif not canSit(other) or closed[other] or sessions[other] or invites[other] then
		return note(player, `{other.DisplayName} can't trade right now.`)
	elseif os.clock() - (askedAt[player] or -math.huge) < INVITE_EVERY then
		return note(player, "Wait a moment before asking again.")
	elseif os.clock() < (refused[`{player.UserId}>{other.UserId}`] or 0) then
		return note(player, `{other.DisplayName} said no. Try somebody else for now.`)
	end
	-- One question at a time: a new one takes the old one back.
	for to, waiting in invites do
		if waiting.from == player then
			invites[to] = nil
			NetworkService.send(NetNames.TradeState, to, { kind = "NoInvite" })
		end
	end
	askedAt[player] = os.clock()
	local asked: Invite = {
		id = HttpService:GenerateGUID(false),
		from = player,
		to = other,
		expiresAt = now() + INVITE_SECONDS,
	}
	invites[other] = asked
	NetworkService.send(NetNames.TradeState, other, {
		kind = "Invite",
		id = asked.id,
		userId = player.UserId,
		name = player.Name,
		display = player.DisplayName,
		expiresAt = asked.expiresAt,
	})
	note(player, `Asked {other.DisplayName} to trade.`)
end

local function answer(player: Player, id: any, yes: any)
	local asked = invites[player]
	if not asked or asked.id ~= id then
		return
	end
	invites[player] = nil
	NetworkService.send(NetNames.TradeState, player, { kind = "NoInvite" })
	local from = asked.from
	if yes ~= true then
		refused[`{from.UserId}>{player.UserId}`] = os.clock() + REFUSED_SECONDS
		return note(from, `{player.DisplayName} doesn't want to trade now.`)
	elseif not canSit(player) or not canSit(from) or sessions[player] or sessions[from] then
		note(from, "That trade could not start.")
		return note(player, "That trade could not start.")
	end
	local session = TradeSession.new(HttpService:GenerateGUID(false), from.UserId, player.UserId, now())
	sessions[player], sessions[from] = session, session
	publish(session)
	for _, one in { player, from } do
		task.spawn(function()
			askPolicy(one)
			if sessions[one] == session then
				publish(session)
			end
		end)
	end
end

local function offer(player: Player, session: Session, side: TradeSession.Side, revision: any, change: any)
	if type(change) ~= "table" or type(change.id) ~= "string" or type(change.on) ~= "boolean" then
		return
	end
	if change.on then
		local allowed = true
		for _, each: TradeSession.Side in { "a", "b" } :: { any } do
			local who = personOf(session, each)
			allowed = allowed and who ~= nil and paidOk[who] == true
		end
		if Collection.refusal(ProfileService.copies(player)[change.id], allowed) then
			return
		end
	end
	TradeSession.toggle(session, side, revision, change.id, change.on, now())
end

function TradeService.start(free: (Player) -> boolean)
	isFree = free
	if not RunService:IsStudio() then
		store = DataStoreService:GetDataStore(STORE_NAME)
	end
	ProfileService.onTradePending = TradeService.recover
	NetworkService.on(
		NetNames.RequestTrade,
		function(player: Player, action: any, id: any, revision: any, change: any)
			if action == "Roster" then
				return sendRoster(player)
			elseif action == "Open" then
				closed[player] = if id == true then nil else true
				return sendRoster(player)
			elseif action == "Invite" then
				return invite(player, id)
			elseif action == "Answer" then
				return answer(player, id, revision)
			end
			local session = sessions[player]
			local side = session and TradeSession.sideOf(session, player.UserId)
			if not session or not side or id ~= session.id then
				return
			end
			if action == "Offer" then
				offer(player, session, side, revision, change)
			elseif action == "Lock" then
				TradeSession.lock(session, side, revision, now())
			elseif action == "Unlock" then
				TradeSession.unlock(session, side, revision, now())
			elseif action == "Confirm" then
				local _, both = TradeSession.confirm(session, side, revision, now())
				if both then
					return settle(session)
				end
			elseif action == "Cancel" then
				return cancel(session, "Cancelled")
			else
				return
			end
			publish(session) -- also after a refusal: whoever was looking at something old sees what is there
		end
	)
	Players.PlayerRemoving:Connect(function(player)
		local session = sessions[player]
		sessions[player] = nil
		if session then
			cancel(session, "Left")
		end
		for to, asked in invites do
			if to == player or asked.from == player then
				invites[to] = nil
				NetworkService.send(NetNames.TradeState, to, { kind = "NoInvite" })
			end
		end
		closed[player], askedAt[player], paidOk[player] = nil, nil, nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			for to, asked in invites do
				if now() >= asked.expiresAt or not config.TradingEnabled then
					invites[to] = nil
					NetworkService.send(NetNames.TradeState, to, { kind = "NoInvite" })
					note(asked.from, `{to.DisplayName} did not answer.`)
				end
			end
			for player, session in sessions do
				if session.state == "Settling" then
					continue
				elseif not config.TradingEnabled then
					cancel(session, "Closed")
				elseif not canSit(player) then
					cancel(session, "Moved")
				elseif TradeSession.expire(session, now()) then
					leaveTable(
						session,
						{ kind = "Ended", id = session.id, done = false, text = ENDINGS.Expired }
					)
				end
			end
			for pair, untilAt in refused do
				if os.clock() > untilAt then
					refused[pair] = nil
				end
			end
		end
	end)
	game:BindToClose(function()
		for _, session in sessions do
			cancel(session, "Closed")
		end
		local stop = os.clock() + 20
		while settling > 0 and os.clock() < stop do
			task.wait(0.1)
		end
	end)
end

-- Studio tests only.
function TradeService.testJournal(id: string): any
	assert(RunService:IsStudio(), "test hook")
	return memory[id]
end
function TradeService.testSession(player: Player): Session?
	assert(RunService:IsStudio(), "test hook")
	return sessions[player]
end

return TradeService
