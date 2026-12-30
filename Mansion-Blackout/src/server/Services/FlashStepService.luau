--!strict
-- Flash Step: the Beast walks through the inner walls of the house. Only the walls that could be broken let it
-- pass; furniture, floors, stairs and everything that holds the house up stay solid. Its body has a collision
-- group of its own for the hunt, and never comes back to the usual one inside a wall.
local RunService = game:GetService("RunService")
local ActorService = require(script.Parent.ActorService)
local MovementService = require(script.Parent.MovementService)
local SpawnService = require(script.Parent.SpawnService)

local FlashStepService = {}

type Actor = ActorService.Actor

local BODY = Vector3.new(1.9, 4, 0.95)
local walker: Actor? = nil
local body: Model? = nil
local safe: CFrame? = nil

local function inWall(at: CFrame): boolean
	for _, part in workspace:GetPartBoundsInBox(at, BODY) do
		if part.CollisionGroup == SpawnService.INNER then
			return true
		end
	end
	return false
end
FlashStepService.inWall = inWall

function FlashStepService.begin(actor: Actor)
	walker, body, safe = actor, ActorService.character(actor), nil
	SpawnService.setGroup(actor, SpawnService.PHASER)
	MovementService.flashStep(actor.key)
end

function FlashStepService.clear()
	local actor = walker
	if not actor then
		return
	end
	walker = nil
	local root = ActorService.root(actor)
	if ActorService.character(actor) ~= body then
		return -- a new body never had it
	end
	if root and safe and inWall(root.CFrame) then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = safe
	end
	SpawnService.setGroup(actor, nil)
end

function FlashStepService.start()
	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if not walker or since < 0.1 then
			return
		end
		since = 0
		local root = ActorService.root(walker)
		if root and not inWall(root.CFrame) then
			safe = root.CFrame
		end
	end)
end

return FlashStepService
