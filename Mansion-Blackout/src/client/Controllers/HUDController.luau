--!strict
-- Turns snapshots into words. Countdowns come from server deadlines, never from a local counter.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local ActorRules = require(Shared.ActorRules)
local Catalog = require(Shared.Catalog)
local Config = require(Shared.Config)
local NetNames = require(Shared.NetNames)
local RewardRules = require(Shared.RewardRules)
local StatsRules = require(Shared.StatsRules)
local TimeFormat = require(Shared.TimeFormat)
local Types = require(Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local HUD = require(script.Parent.Parent.UI.HUD)
local Theme = require(script.Parent.Parent.UI.Theme)
local AbilityController = require(script.Parent.AbilityController)
local EffectsController = require(script.Parent.EffectsController)
local ScanController = require(script.Parent.ScanController)
local SpectatorController = require(script.Parent.SpectatorController)
local SoundController = require(script.Parent.SoundController)
local VisionController = require(script.Parent.VisionController)
local WeaponController = require(script.Parent.WeaponController)

local HUDController = {}

local OUTCOMES: { [string]: string } = {
	SeekerWins = "BEAST WINS",
	HidersSurvive = "HIDERS SURVIVE",
	NoContest = "NO CONTEST",
	Aborted = "ROUND ABORTED",
}
local cardUntil = 0
local noticeUntil = 0
local feedbackUntil = 0
local uiScale = 1
local collapsed = false -- the one Hide UI switch
local menu: string? = nil -- the one open drop-down
local storeTab = "weapon"
local knownWins: number? = nil -- lifetime wins last seen, to announce new unlocks once
local buying = false
local wanted = "" -- the item the open question is about
local reward: Types.RoundReward? = nil -- what the server last said was saved
local resultsFor = "" -- the round whose results card is up
local adminToken: string? = nil

HUDController.ui = nil :: any

local function showCard(title: string, body: string, seconds: number)
	local ui = HUDController.ui
	resultsFor = ""
	ui.cardTitle.Text = title
	ui.cardTitle.TextColor3 = Theme.ivory
	ui.cardBody.Text = body
	ui.card.Visible = true
	cardUntil = os.clock() + seconds
end

local function showNotice(text: string, seconds: number)
	HUDController.ui.notice.Text = text
	noticeUntil = os.clock() + seconds
end

local function myKey(): string
	return ActorRules.humanKey(Players.LocalPlayer.UserId)
end

local function rewardText(summary: Types.Summary, role: string): string
	if role == "None" then
		return ""
	end
	local amount = summary.winners[myKey()]
	if summary.mode == "Practice" then
		return if amount
			then "You won this practice round. Practice wins are not saved."
			else "Practice round: nothing is saved."
	elseif not amount then
		return "No win this round."
	end
	local saved = reward
	local wins = `+{amount} lifetime {if amount == 1 then "win" else "wins"}`
	if not saved or saved.roundId ~= ClientState.snapshot.roundId then
		return `{wins}. Saving your reward...`
	elseif saved.skin then
		return `{wins} • the skin replaces this round's trophies`
	end
	local text = `{wins} • +{saved.trophies} {if saved.trophies == 1 then "trophy" else "trophies"}`
	if saved.candidate ~= "Trophies" then
		text ..= `\nRare drop: {saved.candidate} Beast. You already own it, so you got trophies.`
	end
	return text
end

local function resultText(summary: Types.Summary, role: string, status: string): string
	local you = "You watched this one from the lobby."
	if role == "Seeker" then
		you = `You were the Beast and tagged {summary.tags}.`
	elseif role == "Hider" then
		you = if status == "Eliminated"
			then "You were found."
			elseif status == "Forfeited" then "You left play before the end."
			elseif summary.outcome == "Aborted" then "You were a Hider."
			else "You survived."
	end
	return `{summary.reason} {you}\nTagged {summary.tags}   Forfeited {summary.forfeits}   Survived {summary.survivors}   Hunt time {TimeFormat.clock(
		summary.elapsed
	)}\n{rewardText(summary, role)}`
end

local WEAPON_HELP: { [string]: string } = {
	Gun = "Hold to fire your light blaster.",
	Scythe = "Dash through Hiders with your Scythe, and sweep a whole room with E, RB or SWEEP.",
	Fist = "Your fists need no button: touch a Hider to tag them.",
	Flamethrower = "Hold for 3 seconds to light the flame, and keep holding to burn. Then it recharges.",
}

local ABILITY_HELP = "Wallbreaker (R, Y or BREAK) smashes inner walls for 5 seconds."
local FREEZE_HELP = "Hiders who enter your circle freeze for 2 seconds."

local function infoText(s: Types.Snapshot): string
	local lines = {}
	if s.mode == "Practice" then
		table.insert(lines, "Practice round: wins are not saved.")
	end
	if s.role == "Seeker" and not ClientState.spectating then
		table.insert(lines, "You are the BEAST. Tag every Hider.")
		for _, slot in Catalog.slots do
			local item = Catalog.find(slot, (s.loadout :: any)[slot])
			if item then
				table.insert(lines, `{(Catalog.titles :: any)[slot]}: {item.name}`)
			end
		end
		table.insert(lines, WEAPON_HELP[s.loadout.weapon])
		if s.loadout.circle == "Freeze" then
			table.insert(lines, FREEZE_HELP)
		end
		if s.loadout.ability == "Wallbreaker" then
			table.insert(lines, ABILITY_HELP)
		end
	elseif s.role == "Hider" and s.status == "Active" then
		table.insert(lines, "You are a HIDER. Survive until time runs out.")
		table.insert(lines, "Stay behind something solid and out of the Beast's circle.")
		table.insert(lines, "The Beast can scan every 20 seconds: move after each one.")
	else
		table.insert(lines, "You are watching. The next round starts by itself.")
	end
	return table.concat(lines, "\n")
end

local PREVIEW = "MAX PREVIEW ACTIVE • ALL ITEMS • STATS 5/5 • PRACTICE / no saved rewards"

-- Shows and hides whole panels. Everything that decides this lives here.
local function layout()
	local ui, s = HUDController.ui, ClientState.snapshot
	local playing = s.status == "Active" and (s.phase == "HidePhase" or s.phase == "HuntPhase")
	local inRound = playing or ClientState.spectating ~= nil
	local lobby = not inRound and s.phase ~= "RoundEnd"
	if collapsed or (menu == "Info" and not inRound) or (menu ~= "Info" and not lobby) then
		menu = nil
	end
	ui.top.Visible = inRound
	ui.watch.Visible = ClientState.spectating ~= nil and not collapsed
	ui.bar.Visible = lobby and not collapsed
	ui.status.Size = UDim2.fromOffset(
		HUD.BarSize.X - 4,
		HUD.StatusHeight + (if ClientState.profile.owned.preview then 18 else 0)
	)
	ui.status.Visible = ui.bar.Visible and menu == nil and adminToken == nil
	ui.info.Visible = inRound and not collapsed
	local open = if menu then ui.menus[menu] else nil
	for _, panel in ui.menus do
		panel.Visible = panel == open
	end
	if not ui.store.panel.Visible then
		ui.store.confirm.Visible = false
	end
	-- An arrow on every menu says it opens; the open one is lit and its arrow turns over.
	local function header(button: TextButton, name: string, text: string)
		button.Text = `{text} {if menu == name then "▲" else "▼"}`
		button.BackgroundColor3 = if menu == name then Theme.blue:Lerp(Theme.ink, 0.45) else Theme.panel
	end
	for name, button in ui.menuButtons do
		header(button, name, if name == "Bots" and s.bots > 0 then `Bots: {s.bots}` else name)
	end
	header(ui.info, "Info", "Info")
	ui.infoText.Text = infoText(s)
	ui.hide.Text = if collapsed then "Show UI" else "Hide UI"
end

function HUDController.toggle()
	if UserInputService:GetFocusedTextBox() then
		return -- typing an H is not a request to hide everything
	end
	collapsed = not collapsed
	layout()
end

-- Opens one drop-down (closing any other); the same name again, or nil, closes it.
function HUDController.openMenu(name: string?)
	menu = if name == menu then nil else name
	HUDController.ui.store.confirm.Visible = false
	if menu == "Shop" then
		storeTab = "skin"
	elseif menu == "Loadout" then
		storeTab = "weapon"
	end
	layout()
	HUDController.refreshStore()
end

-- What each item card says, from the server's view of what is owned and equipped.
function HUDController.refreshStore()
	local ui, profile = HUDController.ui, ClientState.profile
	local store = ui.store
	store.money.Text = if profile.owned.preview
		then "Developer Preview"
		elseif
			profile.state == "Ready"
		then `Lifetime wins: {profile.lifetimeWins}\nTrophies: {profile.trophies}{if profile.saving
			then " (saving)"
			else ""}`
		elseif profile.state == "Loading" then "Loading your wins..."
		else "Your wins can't be loaded.\nPractice only."
	for slot, tab in store.tabs do
		tab.Visible = menu ~= "Shop"
		tab.BackgroundColor3 = if slot == storeTab then Theme.blue:Lerp(Theme.ink, 0.5) else Theme.panel
	end
	store.heading.Visible = menu == "Shop"
	for _, card in store.cards do
		card.frame.Visible = card.slot == storeTab
		local item: Catalog.Item = card.item
		local owned = Catalog.isOwned(card.slot, item.id, profile.owned)
		local equipped = (profile.loadout :: any)[card.slot] == item.id
		local state, action, enabled = "", "", true
		if equipped then
			state, action, enabled = "", "EQUIPPED", false
		elseif owned then
			state, action = if item.wins or item.trophies or item.pass then "Unlocked" else "Free", "Equip"
		elseif item.wins then
			state = `Free at {item.wins} lifetime wins`
			action, enabled = `Locked: {math.min(profile.lifetimeWins, item.wins)}/{item.wins}`, false
		elseif item.trophies then
			local short = profile.trophies < item.trophies
			state = `{item.trophies} trophies, once`
			enabled = profile.state == "Ready" and not short and not buying
			action = if buying
				then "Working..."
				elseif short then `{profile.trophies}/{item.trophies} trophies`
				else "Unlock"
		elseif item.pass then
			local pass = profile.passes[item.id]
			state = `Earnable free after qualifying wins: {(RewardRules.chances :: any)[item.id]}`
			if pass and pass.status == "NotOwned" and pass.price then
				action = `Buy: {pass.price} Robux`
			elseif pass and pass.status == "Unknown" then
				action = "Check game pass"
			else
				action, enabled = "Pass unavailable", false
			end
		end
		card.state.Text = state
		card.button.Text = action
		card.button.Active, card.button.AutoButtonColor = enabled, enabled
		card.button.TextTransparency = if enabled or equipped then 0 else 0.4
		card.button.BackgroundColor3 = if equipped then Theme.blue:Lerp(Theme.ink, 0.5) else Theme.panel
		card.enabled = enabled
	end

	local stats: StatsRules.Stats = if profile.owned.preview then StatsRules.max() else profile.stats
	local panel = ui.stats
	panel.balance.Text = if profile.owned.preview
		then "PREVIEW 5/5: every stat is at its highest. Nothing is spent or saved."
		elseif profile.state ~= "Ready" then store.money.Text
		else `Trophies: {profile.trophies}    Lifetime wins: {profile.lifetimeWins}\n{if StatsRules.remaining(
				stats
			) == 0
			then "Everything is at its highest."
			else `{StatsRules.remaining(stats)} trophies left to reach the highest of everything.`}`
	for kind, row in panel.rows do
		local level = (stats :: any)[kind]
		for step, segment in row.segments do
			segment.BackgroundColor3 = if step <= level then Theme.brass else Theme.empty
		end
		row.level.Text = `{level}/{StatsRules.MAX}`
		local short = profile.trophies < StatsRules.COST
		local text, on = `+1  ({StatsRules.COST} trophies)`, false
		if profile.owned.preview then
			text = "PREVIEW"
		elseif profile.state ~= "Ready" then
			text = "Unavailable"
		elseif level >= StatsRules.MAX then
			text = "MAX"
		elseif buying then
			text = "Saving..."
		elseif short then
			text = `{profile.trophies}/{StatsRules.COST} trophies`
		else
			on = true
		end
		row.button.Text = text
		row.button.Active, row.button.AutoButtonColor = on, on
		row.button.TextTransparency = if on then 0 else 0.4
	end
end

-- An answer always comes; the timer only stops a lost one locking every button.
local function spend(name: string, ...: any)
	if buying then
		return
	end
	buying = true
	HUDController.refreshStore()
	remote(name):FireServer(...)
	task.delay(15, function()
		buying = false
		HUDController.refreshStore()
	end)
end

local function pressCard(card: any)
	if not card.enabled then
		return
	end
	local item: Catalog.Item, profile = card.item, ClientState.profile
	if Catalog.isOwned(card.slot, item.id, profile.owned) then
		remote(NetNames.RequestLoadout):FireServer(card.slot, item.id)
	elseif item.trophies then
		local store = HUDController.ui.store
		wanted = item.id
		store.question.Text =
			`Unlock {item.name} for {item.trophies} trophies?\nYou have {profile.trophies}. Your lifetime wins and free unlocks do not change.`
		store.confirm.Visible = true
	elseif item.pass then
		local pass = profile.passes[item.id]
		remote(NetNames.RequestPass):FireServer(
			item.id,
			if pass and pass.status == "NotOwned" then "Buy" else "Refresh"
		)
	end
end

local function showResults(new: Types.Snapshot)
	local summary = new.summary :: Types.Summary
	local function card()
		local saved = reward
		local skin = if saved and saved.roundId == new.roundId then saved.skin else nil
		showCard(
			if skin then `{string.upper(skin)} BEAST UNLOCKED` else OUTCOMES[summary.outcome],
			resultText(summary, new.role, new.status),
			math.max(1, new.deadline - ClientState.now())
		)
		resultsFor = new.roundId
		if skin then
			HUDController.ui.cardTitle.TextColor3 = if skin == "Ice" then Theme.ice else Theme.electric
		end
	end
	if not summary.wheel then
		card()
		return
	end
	cardUntil = 0
	local wheel = HUDController.ui.wheel
	local mine = summary.winners[myKey()]
	local prize = if mine and summary.mode ~= "Practice"
		then `+{mine} lifetime {if mine == 1 then "win" else "wins"}`
		else "Winners this round get this many wins."
	wheel.spin(summary.multiplier, prize, Theme.reducedFlashes, function()
		task.delay(2.2, function()
			wheel.hide()
			if ClientState.snapshot.phase == "RoundEnd" and ClientState.snapshot.roundId == new.roundId then
				card()
			end
		end)
	end)
end

local function onReward(saved: Types.RoundReward)
	reward = saved
	local s = ClientState.snapshot
	if s.phase == "RoundEnd" and s.roundId == saved.roundId then
		-- With the wheel still turning, the card that follows it will say this.
		if resultsFor == saved.roundId and s.summary then
			local wheel = s.summary.wheel
			s = table.clone(s)
			s.summary = table.clone(s.summary)
			s.summary.wheel = false
			showResults(s)
			s.summary.wheel = wheel
		end
	elseif saved.skin then
		showNotice(`{saved.skin} Beast unlocked by a rare drop. Equip it under Loadout.`, 8)
	else
		showNotice(`Last round saved: +{saved.wins} wins, +{saved.trophies} trophies.`, 5)
	end
end

local function onSnapshot(new: Types.Snapshot, old: Types.Snapshot)
	local ui = HUDController.ui
	local practice = if new.mode == "Practice" then "Practice: wins are not saved.\n" else ""
	local revealed = new.phase == "HidePhase" and (old.phase ~= "HidePhase" or old.roundId ~= new.roundId)
	if revealed and new.role == "Seeker" then
		showCard(
			"YOU ARE THE BEAST",
			`{practice}Tag all {new.hidersTotal} Hiders. {WEAPON_HELP[new.loadout.weapon]}`,
			6
		)
	elseif revealed and new.role == "Hider" then
		showCard(
			"YOU ARE A HIDER",
			practice
				.. "Get behind something solid. Stay out of the Beast's circle, and move after each scan.",
			6
		)
	elseif new.phase == "HuntPhase" and old.phase == "HidePhase" and new.role ~= "None" then
		cardUntil = 0
		showNotice(
			if new.role == "Seeker" then "The hunt is on. Your scan is ready." else "The Beast is loose.",
			4
		)
	elseif new.phase == "RoundEnd" and old.phase ~= "RoundEnd" and new.summary then
		showResults(new)
	elseif new.phase == "WaitingForPlayers" and old.phase ~= "WaitingForPlayers" then
		cardUntil = 0
		ui.wheel.hide()
	end

	local spectating = ClientState.spectating
	if spectating then
		local who = if spectating.role == "Seeker" then "Beast" else "Hider"
		ui.watching.Text = `Watching {spectating.name} ({who})`
	end
	local live = new.phase == "HidePhase" or new.phase == "HuntPhase"
	local waiting = new.phase == "WaitingForPlayers" or new.phase == "Intermission"
	local function dim(button: TextButton, on: boolean)
		button.TextTransparency = if on then 0 else 0.5
	end
	dim(ui.watchButton, live)
	ui.spectateText.Text = if live
		then `A round is on: {new.hidersActive} of {new.hidersTotal} Hiders left. Follow the Beast or any Hider.`
		else "No active round. You can watch as soon as one starts."
	dim(ui.addBot, waiting and new.humans + new.bots < new.maxPlayers)
	dim(ui.removeBot, waiting and new.bots > 0)
	local choice = waiting and new.humans == 1 and new.bots > 0
	dim(ui.roleButton, choice)
	ui.roleButton.Text = if not choice
		then "Play as: random (choose when alone with bots)"
		else `Play as: {if new.rolePreference == "Beast"
			then "the Beast"
			elseif new.rolePreference == "Hider" then "a Hider"
			else "random"}  (tap to change)`
	ui.botsText.Text =
		`Humans {new.humans} + Bots {new.bots} = {new.humans + new.bots}/{new.maxPlayers}\nRounds need {new.minPlayers}. Rounds with bots are practice: wins are not saved.`
	layout()
	HUDController.refreshStore()
end

local function onProfile(profile: Types.Profile)
	ClientState.profile = profile
	if profile.state == "Ready" then
		if knownWins and profile.lifetimeWins > knownWins then
			local names = {}
			for _, item in Catalog.unlockedBetween(knownWins, profile.lifetimeWins) do
				table.insert(names, item.name)
			end
			if #names > 0 then
				showNotice(`Unlocked: {table.concat(names, ", ")}. Equip it under Loadout.`, 7)
			end
		end
		knownWins = profile.lifetimeWins
	end
	onSnapshot(ClientState.snapshot, ClientState.snapshot)
end

-- One dock chip: ready in white, recharging in grey with the seconds left.
local function setMeter(meter: any, ready: string, waiting: string, nextAt: number, length: number)
	local left = nextAt - ClientState.now()
	if left > 0 then
		meter.label.Text = `{waiting} {string.format(if left < 1 then "%.1f" else "%.0f", left)}`
		meter.label.TextColor3 = Theme.muted
		meter.fill.Size = UDim2.new(math.clamp(1 - left / length, 0, 1), 0, 0, 2)
	else
		meter.label.Text = ready
		meter.label.TextColor3 = Theme.ivory
		meter.fill.Size = UDim2.new(1, 0, 0, 2)
	end
end

local function setButton(button: TextButton, name: string, nextAt: number)
	local wait = nextAt - ClientState.now()
	button.Text = if wait > 0 then tostring(math.ceil(wait)) else name
	button.TextTransparency = if wait > 0 then 0.4 else 0
end

local function render()
	local ui, s = HUDController.ui, ClientState.snapshot
	local serverNow = ClientState.now()
	local left = s.deadline - serverNow
	local clock = os.clock()

	ui.timer.Text = TimeFormat.clock(left)
	ui.timer.TextColor3 = if s.phase == "HuntPhase" and left <= 60
		then Color3.fromRGB(255, 150, 130)
		else Theme.ivory
	ui.count.Text = if s.phase == "HidePhase"
		then (if s.role == "Seeker" then "until your release" else "until the Beast is out")
		else `Hiders {s.hidersActive}/{s.hidersTotal}`

	if s.phase == "WaitingForPlayers" then
		ui.status.Text = `Waiting for players: {s.readyCount} of {s.minPlayers}. Add bots to start now.`
	elseif s.phase == "Intermission" then
		ui.status.Text = `Round starts in {math.max(0, math.ceil(left))} with {s.readyCount} players{if s.mode
				== "Practice"
			then ". Practice: wins not saved"
			else ""}`
	elseif s.phase == "HuntPhase" then
		ui.status.Text =
			`{if s.status == "Eliminated" then "You were found" else "Round in progress"}: {TimeFormat.clock(
				left
			)}, {s.hidersActive}/{s.hidersTotal} hiding`
	else
		ui.status.Text = "Round in progress"
	end
	if ClientState.profile.owned.preview then
		ui.status.Text = `{PREVIEW}\n{ui.status.Text}`
	end

	-- Panels hang under the row that opened them; messages sit under whatever is open.
	local scale = ui.scales[1].Scale
	local below = 8 + HUD.BarSize.Y * scale
	ui.status.Position = UDim2.new(0.5, 0, 0, below)
	for name, panel in ui.menus do
		panel.Position = if name == "Info"
			then UDim2.new(1, -6, 0, 8 + 46 * scale)
			else UDim2.new(0.5, 0, 0, below)
	end
	ui.info.Position = UDim2.new(1, -12 - 66 * scale, 0, 4)
	local under = if ui.top.Visible then 10 + HUD.DockHeight * scale else 6
	if ui.status.Visible then
		under = below + (ui.status.Size.Y.Offset + 6) * scale
	elseif menu and menu ~= "Info" then
		under = below + (ui.menus[menu].Size.Y.Offset + 4) * scale
	end
	local noticeY = math.min(under, ui.gui.AbsoluteSize.Y - 32)
	ui.notice.Position = UDim2.new(0.5, 0, 0, noticeY)
	ui.notice.Visible = clock < noticeUntil
	ui.alert.Position = UDim2.new(0.5, 0, 0, noticeY + 32)

	ui.card.Position =
		UDim2.new(0.5, 0, 0, if ui.top.Visible then 10 + HUD.DockHeight * scale else 60 * scale)

	local hunting = ClientState.isHunting()
	local weapon, breaker = s.loadout.weapon, s.loadout.ability == "Wallbreaker"
	local input = UserInputService.PreferredInput
	local touch, pad = input == Enum.PreferredInput.Touch, input == Enum.PreferredInput.Gamepad
	local function key(keyboard: string, gamepad: string): string
		return if touch then "" elseif pad then `[{gamepad}] ` else `[{keyboard}] `
	end
	local chips = hunting and not collapsed
	ui.crosshair.Visible = hunting and weapon ~= "Fist"
	ui.fireButton.Visible = hunting and touch and weapon ~= "Fist"
	ui.scanButton.Visible = hunting and touch
	ui.sweepButton.Visible = hunting and touch and weapon == "Scythe"
	ui.abilityButton.Visible = hunting and touch and breaker
	-- On touch the round buttons already count down, so the dock stays short.
	ui.attack.box.Visible = chips and (not touch or weapon == "Fist")
	ui.sweep.box.Visible = chips and not touch and weapon == "Scythe"
	ui.scan.box.Visible = chips and not touch
	ui.ability.box.Visible = chips and breaker
	if hunting then
		if weapon == "Flamethrower" then
			ui.attack.label.Text = if touch then "" else `{key("Hold click", "RT")}FLAME`
			ui.attack.label.TextColor3 = Theme.ivory
			ui.attack.fill.Size = UDim2.new(1, 0, 0, 2)
		elseif weapon == "Fist" then
			ui.attack.label.Text = "FIST • Contact tags"
			ui.attack.label.TextColor3 = Theme.ivory
			ui.attack.fill.Size = UDim2.new(1, 0, 0, 2)
		elseif weapon == "Scythe" then
			setMeter(
				ui.attack,
				key("Click", "RT") .. "DASH",
				"DASH",
				WeaponController.nextDashAt,
				Config.DashCooldownSeconds
			)
			setMeter(
				ui.sweep,
				key("E", "RB") .. "SWEEP",
				"SWEEP",
				WeaponController.nextSweepAt,
				Config.SweepCooldownSeconds
			)
		else
			setMeter(
				ui.attack,
				key("Hold click", "RT") .. "FIRE",
				"FIRE",
				WeaponController.nextShotAt,
				Config.GunCooldownSeconds
			)
		end
		setMeter(
			ui.scan,
			key("Q", "LB") .. "SCAN",
			"SCAN",
			ScanController.nextScanAt,
			Config.ScanCooldownSeconds
		)
		local breaking = AbilityController.activeUntil - serverNow
		if breaking > 0 then
			ui.ability.label.Text = if AbilityController.broken >= AbilityController.limit
				then "BREAK LIMIT REACHED"
				else `BREAKING {string.format("%.1f", breaking)}  {AbilityController.broken}/{AbilityController.limit}`
			ui.ability.label.TextColor3 = Theme.brass
			ui.ability.fill.Size = UDim2.new(math.clamp(breaking / Config.WallbreakerSeconds, 0, 1), 0, 0, 2)
			ui.abilityButton.Text = string.format("%.1f", breaking)
			ui.abilityButton.TextTransparency = 0
		else
			setMeter(
				ui.ability,
				key("R", "Y") .. "BREAK",
				"BREAK",
				AbilityController.nextAt,
				Config.WallbreakerCooldownSeconds
			)
			setButton(ui.abilityButton, "BREAK", AbilityController.nextAt)
		end
		setButton(ui.scanButton, "SCAN", ScanController.nextScanAt)
		setButton(ui.sweepButton, "SWEEP", WeaponController.nextSweepAt)
		if weapon == "Scythe" then
			setButton(ui.fireButton, "DASH", WeaponController.nextDashAt)
		else
			setButton(ui.fireButton, if weapon == "Flamethrower" then "FLAME" else "FIRE", 0)
		end
	end

	-- The Flamethrower's tank: filling while charging, draining while burning, filling while recharging.
	ui.energy.Visible = hunting and weapon == "Flamethrower"
	if ui.energy.Visible then
		-- On touch the action buttons own the bottom right, so the tank is narrower and sits left of them.
		ui.energy.Size = UDim2.fromOffset(if touch then 190 else 300, 40)
		ui.energy.Position = UDim2.new(0.5, if touch then -50 * scale else 0, 1, -14)
		local flame = WeaponController.flame
		local state = if flame and flame.roundId == s.roundId then flame.state else "Ready"
		local full, text, color = 1, "Ready — hold to charge", Theme.ivory
		if flame and state == "Charging" then
			local held = math.clamp(
				Config.FlameChargeSeconds - (flame.chargeEndsAt - serverNow),
				0,
				Config.FlameChargeSeconds
			)
			full = held / Config.FlameChargeSeconds
			text =
				`Charging {string.format("%.1f", held)} / {string.format("%.1f", Config.FlameChargeSeconds)}s`
			color = Theme.brass
		elseif flame and state == "Firing" then
			full = math.clamp((flame.fireEndsAt - serverNow) / Config.FlameFireSeconds, 0, 1)
			text, color = "Flame active", Color3.fromRGB(255, 140, 50)
		elseif flame and state == "Recharging" then
			local wait = math.max(0, flame.readyAt - serverNow)
			full = math.clamp(1 - wait / Config.FlameRechargeSeconds, 0, 1)
			text = `{if touch then "" else "FLAMETHROWER "}RECHARGING {string.format("%.1f", wait)}s`
			color = Theme.muted
		end
		ui.energyText.Text = text
		ui.energyFill.Size = UDim2.fromScale(full, 1)
		ui.energyFill.BackgroundColor3 = color
	end

	-- The circle.
	local tier = EffectsController.tier()
	local sweeping = clock < EffectsController.warningUntil
	local frozen = EffectsController.frozenUntil - serverNow
	if frozen > 0 then
		ui.alert.Text = `FROZEN • {string.format("%.1f", frozen)}s`
		ui.alert.TextColor3 = Theme.ice
	elseif sweeping then
		ui.alert.Text = "ROOM SWEEP: GET OUT OF THIS ROOM"
		ui.alert.TextColor3 = Color3.fromRGB(255, 110, 110)
	elseif tier > 0 and s.role == "Seeker" then
		ui.alert.Text = "SOMEONE IS NEAR"
		ui.alert.TextColor3 = Color3.new(1, 1, 1)
	elseif tier > 0 then
		ui.alert.Text = if tier >= 2 then "THE BEAST IS CLOSE" else "THE BEAST IS NEAR"
		ui.alert.TextColor3 = Color3.fromRGB(255, 140, 140)
	else
		ui.alert.Text = ""
	end
	local edge = 1
	if s.role == "Hider" and (tier > 0 or sweeping) then
		local pulse = if Theme.reducedFlashes then 0 else math.sin(clock * 6) * 0.1
		edge = (if tier >= 2 or sweeping then 0.45 else 0.68) + pulse
	end
	if frozen > 0 then
		edge = 0.4
	end
	ui.dangerStroke.Color = if frozen > 0 then Theme.ice else Color3.fromRGB(190, 40, 60)
	ui.dangerStroke.Transparency = edge

	if ui.card.Visible and clock >= cardUntil then
		ui.card.Visible = false
	end
	if clock >= feedbackUntil then
		ui.feedback.Text = ""
	end
end

-- Sized from the space the HUD really has (below the top bar, inside the notches), so phones stay
-- readable and tappable and nothing runs off the bottom.
local function rescale()
	local ui = HUDController.ui
	local size = ui.gui.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local fit = math.clamp(math.min(size.X / 640, size.Y / 320), 0.7, 1.15)
	local scale = math.min(
		fit * uiScale,
		(size.X - 12) / HUD.StoreSize.X,
		size.X / (HUD.BarSize.X + 150), -- leaves room for Hide UI beside the menus
		(size.Y - 14) / (HUD.BarSize.Y + HUD.StoreSize.Y)
	)
	for _, item in ui.scales do
		item.Scale = scale
	end

	-- Roblox's jump button is bigger and higher on tablets, so the action buttons move out of its way.
	-- Uses the HUD's own size: the camera's viewport is not final yet when this first runs.
	local tablet = math.min(size.X, size.Y) > 500
	ui.fireButton.Position = if tablet then UDim2.new(1, -250, 1, -90) else UDim2.new(1, -210, 1, -62)
	ui.sweepButton.Position = if tablet then UDim2.new(1, -240, 1, -210) else UDim2.new(1, -176, 1, -164)
	ui.abilityButton.Position = if tablet then UDim2.new(1, -360, 1, -150) else UDim2.new(1, -290, 1, -150)
	ui.scanButton.Position = if tablet then UDim2.new(1, -110, 1, -300) else UDim2.new(1, -64, 1, -200)
end

local function connectOptions()
	local ui = HUDController.ui
	local thick, large = false, false
	local buttons = ui.settingButtons
	local function refresh()
		buttons.Sound.Text = `Sound: {if SoundController.isEnabled() then "on" else "off"}`
		buttons.Lines.Text = `Beast outlines: {if thick then "thick" else "normal"}`
		buttons.Flashes.Text = `Pulsing effects: {if Theme.reducedFlashes then "off" else "on"}`
		buttons.Size.Text = `Text and panels: {if large then "large" else "normal"}`
	end
	refresh()
	buttons.Sound.Activated:Connect(function()
		SoundController.setEnabled(not SoundController.isEnabled())
		refresh()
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

-- Roblox's chat window opens over the menus and takes their clicks even after it fades.
-- It starts closed, and with a keyboard it sits in the bottom corner. On touch the thumbstick is there.
local function placeChat()
	local window = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if window and not UserInputService.TouchEnabled then
		window.HorizontalAlignment = Enum.HorizontalAlignment.Left
		window.VerticalAlignment = Enum.VerticalAlignment.Bottom
	end
	task.spawn(function()
		for _ = 1, 20 do -- fails until Roblox's own scripts are ready
			if pcall(StarterGui.SetCore, StarterGui, "ChatActive", false) then
				return
			end
			task.wait(0.5)
		end
	end)
end

function HUDController.init()
	local ui = HUD.build(Players.LocalPlayer:WaitForChild("PlayerGui"))
	HUDController.ui = ui
	-- Roblox's player list opens over the top-right buttons. It is still in the Esc menu.
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	placeChat()
	connectOptions()
	rescale()
	ui.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(rescale)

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
			elseif data.attack == "Dash" and data.result == "Miss" then ""
			else (FEEDBACK :: any)[data.result] or ""
		ui.feedback.TextColor3 = if data.result == "Hit" then Color3.new(1, 1, 1) else Theme.muted
		feedbackUntil = os.clock() + (if data.result == "Hit" or data.result == "NoRoom" then 1.6 else 0.7)
	end
	ui.hide.Activated:Connect(HUDController.toggle)
	for name, button in ui.menuButtons do
		button.Activated:Connect(function()
			HUDController.openMenu(name)
		end)
	end
	ui.info.Activated:Connect(function()
		HUDController.openMenu("Info")
	end)
	ui.addBot.Activated:Connect(function()
		local s = ClientState.snapshot
		if s.phase ~= "WaitingForPlayers" and s.phase ~= "Intermission" then
			showNotice("Bots can be added between rounds.", 3)
		elseif s.humans + s.bots >= s.maxPlayers then
			showNotice("The round is full.", 3)
		else
			remote(NetNames.RequestBots):FireServer(1)
		end
	end)
	ui.removeBot.Activated:Connect(function()
		if ClientState.snapshot.bots > 0 then
			remote(NetNames.RequestBots):FireServer(-1)
		else
			showNotice("There are no bots to remove.", 3)
		end
	end)
	ui.watchButton.Activated:Connect(function()
		local phase = ClientState.snapshot.phase
		if phase == "HidePhase" or phase == "HuntPhase" then
			SpectatorController.request(0)
		else
			showNotice("No active round to watch.", 3)
		end
	end)
	ui.roleButton.Activated:Connect(function()
		local following = { Auto = "Beast", Beast = "Hider", Hider = "Auto" }
		remote(NetNames.RequestRole):FireServer(following[ClientState.snapshot.rolePreference])
	end)
	local store = ui.store
	for slot, tab in store.tabs do
		tab.Activated:Connect(function()
			storeTab = slot
			store.confirm.Visible = false
			HUDController.refreshStore()
		end)
	end
	for _, card in store.cards do
		card.button.Activated:Connect(function()
			pressCard(card)
		end)
	end
	store.no.Activated:Connect(function()
		store.confirm.Visible = false
	end)
	store.yes.Activated:Connect(function()
		store.confirm.Visible = false
		spend(NetNames.RequestBuy, wanted)
	end)
	for kind, row in ui.stats.rows do
		row.button.Activated:Connect(function()
			local profile = ClientState.profile
			local level = (profile.stats :: any)[kind]
			if
				profile.state == "Ready"
				and not profile.owned.preview
				and level < StatsRules.MAX
				and profile.trophies >= StatsRules.COST
			then
				spend(NetNames.RequestUpgrade, kind, level)
			end
		end)
	end
	local SHOP: { [string]: string } = {
		Bought = "%s unlocked. Equip it whenever you like.",
		Owned = "You already own %s.",
		Upgraded = "%s upgraded.",
		Maxed = "%s is already at its highest.",
		Stale = "%s had already changed, so nothing was spent.",
		Insufficient = "Not enough trophies yet.",
		Busy = "Still working on that...",
		Preview = "Spending is off in Developer Preview.",
		Unavailable = "Your save is not loaded, so nothing was spent.",
		Failed = "That did not save. Check your trophies before trying again.",
	}
	remote(NetNames.ShopFeedback).OnClientEvent:Connect(function(data)
		buying = data.result == "Busy"
		local name = StatsRules.titles[data.item]
		for _, slot in Catalog.slots do
			local item = Catalog.find(slot, data.item)
			name = name or (if item then item.name else nil)
		end
		showNotice(((SHOP[data.result] or ""):gsub("%%s", name or "It")), 5)
		HUDController.refreshStore()
	end)
	remote(NetNames.RoundReward).OnClientEvent:Connect(onReward)

	local admin = ui.admin
	local function answer(action: string)
		if adminToken then
			remote(NetNames.RequestAdmin):FireServer(action, adminToken, admin.box.Text)
			admin.box.Text = ""
		end
	end
	admin.submit.Activated:Connect(function()
		answer("Submit")
	end)
	admin.cancel.Activated:Connect(function()
		answer("Cancel")
	end)
	admin.box.FocusLost:Connect(function(entered: boolean)
		if entered then
			answer("Submit")
		end
	end)
	remote(NetNames.AdminState).OnClientEvent:Connect(function(data)
		if data.state == "Prompt" then
			adminToken = data.token
			admin.box.Text = ""
			admin.message.Text = "For the game's developers. This is a game code, never an account password."
			admin.panel.Visible = true
		elseif data.state == "Denied" then
			admin.message.Text = data.text
		else
			adminToken = nil
			admin.panel.Visible = false
			admin.box:ReleaseFocus()
			if data.text then
				showNotice(data.text, 4)
			end
		end
		layout()
	end)
	remote(NetNames.DevStatus).OnClientEvent:Connect(function(data)
		showNotice(data.text, 5)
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
				showCard("YOU WERE FOUND", "The Beast tagged you. You can watch the rest of the round.", 3)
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
