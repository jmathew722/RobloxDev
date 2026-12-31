--!strict
-- The Fist. Nothing to press: while the Beast has it equipped, really touching a Hider tags them. The
-- server compares two standard body shapes, so ping, costumes and the punching arms change nothing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StatsRules = require(ReplicatedStorage.Shared.StatsRules)
local ContactRules = require(ReplicatedStorage.Shared.ContactRules)
local ActorService = require(script.Parent.ActorService)
local MovementService = require(script.Parent.MovementService)
local Settings = require(script.Parent.Settings)
local WeaponService = require(script.Parent.WeaponService)

local ContactService = {}

type Actor = ActorService.Actor

function ContactService.start(round: any)
	local config = Settings.values
	local last: { [Actor]: ContactRules.Body } = {}
	local lastRound = ""
	task.spawn(function()
		while true do
			task.wait(1 / config.ContactChecksPerSecond)
			local context = round.context()
			local beast: Actor? = if context.phase == "HuntPhase"
					and WeaponService.weapon() == "Fist"
				then round.hunter()
				else nil
			local root = beast and ActorService.root(beast)
			-- Whoever it falls past in a Downward Smash is not touched.
			if not beast or not root or MovementService.isGliding(beast.key) then
				last = {}
				continue
			end
			if lastRound ~= context.roundId then
				lastRound, last = context.roundId, {}
			end
			local tolerance = StatsRules.fistTolerance(config, WeaponService.stats())
			local touched = WeaponService.touching(beast, root, round.activeHiders(), last, tolerance)
			if #touched > 0 and round.canAct(beast, context.roundId) then
				local tagged = #round.tagMany(beast, touched, "Fist")
				if tagged > 0 then
					WeaponService.report(beast, context.roundId, "Contact", tagged)
				end
			end
		end
	end)
end

return ContactService
