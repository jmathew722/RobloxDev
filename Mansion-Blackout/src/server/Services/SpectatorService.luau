--!strict
-- People who are not playing the running round may follow the Hunter or a living Hider.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local SpectatorRules = require(script.Parent.Parent.Logic.SpectatorRules)
local ActorService = require(script.Parent.ActorService)
local NetworkService = require(script.Parent.NetworkService)

local SpectatorService = {}

local watching: { [Player]: string } = {}
local round: any
local onHunterView: (Player) -> () = function(_player) end

-- Spectators currently looking through the Hunter's eyes.
function SpectatorService.hunterWatchers(): { Player }
	local list = {}
	local hunter = round and round.hunter()
	for player, target in watching do
		if hunter and target == hunter.key then
			table.insert(list, player)
		end
	end
	return list
end

function SpectatorService.all(): { Player }
	local list = {}
	for player in watching do
		table.insert(list, player)
	end
	return list
end

local function targets(): { string }
	local list = {}
	local hunter = round.hunter()
	if hunter then
		table.insert(list, hunter.key)
	end
	for _, actor in round.activeHiders() do
		table.insert(list, actor.key)
	end
	return list
end

local function show(player: Player, step: number)
	local context = round.context()
	local hunter = round.hunter()
	local target = if SpectatorRules.eligible(context.phase, round.statusOf(ActorService.ofPlayer(player)))
		then SpectatorRules.pick(targets(), watching[player], step)
		else nil
	local changed = watching[player] ~= target
	watching[player] = target
	local other = ActorService.get(target)
	NetworkService.send(NetNames.SpectatorState, player, {
		roundId = context.roundId,
		targetKey = target,
		role = if not other then nil elseif hunter == other then "Seeker" else "Hider",
		name = if other then other.name else nil,
	})
	if changed and hunter and target == hunter.key then
		onHunterView(player)
	end
end

local function stop(player: Player)
	if watching[player] then
		watching[player] = nil
		NetworkService.send(NetNames.SpectatorState, player, { roundId = round.context().roundId })
	end
end

-- Call whenever the phase or a participant changes.
function SpectatorService.refresh()
	for player, target in watching do
		local context = round.context()
		if not SpectatorRules.eligible(context.phase, round.statusOf(ActorService.ofPlayer(player))) then
			stop(player)
		elseif not table.find(targets(), target) then
			show(player, 0)
		end
	end
end

function SpectatorService.start(roundService: any, hunterView: (Player) -> ())
	round, onHunterView = roundService, hunterView
	NetworkService.on(NetNames.RequestSpectate, function(player: Player, roundId: any, step: any)
		if roundId ~= round.context().roundId then
			return
		end
		if step == 0 or step == 1 or step == -1 then
			show(player, step)
		elseif step == 2 then
			stop(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		watching[player] = nil
	end)
end

return SpectatorService
