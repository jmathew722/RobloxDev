--!strict
-- Character loading, lobby readiness and every server teleport.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local ActorService = require(script.Parent.ActorService)
local AvatarService = require(script.Parent.AvatarService)
local Settings = require(script.Parent.Settings)
local MapService = require(script.Parent.MapService)

local SpawnService = {}

type Actor = ActorService.Actor

local clientReady: { [Player]: boolean } = {} -- the client has booted and asked for a snapshot
local inLobby: { [string]: boolean } = {}
local loading: { [Player]: boolean } = {}
local random = Random.new()
local onDied: (Actor) -> () = function(_actor) end
local botFolder = Instance.new("Folder")

function SpawnService.isReady(actor: Actor): boolean
	return (not actor.player or clientReady[actor.player] == true)
		and inLobby[actor.key] == true
		and ActorService.root(actor) ~= nil
end

function SpawnService.markClientReady(player: Player)
	clientReady[player] = true
end

local function place(actor: Actor, position: Vector3): boolean
	local character = ActorService.character(actor)
	local root = ActorService.root(actor)
	local humanoid = ActorService.humanoid(actor)
	if not (character and root and humanoid) then
		return false
	end
	humanoid.Sit = false
	-- Stand the avatar on the floor whatever its height.
	local height = root.Size.Y / 2 + math.max(humanoid.HipHeight, 2) + 0.2
	root.AssemblyLinearVelocity = Vector3.zero
	character:PivotTo(
		CFrame.new(position + Vector3.new(0, height, 0))
			* (character:GetPivot() - character:GetPivot().Position)
	)
	return true
end

local function clearSpot(spot: MapLayout.Spot): boolean
	local parts = workspace:GetPartBoundsInBox(CFrame.new(spot.x, spot.y + 3.2, spot.z), Vector3.new(4, 5, 4))
	for _, part in parts do
		if part.CanCollide and part:GetAttribute("ProxyKind") then
			return false
		end
	end
	return true
end

-- Spreads Hiders over different wings where possible.
function SpawnService.placeHiders(hiders: { Actor }): boolean
	local spots = {}
	for _, spot in MapService.layout.hiderSpawns do
		if clearSpot(spot) then
			table.insert(spots, spot)
		else
			warn(`[SpawnService] spawn in {spot.room} is obstructed; skipping it`)
		end
	end
	random:Shuffle(spots)
	local chosen, usedWing, used = {}, {}, {}
	for _, spot in spots do
		if #chosen < #hiders and not usedWing[spot.wing] then
			usedWing[spot.wing], used[spot] = true, true
			table.insert(chosen, spot)
		end
	end
	for _, spot in spots do
		if #chosen < #hiders and not used[spot] then
			table.insert(chosen, spot)
		end
	end
	for index, actor in hiders do
		local spot = chosen[index]
		if not spot or not place(actor, Vector3.new(spot.x, spot.y, spot.z)) then
			return false
		end
		inLobby[actor.key] = false
	end
	return true
end

local function placeAt(actor: Actor, spot: MapLayout.Spot): boolean
	inLobby[actor.key] = false
	return place(actor, Vector3.new(spot.x, spot.y, spot.z))
end

function SpawnService.holdSeeker(actor: Actor): boolean
	return placeAt(actor, MapService.layout.holdingSpawn)
end

function SpawnService.releaseSeeker(actor: Actor): boolean
	return placeAt(actor, MapService.layout.seekerSpawn)
end

local GROUP = "Avatars"
SpawnService.GROUP = GROUP

-- Puts a whole figure in another collision group, or back in the usual one.
function SpawnService.setGroup(actor: Actor, group: string?)
	local character = ActorService.character(actor)
	for _, item in if character then character:GetDescendants() else {} do
		if item:IsA("BasePart") then
			item.CollisionGroup = group or GROUP
		end
	end
end

-- Moves someone in the lobby back to where people arrive.
function SpawnService.sendBack(actor: Actor)
	local lobby = MapLayout.LOBBY
	place(actor, Vector3.new(lobby.x, lobby.y, lobby.z + 6))
