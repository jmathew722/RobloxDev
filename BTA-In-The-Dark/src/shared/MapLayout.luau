--!strict
-- The mansion as data. The server builds real Parts from it and the Seeker's client builds the
-- black-and-white view from it, so collision and outlines cannot drift apart.
-- Plain numbers only (no Vector3), deterministic, and free of Roblox services: tests run it offline.
-- Units are studs. x runs west to east, z runs back (-) to front (+), y is up.

local MapLayout = {}

MapLayout.STORY = 16 -- floor to floor
MapLayout.CEILING = 15 -- clear height inside a room
MapLayout.WALL = 1
MapLayout.DOOR_HEIGHT = 9
MapLayout.LOBBY = { x = 600, y = 0, z = 0 }

export type Room = {
	id: string,
	name: string,
	floor: string,
	y: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	wing: string,
	theme: string,
	corridor: boolean,
	sealed: boolean,
	props: string,
}
export type Box = {
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	kind: string, -- slab | wall | stair | prop | rail | trim (trim is decoration only)
	color: string,
	material: string,
	room: string?,
	outlined: boolean,
	prefab: string?,
}
export type Edge = { x: number, y: number, z: number, length: number, axis: string, room: string }
export type Door = {
	a: string,
	b: string,
	axis: string,
	at: number,
	line: number,
	width: number,
	height: number,
	y: number,
}
export type Stair = {
	id: string,
	lower: string,
	upper: string,
	axis: string,
	from: number, -- coordinate of the bottom end
	to: number, -- coordinate of the top end
	c0: number, -- cross-axis range
	c1: number,
	y: number, -- floor height at the bottom
}
export type Spot = { x: number, y: number, z: number, room: string, wing: string }
export type Light = { x: number, y: number, z: number, range: number, room: string }
export type Layout = {
	rooms: { Room },
	byId: { [string]: Room },
	doors: { Door },
	stairs: { Stair },
	boxes: { Box },
	edges: { Edge },
	lights: { Light },
	hiderSpawns: { Spot },
	seekerSpawn: Spot,
	holdingSpawn: Spot,
	skippedProps: number,
}

local FLOOR_Y: { [string]: number } = { Basement = -16, Ground = 0, Upper = 16 }

