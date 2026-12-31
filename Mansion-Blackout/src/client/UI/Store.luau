--!strict
-- What drops down under Loadout, Shop and Taunt Roles: shelves of item cards. HUDController fills in what each card says.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Preview = require(script.Parent.Preview)
local Theme = require(script.Parent.Theme)

local Store = {}

export type Card = {
	frame: Frame,
	state: TextLabel,
	button: TextButton,
	second: TextButton?,
	item: Catalog.Item,
	slot: string,
}

function Store.build(gui: Instance, size: Vector2)
	local panel = Theme.frame(gui, {
		Name = "Store",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundTransparency = 0.04,
		Visible = false,
		Active = true,
		ZIndex = 4,
	})
	local tabs: { [string]: TextButton } = {}
	for index, slot: string in Catalog.beastSlots do
		tabs[slot] = Theme.button(panel, (Catalog.titles :: { [string]: string })[slot], {
			Name = `Tab_{slot}`,
			Position = UDim2.fromOffset(8 + (index - 1) * 92, 5),
			Size = UDim2.fromOffset(88, 44),
			TextSize = 13,
		})
	end
	local money = Theme.label(panel, "", 11, {
		Name = "Money",
		Position = UDim2.fromOffset(470, 5),
		Size = UDim2.fromOffset(122, 44),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Theme.brass,
	})
	-- A single shelf shows a heading where the loadout shows tabs.
	local heading = Theme.label(panel, "", 13, {
		Name = "Heading",
		Position = UDim2.fromOffset(12, 5),
		Size = UDim2.fromOffset(450, 46),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
	})

	-- Some shelves hold more than fits side by side: those slide.
	local shelves: { [string]: ScrollingFrame } = {}
	for _, slot in Catalog.slots do
		local each = if slot == "taunt" then 180 else 147
		shelves[slot] = Theme.make("ScrollingFrame", {
			Name = `Shelf_{slot}`,
			Position = UDim2.fromOffset(8, 54),
			Size = UDim2.new(1, -16, 0, 220),
			CanvasSize = UDim2.fromOffset(#Catalog.items[slot] * each - 4, 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = if #Catalog.items[slot] * each - 4 > size.X - 16 then 6 else 0,
			ScrollBarImageColor3 = Theme.brass,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			Parent = panel,
		}) :: ScrollingFrame
	end
	local warning =
		Theme.label(panel, "This loadout has no damaging attack. Equip Dead Zone or switch weapons.", 13, {
			Name = "Warning",
			Position = UDim2.new(0, 8, 1, 4),
			Size = UDim2.new(1, -16, 0, 26),
			TextColor3 = Color3.fromRGB(255, 190, 90),
			BackgroundTransparency = 0.15,
			BackgroundColor3 = Theme.ink,
			Visible = false,
		})

	local cards: { Card } = {}
	for _, slot in Catalog.slots do
		for index, item in Catalog.items[slot] do
			local taunt = slot == "taunt"
			local frame = Theme.frame(shelves[slot], {
				Name = `Item_{item.id}`,
				Position = if taunt
					then UDim2.fromOffset((index - 1) * 180, 0)
					else UDim2.fromOffset((index - 1) * 147, 0),
				Size = if taunt then UDim2.fromOffset(176, 212) else UDim2.fromOffset(143, 212),
				BackgroundColor3 = Theme.ink,
				Visible = false,
			})
			task.spawn(Preview, frame, slot, item.id, false)
			if slot == "skin" then
				-- The sign it goes by on the trade table, in the corner of its picture.
				local sign = Theme.frame(frame, {
					Name = "Sign",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 8),
					Size = UDim2.fromOffset(34, 34),
					BackgroundColor3 = Theme.ink,
					ZIndex = 3,
				})
				task.spawn(Preview, sign, slot, item.id, true)
			end
			Theme.label(frame, item.name, 15, {
				Position = UDim2.fromOffset(4, if taunt then 57 else 80),
				Size = UDim2.new(1, -8, 0, 18),
				Font = Enum.Font.GothamBold,
			})
			Theme.label(frame, item.blurb, 11, {
				Position = UDim2.fromOffset(4, if taunt then 75 else 98),
				Size = UDim2.new(1, -8, 0, if taunt then 76 else 40),
				TextColor3 = Theme.muted,
			})
			local state = Theme.label(frame, "", 11, {
				Name = "State",
				Position = UDim2.fromOffset(4, if taunt then 151 else 139),
				Size = UDim2.new(1, -8, 0, if taunt then 14 else 26),
				TextColor3 = Theme.brass,
			})
			local button = Theme.button(frame, "", {
				Name = "Action",
				Position = UDim2.new(0, 5, 1, if taunt then -46 else -50),
				Size = UDim2.new(1, -10, 0, if taunt then 42 else 45),
				TextSize = 14,
			})
			local second = if item.product
				then Theme.button(frame, "", {
					Name = "Robux",
					Position = UDim2.new(0.5, 2, 1, -46),
					Size = UDim2.new(0.5, -7, 0, 42),
					TextSize = 12,
				})
				else nil
			if item.legendary then
				Theme.label(frame, "LEGENDARY", 11, {
					Name = "Legendary",
					Position = UDim2.fromOffset(8, 8),
					Size = UDim2.fromOffset(78, 16),
					Font = Enum.Font.GothamBold,
					TextColor3 = Theme.ink,
					BackgroundColor3 = Theme.brass,
					BackgroundTransparency = 0,
					ZIndex = 3,
				})
			end
			table.insert(cards, {
				frame = frame,
				state = state,
				button = button,
				second = second,
				item = item,
				slot = slot,
			})
		end
	end

	-- Spending trophies on an item always takes a second, separate yes.
	local confirm = Theme.make("TextButton", {
		Name = "Confirm",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.ink,
		BackgroundTransparency = 0.1,
		Visible = false,
		ZIndex = 5,
		Parent = panel,
	}) :: TextButton
	local question = Theme.label(confirm, "", 16, {
		Position = UDim2.fromOffset(30, 20),
		Size = UDim2.new(1, -60, 0, 150),
	})
	local yes = Theme.button(confirm, "Unlock", {
		Name = "Yes",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, -8, 0, 188),
		Size = UDim2.fromOffset(150, 50),
	})
	local no = Theme.button(confirm, "Cancel", {
		Name = "No",
		Position = UDim2.new(0.5, 8, 0, 188),
		Size = UDim2.fromOffset(150, 50),
	})

	return {
		panel = panel,
		tabs = tabs,
		money = money,
		heading = heading,
		cards = cards,
		shelves = shelves,
		warning = warning,
		confirm = confirm,
		question = question,
		yes = yes,
		no = no,
	}
end

return Store
