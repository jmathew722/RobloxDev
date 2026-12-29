--!strict
-- The Ice Beast game pass. Roblox is the only record of who owns it: nothing here is ever saved, and
-- any doubt means "not owned". The pass changes looks only.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Settings = require(script.Parent.Settings)

local PassService = {}

export type Status = "Unavailable" | "Unknown" | "NotOwned" | "Owned"

local passId: number = Settings.values.IcePassId
local owners: { [Player]: Status } = {}
local price: number? = nil
local onSale = false
local changed: (Player) -> () = function(_player) end

function PassService.status(player: Player): { status: Status, price: number? }
	if passId <= 0 then
		return { status = "Unavailable" }
	end
	local status: Status = owners[player] or "Unknown"
	if status == "NotOwned" and not onSale then
		status = "Unavailable"
	end
	return { status = status, price = price }
end

function PassService.owns(player: Player): boolean
	return owners[player] == "Owned"
end

-- Asks Roblox again. A failed call never changes a known answer. Yields.
function PassService.refresh(player: Player)
	if passId <= 0 then
		return
	end
	local ok, owned =
		pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
	if player.Parent ~= Players then
		return
	end
	if ok then
		owners[player] = if owned then "Owned" else "NotOwned"
	else
		owners[player] = owners[player] or "Unknown"
		warn(`[Pass] ownership check failed: {owned}`)
	end
	changed(player)
end

function PassService.prompt(player: Player)
	if PassService.status(player).status == "NotOwned" then
		MarketplaceService:PromptGamePassPurchase(player, passId)
	end
end

function PassService.start(onChange: (Player) -> ())
	changed = onChange
	Players.PlayerRemoving:Connect(function(player)
		owners[player] = nil
	end)
	if passId <= 0 then
		warn("[Pass] no Ice Beast pass id is configured, so the shop shows it as unavailable")
		return
	end
	-- The price shown is always the one Roblox reports.
	task.spawn(function()
		for attempt = 1, 5 do
			local ok, info = pcall(
				MarketplaceService.GetProductInfoAsync,
				MarketplaceService,
				passId,
				Enum.InfoType.GamePass
			)
			if ok and info then
				price, onSale = info.PriceInRobux, info.IsForSale == true
				for _, player in Players:GetPlayers() do
					changed(player)
				end
				return
			end
			task.wait(2 ^ attempt)
		end
	end)
	-- "Finished" only means the window closed; ownership is checked again before anything is granted.
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id)
		if id == passId then
			PassService.refresh(player)
		end
	end)
	Players.PlayerAdded:Connect(PassService.refresh)
	for _, player in Players:GetPlayers() do
		task.spawn(PassService.refresh, player)
	end
end

return PassService
