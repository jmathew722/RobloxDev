--!strict
-- The trading screen. It shows what the server says lies on the table and asks for changes to exactly that
-- revision; it never decides that anything changed hands.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Shared = ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local Collection = require(Shared.Collection)
local NetNames = require(Shared.NetNames)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local HUDController = require(script.Parent.HUDController)

local TradeController = {}

TradeController.session = nil :: any -- what the server last said about the table
TradeController.invite = nil :: any
local ended: any = nil
local open = true
local faces: { [number]: string } = {}
local mine: { [string]: any } = {} -- tiles of what this player has, by copy id
local readyAt = math.huge -- when the button last became a "yes"

local KINDS: { [string]: string } = { skin = "Beast Skin", gem = "Gemstone", taunt = "Legendary Role" }

local function nameOf(kind: string, item: string): string
	local found = Catalog.find(kind, item)
	return if found then found.name else item
end
local function say(action: string, id: any, revision: any, change: any)
	remote(NetNames.RequestTrade):FireServer(action, id or false, revision or false, change or false)
end

local function isBlocked(userId: number): boolean
	local ok, list = pcall(StarterGui.GetCore, StarterGui, "GetBlockedUserIds")
	return ok and type(list) == "table" and table.find(list, userId) ~= nil
end

local function face(label: ImageLabel, userId: number)
	label.Image = faces[userId] or ""
	if faces[userId] or userId <= 0 then
		return
	end
	task.spawn(function()
		local ok, image = pcall(
			Players.GetUserThumbnailAsync,
			Players,
			userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
		if ok then
			faces[userId] = image
			label.Image = image
		end
	end)
end

local function drawRoster(data: any)
	local ui = HUDController.ui.trade
	open = data.open
	ui.open.Text = if open then "Invites: on" else "Invites: off"
	local people = {}
	for _, person in data.people do
		if not isBlocked(person.userId) then
			table.insert(people, person)
		end
	end
	ui.info.Text = if not data.enabled
		then "Trading is switched off for now."
		elseif not data.able then "You can trade from the lobby, once your save has loaded."
		elseif #people == 0 then "Nobody else is here. Trading needs another player in this server."
		else "Swap Beast skins and gemstones, up to four each. Skins and gems are separate things."
	for index, row in ui.rows do
		local person = people[index]
		row.frame.Visible = person ~= nil
		if person then
			row.userId = person.userId
			row.name.Text = `{person.display}\n@{person.name}`
			row.ask.Text = if person.free then "Ask to trade" else "Busy"
			row.ask.TextTransparency = if person.free and data.able then 0 else 0.5
			face(row.face, person.userId)
		end
	end
end

-- "2 x Fire Beast, Freeze"
local function listOf(items: { any }): string
	local counts, order = {}, {}
	for _, item in items do
		local name = nameOf(item.kind, item.item)
		if not counts[name] then
			counts[name] = 0
			table.insert(order, name)
		end
		counts[name] += 1
	end
	for index, name in order do
		order[index] = if counts[name] > 1 then `{counts[name]} x {name}` else name
	end
	return if #order > 0 then table.concat(order, ", ") else "nothing yet"
end

local WHY: { [string]: string } = {
	Bound = "Can't trade",
	Reserved = "On hold",
	Unknown = "Can't trade",
	Paid = "Can't trade: paid",
}

local function drawMine(session: any)
	local ui = HUDController.ui.trade
	local copies, ids = ClientState.profile.copies, {}
	for id, copy in copies do
		if Catalog.find(copy.kind, copy.item) then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a: string, b: string)
		local x, y = copies[a], copies[b]
		return if x.kind ~= y.kind then x.kind > y.kind elseif x.item ~= y.item then x.item < y.item else a < b
	end)
	local offered = {}
	for _, item in session.give do
		offered[item.id] = true
	end
	for id, tile in mine do
		if not copies[id] then
			tile.frame:Destroy()
			mine[id] = nil
		end
	end
	for index, id in ids do
		local copy = copies[id]
		local tile = mine[id]
		if not tile then
			tile = ui.tile(ui.shelf, "Copy", UDim2.new(), UDim2.fromOffset(136, 64))
			mine[id] = tile
			tile.frame.Activated:Connect(function()
				local now = TradeController.session
				if
					now
					and not now.locked
					and not Collection.refusal(ClientState.profile.copies[id], now.paidOk)
				then
					local on = true
					for _, item in now.give do
						on = on and item.id ~= id
					end
					say("Offer", now.id, now.revision, { id = id, on = on })
				end
			end)
		end
		tile.set(copy.kind, copy.item)
		tile.frame.Position = UDim2.fromOffset((index - 1) * 140 + 4, 4)
		tile.name.Text = nameOf(copy.kind, copy.item)
		local refusal = Collection.refusal(copy, session.paidOk)
		tile.mark.Text = if refusal
			then WHY[refusal]
			elseif offered[id] then "✓ Offered"
			else KINDS[copy.kind]
		tile.frame.BackgroundColor3 = if offered[id] then Theme.blue:Lerp(Theme.ink, 0.5) else Theme.ink
		tile.name.TextTransparency = if refusal then 0.5 else 0
	end
	ui.shelf.CanvasSize = UDim2.fromOffset(#ids * 140 + 4, 0)
end

local function press(button: TextButton, text: string, on: boolean)
	button.Text = text
	button.Active, button.AutoButtonColor = on, on
	button.TextTransparency = if on then 0 else 0.5
end

local function draw()
	local ui, session = HUDController.ui.trade, TradeController.session
	ui.board.Visible = session ~= nil
	ui.receipt.Visible = session == nil and ended ~= nil
	ui.roster.Visible = session == nil and ended == nil
	if not session then
		return
	end
	local partner = session.partner
	ui.title.Text = if partner then `Trading with {partner.display} (@{partner.name})` else "Trade"
	for _, side in { "give", "get" } do
		for index, tile in ui.offers[side] do
			local item = session[side][index]
			tile.set(item and item.kind, item and item.item)
			tile.name.Text = if item then nameOf(item.kind, item.item) else ""
			tile.mark.Text = if item then KINDS[item.kind] or "" else ""
			tile.frame.BackgroundTransparency = if item then 0.12 else 0.7
		end
		ui.labels[side].Text = `{if side == "give" then "You give" else "You receive"}\n{#session[side]} of 4`
	end
	local reviewing = session.state == "Review" or session.state == "Settling"
	ui.shelf.Visible = not reviewing
	ui.review.Visible = reviewing
	if not reviewing then
		drawMine(session)
	else
		local last = {}
		for _, item in session.give do
			local equipped = (ClientState.profile.loadout :: any)[item.kind] == item.item
			if equipped and Collection.count(ClientState.profile.copies, item.item) <= 1 then
				table.insert(last, nameOf(item.kind, item.item))
			end
		end
		ui.review.Text =
			`You give: {listOf(session.give)}\nYou receive: {listOf(session.get)}\nA swap can't be undone, and what you give away can't be bought again.{if #last
					> 0
				then ` You are wearing {table.concat(last, " and ")}: it comes off.`
				else ""}`
	end
	local settling = session.state == "Settling"
	press(ui.cancel, "Cancel trade", not settling)
	ui.unlock.Visible = session.locked and not settling
	local wait = session.reviewAt - ClientState.now()
	if settling then
		press(ui.main, "Working...", false)
		ui.state.Text = "Saving both sides. Please wait."
	elseif session.state == "Review" then
		local able = wait <= 0 and not session.confirmed
		if able and readyAt == math.huge then
			readyAt = os.clock()
		end
		press(
			ui.main,
			if session.confirmed
				then "Confirmed"
				elseif wait > 0 then `Check it: {math.ceil(wait)}`
				else "Confirm trade",
			able
		)
		ui.state.Text = if session.otherConfirmed
			then "They have confirmed."
			elseif session.confirmed then "Waiting for them to confirm."
			else "Both offers are locked."
	else
		local able = not session.locked and #session.give > 0 and #session.get > 0
		press(ui.main, if session.locked then "Locked" else "Lock offer", able)
		ui.state.Text = if session.otherLocked
			then "They have locked their offer."
			elseif session.locked then "Waiting for them to lock."
			elseif #session.give == 0 then "Tap what you want to give."
			elseif #session.get == 0 then "Waiting for their offer."
			else "Lock it when you are happy."
	end
	if session.state ~= "Review" or session.confirmed or wait > 0 then
		readyAt = math.huge
	end
end
TradeController.draw = draw

local function drawInvite()
	local ui, invite = HUDController.ui.trade, TradeController.invite
	local live = invite ~= nil and HUDController.inLobby()
	ui.invite.Visible = live and not HUDController.hidden
	HUDController.ui.eye.dot.Visible = live and HUDController.hidden
	if live then
		ui.inviteText.Text = `{invite.display} (@{invite.name}) wants to trade. {math.max(
			0,
			math.ceil(invite.expiresAt - ClientState.now())
		)} s`
	end
end

local function names(items: { string }): string
	local list = {}
	for _, item in items do
		table.insert(list, nameOf(Collection.kindOf(item) or "", item))
	end
	return table.concat(list, ", ")
end

local function onState(data: any)
	local ui = HUDController.ui.trade
	if data.kind == "Roster" then
		drawRoster(data)
	elseif data.kind == "Invite" then
		if isBlocked(data.userId) then
			say("Answer", data.id, false)
			return
		end
		TradeController.invite = data
	elseif data.kind == "NoInvite" then
		TradeController.invite = nil
	elseif data.kind == "Session" then
		local old = TradeController.session
		if old and old.id == data.id and data.revision < old.revision then
			return -- an older table that arrived late
		elseif not old or old.id ~= data.id or old.revision ~= data.revision then
			readyAt = math.huge
		end
		TradeController.session, ended = data, nil
		HUDController.hold("Trade")
	elseif data.kind == "Ended" then
		TradeController.session, ended = nil, data
		HUDController.release()
		ui.result.Text = if data.done
			then "TRADE COMPLETE"
			elseif data.pending then "STILL SETTLING"
			else "NO TRADE"
		ui.lines.Text = if data.done
			then `You gave: {names(data.gave)}\nYou received: {names(data.got)}\n\nWith @{data.partner or "somebody who left"}\nReceipt {string.sub(
				data.id,
				1,
				8
			)}. It is in your loadout now.`
			else data.text
		say("Roster")
	end
	draw()
	drawInvite()
end

function TradeController.init()
	local ui = HUDController.ui.trade
	remote(NetNames.TradeState).OnClientEvent:Connect(onState)
	HUDController.onMenu(function(name)
		if name == "Trade" and not TradeController.session then
			say("Roster")
		elseif name ~= "Trade" then
			ended = nil
			draw()
		end
	end)
	ui.open.Activated:Connect(function()
		say("Open", not open)
	end)
	for _, row in ui.rows do
		row.ask.Activated:Connect(function()
			say("Invite", row.userId)
		end)
	end
	local function answer(yes: boolean)
		local invite = TradeController.invite
		if invite then
			TradeController.invite = nil
			say("Answer", invite.id, yes)
			drawInvite()
		end
	end
	ui.accept.Activated:Connect(function()
		answer(true)
	end)
	ui.decline.Activated:Connect(function()
		answer(false)
	end)
	ui.cancel.Activated:Connect(function()
		local session = TradeController.session
		if session and session.state ~= "Settling" then
			say("Cancel", session.id)
		end
	end)
	ui.unlock.Activated:Connect(function()
		local session = TradeController.session
		if session then
			say("Unlock", session.id, session.revision)
		end
	end)
	ui.main.Activated:Connect(function()
		local session = TradeController.session
		if not session then
			return
		elseif session.state == "Editing" and not session.locked then
			say("Lock", session.id, session.revision)
		elseif
			session.state == "Review"
			and not session.confirmed
			-- A press that was meant for the button's last meaning is not a yes.
			and os.clock() - readyAt > 0.35
		then
			say("Confirm", session.id, session.revision)
		end
	end)
	ui.done.Activated:Connect(function()
		ended = nil
		draw()
	end)
	local nextRoster = 0
	RunService.Heartbeat:Connect(function()
		local session = TradeController.session
		if session then
			local left = math.max(0, math.ceil(session.idleAt - ClientState.now()))
			ui.clock.Text = if session.state == "Settling" then "" else `{left} s left`
			if session.state == "Review" then
				draw()
			end
		elseif ui.roster.Visible and ui.panel.Visible and os.clock() > nextRoster then
			nextRoster = os.clock() + 3 -- people come and go
			say("Roster")
		end
		if TradeController.invite then
			if ClientState.now() > TradeController.invite.expiresAt then
				TradeController.invite = nil
			end
			drawInvite()
		end
	end)
	local shown = ClientState.profile
	ClientState.onChange(function()
		if ClientState.profile ~= shown then
			shown = ClientState.profile
			draw()
		end
		drawInvite()
	end)
	draw()
end

return TradeController