end

-- Avatars pass through each other, so bumping into an unseen Hider cannot give them away.
local function ghost(character: Model)
	local function apply(item: Instance)
		if item:IsA("BasePart") then
			item.CollisionGroup = GROUP
		end
	end
	character.DescendantAdded:Connect(apply)
	for _, item in character:GetDescendants() do
		apply(item)
	end
end

local function watchCharacter(actor: Actor, character: Model)
	ghost(character)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid or not root then
		return
	end
	-- Names above heads would give Hiders away.
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local lost = false
	local function lose()
		if lost or ActorService.character(actor) ~= character or (actor.player and loading[actor.player]) then
			return
		end
		lost = true
		inLobby[actor.key] = false
		onDied(actor)
		task.delay(Settings.values.RespawnSeconds, function()
			if ActorService.get(actor.key) == actor and ActorService.character(actor) == character then
				SpawnService.toLobby(actor)
			end
		end)
	end
	humanoid.Died:Connect(lose)
	root.AncestryChanged:Connect(function()
		if not root:IsDescendantOf(workspace) then
			lose()
		end
	end)
end

local IDLE, WALK = "rbxassetid://180435571", "rbxassetid://180426354" -- Roblox's own classic animations

local function animate(model: Model)
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local function track(id: string): AnimationTrack
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local loaded = (animator :: Animator):LoadAnimation(animation)
		loaded.Looped = true
		return loaded
	end
	local idle, walk = track(IDLE), track(WALK)
	idle:Play()
	humanoid.Running:Connect(function(speed)
		if speed > 0.5 then
			if not walk.IsPlaying then
				walk:Play()
			end
			walk:AdjustSpeed(speed / 14.5)
		else
			walk:Stop()
		end
	end)
end

-- A bot's body is thrown away and made again, just as a player's character is.
local function newBody(actor: Actor)
	local old = actor.model
	local slot = tonumber(string.match(actor.key, "%d+")) or 1
	local model = AvatarService.new(actor.key)
	actor.model = model
	local lobby = MapLayout.LOBBY
	model:PivotTo(
		CFrame.new(lobby.x - 12 + slot * 5, lobby.y + 3.2, lobby.z - 14) * CFrame.Angles(0, math.pi, 0)
	)
	model.Parent = botFolder
	if old then
		old:Destroy()
	end
	watchCharacter(actor, model)
	animate(model);
	(model:FindFirstChild("HumanoidRootPart") :: BasePart):SetNetworkOwner(nil)
	inLobby[actor.key] = true
end

-- Loads a fresh character in the lobby. Yields.
function SpawnService.toLobby(actor: Actor)
	local player = actor.player
	if not player then
		if ActorService.get(actor.key) == actor then
			newBody(actor)
		end
		return
	end
	if loading[player] or player.Parent ~= Players then
		return
	end
	loading[player] = true
	inLobby[actor.key] = false
	local ok, err = pcall(function()
		player:LoadCharacterAsync()
	end)
	loading[player] = nil
	if not ok then
		warn(`[SpawnService] could not load {player.Name}: {err}`)
	elseif player.Parent == Players then
		inLobby[actor.key] = true
	end
end

function SpawnService.removeBot(actor: Actor)
	ActorService.removeBot(actor.key)
	inLobby[actor.key] = nil
	if actor.model then
		actor.model:Destroy()
		actor.model = nil
	end
end

function SpawnService.start(diedCallback: (Actor) -> ())
	onDied = diedCallback
	botFolder.Name = "Bots"
	botFolder.Parent = workspace
	PhysicsService:RegisterCollisionGroup(GROUP)
	PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, false)
	local function added(player: Player)
		local actor = ActorService.ofPlayer(player)
		player.CharacterAdded:Connect(function(character)
			watchCharacter(actor, character)
		end)
		SpawnService.toLobby(actor)
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do
		task.spawn(added, player)
	end
end

function SpawnService.forget(player: Player)
	clientReady[player], inLobby[ActorService.ofPlayer(player).key], loading[player] = nil, nil, nil
end

return SpawnService
