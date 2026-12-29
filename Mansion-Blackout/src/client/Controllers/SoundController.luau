--!strict
-- Every sound in the game. Cues play flat, with no direction, except a shot heard by Hiders.
-- The Hunter is only ever told "someone is near", never who, where or how many.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ActorRules = require(ReplicatedStorage.Shared.ActorRules)
local AudioManifest = require(ReplicatedStorage.Shared.AudioManifest)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local Actors = require(script.Parent.Parent.Actors)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local EffectsController = require(script.Parent.EffectsController)

local SoundController = {}

local CROSSFADE = 1
local FINAL_MINUTE, FINAL_SECONDS = 60, 15
local COUNTDOWN_SECONDS = 3
local PING_GAP = 2
local BEAST_HEARING = 45
local SHOT_FALLOFF = { [0] = 1, [15] = 0.8, [50] = 0.3, [110] = 0 }

local cues: { [string]: AudioPlayer } = {}
local loops: { [string]: AudioPlayer } = {}
local master: AudioFader
local shotPoint: Attachment
local worldShot: AudioPlayer
local enabled = true
local countedDown, finalCued = "", ""
local round = 0
local lastPing = 0
local mixKey = ""

-- How often each cue has played, and which music is up. The Studio tests read these.
SoundController.played = {} :: { [string]: number }
SoundController.state = "lobby"

local function wire(from: Instance, to: Instance)
	local link = Instance.new("Wire")
	link.SourceInstance = from
	link.TargetInstance = to
	link.Parent = from
end

local function newPlayer(name: string, cue: AudioManifest.Cue): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Name = name
	player.Asset = `rbxassetid://{cue.id}` :: any
	player.Volume = cue.volume
	player.PlaybackSpeed = cue.speed or 1
	if cue.stop then
		player.PlaybackRegion = NumberRange.new(0, cue.stop)
	end
	return player
end

local function start(name: string, player: AudioPlayer, from: number)
	player:Stop()
	player.TimePosition = from
	player:Play()
	SoundController.played[name] = (SoundController.played[name] or 0) + 1
end

function SoundController.play(name: string, from: number?)
	start(name, cues[name], from or 0)
end

function SoundController.isEnabled(): boolean
	return enabled
end

function SoundController.setEnabled(on: boolean)
	enabled = on
	master.Volume = if on then 1 else 0
end

-- Which music belongs to this moment, and how loud each layer is (1 = its manifest volume).
local function wanted(): (string, { [string]: number })
	local s = ClientState.snapshot
	local calm = if round % 2 == 0 then "Calm1" else "Calm2"
	local tense = if round % 2 == 0 then "Tense1" else "Tense2"
	local playing = ClientState.isPlaying()
	local duel = ClientState.duel
	if duel then
		return "duel", { [tense] = if duel.state == "Fight" then 0.9 else 0.4 }
	elseif s.phase == "RoundEnd" then
		return "results", {}
	elseif not playing and not ClientState.spectating then
		return "lobby", { [calm] = 0.6 }
	elseif s.phase ~= "HuntPhase" then
		return "hide", { [calm] = 0.8 }
	end
	local near = s.role == "Hider" and s.status == "Active" and EffectsController.tier() > 0
	if near then
		return "near", { [tense] = 1, Heartbeat = if EffectsController.tier() >= 2 then 1 else 0.7 }
	elseif s.deadline - ClientState.now() <= FINAL_MINUTE then
		return "final", { [tense] = 0.85 }
	end
	return "hunt", { [calm] = 1 }
end

local function mix()
	local state, levels = wanted()
	local key = state .. round
	for name, level in levels do
		key ..= name .. level
	end
	if key == mixKey then
		return
	end
	mixKey, SoundController.state = key, state
	for name, player in loops do
		local volume = AudioManifest.loops[name].volume * (levels[name] or 0)
		TweenService:Create(player, TweenInfo.new(CROSSFADE), { Volume = volume }):Play()
	end
end

-- The Beast's own noises: always for the Beast's view, and for others only from close by.
local function nearBeast(name: string)
	if not ClientState.viewingHunter() then
		local mine = Actors.root(ActorRules.humanKey(Players.LocalPlayer.UserId))
		local camera = workspace.CurrentCamera
		local beast = Actors.root(ClientState.snapshot.hunterKey)
		local from = if ClientState.spectating and camera
			then camera.CFrame.Position
			elseif mine then mine.Position
			else nil
		if not from or not beast or (from - beast.Position).Magnitude > BEAST_HEARING then
			return
		end
	end
	SoundController.play(name)
end

