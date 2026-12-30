--!strict
-- Furniture on fire. The flame only asks; what may burn, when it is gone and putting it back are decided
-- here. Clients see the mark on a burning piece, which also reaches anybody who joins or starts watching late.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BurnRules = require(ReplicatedStorage.Shared.BurnRules)
local DestructionService = require(script.Parent.DestructionService)
local MapService = require(script.Parent.MapService)
local Settings = require(script.Parent.Settings)

local BurnService = {}

local config = Settings.values
local burns: BurnRules.Burns = {}
local marks: { [string]: BasePart } = {}
local roundId = ""

local function unmark(id: string)
	local part = marks[id]
	marks[id] = nil
	if part then
		CollectionService:RemoveTag(part, BurnRules.BURNING)
		part:SetAttribute("BurnEndsAt", nil)
	end
end

-- The biggest part of the piece, or nil when any part of it says that it must not burn.
local function burnable(id: string): BasePart?
	local best: BasePart? = nil
	for _, part in MapService.partsOf(id) do
		if
			not part.Parent
			or not CollectionService:HasTag(part, BurnRules.TAG)
			or not BurnRules.allowed(part.Name, id)
		then
			return nil
		elseif not best or part.Size.Magnitude > best.Size.Magnitude then
			best = part
		end
	end
	return best
end

-- True only when this started a new fire.
function BurnService.ignite(currentRound: string, id: any): boolean
	if type(id) ~= "string" or burns[id] then
		return false
	end
	local part = burnable(id)
	if not part then
		return false
	end
	roundId = currentRound
	BurnRules.ignite(burns, id, workspace:GetServerTimeNow(), config.FlameBurnSeconds)
	marks[id] = part
	part:SetAttribute("BurnEndsAt", burns[id])
	CollectionService:AddTag(part, BurnRules.BURNING)
	return true
end

function BurnService.isBurning(id: string?): boolean
	return id ~= nil and burns[id] ~= nil
end

function BurnService.count(): number
	local count = 0
	for _ in burns do
		count += 1
	end
	return count
end

-- Out at once, with everything still standing. Nothing from this round can go off in the next.
function BurnService.clear()
	for id in table.clone(marks) do
		unmark(id)
	end
	burns = {}
end

function BurnService.start()
	RunService.Heartbeat:Connect(function()
		if not next(burns) then
			return
		end
		for _, id in BurnRules.due(burns, workspace:GetServerTimeNow()) do
			local part = marks[id]
			local at = if part then part.Position else Vector3.zero
			unmark(id)
			DestructionService.destroy(roundId, { id }, 1, at, "Flame")
		end
	end)
end

return BurnService
