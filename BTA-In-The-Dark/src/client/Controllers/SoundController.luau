--!strict
-- Every sound in the game. Cues play flat, with no direction, except a shot heard by Hiders.
-- The Seeker is never played anything caused by a Hider.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local SoundController = {}

type Cue = { id: number, volume: number, speed: number?, stop: number? }

-- Free Creator Store audio; sources are listed in docs/AUDIO.md. Volumes were set from measured peaks.
local LASER, SONAR, BELL = 115842676995967, 116046084124523, 87058958593472
local CUES: { [string]: Cue } = {
	Shot = { id = LASER, volume = 0.4 },
	TagConfirm = { id = BELL, volume = 0.4, speed = 2.5 },
	Scan = { id = SONAR, volume = 0.6 },
	ScanWarning = { id = SONAR, volume = 0.5, speed = 0.75 },
	Countdown = { id = 136924498052589, volume = 0.3, stop = 2.9 }, -- beeps at 0, 1 and 2 s
	Release = { id = BELL, volume = 0.6 },
	Tagged = { id = 1845391028, volume = 0.9 },
	Win = { id = 120558599391303, volume = 0.5 },
	Lose = { id = 1846887425, volume = 0.8 },
}
local WIND = 9113203785 -- a very quiet recording, so its volume can go above 1 without clipping
local WIND_PLAYING, WIND_LOBBY = 2, 0.8
local COUNTDOWN_SECONDS = 3
local SHOT_FALLOFF = { [0] = 1, [15] = 0.8, [50] = 0.3, [110] = 0 }

local players: { [string]: AudioPlayer } = {}
local master: AudioFader
local wind: AudioPlayer
local shotPoint: Attachment
local worldShot: AudioPlayer
local enabled = true
local countedDown = ""

-- How often each cue has played. The Studio tests read this.
SoundController.played = {} :: { [string]: number }

local function wire(from: Instance, to: Instance)
	local link = Instance.new("Wire")
	link.SourceInstance = from
	link.TargetInstance = to
	link.Parent = from
end

local function newPlayer(name: string, id: number, volume: number): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Name = name
	player.Asset = `rbxassetid://{id}` :: any
	player.Volume = volume
	return player
end

local function start(name: string, player: AudioPlayer, from: number)
	player:Stop()
	player.TimePosition = from
	player:Play()
	SoundController.played[name] = (SoundController.played[name] or 0) + 1
end

function SoundController.play(name: string, from: number?)
	start(name, players[name], from or 0)
end

function SoundController.isEnabled(): boolean
	return enabled
end

function SoundController.setEnabled(on: boolean)
	enabled = on
	master.Volume = if on then 1 else 0
end

local function onSnapshot(new: Types.Snapshot, old: Types.Snapshot)
	local playing = new.status == "Active" and (new.phase == "HidePhase" or new.phase == "HuntPhase")
	TweenService:Create(wind, TweenInfo.new(2), { Volume = if playing then WIND_PLAYING else WIND_LOBBY })
		:Play()
	if new.phase == old.phase then
		return
	end
	players.Countdown:Stop()
	if new.phase == "HuntPhase" and playing then
		SoundController.play("Release")
	elseif new.phase == "RoundEnd" and new.summary and new.role ~= "None" then
		local outcome = new.summary.outcome
		if outcome ~= "Aborted" then
			players.Tagged:Stop()
			local won = (outcome == "SeekerWins") == (new.role == "Seeker")
			SoundController.play(if won then "Win" else "Lose")
		end
	end
end

-- The last three seconds before the release, and before time runs out.
local function countdown()
	local s = ClientState.snapshot
	if s.status ~= "Active" or (s.phase ~= "HidePhase" and s.phase ~= "HuntPhase") then
		return
	end
	local left = s.deadline - ClientState.now()
	local key = s.roundId .. s.phase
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

	for name, cue in CUES do
		local player = newPlayer(name, cue.id, cue.volume)
		player.PlaybackSpeed = cue.speed or 1
		if cue.stop then
			player.PlaybackRegion = NumberRange.new(0, cue.stop)
		end
		player.Parent = folder
		wire(player, master)
		players[name] = player
	end

	wind = newPlayer("Wind", WIND, WIND_LOBBY)
	wind.Looping = true
	wind.LoopRegion = NumberRange.new(2, 84) -- skips the fades at each end of the recording
	wind.Parent = folder
	wire(wind, master)
	wind:Play()

	shotPoint = Instance.new("Attachment")
	shotPoint.Name = "ShotSound"
	shotPoint.Parent = workspace:WaitForChild("Terrain")
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation(SHOT_FALLOFF)
	emitter.Parent = shotPoint
	worldShot = newPlayer("WorldShot", LASER, 0.6)
	worldShot.Parent = shotPoint
	wire(worldShot, emitter)

	local function onRound(name: string, handler: (any) -> ())
		remote(name).OnClientEvent:Connect(function(data)
			if data.roundId == ClientState.snapshot.roundId then
				handler(data)
			end
		end)
	end
	onRound(NetNames.ShotFeedback, function(feedback: Types.ShotFeedback)
		if feedback.result == "Hit" then
			SoundController.play("TagConfirm")
		end
	end)
	onRound(NetNames.ScanResult, function()
		SoundController.play("Scan")
	end)
	onRound(NetNames.ScanWarning, function()
		SoundController.play("ScanWarning")
	end)
	onRound(NetNames.EliminationNotice, function(notice)
		if notice.status == "Eliminated" and ClientState.snapshot.phase ~= "RoundEnd" then
			SoundController.play("Tagged")
		end
	end)
	remote(NetNames.ShotEffect).OnClientEvent:Connect(function(effect)
		if enabled and not ClientState.isSeeker() then
			shotPoint.WorldPosition = effect.from
			start("WorldShot", worldShot, 0)
		end
	end)
	ClientState.onChange(onSnapshot)
	RunService.Heartbeat:Connect(countdown)
end

return SoundController
