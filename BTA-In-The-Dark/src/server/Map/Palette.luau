--!strict
local rgb = Color3.fromRGB

local colors: { [string]: Color3 } = {
	floor_wood = rgb(92, 64, 44),
	floor_blue = rgb(74, 62, 58),
	floor_red = rgb(98, 58, 44),
	floor_stone = rgb(108, 110, 116),
	floor_hall = rgb(120, 114, 108),
	floor_cellar = rgb(74, 72, 72),
	wall_Ground = rgb(126, 124, 134),
	wall_Upper = rgb(122, 126, 142),
	wall_Basement = rgb(96, 88, 84),
	panel_wood = rgb(74, 48, 34),
	panel_blue = rgb(48, 62, 92),
	panel_red = rgb(94, 38, 42),
	panel_stone = rgb(86, 92, 98),
	panel_hall = rgb(70, 48, 38),
	panel_cellar = rgb(62, 58, 56),
	roof = rgb(44, 46, 56),
	marble = rgb(188, 184, 178),
	stone = rgb(120, 118, 120),
	slate = rgb(78, 84, 94),
	wood = rgb(112, 74, 48),
	darkwood = rgb(66, 42, 32),
	crate = rgb(128, 94, 62),
	brass = rgb(170, 134, 74),
	steel = rgb(96, 100, 106),
	curtain = rgb(112, 34, 42),
	fabric = rgb(52, 66, 104),
	plaster = rgb(176, 168, 156),
	clay = rgb(132, 82, 62),
	leaf = rgb(52, 78, 52),
	lamp = rgb(255, 224, 170),
	black = rgb(28, 26, 30),
	moon = rgb(46, 62, 104),
}

return colors
