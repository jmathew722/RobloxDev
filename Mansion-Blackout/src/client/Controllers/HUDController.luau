--!strict
-- Turns snapshots into words. Countdowns come from server deadlines, never from a local counter.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local ActorRules = require(Shared.ActorRules)
local Catalog = require(Shared.Catalog)
local ChallengeRules = require(Shared.ChallengeRules)
local Collection = require(Shared.Collection)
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
local ActionsController = require(script.Parent.ActionsController)
local EffectsController = require(script.Parent.EffectsController)
local FieldController = require(script.Parent.FieldController)
local MaskController = require(script.Parent.MaskController)
local RoleController = require(script.Parent.RoleController)
local SpectatorController = require(script.Parent.SpectatorController)
local SoundController = require(script.Parent.SoundController)
local Quality = require(script.Parent.Parent.Quality)
local VisionController = require(script.Parent.VisionController)
local WeaponController = require(script.Parent.WeaponController)
local ZoneController = require(script.Parent.ZoneController)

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
local menu: string? = nil -- the one open drop-down
local storeTab = "weapon"
local held: string? = nil -- a menu that cannot be left before something in it is finished
local compact = false -- the row of menus without its arrows
local isAdmin = false
local onMenu: { (string?) -> () } = {}
local knownWins: number? = nil -- lifetime wins last seen, to announce new unlocks once
local buying = false
local wanted = "" -- the item the open question is about
local reward: Types.RoundReward? = nil -- what the server last said was saved
local resultsFor = "" -- the round whose results card is up
local adminToken: string? = nil
local alertUntil, alertTier = 0, 0

HUDController.ui = nil :: any
HUDController.hidden = false -- the lobby's interface, put away with the eye; for this visit only

local function showCard(title: string, body: string, seconds: number)
	local ui = HUDController.ui
	resultsFor = ""
	ui.cardTitle.Text = title
	ui.cardTitle.TextColor3 = Theme.ivory
	ui.cardBody.Text = body
	ui.card.Visible = true
	cardUntil = os.clock() + seconds
end

-- A word under the crosshair that goes away by itself.
function HUDController.feedback(text: string, color: Color3?, seconds: number?)
	local ui = HUDController.ui
	ui.feedback.Text = text
	ui.feedback.TextColor3 = color or Color3.new(1, 1, 1)
	feedbackUntil = os.clock() + (seconds or 1.2)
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
	end
	local wins = if amount
		then `+{amount} lifetime {if amount == 1 then "win" else "wins"}`
		else "No win this round"
	local saved = reward
	if not saved or saved.roundId ~= ClientState.snapshot.roundId then
		return if amount then `{wins}. Saving your reward...` else `{wins}.`
	end
	local text = wins
	if saved.skin then
		text ..= " • the skin replaces this round's trophies"
	elseif amount then
		local normal = saved.trophies - saved.bonus
		text ..= ` • +{normal} {if normal == 1 then "trophy" else "trophies"}`
		if saved.candidate ~= "Trophies" then
			text ..= `\nRare drop: {saved.candidate} Beast. You already own it, so you got trophies.`
		end
	end
	if saved.bonus > 0 then
		text ..= `\nKing's Foot: +{saved.bonus} trophy`
	end
	local wild = saved.wild
	if wild and wild.state ~= "Idle" then
		text ..= if wild.state == "Complete"
			then "\nCall of the Wild complete: Skull is yours."
			elseif wild.state == "Failed" then "\nCall of the Wild failed. Restart it under Challenges."
			else `\nCall of the Wild: {wild.streak}/{ChallengeRules.WINS}`
	end
	return text
end

local function resultText(summary: Types.Summary, role: string, status: string, cause: string?): string
	local you = "You watched this one from the lobby."
	if role == "Seeker" then
		you = if summary.knockout
			then (if summary.blast
				then "A Self-Destruct finished you off."
				else "Ten punches knocked you out.")
			else `You were the Beast and tagged {summary.tags}.`
	elseif role == "Mini" then
		you = "You were the Mini Beast."
	elseif role == "Angel" then
		you = "You were an Angel for the Hiders."
	elseif role == "Hider" then
		you = if cause == "SelfSacrifice"
			then (if summary.blast then "Your blast won it." else "You blew yourself up.")
			elseif cause == "BlastCollateral" then "You were caught in a teammate's blast."
			elseif status == "Eliminated" then "You were found."
			elseif status == "Forfeited" then "You left play before the end."
			elseif summary.outcome == "Aborted" then "You were a Hider."
			else "You survived."
	end
	local lost = summary.sacrifices + summary.collateral
	local blown = if lost > 0 then `   Blown up {lost}` else ""
	return `{summary.reason} {you}\nTagged {summary.tags}{blown}   Forfeited {summary.forfeits}   Survived {summary.survivors}   Hunt time {TimeFormat.clock(
		summary.elapsed
	)}\n{rewardText(summary, role)}`