local function onSnapshot(new: Types.Snapshot, old: Types.Snapshot)
	if new.roundId ~= old.roundId and new.roundId ~= "" then
		round += 1
	end
	if new.phase == old.phase then
		return
	end
	cues.Countdown:Stop()
	local playing = new.status == "Active" and (new.phase == "HidePhase" or new.phase == "HuntPhase")
	if new.phase == "HuntPhase" and playing then
		SoundController.play("Release")
	elseif new.phase == "RoundEnd" and new.summary and new.role ~= "None" then
		local outcome = new.summary.outcome
		if outcome == "SeekerWins" or outcome == "HidersSurvive" then
			cues.Tagged:Stop()
			local beasts = new.role == "Seeker" or new.role == "Mini"
			local won = (outcome == "SeekerWins") == beasts
			SoundController.play(if won then "Win" else "Lose")
		end
	end
end

-- The last fifteen seconds of a hunt, and the last three of a countdown.
local function clock()
	mix()
	local s = ClientState.snapshot
	if s.status ~= "Active" or (s.phase ~= "HidePhase" and s.phase ~= "HuntPhase") then
		return
	end
	local left = s.deadline - ClientState.now()
	local key = s.roundId .. s.phase
	if s.phase == "HuntPhase" and left > 0 and left <= FINAL_SECONDS and finalCued ~= key then
		finalCued = key
		SoundController.play("FinalSeconds")
	end
	if left > 0 and left <= COUNTDOWN_SECONDS and countedDown ~= key then
		countedDown = key
		SoundController.play("Countdown", COUNTDOWN_SECONDS - left)
	end
end

function SoundController.init()
	local folder = Instance.new("Folder")
	folder.Name = "GameAudio"
	folder.Parent = SoundService
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	master = Instance.new("AudioFader")
	master.Parent = folder
	wire(master, output)

	for name, cue in AudioManifest.cues do
		local player = newPlayer(name, cue)
		player.Parent = folder
		wire(player, master)
		cues[name] = player
	end
	for name, loop in AudioManifest.loops do
		local player = newPlayer(name, loop)
		player.Looping = true
		player.Volume = 0
		player.Parent = folder
		wire(player, master)
		player:Play()
		loops[name] = player
	end

	shotPoint = Instance.new("Attachment")
	shotPoint.Name = "ShotSound"
	shotPoint.Parent = workspace:WaitForChild("Terrain")
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation(SHOT_FALLOFF)
	emitter.Parent = shotPoint
	worldShot = newPlayer("WorldShot", AudioManifest.cues.Shot)
	worldShot.Parent = shotPoint
	wire(worldShot, emitter)

	local function onRound(name: string, handler: (any) -> ())
		remote(name).OnClientEvent:Connect(function(data)
			if data.roundId == ClientState.snapshot.roundId then
				handler(data)
			end
		end)
	end
	onRound(NetNames.AttackFeedback, function(feedback: Types.AttackFeedback)
		if feedback.tagged > 0 then
			SoundController.play("TagConfirm")
		end
	end)
	onRound(NetNames.ScanStart, function(grant)
		if grant.source == "Scan" then
			SoundController.play("Scan")
		elseif string.find(grant.source, "Alert") and ClientState.viewingHunter() then
			SoundController.play("Alert")
		end
	end)
	onRound(NetNames.ScanWarning, function()
		SoundController.play("ScanWarning")
	end)
	onRound(NetNames.EliminationNotice, function(notice)
		if notice.status == "Eliminated" and ClientState.snapshot.phase ~= "RoundEnd" then
			SoundController.play("Tagged")
		end
	end)
	onRound(NetNames.DestructionDelta, function()
		SoundController.play("Smash")
	end)
	onRound(NetNames.FreezeState, function()
		SoundController.play("Freeze")
	end)
	onRound(NetNames.CombatCue, function(data)
		if data.kind == "Dash" then
			nearBeast("Dash")
		elseif data.kind == "SweepWindup" then
			SoundController.play("SweepCharge")
		elseif data.kind == "Shot" and enabled then
			if ClientState.viewingHunter() then
				SoundController.play("Shot")
			else
				shotPoint.WorldPosition = data.from
				start("WorldShot", worldShot, 0)
			end
		end
	end)
	EffectsController.onFlame(function(state)
		if state == "Charging" then
			nearBeast("FlameCharge")
		elseif state == "Burning" then
			nearBeast("Flame")
		elseif state ~= "Firing" then
			cues.FlameCharge:Stop()
		end
	end)
	local previousTier = 0
	EffectsController.onTier(function(tier)
		if tier > 0 and previousTier == 0 and os.clock() - lastPing >= PING_GAP then
			lastPing = os.clock()
			SoundController.play(
				if ClientState.snapshot.role == "Seeker" then "HunterPing" else "NearStinger"
			)
		end
		previousTier = tier
		mix()
	end)
	ClientState.onChange(onSnapshot)
	RunService.Heartbeat:Connect(clock)
end

return SoundController