-- id, display name, floor, x0, x1, z0, z1, wing, theme, props
local ROOMS: { { any } } = {
	-- Ground: west wing
	{
		"conservatory",
		"Conservatory",
		"Ground",
		-120,
		-72,
		-90,
		-42,
		"GW",
		"stone",
		"hedge*5 plant*4 statue bench*2",
	},
	{
		"parlor",
		"Parlor",
		"Ground",
		-120,
		-72,
		-42,
		-6,
		"GW",
		"blue",
		"fireplace nook sofa*2 armchair*2 table screen",
	},
	{
		"office",
		"Office",
		"Ground",
		-120,
		-72,
		-6,
		30,
		"GW",
		"wood",
		"desk*2 bookshelf*3 wardrobe armchair*2 screen",
	},
	{
		"library",
		"Library",
		"Ground",
		-120,
		-72,
		30,
		90,
		"GW",
		"wood",
		"bookshelf*5 stacks*7 desk armchair*2",
	},
	-- Ground: east wing
	{
		"sunroom",
		"Sunroom",
		"Ground",
		72,
		120,
		-90,
		-42,
		"GE",
		"stone",
		"sofa*2 plant*6 hedge*2 table bench*2",
	},
	{
		"kitchen",
		"Kitchen",
		"Ground",
		72,
		120,
		-42,
		6,
		"GE",
		"stone",
		"counter*4 fridge*2 island*3 rack*2 nook",
	},
	{ "pantry", "Pantry", "Ground", 72, 120, 6, 30, "GE", "stone", "rack*4 crates*4 barrels*2" },
	{
		"dining_hall",
		"Dining Hall",
		"Ground",
		72,
		120,
		30,
		90,
		"GE",
		"red",
		"longtable*3 dresser*2 fireplace nook clock screen*2",
	},
	-- Ground: centre
	{
		"entrance",
		"Grand Entrance",
		"Ground",
		-24,
		24,
		54,
		90,
		"GC",
		"red",
		"statue*2 clock plant*2 bench*2",
	},
	{
		"cloakroom",
		"Cloakroom",
		"Ground",
		-60,
		-24,
		54,
		90,
		"GC",
		"wood",
		"wardrobe*4 screen*2 bench trunk*2",
	},
	{
		"trophy_room",
		"Trophy Room",
		"Ground",
		24,
		60,
		54,
		90,
		"GC",
		"wood",
		"statue*4 fireplace armchair*2 bookshelf*2",
	},
	{
		"foyer",
		"Foyer",
		"Ground",
		-60,
		60,
		18,
		54,
		"GC",
		"red",
		"@pillar:-24:-10 @pillar:24:-10 @pillar:-14:12 @pillar:14:12 @pillar:44:0 plant*4 bench*2 statue*2",
	},
	{ "cross_hall", "Cross Hall", "Ground", -60, 60, 6, 18, "GC", "hall", "" },
	{
		"ballroom",
		"Ballroom",
		"Ground",
		-60,
		36,
		-54,
		6,
		"GC",
		"blue",
		"@pillar:-32:-14 @pillar:-12:-14 @pillar:12:-14 @pillar:32:-14 @pillar:-32:14 @pillar:-12:14 @pillar:12:14 @pillar:32:14 piano nook*4 sofa*3 screen*2",
	},
	{ "stair_hall", "Stair Hall", "Ground", 36, 60, -54, 6, "GC", "wood", "clock" },
	{ "service_hall", "Service Hall", "Ground", -60, 60, -66, -54, "GC", "hall", "" },
	{
		"smoking_room",
		"Smoking Room",
		"Ground",
		-60,
		-20,
		-90,
		-66,
		"GC",
		"wood",
		"fireplace armchair*3 screen wardrobe",
	},
	{ "chapel", "Chapel", "Ground", -20, 20, -90, -66, "GC", "stone", "pew*4 statue*2 nook" },
	{ "scullery", "Scullery", "Ground", 20, 60, -90, -66, "GC", "stone", "counter*2 washer*2 rack*2 crates" },
	{ "west_hall", "West Hall", "Ground", -72, -60, -90, 90, "GW", "hall", "" },
	{ "east_hall", "East Hall", "Ground", 60, 72, -90, 90, "GE", "hall", "" },
	-- Upper: west wing
	{
		"linen_closet",
		"Linen Closet",
		"Upper",
		-120,
		-72,
		-90,
		-66,
		"UW",
		"wood",
		"rack*4 wardrobe*2 trunk*2 screen",
	},
	{
		"guest_a",
		"Guest Room A",
		"Upper",
		-120,
		-72,
		-66,
		-30,
		"UW",
		"blue",
		"bed*2 wardrobe*2 dresser nook screen",
	},
	{ "study", "Study", "Upper", -120, -72, -30, 12, "UW", "wood", "desk*2 bookshelf*4 stacks*2 armchair*2" },
	{
		"dressing_room",
		"Dressing Room",
		"Upper",
		-120,
		-72,
		12,
		36,
		"UW",
		"red",
		"wardrobe*4 screen*3 dresser*2",
	},
	{
		"master_bedroom",
		"Master Bedroom",
		"Upper",
		-120,
		-72,
		36,
		90,
		"UW",
		"red",
		"bed fireplace wardrobe*2 nook*2 sofa*2 dresser screen*2",
	},
	-- Upper: east wing
	{
		"guest_b",
		"Guest Room B",
		"Upper",
		72,
		120,
		-90,
		-48,
		"UE",
		"blue",
		"bed*2 wardrobe*2 dresser nook screen*2",
	},
	{
		"game_room",
		"Game Room",
		"Upper",
		72,
		120,
		-48,
		0,
		"UE",
		"wood",
		"billiard*2 armchair*3 bookshelf*2 screen nook",
	},
	{
		"sewing_room",
		"Sewing Room",
		"Upper",
		72,
		120,
		0,
		36,
		"UE",
		"blue",
		"mannequin*5 desk*2 rack*2 wardrobe screen",
	},
	{
		"music_room",
		"Music Room",
		"Upper",
		72,
		120,
		36,
		90,
		"UE",
		"red",
		"piano*2 nook*2 bench*3 screen*3 bookshelf*2",
	},
	-- Upper: centre
	{
		"long_gallery",
		"Long Gallery",
		"Upper",
		-60,
		60,
		54,
		90,
		"UC",
		"red",
		"statue*6 bench*4 partition*4 nook*2",
	},
	{
		"balcony_hall",
		"Balcony Hall",
		"Upper",
		-60,
		60,
		18,
		54,
		"UC",
		"red",
		"@pillar:-34:0 @pillar:34:0 plant*4 bench*3 statue*2",
	},
	{ "upper_cross", "Upper Cross Hall", "Upper", -60, 60, 6, 18, "UC", "hall", "" },
	{ "theatre", "Private Theatre", "Upper", -60, -12, -54, 6, "UC", "red", "pew*8 nook*3 partition" },
	{ "map_room", "Map Room", "Upper", -12, 36, -54, 6, "UC", "wood", "island*2 bookshelf*4 stacks*3 desk" },
	{ "upper_stair_hall", "Upper Stair Hall", "Upper", 36, 60, -54, 6, "UC", "wood", "clock" },
	{ "upper_back_hall", "Upper Back Hall", "Upper", -60, 60, -66, -54, "UC", "hall", "" },
	{ "bathroom", "Bathroom", "Upper", -60, -20, -90, -66, "UC", "stone", "bathtub*2 screen*3 dresser" },
	{ "nursery", "Nursery", "Upper", -20, 20, -90, -66, "UC", "blue", "bed trunk*3 wardrobe screen" },
	{ "trunk_room", "Trunk Room", "Upper", 20, 60, -90, -66, "UC", "wood", "trunk*4 crates*3 wardrobe" },
	{ "upper_west_hall", "Upper West Hall", "Upper", -72, -60, -90, 90, "UW", "hall", "" },
	{ "upper_east_hall", "Upper East Hall", "Upper", 60, 72, -90, 90, "UE", "hall", "" },
	-- Basement
	{ "cellar_landing", "Cellar Landing", "Basement", -60, -24, 18, 54, "BW", "cellar", "barrels*2 crates" },
	{
		"wine_cellar",
		"Wine Cellar",
		"Basement",
		-24,
		24,
		18,
		54,
		"BC",
		"cellar",
		"rack*2 stacks*5 barrels*4",
	},
	{
		"storage_vault",
		"Storage Vault",
		"Basement",
		24,
		60,
		18,
		54,
		"BE",
		"cellar",
		"stacks*2 crates*5 trunk*3 rack*3 screen",
	},
	{ "servants_corridor", "Servants' Corridor", "Basement", -60, 60, 6, 18, "BC", "hall", "" },
	{ "boiler_room", "Boiler Room", "Basement", -60, -12, -30, 6, "BW", "cellar", "boiler*4 crates*2 rack" },
	{ "laundry", "Laundry", "Basement", -12, 36, -30, 6, "BC", "stone", "washer*3 counter*2 screen*3 rack" },
	{
		"lower_stair_hall",
		"Lower Stair Hall",
		"Basement",
		36,
		60,
		-66,
		6,
		"BE",
		"cellar",
		"rack*2 barrels*2 crates",
	},
	{ "workshop", "Workshop", "Basement", -60, -12, -66, -30, "BW", "cellar", "workbench*3 crates*3 rack*2" },
	{
		"utility_room",
		"Utility Room",
		"Basement",
		-12,
		36,
		-66,
		-30,
		"BC",
		"cellar",
		"boiler crates*2 rack*2 workbench barrels*2",
	},
	-- The Seeker waits here during the hide phase. It has no door by design.
	{ "holding", "Sealed Vestibule", "Ground", -14, 14, 130, 158, "X", "stone", "" },
}