end

-- The Beast has exactly one ability a round.
local ABILITY_READY: { [string]: string } = {
	Scan = "Your scan is ready.",
	Wallbreaker = `Wallbreaker is ready in {Config.WallbreakerFirstDelaySeconds} seconds.`,
	DownwardSmash = `Downward Smash is ready in {Config.SmashFirstDelaySeconds} seconds.`,
}

local HARMLESS = "This loadout has no damaging attack. Equip Dead Zone or switch weapons."

local WEAPON_HELP: { [string]: string } = {
	Gun = "Hold to fire your light blaster.",
	Scythe = "One press of DASH ATTACK is one dash through Hiders. Sweep a whole room with E, RB or SWEEP.",
	Fist = "Your fists need no button: touch a Hider to tag them.",
	Flamethrower = `Hold for {Config.FlameChargeSeconds} seconds to light the flame, and keep holding: it burns for {Config.FlameFireSeconds}. Let go to charge again.`,
	FlashStep = "You are half again as fast, and inner walls and furniture do not stop you. It has no attack.",
}

local TOUCH_HELP: { [string]: string } = {
	Gun = "Hold the right side of the screen to fire, and drag the same thumb to aim.",
	Scythe = "Tap DASH ATTACK to dash through Hiders, and sweep a whole room with SWEEP. Drag anywhere else to look.",
	Flamethrower = `Hold the right side of the screen for {Config.FlameChargeSeconds} seconds to light the flame, and keep holding: it burns for {Config.FlameFireSeconds}. Let go to charge again.`,
}

local function weaponHelp(weapon: string): string
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	return touch and TOUCH_HELP[weapon] or WEAPON_HELP[weapon]
end

-- The Beast's own circle, or what goes wrong without it.
local function zoneHelp(new: Types.Snapshot): string
	if new.zoneStep > 0 then
		return ` Your Dead Zone wears down everyone in the ring: {math.ceil(Config.ZoneHealth / new.zoneStep)} seconds each.`
	end
	return if Catalog.isHarmless(new.loadout) then ` {HARMLESS}` else ""
end

local TAUNT_HELP: { [string]: string } = {
	Dash = `DASH bursts you forward through one inner wall or piece of furniture, never through two. It takes {Config.BurstCooldownSeconds} seconds to come back and protects you from nothing.`,
	ShoutSlap = "SCREAM doubles your speed for 4 seconds, but the Beast sees you for 3. Get close and PUNCH: no aiming, up to 5 hits. Ten from the team knock the Beast out.",
	Angel = "Get near the Beast and press ARM. If it tags you within 15 seconds, you come back as a flying protector.",
	SelfDestruct = `BLAST roots you for {Config.BombFuseSeconds} seconds. Nothing can hurt or stop you until it explodes. Then you die, a Beast in the ring loses half its full health, and teammates in it die too. It slows the Beast, who sees you for the last {Config.BombWarnSeconds} seconds. One use for the whole team.`,
	Flashbang = `AIM shows where it will land, THROW throws it up to {Config.FlashRange} studs. It goes off {Config.FlashFuseSeconds} seconds after it lands. In the double ring, the Beast sees black for {Config.FlashBlackSeconds} seconds and everyone else, you too, sees white for {Config.FlashWhiteSeconds}. One each per round.`,
	GreatSamurai = `Your ARMOR stops one hit. Once each: SLASH charges {Config.SlashDistance} studs and takes 30% of the Beast's health; CALTROPS drops three traps that hurt and slow only the Beast. After the Black Sword Quest: BLACK SLASH, once all three are used up.`,
	Extractor = "AIM shows where a throw would land and THROW throws it. AIM again puts it away. Land 3 syringes on the Beast first and you become the Mini Beast.",
}

