-- Loads every image of the game once and shares it between all scenes.

local support = require("support")

local Assets = {}

Assets.loaded = false
Assets.images = {}

function Assets.load()
	if Assets.loaded then
		return Assets.images
	end
	local images = {}
	images.land = support.import_folder_dict("graphics/terrain/land")
	images.water_bottom = support.load_image("graphics/terrain/water/water_bottom.png")
	images.water_top = support.import_folder("graphics/terrain/water/animation")

	images.gold = support.import_folder("graphics/items/gold")
	images.silver = support.import_folder("graphics/items/silver")
	images.diamond = support.import_folder("graphics/items/diamond")
	images.particle = support.import_folder("graphics/items/particle")

	images.palms = {}
	for _, folder in ipairs(support.folder_names("graphics/terrain/palm")) do
		images.palms[folder] = support.import_folder("graphics/terrain/palm/" .. folder)
	end

	images.spikes = support.load_image("graphics/enemies/spikes/spikes.png")

	images.tooth = {}
	for _, folder in ipairs(support.folder_names("graphics/enemies/tooth")) do
		images.tooth[folder] = support.import_folder("graphics/enemies/tooth/" .. folder)
	end

	images.shell = {}
	for _, folder in ipairs(support.folder_names("graphics/enemies/shell_left")) do
		images.shell[folder] = support.import_folder("graphics/enemies/shell_left/" .. folder)
	end

	images.pearl = support.load_image("graphics/enemies/pearl/pearl.png")

	images.player = {}
	for _, folder in ipairs(support.folder_names("graphics/player")) do
		images.player[folder] = support.import_folder("graphics/player/" .. folder)
	end

	images.clouds = support.import_folder("graphics/clouds")
	images.menu_land = support.load_image("graphics/menu/land.png")
	images.menu_water = support.load_image("graphics/menu/water.png")
	images.menu_gold = support.load_image("graphics/menu/gold.png")
	images.menu_silver = support.load_image("graphics/menu/silver.png")
	images.menu_diamond = support.load_image("graphics/menu/diamond.png")
	images.menu_spikes = support.load_image("graphics/menu/spikes.png")
	images.menu_tooth = support.load_image("graphics/menu/tooth.png")
	images.menu_shell_left = support.load_image("graphics/menu/shell_left.png")
	images.menu_shell_right = support.load_image("graphics/menu/shell_right.png")

	Assets.images = images
	Assets.loaded = true
	return images
end

-- The shape the original Level and Editor expect.
function Assets.legacy_table()
	local images = Assets.load()
	return {
		land = images.land,
		water_bottom = images.water_bottom,
		water_top = images.water_top,
		gold = images.gold,
		silver = images.silver,
		diamond = images.diamond,
		particle = images.particle,
		palms = images.palms,
		spikes = images.spikes,
		tooth = images.tooth,
		shell = images.shell,
		player = images.player,
		pearl = images.pearl,
		clouds = images.clouds,
	}
end

function Assets.get(name)
	Assets.load()
	return Assets.images[name]
end

function Assets.player_frames()
	Assets.load()
	return Assets.images.player
end

return Assets