-- room a, room b, position along the shared wall (nil = middle), width (nil = 6)
local DOORS: { { any } } = {
	{ "conservatory", "west_hall" },
	{ "conservatory", "parlor", -100 },
	{ "parlor", "west_hall" },
	{ "parlor", "office", -90 },
	{ "office", "west_hall" },
	{ "office", "library", -104 },
	{ "library", "west_hall", 44 },
	{ "library", "west_hall", 78 },
	{ "sunroom", "east_hall" },
	{ "sunroom", "kitchen", 100 },
	{ "kitchen", "east_hall" },
	{ "kitchen", "pantry", 90 },
	{ "pantry", "east_hall" },
	{ "pantry", "dining_hall", 104 },
	{ "dining_hall", "east_hall", 42 },
	{ "dining_hall", "east_hall", 78 },
	{ "entrance", "foyer", 0, 10 },
	{ "entrance", "cloakroom", 80 },
	{ "entrance", "trophy_room", 80 },
	{ "cloakroom", "west_hall", 66 },
	{ "cloakroom", "foyer", -32 },
	{ "trophy_room", "east_hall", 66 },
	{ "trophy_room", "foyer", 42 },
	{ "foyer", "west_hall", 28 },
	{ "foyer", "east_hall", 36 },
	{ "foyer", "cross_hall", -34, 8 },
	{ "foyer", "cross_hall", 34, 8 },
	{ "cross_hall", "west_hall", 12, 9 },
	{ "cross_hall", "east_hall", 12, 9 },
	{ "cross_hall", "ballroom", -12, 10 },
	{ "ballroom", "west_hall", -24 },
	{ "ballroom", "service_hall", -40 },
	{ "ballroom", "service_hall", 16 },
	{ "ballroom", "stair_hall", -16 },
	{ "stair_hall", "cross_hall", 42 },
	{ "stair_hall", "service_hall", 53 },
	{ "stair_hall", "east_hall", -40 },
	{ "service_hall", "west_hall", -60, 9 },
	{ "service_hall", "east_hall", -60, 9 },
	{ "smoking_room", "service_hall" },
	{ "smoking_room", "west_hall", -80 },
	{ "smoking_room", "chapel", -84 },
	{ "chapel", "service_hall" },
	{ "scullery", "service_hall" },
	{ "scullery", "east_hall", -80 },
	{ "scullery", "chapel", -84 },

	{ "linen_closet", "upper_west_hall" },
	{ "linen_closet", "guest_a", -108 },
	{ "guest_a", "upper_west_hall" },
	{ "guest_a", "study", -84 },
	{ "study", "upper_west_hall" },
	{ "study", "dressing_room", -108 },
	{ "dressing_room", "upper_west_hall" },
	{ "dressing_room", "master_bedroom", -86 },
	{ "master_bedroom", "upper_west_hall", 72 },
	{ "guest_b", "upper_east_hall" },
	{ "guest_b", "game_room", 104 },
	{ "game_room", "upper_east_hall" },
	{ "game_room", "sewing_room", 84 },
	{ "sewing_room", "upper_east_hall" },
	{ "sewing_room", "music_room", 108 },
	{ "music_room", "upper_east_hall", 72 },
	{ "long_gallery", "balcony_hall", -40, 8 },
	{ "long_gallery", "balcony_hall", 40, 8 },
	{ "long_gallery", "upper_west_hall", 72, 8 },
	{ "long_gallery", "upper_east_hall", 72, 8 },
	{ "balcony_hall", "upper_west_hall", 36, 8 },
	{ "balcony_hall", "upper_east_hall", 36, 8 },
	{ "balcony_hall", "upper_cross", -26, 8 },
	{ "balcony_hall", "upper_cross", 26, 8 },
	{ "upper_cross", "upper_west_hall", 12, 9 },
	{ "upper_cross", "upper_east_hall", 12, 9 },
	{ "theatre", "upper_cross", -36, 8 },
	{ "theatre", "upper_west_hall", -40 },
	{ "theatre", "map_room", -46 },
	{ "map_room", "upper_cross", 12 },
	{ "map_room", "upper_back_hall", 12 },
	{ "map_room", "upper_stair_hall", -16 },
	{ "upper_stair_hall", "upper_cross", 42 },
	{ "upper_stair_hall", "upper_back_hall", 50 },
	{ "upper_stair_hall", "upper_east_hall", -40 },
	{ "theatre", "upper_back_hall", -26 },
	{ "upper_back_hall", "upper_west_hall", -60, 9 },
	{ "upper_back_hall", "upper_east_hall", -60, 9 },
	{ "bathroom", "upper_back_hall" },
	{ "bathroom", "upper_west_hall", -80 },
	{ "nursery", "upper_back_hall" },
	{ "nursery", "bathroom", -84 },
	{ "trunk_room", "upper_back_hall" },
	{ "trunk_room", "upper_east_hall", -80 },
	{ "trunk_room", "nursery", -84 },

	{ "cellar_landing", "servants_corridor" },
	{ "cellar_landing", "wine_cellar", 28 },
	{ "wine_cellar", "servants_corridor" },
	{ "wine_cellar", "storage_vault", 44 },
	{ "storage_vault", "servants_corridor" },
	{ "servants_corridor", "boiler_room" },
	{ "servants_corridor", "laundry" },
	{ "servants_corridor", "lower_stair_hall", 53 },
	{ "boiler_room", "laundry", -22 },
	{ "boiler_room", "workshop", -48 },
	{ "laundry", "utility_room", 24 },
	{ "laundry", "lower_stair_hall", -10 },
	{ "workshop", "utility_room", -58 },
	{ "utility_room", "lower_stair_hall", -59 },
}

local STAIRS: { Stair } = {
	{
		id = "grand",
		lower = "foyer",
		upper = "balcony_hall",
		axis = "x",
		from = -12,
		to = 12,
		c0 = 22,
		c1 = 32,
		y = 0,
	},
	{
		id = "service",
		lower = "stair_hall",
		upper = "upper_stair_hall",
		axis = "z",
		from = -4,
		to = -28,
		c0 = 49,
		c1 = 59,
		y = 0,
	},
	{
		id = "cellar_east",
		lower = "lower_stair_hall",
		upper = "stair_hall",
		axis = "z",
		from = -52,
		to = -28,
		c0 = 37,
		c1 = 46,
		y = -16,
	},
	{
		id = "cellar_west",
		lower = "cellar_landing",
		upper = "foyer",
		axis = "x",
		from = -52,
		to = -28,
		c0 = 43,
		c1 = 52,
		y = -16,
	},
}
local STEPS = 16

local HIDER_SPAWN_ROOMS = {
	"conservatory",
	"parlor",
	"library",
	"sunroom",
	"kitchen",
	"dining_hall",
	"smoking_room",
	"scullery",
	"chapel",
	"guest_a",
	"study",
	"master_bedroom",
	"guest_b",
	"game_room",
	"music_room",
	"theatre",
	"nursery",
	"map_room",
	"wine_cellar",
	"storage_vault",
	"boiler_room",
	"laundry",
	"workshop",
}

