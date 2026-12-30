--!strict
-- The small effects of each Beast skin, as numbers. Decoration only: they give no light, freeze nobody, jump
-- to nobody and are drawn only for people who already see the Beast in the open.

export type Profile = {
	motes: number, -- drifting bits a second, on Medium
	crackle: number?, -- sparks thrown now and then
	trail: ColorSequence?, -- behind a swing or a fist
	seconds: number, -- how long a trail stays
}

local rgb = Color3.fromRGB
local SkinFx: { [string]: Profile } = {
	Default = { motes = 0, trail = ColorSequence.new(rgb(196, 200, 212), rgb(90, 94, 108)), seconds = 0.14 },
	Fire = { motes = 5, trail = ColorSequence.new(rgb(255, 150, 60), rgb(140, 36, 16)), seconds = 0.2 },
	Ice = { motes = 5, trail = ColorSequence.new(rgb(214, 240, 250), rgb(110, 170, 210)), seconds = 0.2 },
	Electric = {
		motes = 3,
		crackle = 5,
		trail = ColorSequence.new(rgb(200, 196, 255), rgb(110, 84, 220)),
		seconds = 0.16,
	},
	DarkLord = { motes = 0, trail = ColorSequence.new(rgb(196, 40, 66), rgb(50, 12, 24)), seconds = 0.18 },
}

return SkinFx
