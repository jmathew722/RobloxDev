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
local LASER, SONAR = 115842676995967, 116046084124523
local CUES: { [string]: Cue } = {
	Shot = { id = LASER, volume = 0.65 },
	TagConfirm = { id = 1839884744, volume = 0.7 },
	Scan = { id = SONAR, volume = 0.6 },
	ScanWarning = { id = SONAR, volume = 0.5, speed = 0.75 },
	Countdown = { id = 136924498052589, volume = 0.3, stop = 2.9 }, -- beeps at 0, 1 and 2 s
	Release = { id = 1839895012, volume = 0.6 },
	Tagged = { id = 1837950656, volume = 0.6 },
	Win = { id = 120558599391303, volume = 0.5 },
	Lose = { id = 1837950639, volume = 0.6 },
}
-- Background music: quiet in the lobby, up a little while hiding, full during the hunt, silent for the result.
-- Kept low so nearby footsteps still come through.
local MUSIC = 1839857793
local MUSIC_LOBBY, MUSIC_HIDE, MUSIC_HUNT = 0.1, 0.16, 0.26
local COUNTDOWN_SECONDS = 3
local SHOT_FALLOFF = { [0] = 1, [15] = 0.8, [50] = 0.3, [110] = 0 }

local players: { [string]: AudioPlayer } = {}
local master: AudioFader
local music: AudioPlayer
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
	local level = MUSIC_LOBBY
	if playing then
		level = if new.phase == "HuntPhase" then MUSIC_HUNT else MUSIC_HIDE
	elseif new.phase == "RoundEnd" then
		level = 0
	end
	TweenService:Create(music, TweenInfo.new(0.8), { Volume = level }):Play()
	if new.phase == old.phase then
		return
	end
	players.Countdown:Stop()
	if new.phase == "HuntPhase" and playing then
		SoundController.play("Release")
		music.TimePosition = 0 -- the hunt opens on the start of the track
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

	music = newPlayer("Music", MUSIC, MUSIC_LOBBY)
	music.Looping = true
	music.LoopRegion = NumberRange.new(2, 248) -- skips the ending
	music.Parent = folder
	wire(music, master)
	music:Play()

	shotPoint = Instance.new("Attachment")
	shotPoint.Name = "ShotSound"
	shotPoint.Parent = workspace:WaitForChild("Terrain")
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation(SHOT_FALLOFF)
	emitter.Parent = shotPoint
	worldShot = newPlayer("WorldShot", LASER, 0.8)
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
