--!strict
-- Ten times a second: which Hiders are inside the Hunter's circle? Each Hider hears only about
-- themselves; the Hunter hears only "someone", with no name, count or direction.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ProximityRules = require(script.Parent.Parent.Logic.ProximityRules)
local NetworkService = require(script.Parent.NetworkService)
local SpawnService = require(script.Parent.SpawnService)
local Settings = require(script.Parent.Settings)

local ProximityService = {}

local config = Settings.values
local tiers: { [Player]: number } = {}
local hunter: Player? = nil
local hunterNear = false
local roundId = ""
local sequence = 0

local function tell(player: Player, tier: number)
	sequence += 1
	NetworkService.send(
		NetNames.ProximityState,
		player,
		{ roundId = roundId, sequence = sequence, tier = tier }
	)
end

function ProximityService.reset()
	for player, tier in tiers do
		if tier > 0 then
			tell(player, 0)
		end
	end
	if hunter and hunterNear then
		tell(hunter, 0)
	end
	tiers, hunter, hunterNear = {}, nil, false
end

function ProximityService.start(round: any)
	task.spawn(function()
		local beat = 0
		while true do
			task.wait(0.1)
			local context = round.context()
			local seeker: Player? = if context.phase == "HuntPhase" then round.hunter() else nil
			local root = seeker and SpawnService.livingRoot(seeker)
			if not seeker or not root or context.now >= context.deadline then
				if hunter or next(tiers) then
					ProximityService.reset()
				end
				continue
			end
			roundId, hunter = context.roundId, seeker
			beat += 1
			local any = false
			local seen: { [Player]: boolean } = {}
			for _, player in round.activeHiders() :: { Player } do
				local other = SpawnService.livingRoot(player)
				if not other then
					continue
				end
				seen[player] = true
				local previous = tiers[player] or 0
				local offset = other.Position - root.Position
				local tier = ProximityRules.tier(config, previous, offset.X, offset.Y, offset.Z)
				tiers[player] = tier
				any = any or tier > 0
				-- Changes go at once; a slow repeat covers a lost message.
				if tier ~= previous or (tier > 0 and beat % 10 == 0) then
					tell(player, tier)
				end
			end
			for player, tier in tiers do
				if not seen[player] then
					if tier > 0 then
						tell(player, 0)
					end
					tiers[player] = nil
				end
			end
			if any ~= hunterNear or (any and beat % 10 == 0) then
				hunterNear = any
				tell(seeker, if any then 1 else 0)
			end
		end
	end)
end

return ProximityService