local SHELF: { [string]: string } = {
	Shop = "Beast skins: looks only, no advantage. Each brings its own gemstone, once.\nA rare drop you already own pays trophies instead.",
	["Taunt Roles"] = "For when you hide. Bought once, yours for good. One per round.\nPunches: the team needs ten, and each Hider with Shout & Slap has five.",
}

local PREVIEW = "MAX PREVIEW ACTIVE • ALL ITEMS • STATS 5/5 • PRACTICE / no saved rewards"

-- Neither in a round, nor watching one, nor in a duel.
function HUDController.inLobby(): boolean
	return not ClientState.isPlaying()
		and ClientState.spectating == nil
		and ClientState.snapshot.phase ~= "RoundEnd"
		and ClientState.duel == nil
end

-- Shows and hides whole panels. Everything that decides this lives here. During a round nothing of the
-- game's own stays up but the action buttons.
local function layout()
	local ui, s = HUDController.ui, ClientState.snapshot
	local duel = ClientState.duel
	local lobby = HUDController.inLobby()
	if not lobby or HUDController.hidden then
		-- A developer may look at a test run from anywhere.
		if menu ~= "Tests" or lobby or not isAdmin then
			menu = nil
		end
	end
	ui.eye.gui.Enabled = lobby
	ui.eye.show(HUDController.hidden)
	ui.testsButton.Visible = isAdmin and not lobby
	ui.watch.Visible = ClientState.spectating ~= nil
	ui.bar.Visible = lobby and not HUDController.hidden
	ui.status.Size = UDim2.fromOffset(
		HUD.StatusSize.X,
		HUD.StatusSize.Y + (if ClientState.profile.owned.preview then 18 else 0)
	)
	ui.status.Visible = lobby and menu == nil and adminToken == nil and not HUDController.hidden
	local open = if menu then ui.menus[menu] else nil
	for _, panel in ui.menus do
		panel.Visible = panel == open
	end
	if not ui.store.panel.Visible then
		ui.store.confirm.Visible = false
	end
	-- An arrow on every menu says it opens; the open one is lit and its arrow turns over.
	for name, button in ui.menuButtons do
		local text = if name == "Bots" and s.bots > 0 then `Bots: {s.bots}` else name
		button.Text = (if name == "Trade" then "⇄ " else "")
			.. text
			.. (if compact then "" elseif menu == name then " ▲" else " ▼")
		button.BackgroundColor3 = if menu == name then Theme.blue:Lerp(Theme.ink, 0.45) else Theme.panel
	end

	local over = duel ~= nil and (duel.state == "Won" or duel.state == "Lost" or duel.state == "Ended")
	ui.duel.Visible = over
	ui.duelLeave.Visible = duel ~= nil and not over
	if duel and over then
		ui.duelTitle.Text = if duel.state == "Won" then "THE KING FALLS" else "CHALLENGE FAILED"
		ui.duelBody.Text = if duel.state == "Won"
			then "Ten punches, on your own. King's Foot is yours: +1 trophy for every finished round you start as a Hider."
			else `{duel.reason}\nYou took {Config.BeastHealth - duel.health} of its {Config.BeastHealth} health.`
		ui.duelRetry.Text = if duel.state == "Won" then "Play again" else "Retry"
		if duel.unranked then
			ui.duelTitle.Text = if duel.state == "Won" then "TEST RUN: WON" else "TEST RUN: LOST"
			ui.duelBody.Text ..= "\nThis was a test. Nothing was saved."
		end
	end
end

-- Opens one drop-down (closing any other); the same name again, or nil, closes it.
function HUDController.openMenu(name: string?)
	if held and name ~= held then
		showNotice("Finish the trade or cancel it first.", 3)
		return
	elseif held and menu == held then
		return
	end
	menu = if name == menu then nil else name
	HUDController.ui.store.confirm.Visible = false
	if menu == "Shop" then
		storeTab = "skin"
	elseif menu == "Taunt Roles" then
		storeTab = "taunt"
	elseif menu == "Loadout" then
		storeTab = "weapon"
	end
	layout()
	HUDController.refreshStore()
	for _, listener in onMenu do
		listener(menu)
	end
end

function HUDController.onMenu(listener: (string?) -> ())
	table.insert(onMenu, listener)
end

function HUDController.menu(): string?
	return menu
end

