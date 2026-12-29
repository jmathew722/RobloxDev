--!strict
-- What drops down under Loadout and Shop: four tabs of item cards. HUDController fills in what each card says.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Preview = require(script.Parent.Preview)
local Theme = require(script.Parent.Theme)

local Store = {}

export type Card = { frame: Frame, state: TextLabel, button: TextButton, item: Catalog.Item, slot: string }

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
	for index, slot: string in Catalog.slots do
		tabs[slot] = Theme.button(panel, (Catalog.titles :: { [string]: string })[slot], {
			Name = `Tab_{slot}`,
			Position = UDim2.fromOffset(8 + (index - 1) * 98, 5),
			Size = UDim2.fromOffset(94, 44),
			TextSize = 14,
		})
	end
	local money = Theme.label(panel, "", 12, {
		Name = "Money",
		Position = UDim2.fromOffset(402, 5),
		Size = UDim2.fromOffset(186, 44),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Theme.brass,
	})
	-- The shop has one shelf, so it shows a heading where the loadout shows tabs.
	local heading = Theme.label(
		panel,
		"Beast skins: looks only, no advantage.\nA rare drop you already own pays trophies instead.",
		13,
		{
			Name = "Heading",
			Position = UDim2.fromOffset(12, 5),
			Size = UDim2.fromOffset(380, 44),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.GothamBold,
		}
	)

	local cards: { Card } = {}
	for _, slot in Catalog.slots do
		for index, item in Catalog.items[slot] do
			local frame = Theme.frame(panel, {
				Name = `Item_{item.id}`,
				Position = UDim2.fromOffset(8 + (index - 1) * 147, 54),
				Size = UDim2.fromOffset(143, 216),
				BackgroundColor3 = Theme.ink,
				Visible = false,
			})
			task.spawn(Preview, frame, slot, item.id)
			Theme.label(frame, item.name, 15, {
				Position = UDim2.fromOffset(4, 80),
				Size = UDim2.new(1, -8, 0, 18),
				Font = Enum.Font.GothamBold,
			})
			Theme.label(frame, item.blurb, 11, {
				Position = UDim2.fromOffset(4, 98),
				Size = UDim2.new(1, -8, 0, 40),
				TextColor3 = Theme.muted,
			})
			local state = Theme.label(frame, "", 11, {
				Name = "State",
				Position = UDim2.fromOffset(4, 139),
				Size = UDim2.new(1, -8, 0, 26),
				TextColor3 = Theme.brass,
			})
			local button = Theme.button(frame, "", {
				Name = "Action",
				Position = UDim2.new(0, 5, 1, -50),
				Size = UDim2.new(1, -10, 0, 45),
				TextSize = 14,
			})
			table.insert(cards, { frame = frame, state = state, button = button, item = item, slot = slot })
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
	local question = Theme.label(confirm, "", 17, {
		Position = UDim2.fromOffset(30, 60),
		Size = UDim2.new(1, -60, 0, 80),
	})
	local yes = Theme.button(confirm, "Unlock", {
		Name = "Yes",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, -8, 0, 160),
		Size = UDim2.fromOffset(150, 50),
	})
	local no = Theme.button(confirm, "Cancel", {
		Name = "No",
		Position = UDim2.new(0.5, 8, 0, 160),
		Size = UDim2.fromOffset(150, 50),
	})

	return {
		panel = panel,
		tabs = tabs,
		money = money,
		heading = heading,
		cards = cards,
		confirm = confirm,
		question = question,
		yes = yes,
		no = no,
	}
end

return Store
