--!strict
-- Developer preview: lets the game's creator try every item, with every stat at 5, without earning it.
-- Turned on by /dev or by the button in the Admin Room. It lives in memory, makes the round a practice
-- round, and never touches saves, wins, trophies or purchases.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local DevAccess = require(script.Parent.DevAccess)
local NetworkService = require(script.Parent.NetworkService)
local Settings = require(script.Parent.Settings)

local DevService = {}

local previews: { [Player]: Catalog.Loadout } = {}
local changed: (Player) -> () = function(_player) end

-- The preview loadout, or nil when this player is playing normally.
function DevService.loadout(player: Player): Catalog.Loadout?
	return previews[player]
end

function DevService.isPreviewing(player: Player): boolean
	return previews[player] ~= nil
end

function DevService.anyPreview(): boolean
	return next(previews) ~= nil
end

function DevService.choose(player: Player, slot: string, id: string)
	local loadout = previews[player]
	if loadout and Catalog.find(slot, id) then
		local copy = table.clone(loadout) :: any
		copy[slot] = id
		previews[player] = copy
	end
end

-- The only test of who a developer is. Nothing typed or sent by a client counts.
function DevService.isAuthorized(player: Player): boolean
	return DevAccess[player.UserId] == true or Settings.openPreview
end

function DevService.set(player: Player, on: boolean, isFree: (Player) -> boolean): string
	if not DevService.isAuthorized(player) then
		return "Not authorized."
	elseif not isFree(player) then
		return "The developer preview can only change in the lobby, between rounds."
	elseif not on then
		previews[player] = nil
		return "Developer preview is off."
	end
	previews[player] = previews[player] or table.clone(Catalog.default)
	return "MAX PREVIEW ACTIVE: all items and Taunt Roles, stats 5/5. Practice only, no saved rewards."
end

function DevService.toggle(player: Player, isFree: (Player) -> boolean): string
	return DevService.set(player, previews[player] == nil, isFree)
end

-- Tells the player and refreshes what they see.
function DevService.announce(player: Player, text: string)
	NetworkService.send(
		NetNames.DevStatus,
		player,
		{ preview = DevService.isPreviewing(player), text = text }
	)
	changed(player)
end

function DevService.start(isFree: (Player) -> boolean, onChange: (Player) -> ())
	changed = onChange
	local command = Instance.new("TextChatCommand")
	command.Name = "DevPreview"
	command.PrimaryAlias = "/dev"
	command.AutocompleteVisible = false
	-- This runs on the server, with the sender's id supplied by Roblox.
	command.Triggered:Connect(function(source: TextSource)
		local player = Players:GetPlayerByUserId(source.UserId)
		if player then
			DevService.announce(player, DevService.toggle(player, isFree))
		end
	end)
	command.Parent = TextChatService
	Players.PlayerRemoving:Connect(function(player)
		previews[player] = nil
	end)
end

return DevService
