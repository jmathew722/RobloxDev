--!strict
-- Turns snapshots into words. Countdowns come from server deadlines, never from a local counter.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local NetNames = require(Shared.NetNames)
local TimeFormat = require(Shared.TimeFormat)
local Types = require(Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local HUD = require(script.Parent.Parent.UI.HUD)
local Theme = require(script.Parent.Parent.UI.Theme)
local ScanController = require(script.Parent.ScanController)
local SoundController = require(script.Parent.SoundController)
local VisionController = require(script.Parent.VisionController)
local WeaponController = require(script.Parent.WeaponController)

local HUDController = {}

local OUTCOMES: { [string]: string } =
	{ SeekerWins = "SEEKER WINS", HidersSurvive = "HIDERS SURVIVE", Aborted = "ROUND ABORTED" }
local cardUntil = 0
local noticeUntil = 0
local feedbackUntil = 0
local uiScale = 1

HUDController.ui = nil :: any

local function showCard(title: string, body: string, seconds: number)
	local ui = HUDController.ui
	ui.cardTitle.Text = title
	ui.cardBody.Text = body
	ui.card.Visible = true
	cardUntil = os.clock() + seconds
end

local function showNotice(text: string, seconds: number)
	HUDController.ui.notice.Text = text
	noticeUntil = os.clock() + seconds
end

local function resultText(summary: Types.Summary, role: string, status: string): string
	local you = "You watched this one from the lobby."
	if role == "Seeker" then
		you = `You were the Seeker and tagged {summary.tags}.`
	elseif role == "Hider" then
		you = if status == "Eliminated"
			then "You were found."
			elseif status == "Forfeited" then "You left play before the end."
			elseif summary.outcome == "Aborted" then "You were a Hider."
			else "You survived."
	end
	return `{summary.reason} {you}\n\nTagged {summary.tags}   Left {summary.forfeits}   Survived {summary.survivors}   Hunt time {TimeFormat.clock(
		summary.elapsed
	)}`
end

local function onSnapshot(new: Types.Snapshot, old: Types.Snapshot)
	local ui = HUDController.ui
	local revealed = new.phase == "HidePhase" and (old.phase ~= "HidePhase" or old.roundId ~= new.roundId)
	if revealed and new.role == "Seeker" then
		showCard(
			"YOU ARE THE SEEKER",
			`You see only white outlines. Tag all {new.hidersTotal} Hiders with your light blaster. Scan every {Config.ScanCooldownSeconds} seconds to reveal where they are. You are released when the countdown ends.`,
			8
		)
	elseif revealed and new.role == "Hider" then
		showCard(
			"YOU ARE A HIDER",
			"Get behind something solid before the Seeker is released. Survive until time runs out. When a scan goes off, move.",
			7
		)
	elseif new.phase == "HuntPhase" and old.phase == "HidePhase" and new.role ~= "None" then
		cardUntil = 0
		showNotice(
			if new.role == "Seeker" then "The hunt is on. Your scan is ready." else "The Seeker is loose.",
			4
		)
	elseif new.phase == "RoundEnd" and old.phase ~= "RoundEnd" and new.summary then
		showCard(
			OUTCOMES[new.summary.outcome],
			resultText(new.summary, new.role, new.status),
			math.max(1, new.deadline - ClientState.now())
		)
	elseif new.phase == "WaitingForPlayers" and old.phase ~= "WaitingForPlayers" then
		cardUntil = 0
	end

	local playing = new.status == "Active" and (new.phase == "HidePhase" or new.phase == "HuntPhase")
	ui.lobby.Visible = not playing and new.phase ~= "RoundEnd"
	ui.top.Visible = playing
	if playing then
		ui.settings.Visible = false
	end
	for index, pip in ui.pips do
		pip.BackgroundTransparency = if index <= new.readyCount then 0 else 0.85
	end
end

local function setMeter(meter: any, ready: string, waiting: string, nextAt: number, length: number)
	local left = nextAt - ClientState.now()
	if left > 0 then
		meter.label.Text = `{waiting} {string.format("%.1f", left)}`
		meter.label.TextColor3 = Theme.muted
		meter.fill.Size = UDim2.fromScale(math.clamp(1 - left / length, 0, 1), 1)
	else
		meter.label.Text = ready
		meter.label.TextColor3 = Theme.ivory
		meter.fill.Size = UDim2.fromScale(1, 1)
	end
end

local function render()
	local ui, s = HUDController.ui, ClientState.snapshot
	local left = s.deadline - ClientState.now()
	local clock = os.clock()

	if s.phase == "HidePhase" then
		ui.timer.Text = TimeFormat.clock(left)
		ui.count.Text = if s.role == "Seeker"
			then "until you are released"
			else "until the Seeker is released"
	elseif s.phase == "HuntPhase" then
		ui.timer.Text = TimeFormat.clock(left)
		ui.count.Text = `Hiders left: {s.hidersActive}/{s.hidersTotal}`
	end

	if s.phase == "WaitingForPlayers" then
		ui.lobbyStatus.Text = `Waiting for players: {s.readyCount} of {s.minPlayers} needed`
	elseif s.phase == "Intermission" then
		ui.lobbyStatus.Text = `Round starts in {math.max(0, math.ceil(left))} with {s.readyCount} players`
	elseif s.phase == "HuntPhase" then
		ui.lobbyStatus.Text =
			`{if s.status == "Eliminated" then "You were found" else "Round in progress"}: {TimeFormat.clock(
				left
			)}, {s.hidersActive}/{s.hidersTotal} hiding`
	else
		ui.lobbyStatus.Text = "Round in progress"
	end

	local hunting = ClientState.isHunting()
	local input = UserInputService.PreferredInput
	local touch, pad = input == Enum.PreferredInput.Touch, input == Enum.PreferredInput.Gamepad
	ui.crosshair.Visible = hunting
	ui.meters.Visible = hunting and not touch
	ui.fireButton.Visible = hunting and touch
	ui.scanButton.Visible = hunting and touch
	if hunting then
		setMeter(
			ui.shot,
			if pad then "[RT] FIRE" else "[Click] FIRE",
			"CHARGING",
			WeaponController.nextShotAt,
			Config.FireCooldownSeconds
		)
		setMeter(
			ui.scan,
			if pad then "[LB] SCAN READY" else "[Q] SCAN READY",
			"SCAN IN",
			ScanController.nextScanAt,
			Config.ScanCooldownSeconds
		)
		local wait = ScanController.nextScanAt - ClientState.now()
		ui.scanButton.Text = if wait > 0 then tostring(math.ceil(wait)) else "SCAN"
		ui.scanButton.TextTransparency = if wait > 0 then 0.4 else 0
		ui.fireButton.TextTransparency = if ClientState.now() < WeaponController.nextShotAt then 0.6 else 0
	end

	if ui.card.Visible and clock >= cardUntil then
		ui.card.Visible = false
	end
	if clock >= noticeUntil then
		ui.notice.Text = ""
	end
	if clock >= feedbackUntil then
		ui.feedback.Text = ""
	end
end

local function rescale()
	local camera = workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	local fit = math.clamp(math.min(size.X / 720, size.Y / 560), 0.62, 1.15)
	for _, scale in HUDController.ui.scales do
		scale.Scale = math.min(fit * uiScale, (size.X - 16) / 334)
	end
end

local function connectOptions()
	local ui = HUDController.ui
	local thick, large = false, false
	local buttons = ui.settingButtons
	local function refresh()
		buttons.Sound.Text = `Sound: {if SoundController.isEnabled() then "on" else "off"}`
		buttons.Lines.Text = `Seeker outlines: {if thick then "thick" else "normal"}`
		buttons.Flashes.Text = `Pulsing effects: {if Theme.reducedFlashes then "off" else "on"}`
		buttons.Size.Text = `Text and panels: {if large then "large" else "normal"}`
	end
	refresh()
	buttons.Sound.Activated:Connect(function()
		SoundController.setEnabled(not SoundController.isEnabled())
		refresh()
	end)
	ui.options.Activated:Connect(function()
		ui.settings.Visible = not ui.settings.Visible
	end)
	buttons.Lines.Activated:Connect(function()
		thick = not thick
		refresh()
		VisionController.setLineScale(if thick then 2 else 1)
	end)
	buttons.Flashes.Activated:Connect(function()
		Theme.reducedFlashes = not Theme.reducedFlashes
		refresh()
	end)
	buttons.Size.Activated:Connect(function()
		large = not large
		uiScale = if large then 1.25 else 1
		refresh()
		rescale()
	end)
end

function HUDController.init()
	local ui = HUD.build(Players.LocalPlayer:WaitForChild("PlayerGui"))
	HUDController.ui = ui
	connectOptions()
	rescale()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	WeaponController.onResult = function(result: string)
		ui.feedback.Text = if result == "Hit"
			then "TAGGED"
			elseif result == "Blocked" then "blocked"
			else "missed"
		ui.feedback.TextColor3 = if result == "Hit" then Color3.new(1, 1, 1) else Theme.muted
		feedbackUntil = os.clock() + (if result == "Hit" then 1.6 else 0.7)
	end
	remote(NetNames.ScanWarning).OnClientEvent:Connect(function(warning)
		if warning.roundId == ClientState.snapshot.roundId then
			showNotice("A scan swept the mansion. Move.", 3)
		end
	end)
	remote(NetNames.EliminationNotice).OnClientEvent:Connect(function(notice)
		if notice.roundId == ClientState.snapshot.roundId then
			if notice.status == "Eliminated" then
				showCard("YOU WERE FOUND", "The Seeker tagged you. Wait here for the next round.", 5)
			else
				showCard("YOU ARE OUT", "You left play, so this round counts as a forfeit.", 5)
			end
		end
	end)
	ClientState.onChange(onSnapshot)
	onSnapshot(ClientState.snapshot, ClientState.snapshot)
	RunService.RenderStepped:Connect(render)
end

return HUDController
