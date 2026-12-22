-- Numbers, colors and the editor item table.
-- Paths start at the project folder, because the game runs from there.

local settings = {}

settings.GAME_TITLE = "PirateMaker"
settings.GAME_SUBTITLE = "Build it. Sail it. Conquer the seas."

settings.TILE_SIZE = 64
settings.WINDOW_WIDTH = 1280
settings.WINDOW_HEIGHT = 720
settings.ANIMATION_SPEED = 8

-- One row per editor item. The order is the selection order.
-- The first 19 items are the original Level Loom palette and keep their numbers.
settings.EDITOR_DATA = {
	{style = "player",  type = "object", menu = nil,      menu_surf = nil,                                   preview = nil,                                     graphics = "graphics/player/idle_right"},
	{style = "sky",     type = "object", menu = nil,      menu_surf = nil,                                   preview = nil,                                     graphics = nil},

	{style = "terrain", type = "tile",   menu = "terrain", menu_surf = "graphics/menu/land.png",              preview = "graphics/preview/land.png",              graphics = nil},
	{style = "water",   type = "tile",   menu = "terrain", menu_surf = "graphics/menu/water.png",             preview = "graphics/preview/water.png",             graphics = "graphics/terrain/water/animation"},

	{style = "coin",    type = "tile",   menu = "coin",    menu_surf = "graphics/menu/gold.png",              preview = "graphics/preview/gold.png",              graphics = "graphics/items/gold"},
	{style = "coin",    type = "tile",   menu = "coin",    menu_surf = "graphics/menu/silver.png",            preview = "graphics/preview/silver.png",            graphics = "graphics/items/silver"},
	{style = "coin",    type = "tile",   menu = "coin",    menu_surf = "graphics/menu/diamond.png",           preview = "graphics/preview/diamond.png",           graphics = "graphics/items/diamond"},

	{style = "enemy",   type = "tile",   menu = "enemy",   menu_surf = "graphics/menu/spikes.png",            preview = "graphics/preview/spikes.png",            graphics = "graphics/enemies/spikes"},
	{style = "enemy",   type = "tile",   menu = "enemy",   menu_surf = "graphics/menu/tooth.png",             preview = "graphics/preview/tooth.png",             graphics = "graphics/enemies/tooth/idle"},
	{style = "enemy",   type = "tile",   menu = "enemy",   menu_surf = "graphics/menu/shell_left.png",        preview = "graphics/preview/shell_left.png",        graphics = "graphics/enemies/shell_left/idle"},
	{style = "enemy",   type = "tile",   menu = "enemy",   menu_surf = "graphics/menu/shell_right.png",       preview = "graphics/preview/shell_right.png",       graphics = "graphics/enemies/shell_right/idle"},

	{style = "palm_fg", type = "object", menu = "palm fg", menu_surf = "graphics/menu/small_fg.png",          preview = "graphics/preview/small_fg.png",          graphics = "graphics/terrain/palm/small_fg"},
	{style = "palm_fg", type = "object", menu = "palm fg", menu_surf = "graphics/menu/large_fg.png",          preview = "graphics/preview/large_fg.png",          graphics = "graphics/terrain/palm/large_fg"},
	{style = "palm_fg", type = "object", menu = "palm fg", menu_surf = "graphics/menu/left_fg.png",           preview = "graphics/preview/left_fg.png",           graphics = "graphics/terrain/palm/left_fg"},
	{style = "palm_fg", type = "object", menu = "palm fg", menu_surf = "graphics/menu/right_fg.png",          preview = "graphics/preview/right_fg.png",           graphics = "graphics/terrain/palm/right_fg"},

	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/small_bg.png",          preview = "graphics/preview/small_bg.png",          graphics = "graphics/terrain/palm/small_bg"},
	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/large_bg.png",          preview = "graphics/preview/large_bg.png",          graphics = "graphics/terrain/palm/large_bg"},
	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/left_bg.png",           preview = "graphics/preview/left_bg.png",           graphics = "graphics/terrain/palm/left_bg"},
	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/right_bg.png",          preview = "graphics/preview/right_bg.png",          graphics = "graphics/terrain/palm/right_bg"},

	-- Blocks and platforms (added in PirateMaker).
	{style = "block",    block = "brick",    type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Brick",        glyph = "B", color = {0.78, 0.42, 0.28}},
	{style = "block",    block = "steel",    type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Steel",        glyph = "X", color = {0.55, 0.6, 0.7}},
	{style = "block",    block = "ice",      type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Ice",          glyph = "I", color = {0.55, 0.85, 1.0}},
	{style = "block",    block = "crate",    type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Crate",        glyph = "C", color = {0.68, 0.5, 0.28}},
	{style = "block",    block = "itemblock",type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Item Block",   glyph = "?", color = {0.95, 0.76, 0.22}},
	{style = "block",    block = "gate",     type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Gate",         glyph = "G", color = {0.62, 0.44, 0.85}},
	{style = "block",    block = "switch",   type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Switch",       glyph = "S", color = {0.95, 0.45, 0.4}},
	{style = "platform", platform = "oneway",type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Platform",     glyph = "=", color = {0.72, 0.56, 0.34}},
	{style = "platform", platform = "moveh", type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Move H",       glyph = "-", color = {0.45, 0.78, 0.95}},
	{style = "platform", platform = "movev", type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Move V",       glyph = "|", color = {0.45, 0.78, 0.95}},
	{style = "platform", platform = "crumble", type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Crumble",    glyph = "~", color = {0.82, 0.72, 0.5}},
	{style = "platform", platform = "spring", type = "tile", menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Springboard", glyph = "!", color = {0.9, 0.45, 0.42}},
	{style = "lava",     type = "tile",      menu = "terrain", menu_surf = nil, preview = nil, graphics = nil, label = "Lava",         glyph = "L", color = {1.0, 0.42, 0.12}},

	-- Pickups (added in PirateMaker).
	{style = "coin",     type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Star Coin",  glyph = "*", color = {1.0, 0.86, 0.3}, pickup = "star"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Heart",      glyph = "+", color = {0.92, 0.32, 0.36}, pickup = "heart"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Power Up",   glyph = "?", color = {0.4, 0.85, 0.55}, pickup = "powerup"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Magnet",     glyph = "M", color = {0.9, 0.35, 0.4}, pickup = "magnet"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Speed Boots",glyph = ">", color = {0.95, 0.65, 0.3}, pickup = "boots"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Feather",    glyph = "^", color = {0.45, 0.8, 0.98}, pickup = "feather"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Shield",     glyph = "U", color = {0.4, 0.85, 0.9}, pickup = "shield"},
	{style = "pickup",   type = "tile", menu = "coin", menu_surf = nil, preview = nil, graphics = nil, label = "Extra Life", glyph = "1", color = {0.45, 0.9, 0.45}, pickup = "life"},

	-- New enemies and hazards.
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Crab",     glyph = "R", color = {0.92, 0.42, 0.3}, enemy = "crab"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Slime",    glyph = "Z", color = {0.55, 0.85, 0.4}, enemy = "slime"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Squid",    glyph = "Q", color = {0.75, 0.5, 0.85}, enemy = "squid"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Gull",     glyph = "G", color = {0.95, 0.95, 0.98}, enemy = "gull"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Jellyfish",glyph = "J", color = {0.7, 0.6, 1.0}, enemy = "jelly"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Bat",      glyph = "Y", color = {0.45, 0.35, 0.6}, enemy = "bat"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Octopus",  glyph = "O", color = {0.85, 0.45, 0.65}, enemy = "octopus"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Cannon",   glyph = "K", color = {0.5, 0.5, 0.58}, enemy = "cannon"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Skeleton", glyph = "N", color = {0.9, 0.88, 0.8}, enemy = "skeleton"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Mummy",    glyph = "M", color = {0.8, 0.74, 0.55}, enemy = "mummy"},
	{style = "enemy", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Powder Keg", glyph = "A", color = {0.4, 0.3, 0.25}, enemy = "keg"},
	{style = "hazard", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Saw Blade", glyph = "%", color = {0.8, 0.82, 0.9}, hazard = "saw"},
	{style = "hazard", type = "tile", menu = "enemy", menu_surf = nil, preview = nil, graphics = nil, label = "Fire Geyser", glyph = "!", color = {1.0, 0.55, 0.2}, hazard = "geyser"},
}

-- The item numbers used in the level grid. They match EDITOR_DATA above.
settings.ITEM = {
	player = 1,
	sky = 2,
	terrain = 3,
	water = 4,
	gold = 5,
	silver = 6,
	diamond = 7,
	spikes = 8,
	tooth = 9,
	shell_left = 10,
	shell_right = 11,
	small_fg = 12,
	large_fg = 13,
	left_fg = 14,
	right_fg = 15,
	small_bg = 16,
	large_bg = 17,
	left_bg = 18,
	right_bg = 19,
	brick = 20,
	steel = 21,
	ice = 22,
	crate = 23,
	itemblock = 24,
	gate = 25,
	switch = 26,
	oneway = 27,
	moveh = 28,
	movev = 29,
	crumble = 30,
	spring = 31,
	lava = 32,
	star = 33,
	heart = 34,
	powerup = 35,
	magnet = 36,
	boots = 37,
	feather = 38,
	shield = 39,
	life = 40,
	crab = 41,
	slime = 42,
	squid = 43,
	gull = 44,
	jelly = 45,
	bat = 46,
	octopus = 47,
	cannon = 48,
	skeleton = 49,
	mummy = 50,
	keg = 51,
	saw = 52,
	geyser = 53,
}

-- Grid item number -> gameplay kind, used when the runtime reads an editor grid.
settings.ITEM_ENEMY = {
	[8] = "spikes",
	[9] = "tooth",
	[10] = "shell_left",
	[11] = "shell_right",
	[41] = "crab",
	[42] = "slime",
	[43] = "squid",
	[44] = "gull",
	[45] = "jelly",
	[46] = "bat",
	[47] = "octopus",
	[48] = "cannon",
	[49] = "skeleton",
	[50] = "mummy",
	[51] = "keg",
}

settings.ITEM_PICKUP = {
	[5] = "gold",
	[6] = "silver",
	[7] = "diamond",
	[33] = "star",
	[34] = "heart",
	[35] = "powerup",
	[36] = "magnet",
	[37] = "boots",
	[38] = "feather",
	[39] = "shield",
	[40] = "life",
}

settings.ITEM_HAZARD = {
	[52] = "saw",
	[53] = "geyser",
}

settings.ITEM_PALM = {
	[12] = "small_fg",
	[13] = "large_fg",
	[14] = "left_fg",
	[15] = "right_fg",
	[16] = "small_bg",
	[17] = "large_bg",
	[18] = "left_bg",
	[19] = "right_bg",
}

settings.NEIGHBOR_DIRECTIONS = {
	A = {0, -1},
	B = {1, -1},
	C = {1, 0},
	D = {1, 1},
	E = {0, 1},
	F = {-1, 1},
	G = {-1, 0},
	H = {-1, -1},
}

-- The letters in the order they go into a terrain image name.
settings.NEIGHBOR_ORDER = {"A", "B", "C", "D", "E", "F", "G", "H"}

settings.LEVEL_LAYERS = {
	clouds = 1,
	ocean = 2,
	bg = 3,
	water = 4,
	main = 5,
}

-- The draw order, from the back to the front.
settings.LEVEL_ORDER = {"ocean", "bg", "water", "main"}

-- The order the level builds its sprites in. Terrain comes before the enemies,
-- because an enemy looks for a floor tile at its feet.
settings.LAYER_BUILD_ORDER = {"water", "bg palms", "terrain", "enemies", "coins", "fg objects"}

settings.SKY_COLOR = "#ddc6a1"
settings.SEA_COLOR = "#92a9ce"
settings.HORIZON_COLOR = "#f5f1de"
settings.HORIZON_TOP_COLOR = "#d1aa9d"
settings.LINE_COLOR = "black"
settings.BUTTON_BG_COLOR = "#33323d"
settings.BUTTON_LINE_COLOR = "#f5f1de"

settings.STORY_LIVES = 3
settings.MAX_HEARTS = 3

return settings
