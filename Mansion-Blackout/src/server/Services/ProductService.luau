--!strict
-- The Great Samurai for Robux, as a developer product: it is a thing that can be traded away and bought again,
-- which a game pass is not. Nothing is given for a closed window or for anything a client says: only for a receipt
-- from Roblox, once, and Roblox is told "granted" only after it is saved.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ProfileRules = require(game:GetService("ReplicatedStorage").Shared.ProfileRules)
local SamuraiRules = require(game:GetService("ReplicatedStorage").Shared.SamuraiRules)
local ProfileService = require(script.Parent.ProfileService)
local Settings = require(script.Parent.Settings)

local ProductService = {}

local config = Settings.values
local price: number? = nil
local ready = false -- Roblox confirms that it is on sale at the price it should be

-- "Pending": no product has been set up. "Unavailable": there is one, but it is not what it should be.
function ProductService.status(): { status: string, price: number? }
	return {
		status = if config.SamuraiProductId <= 0
			then "Pending"
			elseif ready then "NotOwned"
			else "Unavailable",
		price = price,
	}
end

function ProductService.prompt(player: Player)
	if ready and config.SamuraiProductId > 0 then
		MarketplaceService:PromptProductPurchase(player, config.SamuraiProductId)
	end
end

type Receipt = { PlayerId: number, ProductId: number, PurchaseId: string, CurrencySpent: number }

function ProductService.process(receipt: Receipt): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	if
		config.SamuraiProductId <= 0
		or receipt.ProductId ~= config.SamuraiProductId
		or type(receipt.PurchaseId) ~= "string"
		or receipt.PurchaseId == ""
	then
		return later
	end
	-- One write: the receipt and what it paid for, or neither.
	local ok, saved = ProfileService.change(receipt.PlayerId, function(profile)
		return ProfileRules.receipt(
			profile,
			SamuraiRules.ID,
			receipt.PurchaseId,
			receipt.CurrencySpent,
			os.time()
		)
	end)
	return if ok
			and saved
			and ProfileRules.hasReceipt(saved, receipt.PurchaseId)
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else later
end

function ProductService.start(changed: (Player) -> ())
	if config.SamuraiProductId <= 0 then
		warn("[Product] no Great Samurai product id is configured, so Robux cannot buy it yet")
		return
	end
	MarketplaceService.ProcessReceipt = ProductService.process :: any
	task.spawn(function()
		for attempt = 1, 5 do
			local ok, info = pcall(
				MarketplaceService.GetProductInfoAsync,
				MarketplaceService,
				config.SamuraiProductId,
				Enum.InfoType.Product
			)
			if ok and info then
				price = info.PriceInRobux
				ready = info.IsForSale == true and price == config.SamuraiRobux
				if not ready then
					warn(`[Product] the Great Samurai is not on sale for {config.SamuraiRobux} Robux`)
				end
				for _, player in Players:GetPlayers() do
					changed(player)
				end
				return
			end
			task.wait(2 ^ attempt)
		end
	end)
end

return ProductService
