--!strict
-- The game passes for the Ice and Electric skins. Roblox is the only record of who bought one: nothing
-- here is ever saved, and any doubt means "not owned". Passes change looks only.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Settings = require(script.Parent.Settings)

local PassService = {}

export type Status = "Unavailable" | "Unknown" | "NotOwned" | "Owned"
export type Pass = { id: number, price: number?, onSale: boolean, owners: { [Player]: Status } }

local passes: { [string]: Pass } = {
	Ice = { id = Settings.values.IcePassId, onSale = false, owners = {} },
	Electric = { id = Settings.values.ElectricPassId, onSale = false, owners = {} },
}
local changed: (Player) -> () = function(_player) end

local function statusOf(pass: Pass, player: Player): { status: Status, price: number? }
	if pass.id <= 0 then
		return { status = "Unavailable" }
	end
	local status: Status = pass.owners[player] or "Unknown"
	if status == "NotOwned" and not pass.onSale then
		status = "Unavailable"
	end
	return { status = status, price = pass.price }
end

function PassService.status(player: Player): { [string]: { status: Status, price: number? } }
	local list = {}
	for skin, pass in passes do
		list[skin] = statusOf(pass, player)
	end
	return list
end

-- Only the passes Roblox has confirmed.
function PassService.owned(player: Player): { [string]: boolean }
	local list = {}
	for skin, pass in passes do
		if pass.owners[player] == "Owned" then
			list[skin] = true
		end
	end
	return list
end

-- Asks Roblox again. A failed call never changes a known answer. Yields.
local function refresh(player: Player, pass: Pass)
	if pass.id <= 0 then
		return
	end
	local ok, owned =
		pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.id)
	if player.Parent ~= Players then
		return
	end
	if ok then
		pass.owners[player] = if owned then "Owned" else "NotOwned"
	else
		pass.owners[player] = pass.owners[player] or "Unknown"
		warn(`[Pass] ownership check failed: {owned}`)
	end
	changed(player)
end

function PassService.refresh(player: Player, skin: any)
	local pass = type(skin) == "string" and passes[skin]
	if pass then
		refresh(player, pass)
	end
end

function PassService.prompt(player: Player, skin: any)
	local pass = type(skin) == "string" and passes[skin]
	if pass and statusOf(pass, player).status == "NotOwned" then
		MarketplaceService:PromptGamePassPurchase(player, pass.id)
	end
end

function PassService.start(onChange: (Player) -> ())
	changed = onChange
	Players.PlayerRemoving:Connect(function(player)
		for _, pass in passes do
			pass.owners[player] = nil
		end
	end)
	local function checkAll(player: Player)
		for _, pass in passes do
			task.spawn(refresh, player, pass)
		end
	end
	for skin, pass in passes do
		if pass.id <= 0 then
			warn(`[Pass] no {skin} pass id is configured, so the shop shows it as unavailable`)
			continue
		end
		-- The price shown is always the one Roblox reports.
		task.spawn(function()
			for attempt = 1, 5 do
				local ok, info = pcall(
					MarketplaceService.GetProductInfoAsync,
					MarketplaceService,
					pass.id,
					Enum.InfoType.GamePass
				)
				if ok and info then
					pass.price, pass.onSale = info.PriceInRobux, info.IsForSale == true
					for _, player in Players:GetPlayers() do
						changed(player)
					end
					return
				end
				task.wait(2 ^ attempt)
			end
		end)
	end
	-- "Finished" only means the window closed; ownership is checked again before anything is granted.
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id)
		for _, pass in passes do
			if pass.id == id then
				refresh(player, pass)
			end
		end
	end)
	Players.PlayerAdded:Connect(checkAll)
	for _, player in Players:GetPlayers() do
		checkAll(player)
	end
end

return PassService