-- Opens a menu and keeps it open until release().
function HUDController.hold(name: string)
	if held ~= name then
		held = name
		HUDController.hidden = false
		if menu ~= name then
			menu = name
			layout()
		end
	end
end

function HUDController.release()
	held = nil
end

-- Puts everything the lobby shows away, or brings it back. Kept until this player leaves the game.
function HUDController.toggleHidden()
	if held then
		showNotice("Finish the trade or cancel it first.", 3)
		return
	end
	HUDController.hidden = not HUDController.hidden
	if HUDController.hidden then
		HUDController.openMenu(nil)
		-- Whatever a controller had picked is gone with the rest.
		local selected = GuiService.SelectedObject
		if selected and selected:IsDescendantOf(HUDController.ui.gui) then
			GuiService.SelectedObject = nil
		end
	end
	layout()
end

function HUDController.setAdmin(on: boolean)
	if isAdmin ~= on then
		isAdmin = on
		HUDController.ui.menuButtons.Tests.Visible = on
		HUDController.rescale()
		layout()
	end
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
		tab.Visible = menu == "Loadout"
		tab.BackgroundColor3 = if slot == storeTab then Theme.blue:Lerp(Theme.ink, 0.5) else Theme.panel
	end
	store.heading.Visible = menu ~= "Loadout"
	store.heading.Text = SHELF[menu or ""] or ""
	for slot, shelf in store.shelves do
		shelf.Visible = slot == storeTab
	end
	store.warning.Visible = menu == "Loadout" and Catalog.isHarmless(profile.loadout)
	for _, card in store.cards do
		card.frame.Visible = card.slot == storeTab
		local item: Catalog.Item = card.item
		local owned = Catalog.isOwned(card.slot, item.id, profile.owned)
		local equipped = (profile.loadout :: any)[card.slot] == item.id
		local state, action, enabled = "", "", true
		-- Given once to every account: whoever traded it away gets another by trade only.
		local traded = Collection.PAIRS[item.id] ~= nil and profile.grants[item.id] ~= nil and not owned
		if equipped then
			state, action, enabled = "", "EQUIPPED", card.slot == "taunt" and item.id ~= "NoTaunt"
			action = if enabled then "Unequip" else action
		elseif owned then
			state, action =
				if item.wins or item.trophies or item.pass or item.with then "Unlocked" else "Free", "Equip"
		elseif traded then
			state, action, enabled = "You traded it away. Trade to get one back.", "Traded away", false
		elseif item.with then
			state = `Comes with the {(Catalog.find("skin", item.with) :: Catalog.Item).name}, or by trade`
			action, enabled = "Not owned", false
		elseif item.wins then
			state = `Free at {item.wins} lifetime wins`
			action, enabled = `Locked: {math.min(profile.lifetimeWins, item.wins)}/{item.wins}`, false
		elseif item.trophies then
			local short = profile.trophies < item.trophies
			state = if short and profile.state == "Ready"
				then `{item.trophies} trophies. You have {profile.trophies}.`
				else `{item.trophies} trophies, once`
			enabled = profile.state == "Ready" and not short and not buying
			action = if buying
				then "Working..."
				elseif short then `Need {item.trophies - profile.trophies} more`
				else `Buy: {item.trophies}`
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
		if owned and item.id == "FlashStep" then
			state = "Pair with Dead Zone for a four-second takedown."
		elseif owned and item.id == "DeadZone" and profile.loadout.weapon == "FlashStep" then
			state = "Flash Step equipped • Four seconds from full health."
		elseif
			item.id == "Dash"
			and profile.loadout.taunt ~= "Dash"
			and profile.loadout.taunt ~= "NoTaunt"
		then
			state = "Replaces your current role."
		end
		-- Two ways to buy: trophies on the left, Robux on the right.
		local second = card.second
		if second then
			local offered = not owned and not equipped
			second.Visible = offered
			card.button.Size = UDim2.new(if offered then 0.5 else 1, if offered then -7 else -10, 0, 42)
			if offered then
				local product = profile.passes[item.id]
				local on = product ~= nil and product.status == "NotOwned" and profile.state == "Ready"
				action = if buying then "Working..." else `{item.trophies} trophies`
				second.Text = if product and product.status == "Pending"
					then "Robux:\nnot set up yet"
					elseif on then `{product.price} Robux`
					else "Robux:\nunavailable"
				second.Active, second.AutoButtonColor = on, on
				second.TextTransparency = if on then 0 else 0.4
			end
		end
		if Collection.kindOf(item.id) then
			local all, free = 0, Collection.count(profile.copies, item.id)
			for _, copy in profile.copies do
				all += if copy.item == item.id then 1 else 0
			end
			if all > 0 then
				state = `You have {all}{if all > free then `, {all - free} on hold for a trade` else ""}`
			end
		elseif card.slot == "skin" or card.slot == "gem" then
			state = "Everybody's, for good"
		end
		card.state.Text = state
		card.button.Text = action
		card.button.Active, card.button.AutoButtonColor = enabled, enabled
		card.button.TextTransparency = if enabled or equipped then 0 else 0.4
		card.button.BackgroundColor3 = if equipped then Theme.blue:Lerp(Theme.ink, 0.5) else Theme.panel
		card.enabled = enabled
	end

	local king, wild = profile.challenges.king, profile.challenges.wild
	local cards, ready = ui.challenges, profile.state == "Ready"
	cards.king.checks[1].Text = if king then "✓" else ""
	cards.king.state.Text = if king then "Complete. King's Foot is active." else "Not beaten yet."
	cards.king.button.Text = if king then "Play again" else "Start the duel"
	cards.king.button.TextTransparency = if ready then 0 else 0.4
	for index, check in cards.wild.checks do
		check.Text = if index <= wild.streak then "✓" else ""
	end
	cards.wild.state.Text = if wild.state == "Complete"
		then "Complete. Skull is active."
		elseif wild.state == "Active" then `Active: {wild.streak}/{ChallengeRules.WINS}`
		elseif wild.state == "Failed" then "Failed. Start over."
		else "Not started."
	local startable = ready and (wild.state == "Idle" or wild.state == "Failed")
	cards.wild.button.Text = if wild.state == "Failed"
		then "Restart"
		elseif wild.state == "Active" then "Active"
		elseif wild.state == "Complete" then "Complete"
		else "Activate"
	cards.wild.button.TextTransparency = if startable then 0 else 0.4
	cards.wild.button.AutoButtonColor = startable

	local quest = profile.quest
	local sword = quest.unlocked or profile.owned.preview
	local known = Catalog.isOwned("taunt", "GreatSamurai", profile.owned) or quest.progress > 0
	ui.challenges.slide.CanvasSize = UDim2.fromOffset(if known then 904 else 600, 0)
	ui.challenges.slide.ScrollBarThickness = if known then 6 else 0
	cards.sword.frame.Visible = known
	for index, check in cards.sword.checks do
		check.Text = if index <= quest.progress or sword then "✓" else ""
	end
	cards.sword.button.Text = if sword
		then "Black katana unlocked"
		else `Hits that counted: {quest.progress}/5`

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
	if (profile.loadout :: any)[card.slot] == item.id then
		remote(NetNames.RequestLoadout):FireServer(card.slot, (Catalog.default :: any)[card.slot])
	elseif Catalog.isOwned(card.slot, item.id, profile.owned) then
		remote(NetNames.RequestLoadout):FireServer(card.slot, item.id)
	elseif item.trophies then
		local store = HUDController.ui.store
		wanted = item.id
		local after = if Collection.kindOf(item.id) and card.slot == "taunt"
			then " It can be traded where Roblox allows it."
			else ""
		store.question.Text =
			`{if card.slot == "taunt" then `{TAUNT_HELP[item.id]}\n\n` else ""}Unlock {item.name} for {item.trophies} trophies?\nYou have {profile.trophies}. Your lifetime wins and free unlocks do not change.{after}`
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
			resultText(summary, new.role, new.status, new.cause),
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
	if saved.wild and saved.wild.state == "Complete" and s.phase ~= "RoundEnd" then
		showNotice("Call of the Wild complete: Skull is yours.", 7)
	end
