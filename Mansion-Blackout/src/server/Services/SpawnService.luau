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
local dueling: { [Player]: boolean } = {}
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

local GROUP, ANGELS, PHASER, INNER = "Avatars", "Angels", "Phaser", "InnerWalls"
SpawnService.GROUP = GROUP
SpawnService.ANGELS = ANGELS
SpawnService.PHASER = PHASER -- a Beast with Flash Step
SpawnService.INNER = INNER -- the walls it walks through

-- Puts a whole figure in another collision group, or back in the usual one.
function SpawnService.setGroup(actor: Actor, group: string?)
	local character = ActorService.character(actor)
	if character then
		character:SetAttribute("CollisionGroup", group) -- for parts that arrive later
	end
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
			local special = character:GetAttribute("CollisionGroup")
			item.CollisionGroup = if type(special) == "string" then special else GROUP
		end
	end
	character.DescendantAdded:Connect(apply)
	for _, item in character:GetDescendants() do
		apply(item)
	end
end

-- Bodies replaced on purpose: losing one is not a death.
local retired: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function watchCharacter(actor: Actor, character: Model)
	ghost(character)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid or not root then
		return
	end
	-- Names above heads would give Hiders away.
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	local lost = false
	local function lose()
		if lost or retired[character] or ActorService.character(actor) ~= character then
			return
		elseif actor.player and loading[actor.player] then
			return
		end
		lost = true
		inLobby[actor.key] = false
		onDied(actor)
		task.delay(Settings.values.RespawnSeconds, function()
			if ActorService.get(actor.key) == actor and ActorService.character(actor) == character then
				if actor.player and dueling[actor.player] then
					return -- the duel sends them home
				end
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

-- Gives a person another body on the spot: the Beast's or the Mini's. Their own avatar comes back with
-- the next trip to the lobby. Bots already have that body. Does not yield.
function SpawnService.wear(actor: Actor, scale: number): boolean
	local player, root = actor.player, ActorService.root(actor)
	if not root then
		return false
	elseif not player then
		return true
	end
	local model = AvatarService.new(player.Name)
	local floor = root.Position.Y - root.Size.Y / 2 - (ActorService.humanoid(actor) :: Humanoid).HipHeight
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	local at = Vector3.new(root.Position.X, floor + 3 * scale + 0.1, root.Position.Z)
	model:PivotTo(CFrame.lookAt(at, at + if look.Magnitude > 0.1 then look.Unit else Vector3.zAxis))
	model:SetAttribute("Costume", true) -- its owner's client animates it: there is no Animate script
	local old = player.Character
	if old then
		retired[old] = true -- setting Character destroys the old body before the property changes
	end
	player.Character = model
	model.Parent = workspace
	if old and old.Parent then
		old:Destroy()
	end
	return true
end

-- An Angel's camera sees through walls instead of lurching at each one, and Shift is its slow key.
local function wingedCamera(player: Player?, on: boolean)
	if player then
		player.DevCameraOcclusionMode = if on
			then Enum.DevCameraOcclusionMode.Invisicam
			else Enum.DevCameraOcclusionMode.Zoom
		player.DevEnableMouseLock = not on
	end
end

-- Through walls and people, and never in anybody's way.
function SpawnService.makeAngel(actor: Actor)
	SpawnService.setGroup(actor, ANGELS)
	local character = ActorService.character(actor)
	if character then
		character:SetAttribute("Angel", true)
	end
	wingedCamera(actor.player, true)
end

-- In a King's Challenge: out of the lobby, so no round can pick them.
function SpawnService.setDueling(player: Player, on: boolean)
	dueling[player] = on or nil
	if on then
		inLobby[ActorService.ofPlayer(player).key] = false
	end
end

function SpawnService.isDueling(player: Player): boolean
	return dueling[player] == true
end

function SpawnService.put(actor: Actor, position: Vector3): boolean
	return place(actor, position)
end

-- A body for the robot, standing in its own arena.
function SpawnService.robotBody(actor: Actor, position: Vector3): Model
	local model = AvatarService.new(actor.key)
	actor.model = model
	model:PivotTo(CFrame.new(position + Vector3.new(0, 3.2, 0)))
	model.Parent = botFolder
	watchCharacter(actor, model)
	animate(model);
	(model:FindFirstChild("HumanoidRootPart") :: BasePart):SetNetworkOwner(nil)
	return model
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
	wingedCamera(player, false)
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
	PhysicsService:RegisterCollisionGroup(INNER)
	PhysicsService:RegisterCollisionGroup(PHASER)
	for _, other in { GROUP, PHASER, INNER } do
		PhysicsService:CollisionGroupSetCollidable(PHASER, other, false)
	end
	PhysicsService:RegisterCollisionGroup(ANGELS)
	for _, other in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable(ANGELS, other.name, false)
	end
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
	dueling[player] = nil
end

return SpawnService
