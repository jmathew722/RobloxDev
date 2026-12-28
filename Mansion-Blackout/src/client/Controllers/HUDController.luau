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
local EffectsController = require(script.Parent.EffectsController)
local ScanController = require(script.Parent.ScanController)
local SpectatorController = require(script.Parent.SpectatorController)
local SoundController = require(script.Parent.SoundController)
local VisionController = require(script.Parent.VisionController)
local WeaponController = require(script.Parent.WeaponController)

local HUDController = {}

local OUTCOMES: { [string]: string } = {
	SeekerWins = "HUNTER WINS",
	HidersSurvive = "HIDERS SURVIVE",
	NoContest = "NO CONTEST",
	Aborted = "ROUND ABORTED",
}
local cardUntil = 0
local noticeUntil = 0
local feedbackUntil = 0
local uiScale = 1
local wasUnlocked: boolean? = nil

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
	local me = tostring(Players.LocalPlayer.UserId)
	local you = "You watched this one from the lobby."
	if role == "Seeker" then
		you = `You were the Hunter and tagged {summary.tags}.`
	elseif role == "Hider" then
		you = if status == "Eliminated"
			then "You were found."
			elseif status == "Forfeited" then "You left play before the end."
			elseif summary.outcome == "Aborted" then "You were a Hider."
			else "You survived."
	end
	local reward = ""
	if role ~= "None" then
		reward = if summary.winners[me] then "\n+1 WIN" else "\nNo win this round."
	end
	return `{summary.reason} {you}\n\nTagged {summary.tags}   Forfeited {summary.forfeits}   Survived {summary.survivors}   Hunt time {TimeFormat.clock(
		summary.elapsed
	)}{reward}`
end

