--!strict
-- Character loading, lobby readiness and every server teleport.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapLayout = require(ReplicatedStorage.Shared.MapLayout)
local Settings = require(script.Parent.Settings)
local MapService = require(script.Parent.MapService)

local SpawnService = {}

local clientReady: { [Player]: boolean } = {} -- the client has booted and asked for a snapshot
local inLobby: { [Player]: boolean } = {}
local loading: { [Player]: boolean } = {}
local random = Random.new()
local onDied: (Player) -> () = function(_player) end

local function livingRoot(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and humanoid and humanoid.Health > 0 and character:IsDescendantOf(workspace) then
		return humanoid.RootPart
	end
	return nil
end
SpawnService.livingRoot = livingRoot

function SpawnService.isReady(player: Player): boolean
	return clientReady[player] == true and inLobby[player] == true and livingRoot(player) ~= nil
end

function SpawnService.markClientReady(player: Player)
	clientReady[player] = true
end

local function place(player: Player, position: Vector3): boolean
	local character = player.Character
	local root = livingRoot(player)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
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
function SpawnService.placeHiders(players: { Player }): boolean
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
		if #chosen < #players and not usedWing[spot.wing] then
			usedWing[spot.wing], used[spot] = true, true
			table.insert(chosen, spot)
		end
	end
	for _, spot in spots do
		if #chosen < #players and not used[spot] then
			table.insert(chosen, spot)
		end
	end
	for index, player in players do
		local spot = chosen[index]
		if not spot or not place(player, Vector3.new(spot.x, spot.y, spot.z)) then
			return false
		end
		inLobby[player] = false
	end
	return true
end

local function placeAt(player: Player, spot: MapLayout.Spot): boolean
	inLobby[player] = false
	return place(player, Vector3.new(spot.x, spot.y, spot.z))
end

function SpawnService.holdSeeker(player: Player): boolean
	return placeAt(player, MapService.layout.holdingSpawn)
end

function SpawnService.releaseSeeker(player: Player): boolean
	return placeAt(player, MapService.layout.seekerSpawn)
end

-- Loads a fresh character in the lobby. Yields.
function SpawnService.toLobby(player: Player)
	if loading[player] or player.Parent ~= Players then
		return
	end
	loading[player] = true
	inLobby[player] = false
	local ok, err = pcall(function()
		player:LoadCharacterAsync()
	end)
	loading[player] = nil
	if not ok then
		warn(`[SpawnService] could not load {player.Name}: {err}`)
	elseif player.Parent == Players then
		inLobby[player] = true
	end
end

local GROUP = "Avatars"

-- Players pass through each other, so bumping into an unseen Hider cannot give them away.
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

local function watchCharacter(player: Player, character: Model)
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
		if lost or player.Character ~= character or loading[player] then
			return
		end
		lost = true
		inLobby[player] = false
		onDied(player)
		task.delay(Settings.values.RespawnSeconds, function()
			if player.Parent == Players and player.Character == character then
				SpawnService.toLobby(player)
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

function SpawnService.start(diedCallback: (Player) -> ())
	onDied = diedCallback
	PhysicsService:RegisterCollisionGroup(GROUP)
	PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, false)
	local function added(player: Player)
		player.CharacterAdded:Connect(function(character)
			watchCharacter(player, character)
		end)
		SpawnService.toLobby(player)
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do
		task.spawn(added, player)
	end
end

function SpawnService.forget(player: Player)
	clientReady[player], inLobby[player], loading[player] = nil, nil, nil
end

return SpawnService
