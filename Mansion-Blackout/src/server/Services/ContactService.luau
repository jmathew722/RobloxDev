--!strict
-- The Fist. Nothing to press: while the Beast has it equipped, really touching a Hider tags them. The
-- server compares two standard body shapes, so ping, costumes and swinging arms change nothing.
local ActorService = require(script.Parent.ActorService)
local ContactRules = require(script.Parent.Parent.Logic.ContactRules)
local Settings = require(script.Parent.Settings)
local WeaponService = require(script.Parent.WeaponService)

local ContactService = {}

type Actor = ActorService.Actor

-- Farther than anyone can run between two checks, even wall-breaking: that was a teleport.
local MAX_STEP = 8

local function bodyOf(root: BasePart): ContactRules.Body
	local right = root.CFrame.RightVector
	return {
		x = root.Position.X,
		y = root.Position.Y,
		z = root.Position.Z,
		yaw = math.atan2(-right.Z, right.X),
	}
end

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
			if not beast or not root then
				last = {}
				continue
			end
			if lastRound ~= context.roundId then
				lastRound, last = context.roundId, {}
			end
			local mine = bodyOf(root)
			local samples: { [Actor]: ContactRules.Body } = { [beast] = mine }
			local touched: { Actor } = {}
			local params = ActorService.worldParams()
			for _, hider in round.activeHiders() :: { Actor } do
				local other = ActorService.root(hider)
				if not other then
					continue
				end
				local theirs = bodyOf(other)
				samples[hider] = theirs
				local hit = ContactRules.swept(
					last[beast] or mine,
					mine,
					last[hider] or theirs,
					theirs,
					config.ContactTolerance,
					MAX_STEP
				)
				-- Two people on either side of a thin wall are not touching.
				if
					hit
					and workspace:Raycast(root.Position, other.Position - root.Position, params) == nil
				then
					table.insert(touched, hider)
				end
			end
			last = samples
			if #touched > 0 and round.canAct(beast, context.roundId) then
				local tagged = #round.tagMany(beast, touched)
				if tagged > 0 then
					WeaponService.contact(beast, context.roundId, tagged)
				end
			end
		end
	end)
end

return ContactService