-- Prefab parts: x, bottom y, z, sx, sy, sz, color, material, outlined.
-- Depth runs along z; a wall prop's back is at -z.
type Prefab = { w: number, d: number, wall: boolean, parts: { { any } } }
local PREFABS: { [string]: Prefab } = {
	pillar = { w = 3, d = 3, wall = false, parts = { { 0, 0, 0, 3, 15, 3, "marble", "Marble", true } } },
	bookshelf = {
		w = 7,
		d = 1.8,
		wall = true,
		parts = {
			{ 0, 0, 0, 7, 9.5, 1.8, "darkwood", "Wood", true },
			{ 0, 4.6, 0.86, 6.6, 0.25, 0.2, "brass", "Metal", false },
		},
	},
	stacks = {
		w = 11,
		d = 2,
		wall = false,
		parts = {
			{ 0, 0, 0, 11, 9.5, 2, "darkwood", "Wood", true },
			{ 0, 9.5, 0, 11.4, 0.4, 2.4, "wood", "Wood", false },
		},
	},
	wardrobe = {
		w = 6.4,
		d = 4,
		wall = true,
		parts = {
			{ 0, 0, -1.85, 6.4, 9, 0.3, "darkwood", "Wood", false },
			{ -3.05, 0, 0, 0.3, 9, 4, "darkwood", "Wood", true },
			{ 3.05, 0, 0, 0.3, 9, 4, "darkwood", "Wood", true },
			{ 0, 9, 0, 6.6, 0.4, 4.2, "wood", "Wood", true },
			{ -1.5, 0, 1.85, 2.8, 9, 0.3, "wood", "Wood", true },
		},
	},
	nook = {
		w = 9,
		d = 4.6,
		wall = true,
		parts = {
			{ -1.6, 0, 2, 5.8, 11, 0.5, "curtain", "Fabric", true },
			{ 0, 11, 2, 9, 0.6, 0.7, "brass", "Metal", true },
			{ 4.3, 0, 2, 0.4, 11, 0.5, "brass", "Metal", false },
		},
	},
	fireplace = {
		w = 9,
		d = 2.4,
		wall = true,
		parts = {
			{ 0, 0, 0, 9, 6.5, 2.4, "stone", "Slate", true },
			{ 0, 6.5, 0.1, 10, 0.6, 2.8, "marble", "Marble", true },
			{ 0, 7.1, -0.4, 6, 7.9, 1.6, "stone", "Slate", true },
		},
	},
	dresser = { w = 5.5, d = 2.2, wall = true, parts = { { 0, 0, 0, 5.5, 4.2, 2.2, "wood", "Wood", true } } },
	counter = { w = 9, d = 2.6, wall = true, parts = { { 0, 0, 0, 9, 3.6, 2.6, "slate", "Slate", true } } },
	fridge = { w = 3.4, d = 3, wall = true, parts = { { 0, 0, 0, 3.4, 8, 3, "steel", "Metal", true } } },
	rack = { w = 8, d = 2.4, wall = true, parts = { { 0, 0, 0, 8, 8.5, 2.4, "wood", "WoodPlanks", true } } },
	clock = {
		w = 2.4,
		d = 1.8,
		wall = true,
		parts = {
			{ 0, 0, 0, 2.4, 9.5, 1.8, "darkwood", "Wood", true },
			{ 0, 6.8, 0.85, 1.6, 1.6, 0.2, "lamp", "SmoothPlastic", true },
		},
	},
	desk = {
		w = 7,
		d = 3.4,
		wall = false,
		parts = {
			{ 0, 3, 0, 7, 0.5, 3.4, "wood", "Wood", true },
			{ -2.9, 0, 0, 1.1, 3, 3, "darkwood", "Wood", true },
			{ 2.9, 0, 0, 1.1, 3, 3, "darkwood", "Wood", true },
		},
	},
	table = {
		w = 6,
		d = 4,
		wall = false,
		parts = {
			{ 0, 2.8, 0, 6, 0.4, 4, "wood", "Wood", true },
			{ 0, 0, 0, 1.4, 2.8, 1.4, "darkwood", "Wood", true },
		},
	},
	longtable = {
		w = 16,
		d = 4.6,
		wall = false,
		parts = {
			{ 0, 3, 0, 16, 0.5, 4.6, "wood", "Wood", true },
			{ -5.5, 0, 0, 1.4, 3, 3, "darkwood", "Wood", true },
			{ 5.5, 0, 0, 1.4, 3, 3, "darkwood", "Wood", true },
		},
	},
	island = { w = 9, d = 4, wall = false, parts = { { 0, 0, 0, 9, 3.8, 4, "slate", "Slate", true } } },
	sofa = {
		w = 8,
		d = 3.4,
		wall = false,
		parts = {
			{ 0, 0, 0.3, 8, 1.8, 2.8, "fabric", "Fabric", true },
			{ 0, 0, -1.35, 8, 4.8, 0.7, "fabric", "Fabric", true },
			{ -3.7, 1.8, 0.3, 0.6, 1, 2.8, "fabric", "Fabric", false },
			{ 3.7, 1.8, 0.3, 0.6, 1, 2.8, "fabric", "Fabric", false },
		},
	},
	armchair = {
		w = 3.8,
		d = 3.4,
		wall = false,
		parts = {
			{ 0, 0, 0.3, 3.8, 1.8, 2.8, "curtain", "Fabric", true },
			{ 0, 0, -1.35, 3.8, 5.2, 0.7, "curtain", "Fabric", true },
		},
	},
	screen = {
		w = 7,
		d = 0.5,
		wall = false,
		parts = {
			{ 0, 0, 0, 7, 7.5, 0.5, "fabric", "Fabric", true },
			{ 0, 7.5, 0, 7.2, 0.3, 0.6, "brass", "Metal", false },
		},
	},
	partition = {
		w = 14,
		d = 1,
		wall = false,
		parts = {
			{ 0, 0, 0, 14, 10.5, 1, "plaster", "SmoothPlastic", true },
			{ 0, 4, 0, 6, 4, 1.2, "brass", "Metal", true },
		},
	},
	crates = {
		w = 5.5,
		d = 5,
		wall = false,
		parts = {
			{ -0.3, 0, 0, 4.8, 4.6, 5, "crate", "WoodPlanks", true },
			{ 0.2, 4.6, -0.3, 3.6, 3.4, 3.6, "crate", "WoodPlanks", true },
		},
	},
	barrels = {
		w = 4,
		d = 4,
		wall = false,
		parts = {
			{ 0, 0, 0, 4, 5.6, 4, "crate", "Wood", true },
			{ 0, 2.6, 0, 4.1, 0.4, 4.1, "steel", "Metal", false },
		},
	},
	boiler = {
		w = 6,
		d = 6,
		wall = false,
		parts = {
			{ 0, 0, 0, 6, 10, 6, "steel", "DiamondPlate", true },
			{ 0, 10, 0, 2, 5, 2, "steel", "Metal", true },
		},
	},
	plant = {
		w = 2.8,
		d = 2.8,
		wall = false,
		parts = {
			{ 0, 0, 0, 2.2, 2, 2.2, "clay", "Slate", true },
			{ 0, 2, 0, 2.8, 4.8, 2.8, "leaf", "Grass", true },
		},
	},
	hedge = { w = 9, d = 2.4, wall = false, parts = { { 0, 0, 0, 9, 7.5, 2.4, "leaf", "Grass", true } } },
	statue = {
		w = 3,
		d = 3,
		wall = false,
		parts = {
			{ 0, 0, 0, 3, 2.6, 3, "marble", "Marble", true },
			{ 0, 2.6, 0, 1.9, 4.4, 1.3, "stone", "Marble", true },
			{ 0, 7, 0, 1.2, 1.3, 1.2, "stone", "Marble", true },
		},
	},
	mannequin = {
		w = 2.2,
		d = 2.2,
		wall = false,
		parts = {
			{ 0, 0, 0, 0.4, 2.4, 0.4, "brass", "Metal", true },
			{ 0, 2.4, 0, 2, 3, 1.1, "plaster", "Fabric", true },
			{ 0, 5.4, 0, 1.1, 1.2, 1.1, "plaster", "Fabric", true },
		},
	},
	bench = { w = 7, d = 2, wall = true, parts = { { 0, 0, 0, 7, 1.9, 2, "wood", "Wood", true } } },
	pew = {
		w = 10,
		d = 2.2,
		wall = false,
		parts = {
			{ 0, 0, 0.3, 10, 1.7, 1.6, "darkwood", "Wood", true },
			{ 0, 0, -0.8, 10, 4.8, 0.6, "darkwood", "Wood", true },
		},
	},
	billiard = {
		w = 10,
		d = 5.4,
		wall = false,
		parts = {
			{ 0, 2, 0, 10, 1.4, 5.4, "leaf", "Fabric", true },
			{ 0, 0, 0, 7, 2, 3.4, "darkwood", "Wood", true },
		},
	},
	piano = {
		w = 6.4,
		d = 6,
		wall = false,
		parts = {
			{ 0, 0, 0, 6.4, 4.4, 6, "black", "SmoothPlastic", true },
			{ -0.6, 4.4, -1, 5, 3.6, 0.3, "black", "SmoothPlastic", true },
		},
	},
	bed = {
		w = 7,
		d = 9,
		wall = true,
		parts = {
			{ 0, 0, 0, 7, 2.6, 9, "fabric", "Fabric", true },
			{ 0, 0, -4.2, 7.6, 6.5, 0.6, "darkwood", "Wood", true },
		},
	},
	bathtub = { w = 8, d = 4, wall = true, parts = { { 0, 0, 0, 8, 2.8, 4, "marble", "Marble", true } } },
	washer = { w = 3.6, d = 3.4, wall = true, parts = { { 0, 0, 0, 3.6, 4.4, 3.4, "steel", "Metal", true } } },
	workbench = {
		w = 9,
		d = 3.4,
		wall = true,
		parts = {
			{ 0, 3, 0, 9, 0.6, 3.4, "wood", "WoodPlanks", true },
			{ -3.8, 0, 0, 1, 3, 3, "darkwood", "Wood", true },
			{ 3.8, 0, 0, 1, 3, 3, "darkwood", "Wood", true },
			{ 0, 3.6, -1.5, 9, 4, 0.4, "darkwood", "Wood", true },
		},
	},
	trunk = {
		w = 4.6,
		d = 2.8,
		wall = false,
		parts = { { 0, 0, 0, 4.6, 2.8, 2.8, "wood", "WoodPlanks", true } },
	},
}

