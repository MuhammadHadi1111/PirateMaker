-- Numbers, colors and the editor item table.
-- Paths start at the project folder, because the game runs from there.

local settings = {}

settings.TILE_SIZE = 64
settings.WINDOW_WIDTH = 1280
settings.WINDOW_HEIGHT = 720
settings.ANIMATION_SPEED = 8

-- One row per editor item. The order is the selection order.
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
	{style = "palm_fg", type = "object", menu = "palm fg", menu_surf = "graphics/menu/right_fg.png",          preview = "graphics/preview/right_fg.png",          graphics = "graphics/terrain/palm/right_fg"},

	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/small_bg.png",          preview = "graphics/preview/small_bg.png",          graphics = "graphics/terrain/palm/small_bg"},
	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/large_bg.png",          preview = "graphics/preview/large_bg.png",          graphics = "graphics/terrain/palm/large_bg"},
	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/left_bg.png",           preview = "graphics/preview/left_bg.png",           graphics = "graphics/terrain/palm/left_bg"},
	{style = "palm_bg", type = "object", menu = "palm bg", menu_surf = "graphics/menu/right_bg.png",          preview = "graphics/preview/right_bg.png",          graphics = "graphics/terrain/palm/right_bg"},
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

return settings