local function onSnapshot(new: Types.Snapshot, old: Types.Snapshot)
	local ui = HUDController.ui
	local revealed = new.phase == "HidePhase" and (old.phase ~= "HidePhase" or old.roundId ~= new.roundId)
	if revealed and new.role == "Seeker" then
		local weapon = if new.weapon == "Scythe"
			then "Slash with your Scythe, and sweep a whole room with E, RB or SWEEP."
			else "Hold to fire your light blaster."
		showCard(
			"YOU ARE THE HUNTER",
			`You see only white outlines. Tag all {new.hidersTotal} Hiders. {weapon} Scan every {Config.ScanCooldownSeconds} seconds to reveal them. You are released when the countdown ends.`,
			9
		)
	elseif revealed and new.role == "Hider" then
		showCard(
			"YOU ARE A HIDER",
			"Get behind something solid before the Hunter is released. Survive until time runs out. Stay out of the Hunter's circle, and move when a scan goes off.",
			8
		)
	elseif new.phase == "HuntPhase" and old.phase == "HidePhase" and new.role ~= "None" then
		cardUntil = 0
		showNotice(
			if new.role == "Seeker" then "The hunt is on. Your scan is ready." else "The Hunter is loose.",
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
	local spectating = ClientState.spectating
	ui.lobby.Visible = not playing and not spectating and new.phase ~= "RoundEnd"
	ui.top.Visible = playing or spectating ~= nil
	ui.watch.Visible = spectating ~= nil
	if spectating then
		local who = if spectating.role == "Seeker" then "Hunter" else "Hider"
		ui.watching.Text = `Watching {spectating.name} ({who})`
	end
	if playing or spectating then
		ui.settings.Visible = false
	end
	ui.spectate.Visible = not playing and (new.phase == "HidePhase" or new.phase == "HuntPhase")
	for index, pip in ui.pips do
		pip.BackgroundTransparency = if index <= new.readyCount then 0 else 0.85
	end

	local profile = ClientState.profile
	local free = not (playing or new.phase == "AssignRoles")
	if profile.state == "Ready" then
		ui.wins.Text = `Lifetime wins: {profile.wins}{if profile.saving then "   saving..." else "   saved"}`
	elseif profile.state == "Loading" then
		ui.wins.Text = "Loading your wins..."
	else
		ui.wins.Text = "Your wins can't be loaded. Retrying..."
	end
	local needed = Config.ScytheUnlockWins
	ui.gun.Text =
		`LIGHT BLASTER\nHold to fire\n{if profile.weapon == "Gun" then "EQUIPPED" else "Tap to equip"}`
	ui.scythe.Text = `SCYTHE (free)\nSlash and room sweep\n{if profile.weapon == "Scythe"
		then "EQUIPPED"
		elseif profile.unlocked then "Tap to equip"
		else `Locked: {math.min(profile.wins, needed)}/{needed} wins`}`
	ui.scythe.TextTransparency = if profile.unlocked then 0 else 0.45
	ui.gun.BackgroundColor3 = if profile.weapon == "Gun" then Theme.blue:Lerp(Theme.ink, 0.6) else Theme.panel
	ui.scythe.BackgroundColor3 = if profile.weapon == "Scythe"
		then Theme.blue:Lerp(Theme.ink, 0.6)
		else Theme.panel
	ui.gun.Active, ui.scythe.Active = free, free and profile.unlocked
end

local function onProfile(profile: Types.Profile)
	ClientState.profile = profile
	if profile.state == "Ready" then
		if wasUnlocked == false and profile.unlocked then
			showNotice("Scythe unlocked. Choose it in the lobby.", 6)
		end
		wasUnlocked = profile.unlocked
	end
	onSnapshot(ClientState.snapshot, ClientState.snapshot)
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
		ui.timer.TextColor3 = Theme.ivory
		ui.count.Text = if s.role == "Seeker"
			then "until you are released"
			else "until the Hunter is released"
	elseif s.phase == "HuntPhase" then
		ui.timer.Text = TimeFormat.clock(left)
		ui.timer.TextColor3 = if left <= 60 then Color3.fromRGB(255, 150, 130) else Theme.ivory
		ui.count.Text = `Hiders left: {s.hidersActive}/{s.hidersTotal}`
	end

	if s.phase == "WaitingForPlayers" then
		ui.lobbyStatus.Text = `Waiting for players: {s.readyCount} / {s.minPlayers} needed`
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
	local scythe = s.weapon == "Scythe"
	local input = UserInputService.PreferredInput
	local touch, pad = input == Enum.PreferredInput.Touch, input == Enum.PreferredInput.Gamepad
	ui.crosshair.Visible = hunting
	ui.meters.Visible = hunting and not touch
	ui.fireButton.Visible = hunting and touch
	ui.scanButton.Visible = hunting and touch
	ui.sweepButton.Visible = hunting and touch and scythe
	ui.sweep.box.Visible = scythe
	if hunting then
		if scythe then
			setMeter(
				ui.attack,
				if pad then "[RT] SLASH" else "[Click] SLASH",
				"RECOVERING",
				WeaponController.nextMeleeAt,
				Config.MeleeCooldownSeconds
			)
			setMeter(
				ui.sweep,
				if pad then "[RB] SWEEP ROOM" else "[E] SWEEP ROOM",
				"SWEEP IN",
				WeaponController.nextSweepAt,
				Config.SweepCooldownSeconds
			)
		else
			setMeter(
				ui.attack,
				if pad then "[RT] FIRE" else "[Hold click] FIRE",
				"CHARGING",
				WeaponController.nextShotAt,
				Config.GunCooldownSeconds
			)
		end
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
		local sweepWait = WeaponController.nextSweepAt - ClientState.now()
		ui.sweepButton.Text = if sweepWait > 0 then tostring(math.ceil(sweepWait)) else "SWEEP"
		ui.sweepButton.TextTransparency = if sweepWait > 0 then 0.4 else 0
		ui.fireButton.Text = if scythe then "SLASH" else "FIRE"
	end

	-- The circle.
	local tier = EffectsController.tier()
	local sweeping = clock < EffectsController.warningUntil
	if sweeping then
		ui.alert.Text = "ROOM SWEEP: GET OUT OF THIS ROOM"
		ui.alert.TextColor3 = Color3.fromRGB(255, 110, 110)
	elseif tier > 0 and s.role == "Seeker" then
		ui.alert.Text = "SOMEONE IS NEAR"
		ui.alert.TextColor3 = Color3.new(1, 1, 1)
	elseif tier > 0 then
		ui.alert.Text = if tier >= 2 then "THE HUNTER IS CLOSE" else "THE HUNTER IS NEAR"
		ui.alert.TextColor3 = Color3.fromRGB(255, 140, 140)
	else
		ui.alert.Text = ""
	end
	local edge = 1
	if s.role == "Hider" and (tier > 0 or sweeping) then
		local pulse = if Theme.reducedFlashes then 0 else math.sin(clock * 6) * 0.1
		edge = (if tier >= 2 or sweeping then 0.45 else 0.68) + pulse
	end
	ui.dangerStroke.Transparency = edge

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
		scale.Scale = math.min(fit * uiScale, (size.X - 16) / 344)
	end
end

local function connectOptions()
	local ui = HUDController.ui
	local thick, large = false, false
	local buttons = ui.settingButtons
	local function refresh()
		buttons.Sound.Text = `Sound: {if SoundController.isEnabled() then "on" else "off"}`
		buttons.Lines.Text = `Hunter outlines: {if thick then "thick" else "normal"}`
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

	local FEEDBACK = {
		Hit = "TAGGED",
		Miss = "missed",
		Windup = "sweeping...",
		Empty = "the room is empty",
		NoRoom = "Enter a room to sweep",
		Cancelled = "sweep cancelled",
	}
	WeaponController.onResult = function(data: Types.AttackFeedback)
		ui.feedback.Text = if data.attack == "RoomSweep" and data.result == "Hit"
			then `SWEPT {data.tagged}`
			else (FEEDBACK :: any)[data.result]
		ui.feedback.TextColor3 = if data.result == "Hit" then Color3.new(1, 1, 1) else Theme.muted
		feedbackUntil = os.clock() + (if data.result == "Hit" or data.result == "NoRoom" then 1.6 else 0.7)
	end
	ui.gun.Activated:Connect(function()
		remote(NetNames.RequestWeapon):FireServer("Gun")
	end)
	ui.scythe.Activated:Connect(function()
		remote(NetNames.RequestWeapon):FireServer("Scythe")
	end)
	ui.spectate.Activated:Connect(function()
		SpectatorController.request(0)
	end)
	ui.previous.Activated:Connect(function()
		SpectatorController.request(-1)
	end)
	ui.next.Activated:Connect(function()
		SpectatorController.request(1)
	end)
	ui.leave.Activated:Connect(function()
		SpectatorController.request(2)
	end)
	remote(NetNames.ProfileSnapshot).OnClientEvent:Connect(onProfile)
	remote(NetNames.ScanWarning).OnClientEvent:Connect(function(warning)
		if warning.roundId == ClientState.snapshot.roundId then
			showNotice("A scan swept the mansion. Move.", 3)
		end
	end)
	remote(NetNames.EliminationNotice).OnClientEvent:Connect(function(notice)
		if notice.roundId == ClientState.snapshot.roundId then
			if notice.status == "Eliminated" then
				showCard("YOU WERE FOUND", "The Hunter tagged you. You can watch the rest of the round.", 3)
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