type Rect = { x0: number, x1: number, z0: number, z1: number }

local function overlaps(a: Rect, b: Rect, gap: number): boolean
	return a.x0 < b.x1 + gap and b.x0 < a.x1 + gap and a.z0 < b.z1 + gap and b.z0 < a.z1 + gap
end

local function stairRect(stair: Stair): Rect
	local low, high = math.min(stair.from, stair.to), math.max(stair.from, stair.to)
	if stair.axis == "x" then
		return { x0 = low, x1 = high, z0 = stair.c0, z1 = stair.c1 }
	end
	return { x0 = stair.c0, x1 = stair.c1, z0 = low, z1 = high }
end
MapLayout.stairRect = stairRect

-- Splits a rectangle around one hole.
local function subtract(rect: Rect, hole: Rect): { Rect }
	if not overlaps(rect, hole, 0) then
		return { rect }
	end
	local out: { Rect } = {}
	local function push(x0: number, x1: number, z0: number, z1: number)
		if x1 - x0 > 0.01 and z1 - z0 > 0.01 then
			table.insert(out, { x0 = x0, x1 = x1, z0 = z0, z1 = z1 })
		end
	end
	local zLow, zHigh = math.max(rect.z0, hole.z0), math.min(rect.z1, hole.z1)
	push(rect.x0, rect.x1, rect.z0, zLow)
	push(rect.x0, rect.x1, zHigh, rect.z1)
	push(rect.x0, math.max(rect.x0, hole.x0), zLow, zHigh)
	push(math.min(rect.x1, hole.x1), rect.x1, zLow, zHigh)
	return out
end

-- Small seeded generator so every client and the server place props identically.
local function newRandom(seed: number): () -> number
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function()
		state = (state * 16807) % 2147483647
		return (state - 1) / 2147483646
	end
end

local cached: Layout? = nil

