--!strict
-- Lets the game's own developers try the challenges for real, from anywhere, without it counting for
-- anything. Who they are is looked up again for every command. A run never touches a save, a round or
-- anybody else: King's Challenge opens its usual hall, unranked, as soon as its player is free; Call of the
-- Wild plays on a made-up save that is thrown away.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ChallengeRules = require(Shared.ChallengeRules)
local NetNames = require(Shared.NetNames)
local ProfileRules = require(Shared.ProfileRules)
local DevService = require(script.Parent.DevService)
local DuelService = require(script.Parent.DuelService)
local NetworkService = require(script.Parent.NetworkService)

local AdminRunService = {}

export type Run = {
	id: string,
	challenge: string,
	mode: string,
	state: string, -- "Queued" | "Running" | "Won" | "Lost" | "Ended"
	startedAt: number,
	wild: ProfileRules.Profile?, -- made up, never saved
	rounds: number,
	text: string,
}

-- Everything that can be tried, and the kinds of round it can be tried as.
local CHALLENGES = { "King", "Wild" }
local MODES = { "Qualifying", "Practice" }

local runs: { [Player]: Run } = {}
local isFree: (Player) -> boolean = function(_player)
	return false
end
AdminRunService.log = {} :: { string }

local function record(player: Player, run: Run, what: string)
	local line = `[AdminRun] {run.id} by {player.UserId}: {run.challenge} as {run.mode}, {what}, {math.floor(
		os.clock() - run.startedAt
	)} s`
	table.insert(AdminRunService.log, line)
	if #AdminRunService.log > 100 then
		table.remove(AdminRunService.log, 1)
	end
	print(line)
end

local function publish(player: Player)
	if not DevService.isAuthorized(player) then
		return NetworkService.send(NetNames.AdminRunState, player, { admin = false })
	end
	local run = runs[player]
	NetworkService.send(NetNames.AdminRunState, player, {
		admin = true,
		challenges = CHALLENGES,
		modes = MODES,
		run = if run
			then {
				id = run.id,
				challenge = run.challenge,
				mode = run.mode,
				state = run.state,
				text = run.text,
				streak = if run.wild then run.wild.challenges.wild.streak else 0,
				wild = if run.wild then run.wild.challenges.wild.state else nil,
			}
			else nil,
	})
end

local function stop(player: Player, why: string)
	local run = runs[player]
	if run then
		runs[player] = nil
		if run.challenge == "King" then -- won or lost, its hall stays open a while for the result
			DuelService.closeUnranked(player)
		end
		record(player, run, why)
	end
end

local function fresh(): ProfileRules.Profile
	return ProfileRules.activateWild(ProfileRules.fresh()) :: ProfileRules.Profile
end

local function begin(player: Player, challenge: string, mode: string)
	stop(player, "replaced")
	local run: Run = {
		id = HttpService:GenerateGUID(false),
		challenge = challenge,
		mode = mode,
		state = if challenge == "Wild" then "Running" else "Queued",
		startedAt = os.clock(),
		wild = if challenge == "Wild" then fresh() else nil,
		rounds = 0,
		text = if challenge == "Wild"
			then "A made-up attempt: say how each round ended."
			else "Opens as soon as you are free. Your round goes on until then.",
	}
	runs[player] = run
	record(player, run, "asked for")
end

-- One made-up round of Call of the Wild, settled by the very rules a real one is.
local function round(player: Player, run: Run, result: string)
	local profile = run.wild
	if not profile or profile.challenges.wild.state ~= "Active" then
		return
	end
	run.rounds += 1
	local wins = if result == "Win" then 1 else 0
	if run.mode == "Practice" then
		run.text = "Practice rounds never count towards it: nothing moved."
		return
	end
	local settled = ProfileRules.award(profile, {
		roundId = `{run.id}/{run.rounds}`,
		amount = wins,
		candidate = "Trophies",
		wild = { attempt = profile.challenges.wild.attempt, decision = result :: any },
		completedAt = os.time(),
	}, {}, os.time())
	run.wild = settled
	local wild = settled.challenges.wild
	run.text = `Round {run.rounds}: {string.lower(result)}. Normally: +{wins} win, `
		.. (
			if wild.state == "Complete"
				then "and Skull unlocked."
				elseif wild.state == "Failed" then "and the attempt has failed."
				else `{wild.streak}/{ChallengeRules.WINS}.`
		)
	if wild.state ~= "Active" then
		run.state = if wild.state == "Complete" then "Won" else "Lost"
		record(player, run, run.state)
	end
end

function AdminRunService.start(free: (Player) -> boolean)
	isFree = free
	NetworkService.on(NetNames.RequestAdminRun, function(player: Player, action: any, what: any, mode: any)
		if not DevService.isAuthorized(player) then
			if runs[player] then
				stop(player, "no longer allowed")
			end
			if action ~= "Look" then
				warn(`[AdminRun] refused {player.UserId}`)
			end
			return publish(player)
		end
		local run = runs[player]
		if action == "Start" and table.find(CHALLENGES, what) and table.find(MODES, mode) then
			begin(player, what, mode)
		elseif action == "Restart" and run then
			begin(player, run.challenge, run.mode)
		elseif action == "End" and run then
			stop(player, "ended")
		elseif action == "Round" and run and (what == "Win" or what == "Loss" or what == "Quit") then
			round(player, run, what)
		elseif action ~= "Look" then
			return
		end
		publish(player)
	end)
	DuelService.onUnranked = function(player, state, reason)
		local run = runs[player]
		if run and run.challenge == "King" and run.state == "Running" then
			run.state = if state == "Won" then "Won" else "Lost"
			run.text = if state == "Won"
				then "Won. Normally: King's Foot, once. Nothing was saved."
				else `{reason} Nothing was saved.`
			record(player, run, run.state)
			publish(player)
		end
	end
	Players.PlayerRemoving:Connect(function(player)
		stop(player, "left the game")
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			for player, run in runs do
				if not DevService.isAuthorized(player) then
					stop(player, "no longer allowed")
					publish(player)
				elseif run.state == "Queued" and isFree(player) then
					if DuelService.begin(player, isFree, true) then
						run.state, run.text = "Running", "In the hall. Unranked: nothing is saved."
						record(player, run, "started")
						publish(player)
					end
				end
			end
		end
	end)
end

-- Studio tests only.
function AdminRunService.testRun(player: Player): Run?
	return runs[player]
end

return AdminRunService