end

local function onSnapshot(new: Types.Snapshot, old: Types.Snapshot)
	local ui = HUDController.ui
	local practice = if new.mode == "Practice" then "Practice: wins are not saved.\n" else ""
	local revealed = new.phase == "HidePhase" and (old.phase ~= "HidePhase" or old.roundId ~= new.roundId)
	if revealed and new.role == "Seeker" then
		showCard(
			"YOU ARE THE BEAST",
			`{practice}Tag all {new.hidersTotal} Hiders. {weaponHelp(new.loadout.weapon)}{zoneHelp(new)}`,
			6
		)
	elseif revealed and new.role == "Hider" then
		showCard(
			"YOU ARE A HIDER",
			practice
				.. (if TAUNT_HELP[new.loadout.taunt] then TAUNT_HELP[new.loadout.taunt] .. "\n" else "")
				.. "Get behind something solid. Stay out of the Beast's circle, and move after each scan.",
			6
		)
	elseif new.phase == "HuntPhase" and old.phase == "HidePhase" and new.role ~= "None" then
		cardUntil = 0
		showNotice(
			if new.role == "Seeker"
				then `The hunt is on. {ABILITY_READY[new.loadout.ability] or ""}`
				else "The Beast is loose.",
			4
		)
	elseif new.role ~= old.role and new.roundId == old.roundId and new.phase == "HuntPhase" then
		if new.role == "Mini" then
			showCard(
				"YOU ARE THE MINI BEAST",
				"You fight for the Beast now. You can't tag anyone: get a Hider inside your ring and press ALERT.",
				5
			)
		elseif new.role == "Angel" then
			showCard(
				"YOU ARE AN ANGEL",
				"Fly through walls to your friends and press PROTECT. Let go to stop; tap SLOW to glide, tap again for full speed.",
				5
			)
		end
	elseif new.phase == "RoundEnd" and old.phase ~= "RoundEnd" and new.summary then
		showResults(new)
	elseif new.phase == "WaitingForPlayers" and old.phase ~= "WaitingForPlayers" then
		cardUntil = 0
		ui.wheel.hide()
	end

	local spectating = ClientState.spectating
	if spectating then
		local who = if spectating.role == "Seeker" then "Beast" else spectating.role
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
	dim(ui.addPro, waiting and new.humans + new.bots < new.maxPlayers)
	dim(ui.removeBot, waiting and new.bots > 0)
	local choice = waiting and new.bots > 0
	for wish, button in ui.roleButtons do
		dim(button, choice)
		local chosen = choice and new.rolePreference == wish
		button.BackgroundColor3 = if chosen then Theme.blue:Lerp(Theme.ink, 0.45) else Theme.panel
	end
	ui.roleText.Text = if not choice
		then "Add a bot to choose your side."
		elseif new.rolePreference == "Beast" then "You will be the Beast next round."
		elseif new.seatHolder ~= "" then `{new.seatHolder} has asked to be the Beast.`
		elseif new.rolePreference == "Hider" then "You will hide next round."
		else "Which side do you want next round?"
	ui.botsText.Text = `Humans {new.humans} + Bots {new.bots}{if new.proBots > 0
		then ` ({new.proBots} Pro)`
		else ""} = {new.humans + new.bots}/{new.maxPlayers}\nRounds need {new.minPlayers}. ProBots are much harder. Rounds with bots are practice: wins are not saved.`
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