function MapLayout.build(): Layout
	if cached then
		return cached
	end
	local STORY, CEILING, WALL = MapLayout.STORY, MapLayout.CEILING, MapLayout.WALL
	local rooms: { Room } = {}
	local byId: { [string]: Room } = {}
	local boxes: { Box } = {}
	local edges: { Edge } = {}

	for index, spec in ROOMS do
		local room: Room = {
			id = spec[1],
			name = spec[2],
			floor = spec[3],
			y = FLOOR_Y[spec[3]],
			x0 = spec[4],
			x1 = spec[5],
			z0 = spec[6],
			z1 = spec[7],
			wing = spec[8],
			theme = spec[9],
			corridor = spec[9] == "hall",
			sealed = spec[1] == "holding",
			props = spec[10],
		}
		rooms[index] = room
		byId[room.id] = room
	end

	local function box(
		x: number,
		y: number,
		z: number,
		sx: number,
		sy: number,
		sz: number,
		kind: string,
		color: string,
		material: string,
		room: string?,
		outlined: boolean?,
		prefab: string?
	)
		table.insert(boxes, {
			x = x,
			y = y,
			z = z,
			sx = sx,
			sy = sy,
			sz = sz,
			kind = kind,
			color = color,
			material = material,
			room = room,
			outlined = outlined == true,
			prefab = prefab,
		})
	end
	-- An outline segment from lo to hi along one axis; long ones are split so distance fading is local.
	local function line(axis: string, lo: number, hi: number, u: number, v: number, room: string)
		local span = hi - lo
		if span < 0.05 then
			return
		end
		local pieces = math.ceil(span / 12)
		local size = span / pieces
		for piece = 1, pieces do
			local mid = lo + size * (piece - 0.5)
			local x, y, z
			if axis == "x" then
				x, y, z = mid, u, v
			elseif axis == "y" then
				x, y, z = u, mid, v
			else
				x, y, z = u, v, mid
			end
			table.insert(edges, { x = x, y = y, z = z, length = size, axis = axis, room = room })
		end
	end
	local function outline(x: number, y: number, z: number, sx: number, sy: number, sz: number, room: string)
		local hx, hy, hz = sx / 2, sy / 2, sz / 2
		for _, a in { -1, 1 } do
			for _, b in { -1, 1 } do
				line("x", x - hx, x + hx, y + a * hy, z + b * hz, room)
				line("y", y - hy, y + hy, x + a * hx, z + b * hz, room)
				line("z", z - hz, z + hz, x + a * hx, y + b * hy, room)
			end
		end
	end

	-- Doors: find the wall two rooms share.
	local doors: { Door } = {}
	for _, spec in DOORS do
		local a, b = byId[spec[1]], byId[spec[2]]
		assert(a and b and a.floor == b.floor, `bad door {spec[1]} - {spec[2]}`)
		local axis: string, coordinate: number, lo: number, hi: number = "z", 0, 0, 0
		if a.x1 == b.x0 or a.x0 == b.x1 then
			axis, coordinate = "z", if a.x1 == b.x0 then a.x1 else a.x0
			lo = math.max(a.z0, b.z0)
			hi = math.min(a.z1, b.z1)
		elseif a.z1 == b.z0 or a.z0 == b.z1 then
			axis, coordinate = "x", if a.z1 == b.z0 then a.z1 else a.z0
			lo = math.max(a.x0, b.x0)
			hi = math.min(a.x1, b.x1)
		else
			error(`rooms {a.id} and {b.id} do not touch`)
		end
		local width: number = spec[4] or 6
		local at: number = spec[3] or (lo + hi) / 2
		assert(
			at - width / 2 >= lo + 1 and at + width / 2 <= hi - 1,
			`door {a.id} - {b.id} leaves the shared wall`
		)
		table.insert(doors, {
			a = a.id,
			b = b.id,
			axis = axis,
			at = at,
			line = coordinate,
			width = width,
			height = MapLayout.DOOR_HEIGHT,
			y = a.y,
		})
	end

	-- Floors, ceilings and roofs, with stair openings cut out.
	local function slab(room: Room, top: number, color: string, material: string)
		local pieces: { Rect } = { { x0 = room.x0, x1 = room.x1, z0 = room.z0, z1 = room.z1 } }
		for _, stair in STAIRS do
			if stair.y + STORY == top then
				local nextPieces: { Rect } = {}
				for _, piece in pieces do
					for _, part in subtract(piece, stairRect(stair)) do
						table.insert(nextPieces, part)
					end
				end
				pieces = nextPieces
			end
		end
		for _, p in pieces do
			box(
				(p.x0 + p.x1) / 2,
				top - 0.5,
				(p.z0 + p.z1) / 2,
				p.x1 - p.x0,
				1,
				p.z1 - p.z0,
				"slab",
				color,
				material,
				room.id
			)
		end
	end
	for _, room in rooms do
		slab(
			room,
			room.y,
			"floor_" .. room.theme,
			if room.theme == "stone" or room.theme == "cellar"
				then "Slate"
				elseif room.theme == "hall" then "Marble"
				else "WoodPlanks"
		)
		if room.floor == "Upper" or room.sealed then
			slab(room, room.y + STORY, "roof", "Slate")
		end
	end
	-- Walls: merge every room side into runs, then cut the door openings.
	local runs: { [string]: { floor: string, axis: string, line: number, spans: { { number } } } } = {}
	local order: { string } = {}
	local function addSide(room: Room, axis: string, coordinate: number, lo: number, hi: number)
		local key = `{room.floor}|{axis}|{coordinate}`
		if not runs[key] then
			runs[key] = { floor = room.floor, axis = axis, line = coordinate, spans = {} }
			table.insert(order, key)
		end
		table.insert(runs[key].spans, { lo, hi })
	end
	for _, room in rooms do
		addSide(room, "x", room.z0, room.x0, room.x1)
		addSide(room, "x", room.z1, room.x0, room.x1)
		addSide(room, "z", room.x0, room.z0, room.z1)
		addSide(room, "z", room.x1, room.z0, room.z1)
	end
	for _, key in order do
		local run = runs[key]
		table.sort(run.spans, function(p: { number }, q: { number })
			return p[1] < q[1]
		end)
		local merged: { { number } } = {}
		for _, span in run.spans do
			local last = merged[#merged]
			if last and span[1] <= last[2] then
				last[2] = math.max(last[2], span[2])
			else
				table.insert(merged, { span[1], span[2] })
			end
		end
		local y = FLOOR_Y[run.floor]
		local cuts: { Door } = {}
		for _, door in doors do
			if door.y == y and door.axis == run.axis and door.line == run.line then
				table.insert(cuts, door)
			end
		end
		table.sort(cuts, function(p: Door, q: Door)
			return p.at < q.at
		end)
		local function wall(lo: number, hi: number, bottom: number, top: number)
			if hi - lo < 0.05 then
				return
			end
			local mid, middle = (lo + hi) / 2, y + (bottom + top) / 2
			local color, material =
				"wall_" .. run.floor, if run.floor == "Basement" then "Brick" else "Plaster"
			if run.axis == "x" then
				box(mid, middle, run.line, hi - lo, top - bottom, WALL, "wall", color, material)
			else
				box(run.line, middle, mid, WALL, top - bottom, hi - lo, "wall", color, material)
			end
		end
		for _, span in merged do
			local cursor = span[1] - WALL / 2
			for _, door in cuts do
				local lo, hi = door.at - door.width / 2, door.at + door.width / 2
				if lo > span[1] and hi < span[2] then
					wall(cursor, lo, 0, CEILING)
					wall(lo, hi, door.height, CEILING)
					cursor = hi
				end
			end
			wall(cursor, span[2] + WALL / 2, 0, CEILING)
		end
	end

	-- Room outlines (floor line, ceiling line, corners), wainscot and door frames.
	local INSET = WALL / 2 + 0.04
	for _, room in rooms do
		local bottom, top = room.y + 0.05, room.y + CEILING - 0.05
		for _, side in
			{
				{ axis = "x", line = room.z0, dir = 1, lo = room.x0, hi = room.x1 },
				{ axis = "x", line = room.z1, dir = -1, lo = room.x0, hi = room.x1 },
				{ axis = "z", line = room.x0, dir = 1, lo = room.z0, hi = room.z1 },
				{ axis = "z", line = room.x1, dir = -1, lo = room.z0, hi = room.z1 },
			}
		do
			local face = side.line + side.dir * INSET
			local lo, hi = side.lo + INSET, side.hi - INSET
			local function level(y: number, from: number, to: number)
				if side.axis == "x" then
					line("x", from, to, y, face, room.id)
				else
					line("z", from, to, face, y, room.id)
				end
			end
			level(top, lo, hi)
			local openings: { Door } = {}
			for _, door in doors do
				if
					door.axis == side.axis
					and door.line == side.line
					and (door.a == room.id or door.b == room.id)
				then
					table.insert(openings, door)
				end
			end
			table.sort(openings, function(p: Door, q: Door)
				return p.at < q.at
			end)
			local cursor = lo
			local function baseboard(from: number, to: number)
				level(bottom, from, to)
				local panel = side.line + side.dir * (WALL / 2 + 0.1)
				if to - from > 0.1 and not room.sealed then
					if side.axis == "x" then
						box(
							(from + to) / 2,
							room.y + 1.9,
							panel,
							to - from,
							3.8,
							0.2,
							"trim",
							"panel_" .. room.theme,
							"Wood",
							room.id
						)
					else
						box(
							panel,
							room.y + 1.9,
							(from + to) / 2,
							0.2,
							3.8,
							to - from,
							"trim",
							"panel_" .. room.theme,
							"Wood",
							room.id
						)
					end
				end
			end
			for _, door in openings do
				local a, b = door.at - door.width / 2, door.at + door.width / 2
				baseboard(cursor, a)
				cursor = b
				for _, edge in { a, b } do
					if side.axis == "x" then
						line("y", room.y, room.y + door.height, edge, face, room.id)
					else
						line("y", room.y, room.y + door.height, face, edge, room.id)
					end
				end
				level(room.y + door.height, a, b)
				local frame = side.line + side.dir * (WALL / 2 + 0.15)
				for _, edge in { a - 0.35, b + 0.35 } do
					if side.axis == "x" then
						box(
							edge,
							room.y + door.height / 2,
							frame,
							0.7,
							door.height,
							0.3,
							"trim",
							"darkwood",
							"Wood",
							room.id
						)
					else
						box(
							frame,
							room.y + door.height / 2,
							edge,
							0.3,
							door.height,
							0.7,
							"trim",
							"darkwood",
							"Wood",
							room.id
						)
					end
				end
			end
			baseboard(cursor, hi)
			-- Tall moonlit windows on walls that face outside.
			if room.floor ~= "Basement" and not room.corridor and not room.sealed then
				local outside = side.line - side.dir * 2
				local middle = (side.lo + side.hi) / 2
				local exterior = true
				for _, other in rooms do
					if other.floor == room.floor then
						local x, z =
							if side.axis == "x" then middle else outside,
							if side.axis == "x" then outside else middle
						if x > other.x0 and x < other.x1 and z > other.z0 and z < other.z1 then
							exterior = false
						end
					end
				end
				if exterior then
					local count = math.floor((side.hi - side.lo) / 13)
					for index = 1, count do
						local at = side.lo + (side.hi - side.lo) * (index - 0.5) / count
						local pane = side.line + side.dir * (WALL / 2 + 0.06)
						if side.axis == "x" then
							box(at, room.y + 9, pane, 4, 8, 0.12, "trim", "moon", "Glass", room.id)
						else
							box(pane, room.y + 9, at, 0.12, 8, 4, "trim", "moon", "Glass", room.id)
						end
					end
				end
			end
		end
		for _, x in { room.x0 + INSET, room.x1 - INSET } do
			for _, z in { room.z0 + INSET, room.z1 - INSET } do
				line("y", bottom, top, x, z, room.id)
			end
		end
	end

	-- Stairs: solid steps, plus railings around the opening above.
	for _, stair in STAIRS do
		local run = (stair.to - stair.from) / STEPS
		local width, centre = stair.c1 - stair.c0, (stair.c0 + stair.c1) / 2
		local rise = STORY / STEPS
		for step = 1, STEPS do
			local near = stair.from + run * (step - 1)
			local middle = near + run / 2
			local height = rise * step
			if stair.axis == "x" then
				box(
					middle,
					stair.y + height / 2,
					centre,
					math.abs(run),
					height,
					width,
					"stair",
					"wood",
					"WoodPlanks",
					stair.lower
				)
				line("z", stair.c0, stair.c1, near, stair.y + height, stair.lower)
			else
				box(
					centre,
					stair.y + height / 2,
					middle,
					width,
					height,
					math.abs(run),
					"stair",
					"wood",
					"WoodPlanks",
					stair.lower
				)
				line("x", stair.c0, stair.c1, stair.y + height, near, stair.lower)
			end
			for _, side in { stair.c0, stair.c1 } do
				local lo, hi = math.min(near, near + run), math.max(near, near + run)
				if stair.axis == "x" then
					line("x", lo, hi, stair.y + height, side, stair.lower)
					line("y", stair.y + height - rise, stair.y + height, near, side, stair.lower)
				else
					line("z", lo, hi, side, stair.y + height, stair.lower)
					line("y", stair.y + height - rise, stair.y + height, side, near, stair.lower)
				end
			end
		end
		local hole, floorY = stairRect(stair), stair.y + STORY
		local function rail(x0: number, x1: number, z0: number, z1: number)
			local x, z, sx, sz = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
			box(x, floorY + 1.9, z, sx, 3.8, sz, "rail", "darkwood", "Wood", stair.upper)
			outline(x, floorY + 1.9, z, sx, 3.8, sz, stair.upper)
		end
		local T = 0.5
		if stair.axis == "x" then
			rail(hole.x0 - T, hole.x1, hole.z0 - T, hole.z0)
			rail(hole.x0 - T, hole.x1, hole.z1, hole.z1 + T)
			if stair.from < stair.to then
				rail(hole.x0 - T, hole.x0, hole.z0, hole.z1)
			else
				rail(hole.x1, hole.x1 + T, hole.z0, hole.z1)
			end
		else
			rail(hole.x0 - T, hole.x0, hole.z0, hole.z1)
			rail(hole.x1, hole.x1 + T, hole.z0, hole.z1)
			if stair.from < stair.to then
				rail(hole.x0 - T, hole.x1 + T, hole.z0 - T, hole.z0)
			else
				rail(hole.x0 - T, hole.x1 + T, hole.z1, hole.z1 + T)
			end
		end
	end

	-- Keep-clear areas: door approaches, stairs, spawn points.
	local clear: { [string]: { Rect } } = {}
	for _, room in rooms do
		clear[room.id] = {}
	end
	for _, door in doors do
		for _, id in { door.a, door.b } do
			local half, depth = door.width / 2 + 1, 6
			if door.axis == "x" then
				table.insert(clear[id], {
					x0 = door.at - half,
					x1 = door.at + half,
					z0 = door.line - depth,
					z1 = door.line + depth,
				})
			else
				table.insert(clear[id], {
					x0 = door.line - depth,
					x1 = door.line + depth,
					z0 = door.at - half,
					z1 = door.at + half,
				})
			end
		end
	end
	for _, stair in STAIRS do
		local rect = stairRect(stair)
		local margin = 7
		for _, id in { stair.lower, stair.upper } do
			if stair.axis == "x" then
				table.insert(
					clear[id],
					{ x0 = rect.x0 - margin, x1 = rect.x1 + margin, z0 = rect.z0, z1 = rect.z1 }
				)
			else
				table.insert(
					clear[id],
					{ x0 = rect.x0, x1 = rect.x1, z0 = rect.z0 - margin, z1 = rect.z1 + margin }
				)
			end
		end
	end
	local function spot(id: string): Spot
		local room = byId[id]
		return {
			x = (room.x0 + room.x1) / 2,
			y = room.y,
			z = (room.z0 + room.z1) / 2,
			room = id,
			wing = room.wing,
		}
	end
	local hiderSpawns: { Spot } = {}
	for _, id in HIDER_SPAWN_ROOMS do
		local s = spot(id)
		table.insert(hiderSpawns, s)
		table.insert(clear[id], { x0 = s.x - 2.5, x1 = s.x + 2.5, z0 = s.z - 2.5, z1 = s.z + 2.5 })
	end
	local seekerSpawn, holdingSpawn = spot("entrance"), spot("holding")
	table.insert(
		clear.entrance,
		{ x0 = seekerSpawn.x - 3, x1 = seekerSpawn.x + 3, z0 = seekerSpawn.z - 3, z1 = seekerSpawn.z + 3 }
	)

	-- Props. GAP keeps every walkway wide enough that an avatar cannot get wedged.
	local GAP = 3.4
	local skipped = 0
	for roomIndex, room in rooms do
		local random = newRandom(7919 * roomIndex + 104729)
		local placed: { Rect } = {}
		local function fits(rect: Rect): boolean
			for _, area in clear[room.id] do
				if overlaps(rect, area, 0) then
					return false
				end
			end
			for _, other in placed do
				if overlaps(rect, other, GAP) then
					return false
				end
			end
			return true
		end
		local function place(name: string, x: number, z: number, turn: number)
			local prefab = PREFABS[name]
			local quarter = turn % 2 == 1
			local w, d = if quarter then prefab.d else prefab.w, if quarter then prefab.w else prefab.d
			local rect = { x0 = x - w / 2, x1 = x + w / 2, z0 = z - d / 2, z1 = z + d / 2 }
			if not fits(rect) then
				return false
			end
			table.insert(placed, rect)
			for _, part in prefab.parts do
				local px, pz = part[1], part[3]
				-- turn 0 faces +z, 1 faces +x, 2 faces -z, 3 faces -x
				local ox, oz
				if turn == 0 then
					ox, oz = px, pz
				elseif turn == 1 then
					ox, oz = pz, -px
				elseif turn == 2 then
					ox, oz = -px, -pz
				else
					ox, oz = -pz, px
				end
				local sx, sz = if quarter then part[6] else part[4], if quarter then part[4] else part[6]
				local cy = room.y + part[2] + part[5] / 2
				box(x + ox, cy, z + oz, sx, part[5], sz, "prop", part[7], part[8], room.id, part[9], name)
				if part[9] then
					outline(x + ox, cy, z + oz, sx, part[5], sz, room.id)
				end
			end
			return true
		end
		local cx, cz = (room.x0 + room.x1) / 2, (room.z0 + room.z1) / 2
		for token in string.gmatch(room.props, "%S+") do
			local fixed, fx, fz = string.match(token, "^@(%a+):(-?%d+):(-?%d+)$")
			if fixed then
				assert(
					place(fixed, cx + tonumber(fx) :: number, cz + tonumber(fz) :: number, 0),
					`fixed prop blocked in {room.id}: {token}`
				)
				continue
			end
			local name, countText = string.match(token, "^(%a+)%*?(%d*)$")
			assert(name and PREFABS[name], `unknown prop {token}`)
			local prefab = PREFABS[name]
			for _ = 1, tonumber(countText) or 1 do
				local done = false
				for _ = 1, 120 do
					local turn = math.floor(random() * 4)
					local quarter = turn % 2 == 1
					local w, d =
						if quarter then prefab.d else prefab.w, if quarter then prefab.w else prefab.d
					-- Free-standing props stay a walkway's width off the wall, leaving cover behind them.
					local margin = if prefab.wall then WALL / 2 + 0.25 else WALL / 2 + GAP + 0.2
					local x0, x1 = room.x0 + margin + w / 2, room.x1 - margin - w / 2
					local z0, z1 = room.z0 + margin + d / 2, room.z1 - margin - d / 2
					if x1 < x0 or z1 < z0 then
						continue
					end
					local x, z = x0 + (x1 - x0) * random(), z0 + (z1 - z0) * random()
					if prefab.wall then
						if turn == 0 then
							z = z0
						elseif turn == 1 then
							x = x0
						elseif turn == 2 then
							z = z1
						else
							x = x1
						end
						-- Wall props also need a walkway, not a sliver, between their end and a corner.
						if quarter then
							z = math.clamp(z, math.min(z0 + GAP, z1), math.max(z1 - GAP, z0))
						else
							x = math.clamp(x, math.min(x0 + GAP, x1), math.max(x1 - GAP, x0))
						end
					end
					x, z = math.floor(x * 4 + 0.5) / 4, math.floor(z * 4 + 0.5) / 4
					if place(name :: string, x, z, turn) then
						done = true
						break
					end
				end
				if not done then
					skipped += 1
				end
			end
		end
	end

	-- Warm ceiling lamps on a grid.
	local lights: { Light } = {}
	for _, room in rooms do
		local w, d = room.x1 - room.x0, room.z1 - room.z0
		local nx, nz = math.max(1, math.floor(w / 26 + 0.5)), math.max(1, math.floor(d / 26 + 0.5))
		for ix = 1, nx do
			for iz = 1, nz do
				local x, z = room.x0 + w * (ix - 0.5) / nx, room.z0 + d * (iz - 0.5) / nz
				local overHole = false
				for _, stair in STAIRS do
					if
						stair.y == room.y
						and overlaps({ x0 = x, x1 = x, z0 = z, z1 = z }, stairRect(stair), 1.5)
					then
						overHole = true
					end
				end
				if not overHole then
					table.insert(
						lights,
						{ x = x, y = room.y + CEILING - 1.2, z = z, range = 30, room = room.id }
					)
				end
			end
		end
	end

	local layout: Layout = {
		rooms = rooms,
		byId = byId,
		doors = doors,
		stairs = STAIRS,
		boxes = boxes,
		edges = edges,
		lights = lights,
		hiderSpawns = hiderSpawns,
		seekerSpawn = seekerSpawn,
		holdingSpawn = holdingSpawn,
		skippedProps = skipped,
	}
	cached = layout
	return layout
end

-- Which room contains a point (nil if none). A small tolerance covers doorways.
function MapLayout.roomAt(layout: Layout, x: number, y: number, z: number): Room?
	for _, room in layout.rooms do
		if
			y >= room.y - 1.5
			and y < room.y + MapLayout.STORY - 1.5
			and x >= room.x0
			and x <= room.x1
			and z >= room.z0
			and z <= room.z1
		then
			return room
		end
	end
	return nil
end

return MapLayout
