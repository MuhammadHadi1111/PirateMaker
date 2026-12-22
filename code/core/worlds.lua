-- The six worlds of the story mode, their colors, music and map details.

local Worlds = {}

Worlds.list = {
	{
		id = 1,
		key = "cove",
		name = "Palm Cove",
		subtitle = "Sunny shores and shallow secrets",
		blurb = "Start the voyage on warm sand. Learn to jump, stomp and swim before the Kraken wakes in its grotto.",
		music = "classic",
		boss = "kraken",
		boss_name = "The Kraken",
		accent = {0.98, 0.80, 0.42},
		map_x = 0.16,
		map_y = 0.62,
		theme = {
			key = "cove",
			sky_top = {0.36, 0.64, 0.90},
			sky_bottom = {0.99, 0.86, 0.66},
			sea = {0.30, 0.55, 0.78},
			horizon = {0.99, 0.95, 0.85},
			glow = {0.98, 0.74, 0.46},
			tint = {1, 1, 1},
			bg = "islands",
			weather = "leaves",
			ambient = "clouds",
			vignette = 0.22,
			fog = 0,
			weather_tint = {0.6, 0.85, 0.45},
		},
	},
	{
		id = 2,
		key = "caves",
		name = "Coral Caves",
		subtitle = "Glowing depths below the tide",
		blurb = "Dive under the reef. Crumbling ledges, ink turrets and tight jumps wait in the blue dark.",
		music = "world2",
		boss = "golem",
		boss_name = "Coral Colossus",
		accent = {0.35, 0.85, 0.88},
		map_x = 0.32,
		map_y = 0.38,
		theme = {
			key = "caves",
			sky_top = {0.03, 0.06, 0.15},
			sky_bottom = {0.07, 0.19, 0.30},
			sea = {0.05, 0.20, 0.32},
			horizon = {0.12, 0.34, 0.48},
			glow = {0.25, 0.75, 0.80},
			tint = {0.66, 0.82, 0.94},
			bg = "cave",
			weather = "bubbles",
			ambient = "drips",
			vignette = 0.42,
			fog = 0.08,
			weather_tint = {0.6, 0.9, 1},
		},
	},
	{
		id = 3,
		key = "marsh",
		name = "Foggy Marsh",
		subtitle = "Crooked trees and murky mist",
		blurb = "Tiptoe over sinking platforms while fireflies drift through the fog. The Mire Hag rules the bog.",
		music = "world3",
		boss = "witch",
		boss_name = "The Mire Hag",
		accent = {0.62, 0.82, 0.45},
		map_x = 0.48,
		map_y = 0.64,
		theme = {
			key = "marsh",
			sky_top = {0.13, 0.19, 0.17},
			sky_bottom = {0.40, 0.47, 0.34},
			sea = {0.20, 0.31, 0.25},
			horizon = {0.48, 0.58, 0.40},
			glow = {0.72, 0.80, 0.45},
			tint = {0.76, 0.86, 0.68},
			bg = "marsh",
			weather = "fog",
			ambient = "flies",
			vignette = 0.36,
			fog = 0.16,
			weather_tint = {0.7, 0.85, 0.5},
		},
	},
	{
		id = 4,
		key = "ice",
		name = "Frostbite Cliffs",
		subtitle = "Slippery stone and howling snow",
		blurb = "Ice blocks make every landing a slide. Watch for icicles and the Rime Behemoth in the pass.",
		music = "world4",
		boss = "titan",
		boss_name = "Rime Behemoth",
		accent = {0.62, 0.86, 1.0},
		map_x = 0.64,
		map_y = 0.36,
		theme = {
			key = "ice",
			sky_top = {0.28, 0.46, 0.72},
			sky_bottom = {0.80, 0.91, 0.98},
			sea = {0.40, 0.65, 0.82},
			horizon = {0.93, 0.97, 1.0},
			glow = {0.85, 0.93, 1.0},
			tint = {0.80, 0.92, 1.0},
			bg = "peaks",
			weather = "snow",
			ambient = "snow",
			vignette = 0.28,
			fog = 0.05,
			weather_tint = {1, 1, 1},
		},
	},
	{
		id = 5,
		key = "volcano",
		name = "Ember Volcano",
		subtitle = "Rivers of fire under a red sky",
		blurb = "Lava bubbles below every broken bridge. Powder kegs and fire geysers guard the Cinder Wyrm's lair.",
		music = "world5",
		boss = "dragon",
		boss_name = "Cinder Wyrm",
		accent = {1.0, 0.58, 0.25},
		map_x = 0.80,
		map_y = 0.62,
		theme = {
			key = "volcano",
			sky_top = {0.13, 0.04, 0.07},
			sky_bottom = {0.48, 0.15, 0.09},
			sea = {0.34, 0.07, 0.05},
			horizon = {0.86, 0.36, 0.15},
			glow = {1.0, 0.58, 0.20},
			tint = {1.0, 0.73, 0.62},
			bg = "volcano",
			weather = "embers",
			ambient = "embers",
			vignette = 0.4,
			fog = 0.06,
			weather_tint = {1, 0.55, 0.2},
		},
	},
	{
		id = 6,
		key = "citadel",
		name = "Tempest Citadel",
		subtitle = "Storm towers above the clouds",
		blurb = "The last climb. Lightning, wind and the Tempest Admiral stand between you and the Pirate King's crown.",
		music = "world6",
		boss = "admiral",
		boss_name = "Tempest Admiral",
		accent = {0.82, 0.72, 1.0},
		map_x = 0.90,
		map_y = 0.28,
		theme = {
			key = "citadel",
			sky_top = {0.08, 0.07, 0.25},
			sky_bottom = {0.36, 0.29, 0.60},
			sea = {0.26, 0.24, 0.52},
			horizon = {0.84, 0.80, 1.0},
			glow = {0.96, 0.88, 0.62},
			tint = {0.86, 0.83, 1.0},
			bg = "towers",
			weather = "rain",
			ambient = "storm",
			vignette = 0.34,
			fog = 0.08,
			weather_tint = {0.75, 0.8, 1},
		},
	},
}

