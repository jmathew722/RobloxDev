--!strict
-- /dev: lets the game's creator try every item without earning it. The preview lives in memory, turns
-- the round into a practice round, and never touches saves, wins, credits or purchases.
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

function DevService.toggle(player: Player, isFree: (Player) -> boolean): string
	if not (DevAccess[player.UserId] or Settings.openPreview) then
		return "Not authorized."
	elseif not isFree(player) then
		return "Use /dev in the lobby, between rounds."
	elseif previews[player] then
		previews[player] = nil
		return "Developer preview is off."
	end
	previews[player] = table.clone(Catalog.default)
	return "Developer preview is on. Everything is unlocked and rounds are practice."
end

function DevService.start(isFree: (Player) -> boolean, changed: (Player) -> ())
	local command = Instance.new("TextChatCommand")
	command.Name = "DevPreview"
	command.PrimaryAlias = "/dev"
	command.AutocompleteVisible = false
	-- This runs on the server, with the sender's id supplied by Roblox.
	command.Triggered:Connect(function(source: TextSource)
		local player = Players:GetPlayerByUserId(source.UserId)
		if player then
			local text = DevService.toggle(player, isFree)
			NetworkService.send(
				NetNames.DevStatus,
				player,
				{ preview = DevService.isPreviewing(player), text = text }
			)
			changed(player)
		end
	end)
	command.Parent = TextChatService
	Players.PlayerRemoving:Connect(function(player)
		previews[player] = nil
	end)
end

return DevService