local function render()
	local ui, s = HUDController.ui, ClientState.snapshot
	local serverNow = ClientState.now()
	local left = s.deadline - serverNow
	local clock = os.clock()

	if s.phase == "WaitingForPlayers" then
		ui.status.Text = `Waiting for players: {s.readyCount} of {s.minPlayers}. Add bots to start now.`
	elseif s.phase == "Intermission" then
		ui.status.Text = `Round starts in {math.max(0, math.ceil(left))} with {s.readyCount} players{if s.mode
				== "Practice"
			then ". Practice: wins not saved"
			else ""}`
	elseif s.phase == "HuntPhase" then
		ui.status.Text =
			`{if s.status == "Eliminated" then "You are out" else "Round in progress"}: {TimeFormat.clock(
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
	local below = 8
		+ (if ui.bar.Visible then HUD.BarHeight * scale elseif ui.testsButton.Visible then 92 * scale else 0)
	ui.status.Position = UDim2.new(0.5, 0, 0, below)
	for _, panel in ui.menus do
		panel.Position = UDim2.new(0.5, 0, 0, below)
	end
	local under = 6
	if ui.status.Visible then
		under = below + (ui.status.Size.Y.Offset + 6) * scale
	elseif menu then
		under = below + (ui.menus[menu].Size.Y.Offset + 4) * scale
	end
	local noticeY = math.min(under, ui.gui.AbsoluteSize.Y - 32)
	ui.notice.Position = UDim2.new(0.5, 0, 0, noticeY)
	ui.notice.Visible = clock < noticeUntil
	ui.alert.Position = UDim2.new(0.5, 0, 0, noticeY + 32)
	ui.card.Position = UDim2.new(0.5, 0, 0, if ui.bar.Visible then 60 * scale else 40 * scale)

	ActionsController.draw(ui)

	local duel = ClientState.duel
	if duel and duel.state == "Countdown" then
		HUDController.feedback(tostring(math.max(1, math.ceil(duel.startsAt - serverNow))), Theme.brass, 0.2)
	end

	-- The circle.
	local tier = EffectsController.tier()
	local sweeping = clock < EffectsController.warningUntil
	local frozen = EffectsController.frozenUntil - serverNow
	local role = RoleController.current()
	local shield = if role then role.shieldUntil - serverNow else 0
	-- Said once when it changes; the ring on the floor, the red edge and the heartbeat carry on.
	if tier ~= alertTier then
		alertUntil = if tier > alertTier then clock + 2 else 0
		alertTier = tier
	end
	local field, fieldColor = FieldController.warning()
	if frozen > 0 then
		ui.alert.Text = `FROZEN • {string.format("%.1f", frozen)}s`
		ui.alert.TextColor3 = Theme.ice
	elseif field then
		ui.alert.Text, ui.alert.TextColor3 = field, fieldColor
	elseif sweeping then
		ui.alert.Text = "ROOM SWEEP: GET OUT OF THIS ROOM"
		ui.alert.TextColor3 = Color3.fromRGB(255, 110, 110)
	elseif shield > 0 then
		ui.alert.Text = `PROTECTED • {string.format("%.1f", shield)}s`
		ui.alert.TextColor3 = Theme.brass
	elseif clock < alertUntil and s.role == "Seeker" then
		ui.alert.Text = "SOMEONE IS NEAR"
		ui.alert.TextColor3 = Color3.new(1, 1, 1)
	elseif clock < alertUntil then
		ui.alert.Text = if tier >= 2 then "THE BEAST IS CLOSE" else "THE BEAST IS NEAR"
		ui.alert.TextColor3 = Color3.fromRGB(255, 140, 140)
	else
		ui.alert.Text = ""
	end
	ui.gauge.show(if MaskController.isOn() then nil else ZoneController.gauge())
	ui.gauge.frame.Position = UDim2.new(0.5, 0, 0, noticeY + 32 + 30 * scale)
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
	if HUDController.hidden and HUDController.inLobby() then
		ui.notice.Visible, ui.alert.Text = false, ""
	end
	-- Under a Flashbang nothing is left but the buttons: words could point at someone.
	if MaskController.isOn() then
		ui.notice.Visible, ui.card.Visible, ui.alert.Text = false, false, ""
	end
end

-- Sized from the space the HUD really has (below the top bar, inside the notches), so phones stay
-- readable and tappable and nothing runs off the bottom.
local EYE_ROOM = 58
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
		(size.Y - 14) / (HUD.BarHeight + HUD.StoreSize.Y)
	)
	-- The row keeps clear of the eye in the corner. Where it would come out small it drops its arrows.
	local room = size.X - EYE_ROOM
	compact = ui.layBar(false) * scale > room
	local width = ui.layBar(compact)
	scale = math.min(scale, room / width)
	for _, item in ui.scales do
		item.Scale = scale
	end
	ui.bar.Position = UDim2.fromOffset(math.min(size.X, 2 * room - width * scale) / 2, 4)
end

HUDController.rescale = rescale

local function connectOptions()
	local ui = HUDController.ui
	local thick, large = false, false
	local buttons = ui.settingButtons
	local function refresh()
		buttons.Sound.Text = `Sound: {if SoundController.isEnabled() then "on" else "off"}`
		buttons.Graphics.Text = if Quality.choice == "Auto"
			then `Graphics: auto ({string.lower(Quality.level())})`
			else `Graphics: {string.lower(Quality.choice)}`
		buttons.Lines.Text = `Beast outlines: {if thick then "thick" else "normal"}`
		buttons.Flashes.Text = `Pulsing effects: {if Theme.reducedFlashes then "off" else "on"}`
		buttons.Soft.Text = `Flashbang whiteout: {if Theme.softFlash then "soft grey" else "white"}`
		buttons.Size.Text = `Text and panels: {if large then "large" else "normal"}`
	end
	refresh()
	buttons.Sound.Activated:Connect(function()
		SoundController.setEnabled(not SoundController.isEnabled())
		refresh()
	end)
	buttons.Graphics.Activated:Connect(function()
		Quality.next()
	end)
	Quality.onChange(refresh)
	buttons.Lines.Activated:Connect(function()
		thick = not thick
		refresh()
		VisionController.setLineScale(if thick then 2 else 1)
	end)
	buttons.Flashes.Activated:Connect(function()
		Theme.reducedFlashes = not Theme.reducedFlashes
		refresh()
	end)
	buttons.Soft.Activated:Connect(function()
		Theme.softFlash = not Theme.softFlash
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
		if data.result == "Started" then
			return
		end
		HUDController.feedback(
			if data.attack == "RoomSweep" and data.result == "Hit"
				then `SWEPT {data.tagged}`
				elseif data.attack == "Dash" and data.result == "Miss" then ""
				else (FEEDBACK :: any)[data.result] or "",
			if data.result == "Hit" then nil else Theme.muted,
			if data.result == "Hit" or data.result == "NoRoom" then 1.6 else 0.7
		)
	end
	for name, button in ui.menuButtons do
		button.Activated:Connect(function()
			HUDController.openMenu(name)
		end)
	end
	ui.testsButton.Activated:Connect(function()
		HUDController.openMenu("Tests")
	end)
	ui.eye.button.Activated:Connect(HUDController.toggleHidden)
	local function addBot(kind: number)
		local s = ClientState.snapshot
		if s.phase ~= "WaitingForPlayers" and s.phase ~= "Intermission" then
			showNotice("Bots can be added between rounds.", 3)
		elseif s.humans + s.bots >= s.maxPlayers then
			showNotice("The round is full.", 3)
		else
			remote(NetNames.RequestBots):FireServer(kind)
		end
	end
	ui.addBot.Activated:Connect(function()
		addBot(1)
	end)
	ui.addPro.Activated:Connect(function()
		addBot(2)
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
	for wish, button in ui.roleButtons do
		button.Activated:Connect(function()
			if ClientState.snapshot.bots > 0 then
				remote(NetNames.RequestRole):FireServer(wish)
			else
				showNotice("Add a bot first: with only people, the Beast is drawn fairly.", 4)
			end
		end)
	end
	ui.challenges.king.button.Activated:Connect(function()
		remote(NetNames.RequestDuel):FireServer("Start", false, false)
	end)
	ui.challenges.wild.button.Activated:Connect(function()
		local state = ClientState.profile.challenges.wild.state
		if state == "Idle" or state == "Failed" then
			remote(NetNames.RequestChallenge):FireServer("Wild")
		end
	end)
	local function duelSays(action: string)
		local duel = ClientState.duel
		if duel then
			remote(NetNames.RequestDuel):FireServer(action, duel.id, false)
		end
	end
	ui.duelRetry.Activated:Connect(function()
		if ClientState.duel and ClientState.duel.unranked then
			remote(NetNames.RequestAdminRun):FireServer("Restart", false, false)
			return
		end
		duelSays("Retry")
	end)
	ui.duelReturn.Activated:Connect(function()
		duelSays("Return")
	end)
	ui.duelLeave.Activated:Connect(function()
		duelSays("Return")
	end)
	RoleController.onNote = function(text)
		HUDController.feedback(text, Theme.muted, 1.8)
	end
	remote(NetNames.Notice).OnClientEvent:Connect(function(data)
		showNotice(data.text, 5)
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
		if card.second then
			card.second.Activated:Connect(function()
				if card.second.Active then
					remote(NetNames.RequestPass):FireServer(card.item.id, "Buy")
				end
			end)
		end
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
			if notice.cause == "SelfSacrifice" then
				showCard("YOU BLEW YOURSELF UP", "You can watch the rest of the round.", 3)
			elseif notice.cause == "BlastCollateral" then
				showCard(
					"CAUGHT IN THE BLAST",
					"It was a Self-Destruct. You can watch the rest of the round.",
					3
				)
			elseif notice.status == "Eliminated" and ClientState.snapshot.role ~= "Angel" then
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