Worlds.by_id = {}
Worlds.by_key = {}
for _, world in ipairs(Worlds.list) do
	Worlds.by_id[world.id] = world
	Worlds.by_key[world.key] = world
end

function Worlds.get(world_id)
	return Worlds.by_id[world_id]
end

function Worlds.world_for_level(level_id)
	local number = tonumber(tostring(level_id):match("^(%d+)"))
	return Worlds.by_id[number or 1]
end

function Worlds.boss_level_id(world_id)
	local world = Worlds.by_id[world_id]
	if not world then
		return nil
	end
	return world.id .. "-B"
end

function Worlds.count()
	return #Worlds.list
end

-- A theme used by title screens, menus and the editor.
function Worlds.default_theme()
	return Worlds.list[1].theme
end

function Worlds.level_id(world_id, index)
	local LevelData = require("core.leveldata")
	local levels = LevelData.for_world(world_id)
	local def = levels[index]
	return def and def.id or nil
end

-- Progression ----------------------------------------------------------------

function Worlds.is_world_complete(profile, world_id)
	if not profile then
		return false
	end
	local boss_id = Worlds.boss_level_id(world_id)
	local record = boss_id and profile.levels[boss_id]
	return record ~= nil and record.completed == true
end

function Worlds.is_world_unlocked(profile, world_id)
	if world_id <= 1 then
		return true
	end
	if not profile then
		return false
	end
	if profile.worlds and profile.worlds[world_id] and profile.worlds[world_id].unlocked then
		return true
	end
	return Worlds.is_world_complete(profile, world_id - 1)
end

function Worlds.is_level_unlocked(profile, level_id)
	local LevelData = require("core.leveldata")
	local def = LevelData.get(level_id)
	if not def then
		return false
	end
	local world_id = def.world_id or Worlds.world_for_level(level_id).id
	if not Worlds.is_world_unlocked(profile, world_id) then
		return false
	end
	local levels = LevelData.for_world(world_id)
	for index, item in ipairs(levels) do
		if item.id == level_id then
			if index == 1 then
				return true
			end
			local previous = levels[index - 1]
			return profile ~= nil and profile.levels[previous.id] ~= nil and profile.levels[previous.id].completed == true
		end
	end
	return false
end

function Worlds.next_level(level_id)
	local LevelData = require("core.leveldata")
	local order = LevelData.level_order
	for i, id in ipairs(order) do
		if id == level_id then
			return order[i + 1]
		end
	end
	return nil
end

function Worlds.next_world_level(level_id)
	local LevelData = require("core.leveldata")
	local def = LevelData.get(level_id)
	if not def then
		return nil
	end
	local levels = LevelData.for_world(def.world_id)
	for index, item in ipairs(levels) do
		if item.id == level_id then
			return levels[index + 1] and levels[index + 1].id or nil
		end
	end
	return nil
end

function Worlds.world_progress(profile, world_id)
	local LevelData = require("core.leveldata")
	local levels = LevelData.for_world(world_id)
	local completed, stars, collected = 0, 0, 0
	for _, def in ipairs(levels) do
		local record = profile and profile.levels[def.id]
		if record then
			if record.completed then
				completed = completed + 1
			end
			stars = stars + (record.stars or 0)
		end
		collected = collected + 1
	end
	return {
		completed = completed,
		total = #levels,
		stars = stars,
		max_stars = #levels * 3,
		percent = #levels > 0 and completed / #levels or 0,
	}
end

function Worlds.first_unfinished_level(profile)
	local LevelData = require("core.leveldata")
	for _, id in ipairs(LevelData.level_order) do
		local record = profile and profile.levels[id]
		if not record or not record.completed then
			if Worlds.is_level_unlocked(profile, id) then
				return id
			end
		end
	end
	return LevelData.level_order[1]
end

function Worlds.highest_unlocked_world(profile)
	local highest = 1
	for _, world in ipairs(Worlds.list) do
		if Worlds.is_world_unlocked(profile, world.id) then
			highest = world.id
		end
	end
	return highest
end

return Worlds
