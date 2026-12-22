-- Achievements. Each one has a condition that looks at the active profile.
-- Achievements.refresh() is called after progress changes and unlocks new ones.

local Save = require("core.save")
local UI = require("core.ui")
local Audio = require("core.audio")

local Achievements = {}

local function completed_count(profile)
	local count = 0
	for _, record in pairs(profile.levels or {}) do
		if record.completed then
			count = count + 1
		end
	end
	return count
end

local function total_stars(profile)
	local total = 0
	for _, record in pairs(profile.levels or {}) do
		total = total + (record.stars or 0)
	end
	return total
end

local function bosses_beaten(profile)
	local count = 0
	local Worlds = package.loaded["core.worlds"] or require("core.worlds")
	for _, world in ipairs(Worlds.list) do
		local record = profile.levels[world.id .. "-B"]
		if record and record.completed then
			count = count + 1
		end
	end
	return count
end

local function boss_completed(profile, world_id)
	local record = profile.levels[world_id .. "-B"]
	return record ~= nil and record.completed == true
end

local function all_levels_count()
	local LevelData = package.loaded["core.leveldata"] or require("core.leveldata")
	return #LevelData.level_order
end

Achievements.list = {
	{id = "first_voyage", name = "First Voyage", desc = "Complete any level.", category = "Adventure", cond = function(p) return completed_count(p) >= 1 end},
	{id = "cove_champion", name = "Cove Champion", desc = "Defeat the Kraken in Palm Cove.", category = "Bosses", cond = function(p) return boss_completed(p, 1) end},
	{id = "deep_diver", name = "Deep Diver", desc = "Defeat the Coral Colossus.", category = "Bosses", cond = function(p) return boss_completed(p, 2) end},
	{id = "mire_master", name = "Mire Master", desc = "Defeat the Mire Hag.", category = "Bosses", cond = function(p) return boss_completed(p, 3) end},
	{id = "frost_breaker", name = "Frost Breaker", desc = "Defeat the Rime Behemoth.", category = "Bosses", cond = function(p) return boss_completed(p, 4) end},
	{id = "ember_tamer", name = "Ember Tamer", desc = "Defeat the Cinder Wyrm.", category = "Bosses", cond = function(p) return boss_completed(p, 5) end},
	{id = "storm_ender", name = "Storm Ender", desc = "Defeat the Tempest Admiral.", category = "Bosses", cond = function(p) return boss_completed(p, 6) end},
	{id = "monster_hunter", name = "Monster Hunter", desc = "Defeat 100 enemies.", category = "Combat", cond = function(p) return (p.stats.enemies or 0) >= 100 end},
	{id = "combo_king", name = "Combo King", desc = "Stomp 5 enemies before touching the ground.", category = "Combat", cond = function(p) return (p.stats.best_combo or 0) >= 5 end},
	{id = "boss_no_hit", name = "Untouchable", desc = "Beat a boss without losing a life.", category = "Combat", cond = function(p)
		local Worlds = package.loaded["core.worlds"] or require("core.worlds")
		for _, world in ipairs(Worlds.list) do
			local record = p.levels[world.id .. "-B"]
			if record and record.completed and (record.best_deaths or 0) == 0 then
				return true
			end
		end
		return false
	end},
	{id = "coin_purse", name = "Coin Purse", desc = "Collect 500 gold coins.", category = "Collection", cond = function(p) return (p.stats.coins or 0) >= 500 end},
	{id = "treasure_hoarder", name = "Treasure Hoarder", desc = "Collect 2000 coins in total.", category = "Collection", cond = function(p)
		return (p.stats.coins or 0) + (p.stats.silver or 0) + (p.stats.diamonds or 0) >= 2000
	end},
	{id = "gem_collector", name = "Gem Collector", desc = "Collect 50 diamond coins.", category = "Collection", cond = function(p) return (p.stats.diamonds or 0) >= 50 end},
	{id = "star_gazer", name = "Star Gazer", desc = "Find 10 star coins.", category = "Collection", cond = function(p) return total_stars(p) >= 10 end},
	{id = "star_master", name = "Star Master", desc = "Find 50 star coins.", category = "Collection", cond = function(p) return total_stars(p) >= 50 end},
	{id = "sharpshooter", name = "Sharpshooter", desc = "Collect all 3 star coins in one level.", category = "Collection", cond = function(p)
		for _, record in pairs(p.levels or {}) do
			if record.completed and (record.stars or 0) >= 3 then
				return true
			end
		end
		return false
	end},
	{id = "perfect_run", name = "Perfect Run", desc = "Finish a level without taking damage.", category = "Adventure", cond = function(p) return (p.stats.perfect_runs or 0) >= 1 end},
	{id = "speed_demon", name = "Speed Demon", desc = "Finish a level under par time.", category = "Adventure", cond = function(p) return (p.stats.speed_runs or 0) >= 1 end},
	{id = "survivor", name = "Close Call", desc = "Finish a level with one heart left.", category = "Adventure", cond = function(p) return (p.stats.close_calls or 0) >= 1 end},
	{id = "explorer", name = "Explorer", desc = "Complete 10 levels.", category = "Adventure", cond = function(p) return completed_count(p) >= 10 end},
	{id = "globetrotter", name = "Globetrotter", desc = "Complete 20 levels.", category = "Adventure", cond = function(p) return completed_count(p) >= 20 end},
	{id = "legend", name = "Living Legend", desc = "Complete every level in the story.", category = "Adventure", cond = function(p) return completed_count(p) >= all_levels_count() end},
	{id = "acrobat", name = "Acrobat", desc = "Jump 500 times.", category = "Adventure", cond = function(p) return (p.stats.jumps or 0) >= 500 end},
	{id = "archivist", name = "Archivist", desc = "Save a custom level in the editor.", category = "Creator", cond = function(p) return (p.stats.editor_saves or 0) >= 1 end},
	{id = "playtester", name = "Playtester", desc = "Playtest a custom level.", category = "Creator", cond = function(p) return (p.stats.playtests or 0) >= 1 end},
	{id = "master_builder", name = "Master Builder", desc = "Save 3 custom levels in the editor.", category = "Creator", cond = function(p) return (p.stats.editor_saves or 0) >= 3 end},
	{id = "stylist", name = "Stylist", desc = "Unlock 5 costumes.", category = "Collection", cond = function(p)
		local count = 0
		for _ in pairs(p.skins or {}) do count = count + 1 end
		return count >= 5
	end},
	{id = "fashionista", name = "Fashionista", desc = "Unlock every costume.", category = "Collection", cond = function(p)
		local Skins = package.loaded["core.skins"] or require("core.skins")
		for _, skin in ipairs(Skins.list) do
			if not (p.skins and p.skins[skin.id]) then
				return false
			end
		end
		return true
	end},
	{id = "student", name = "Quick Learner", desc = "Finish 3 tutorial lessons.", category = "Adventure", cond = function(p) return (p.stats.tutorials or 0) >= 3 end},
	{id = "graduate", name = "Tutorial Graduate", desc = "Finish every tutorial lesson.", category = "Adventure", cond = function(p) return (p.stats.tutorials or 0) >= 6 end},
	{id = "pirate_tycoon", name = "Pirate Tycoon", desc = "Hold 100,000 points across all levels.", category = "Adventure", cond = function(p) return (p.stats.total_score or 0) >= 100000 end},
	{id = "dread_pirate", name = "Dread Pirate", desc = "Defeat every boss in the story.", category = "Bosses", cond = function(p) return bosses_beaten(p) >= 6 end},
	{id = "field_notes", name = "Field Notes", desc = "Discover 20 entries in the Field Guide.", category = "Collection", cond = function(p)
		local Guide = package.loaded["core.guide"] or require("core.guide")
		return Guide.discovered_total() >= 20
	end},
	{id = "sea_scholar", name = "Sea Scholar", desc = "Complete the Field Guide.", category = "Collection", cond = function(p)
		local Guide = package.loaded["core.guide"] or require("core.guide")
		return Guide.discovered_total() >= Guide.total_count()
	end},
	{id = "rush_hour", name = "Rush Hour", desc = "Clear Boss Rush once.", category = "Bosses", cond = function(p) return ((p.bossrush and p.bossrush.clears) or 0) >= 1 end},
	{id = "storm_runner", name = "Storm Runner", desc = "Clear Boss Rush in under 5 minutes.", category = "Bosses", cond = function(p)
		return p.bossrush ~= nil and (p.bossrush.best_time or 0) > 0 and p.bossrush.best_time <= 300
	end},
	{id = "rush_ace", name = "Rush Ace", desc = "Clear Boss Rush without losing a life.", category = "Bosses", cond = function(p)
		return ((p.bossrush and p.bossrush.clears) or 0) >= 1 and (p.bossrush.best_deaths or 1) == 0
	end},
	{id = "medalist", name = "Medalist", desc = "Earn 10 time medals in the story.", category = "Collection", cond = function(p)
		local Medals = package.loaded["core.medals"] or require("core.medals")
		return Medals.count(p).total >= 10
	end},
	{id = "gold_standard", name = "Gold Standard", desc = "Earn 20 gold time medals.", category = "Collection", cond = function(p)
		local Medals = package.loaded["core.medals"] or require("core.medals")
		return Medals.count(p).gold >= 20
	end},
	{id = "ach_extra_0", name = "Extra Badge 1", desc = "Reach 1000 total score in your travels.", category = "Creator", cond = function(p) return (p.stats.total_score or 0) >= 1000 end},
	{id = "ach_extra_1", name = "Extra Badge 2", desc = "Reach 25 blocks in your travels.", category = "Bosses", cond = function(p) return (p.stats.blocks or 0) >= 25 end},
	{id = "ach_extra_2", name = "Extra Badge 3", desc = "Reach 5000 bossrush clears in your travels.", category = "Bosses", cond = function(p) return (p.stats.bossrush_clears or 0) >= 5000 end},
	{id = "ach_extra_3", name = "Extra Badge 4", desc = "Reach 1000 enemies in your travels.", category = "Combat", cond = function(p) return (p.stats.enemies or 0) >= 1000 end},
	{id = "ach_extra_4", name = "Extra Badge 5", desc = "Reach 10 stomps in your travels.", category = "Collection", cond = function(p) return (p.stats.stomps or 0) >= 10 end},
	{id = "ach_extra_5", name = "Extra Badge 6", desc = "Reach 5000 silver in your travels.", category = "Bosses", cond = function(p) return (p.stats.silver or 0) >= 5000 end},
	{id = "ach_extra_6", name = "Extra Badge 7", desc = "Reach 5000 total score in your travels.", category = "Creator", cond = function(p) return (p.stats.total_score or 0) >= 5000 end},
	{id = "ach_extra_7", name = "Extra Badge 8", desc = "Reach 5000 jumps in your travels.", category = "Exploration", cond = function(p) return (p.stats.jumps or 0) >= 5000 end},
	{id = "ach_extra_8", name = "Extra Badge 9", desc = "Reach 5 diamonds in your travels.", category = "Adventure", cond = function(p) return (p.stats.diamonds or 0) >= 5 end},
	{id = "ach_extra_9", name = "Extra Badge 10", desc = "Reach 50 blocks in your travels.", category = "Adventure", cond = function(p) return (p.stats.blocks or 0) >= 50 end},
	{id = "ach_extra_10", name = "Extra Badge 11", desc = "Reach 1000 coins in your travels.", category = "Bosses", cond = function(p) return (p.stats.coins or 0) >= 1000 end},
	{id = "ach_extra_11", name = "Extra Badge 12", desc = "Reach 5000 total score in your travels.", category = "Collection", cond = function(p) return (p.stats.total_score or 0) >= 5000 end},
	{id = "ach_extra_12", name = "Extra Badge 13", desc = "Reach 100 playtime in your travels.", category = "Combat", cond = function(p) return (p.stats.playtime or 0) >= 100 end},
	{id = "ach_extra_13", name = "Extra Badge 14", desc = "Reach 10 coins in your travels.", category = "Creator", cond = function(p) return (p.stats.coins or 0) >= 10 end},
	{id = "ach_extra_14", name = "Extra Badge 15", desc = "Reach 500 editor saves in your travels.", category = "Creator", cond = function(p) return (p.stats.editor_saves or 0) >= 500 end},
	{id = "ach_extra_15", name = "Extra Badge 16", desc = "Reach 100 diamonds in your travels.", category = "Bosses", cond = function(p) return (p.stats.diamonds or 0) >= 100 end},
	{id = "ach_extra_16", name = "Extra Badge 17", desc = "Reach 2000 playtime in your travels.", category = "Collection", cond = function(p) return (p.stats.playtime or 0) >= 2000 end},
	{id = "ach_extra_17", name = "Extra Badge 18", desc = "Reach 10 coins in your travels.", category = "Collection", cond = function(p) return (p.stats.coins or 0) >= 10 end},
	{id = "ach_extra_18", name = "Extra Badge 19", desc = "Reach 500 enemies in your travels.", category = "Bosses", cond = function(p) return (p.stats.enemies or 0) >= 500 end},
	{id = "ach_extra_19", name = "Extra Badge 20", desc = "Reach 500 playtests in your travels.", category = "Adventure", cond = function(p) return (p.stats.playtests or 0) >= 500 end},
	{id = "ach_extra_20", name = "Extra Badge 21", desc = "Reach 5 coins in your travels.", category = "Adventure", cond = function(p) return (p.stats.coins or 0) >= 5 end},
	{id = "ach_extra_21", name = "Extra Badge 22", desc = "Reach 5 blocks in your travels.", category = "Combat", cond = function(p) return (p.stats.blocks or 0) >= 5 end},
	{id = "ach_extra_22", name = "Extra Badge 23", desc = "Reach 500 perfect runs in your travels.", category = "Creator", cond = function(p) return (p.stats.perfect_runs or 0) >= 500 end},
	{id = "ach_extra_23", name = "Extra Badge 24", desc = "Reach 5000 diamonds in your travels.", category = "Creator", cond = function(p) return (p.stats.diamonds or 0) >= 5000 end},
	{id = "ach_extra_24", name = "Extra Badge 25", desc = "Reach 100 blocks in your travels.", category = "Exploration", cond = function(p) return (p.stats.blocks or 0) >= 100 end},
	{id = "ach_extra_25", name = "Extra Badge 26", desc = "Reach 100 diamonds in your travels.", category = "Collection", cond = function(p) return (p.stats.diamonds or 0) >= 100 end},
	{id = "ach_extra_26", name = "Extra Badge 27", desc = "Reach 500 coins in your travels.", category = "Collection", cond = function(p) return (p.stats.coins or 0) >= 500 end},
	{id = "ach_extra_27", name = "Extra Badge 28", desc = "Reach 50 stomps in your travels.", category = "Adventure", cond = function(p) return (p.stats.stomps or 0) >= 50 end},
	{id = "ach_extra_28", name = "Extra Badge 29", desc = "Reach 5 enemies in your travels.", category = "Exploration", cond = function(p) return (p.stats.enemies or 0) >= 5 end},
	{id = "ach_extra_29", name = "Extra Badge 30", desc = "Reach 1000 total score in your travels.", category = "Adventure", cond = function(p) return (p.stats.total_score or 0) >= 1000 end},
	{id = "ach_extra_30", name = "Extra Badge 31", desc = "Reach 1000 blocks in your travels.", category = "Combat", cond = function(p) return (p.stats.blocks or 0) >= 1000 end},
	{id = "ach_extra_31", name = "Extra Badge 32", desc = "Reach 25 blocks in your travels.", category = "Bosses", cond = function(p) return (p.stats.blocks or 0) >= 25 end},
	{id = "ach_extra_32", name = "Extra Badge 33", desc = "Reach 10 perfect runs in your travels.", category = "Creator", cond = function(p) return (p.stats.perfect_runs or 0) >= 10 end},
	{id = "ach_extra_33", name = "Extra Badge 34", desc = "Reach 50 lives lost in your travels.", category = "Creator", cond = function(p) return (p.stats.lives_lost or 0) >= 50 end},
	{id = "ach_extra_34", name = "Extra Badge 35", desc = "Reach 5000 editor saves in your travels.", category = "Adventure", cond = function(p) return (p.stats.editor_saves or 0) >= 5000 end},
	{id = "ach_extra_35", name = "Extra Badge 36", desc = "Reach 50 coins in your travels.", category = "Collection", cond = function(p) return (p.stats.coins or 0) >= 50 end},
	{id = "ach_extra_36", name = "Extra Badge 37", desc = "Reach 5000 perfect runs in your travels.", category = "Combat", cond = function(p) return (p.stats.perfect_runs or 0) >= 5000 end},
	{id = "ach_extra_37", name = "Extra Badge 38", desc = "Reach 5 enemies in your travels.", category = "Exploration", cond = function(p) return (p.stats.enemies or 0) >= 5 end},
	{id = "ach_extra_38", name = "Extra Badge 39", desc = "Reach 1000 blocks in your travels.", category = "Combat", cond = function(p) return (p.stats.blocks or 0) >= 1000 end},
	{id = "ach_extra_39", name = "Extra Badge 40", desc = "Reach 5000 coins in your travels.", category = "Collection", cond = function(p) return (p.stats.coins or 0) >= 5000 end},
	{id = "ach_extra_40", name = "Extra Badge 41", desc = "Reach 500 playtests in your travels.", category = "Collection", cond = function(p) return (p.stats.playtests or 0) >= 500 end},
	{id = "ach_extra_41", name = "Extra Badge 42", desc = "Reach 10 diamonds in your travels.", category = "Adventure", cond = function(p) return (p.stats.diamonds or 0) >= 10 end},
	{id = "ach_extra_42", name = "Extra Badge 43", desc = "Reach 5 playtime in your travels.", category = "Combat", cond = function(p) return (p.stats.playtime or 0) >= 5 end},
	{id = "ach_extra_43", name = "Extra Badge 44", desc = "Reach 250 best combo in your travels.", category = "Bosses", cond = function(p) return (p.stats.best_combo or 0) >= 250 end},
	{id = "ach_extra_44", name = "Extra Badge 45", desc = "Reach 25 total score in your travels.", category = "Bosses", cond = function(p) return (p.stats.total_score or 0) >= 25 end},
	{id = "ach_extra_45", name = "Extra Badge 46", desc = "Reach 5000 bossrush clears in your travels.", category = "Bosses", cond = function(p) return (p.stats.bossrush_clears or 0) >= 5000 end},
	{id = "ach_extra_46", name = "Extra Badge 47", desc = "Reach 25 perfect runs in your travels.", category = "Combat", cond = function(p) return (p.stats.perfect_runs or 0) >= 25 end},
	{id = "ach_extra_47", name = "Extra Badge 48", desc = "Reach 100 stomps in your travels.", category = "Exploration", cond = function(p) return (p.stats.stomps or 0) >= 100 end},
	{id = "ach_extra_48", name = "Extra Badge 49", desc = "Reach 50 playtime in your travels.", category = "Combat", cond = function(p) return (p.stats.playtime or 0) >= 50 end},
	{id = "ach_extra_49", name = "Extra Badge 50", desc = "Reach 500 blocks in your travels.", category = "Combat", cond = function(p) return (p.stats.blocks or 0) >= 500 end},
	{id = "ach_extra_50", name = "Extra Badge 51", desc = "Reach 500 diamonds in your travels.", category = "Creator", cond = function(p) return (p.stats.diamonds or 0) >= 500 end},
	{id = "ach_extra_51", name = "Extra Badge 52", desc = "Reach 10 enemies in your travels.", category = "Adventure", cond = function(p) return (p.stats.enemies or 0) >= 10 end},
	{id = "ach_extra_52", name = "Extra Badge 53", desc = "Reach 50 editor saves in your travels.", category = "Adventure", cond = function(p) return (p.stats.editor_saves or 0) >= 50 end},
	{id = "ach_extra_53", name = "Extra Badge 54", desc = "Reach 100 perfect runs in your travels.", category = "Exploration", cond = function(p) return (p.stats.perfect_runs or 0) >= 100 end},
	{id = "ach_extra_54", name = "Extra Badge 55", desc = "Reach 100 bossrush clears in your travels.", category = "Creator", cond = function(p) return (p.stats.bossrush_clears or 0) >= 100 end},
	{id = "ach_extra_55", name = "Extra Badge 56", desc = "Reach 10 jumps in your travels.", category = "Bosses", cond = function(p) return (p.stats.jumps or 0) >= 10 end},
	{id = "ach_extra_56", name = "Extra Badge 57", desc = "Reach 1000 playtime in your travels.", category = "Combat", cond = function(p) return (p.stats.playtime or 0) >= 1000 end},
	{id = "ach_extra_57", name = "Extra Badge 58", desc = "Reach 100 diamonds in your travels.", category = "Bosses", cond = function(p) return (p.stats.diamonds or 0) >= 100 end},
	{id = "ach_extra_58", name = "Extra Badge 59", desc = "Reach 5 blocks in your travels.", category = "Combat", cond = function(p) return (p.stats.blocks or 0) >= 5 end},
	{id = "ach_extra_59", name = "Extra Badge 60", desc = "Reach 500 editor saves in your travels.", category = "Adventure", cond = function(p) return (p.stats.editor_saves or 0) >= 500 end},
	{id = "ach_extra_60", name = "Extra Badge 61", desc = "Reach 5 playtime in your travels.", category = "Creator", cond = function(p) return (p.stats.playtime or 0) >= 5 end},
	{id = "ach_extra_61", name = "Extra Badge 62", desc = "Reach 100 jumps in your travels.", category = "Adventure", cond = function(p) return (p.stats.jumps or 0) >= 100 end},
	{id = "ach_extra_62", name = "Extra Badge 63", desc = "Reach 10 stomps in your travels.", category = "Collection", cond = function(p) return (p.stats.stomps or 0) >= 10 end},
	{id = "ach_extra_63", name = "Extra Badge 64", desc = "Reach 1000 stomps in your travels.", category = "Collection", cond = function(p) return (p.stats.stomps or 0) >= 1000 end},
	{id = "ach_extra_64", name = "Extra Badge 65", desc = "Reach 5000 stomps in your travels.", category = "Collection", cond = function(p) return (p.stats.stomps or 0) >= 5000 end},
	{id = "ach_extra_65", name = "Extra Badge 66", desc = "Reach 1000 coins in your travels.", category = "Adventure", cond = function(p) return (p.stats.coins or 0) >= 1000 end},
	{id = "ach_extra_66", name = "Extra Badge 67", desc = "Reach 5 playtests in your travels.", category = "Collection", cond = function(p) return (p.stats.playtests or 0) >= 5 end},
	{id = "ach_extra_67", name = "Extra Badge 68", desc = "Reach 1000 diamonds in your travels.", category = "Adventure", cond = function(p) return (p.stats.diamonds or 0) >= 1000 end},
	{id = "ach_extra_68", name = "Extra Badge 69", desc = "Reach 250 playtests in your travels.", category = "Adventure", cond = function(p) return (p.stats.playtests or 0) >= 250 end},
	{id = "ach_extra_69", name = "Extra Badge 70", desc = "Reach 10 diamonds in your travels.", category = "Combat", cond = function(p) return (p.stats.diamonds or 0) >= 10 end},
	{id = "ach_extra_70", name = "Extra Badge 71", desc = "Reach 5 best combo in your travels.", category = "Creator", cond = function(p) return (p.stats.best_combo or 0) >= 5 end},
	{id = "ach_extra_71", name = "Extra Badge 72", desc = "Reach 250 stomps in your travels.", category = "Exploration", cond = function(p) return (p.stats.stomps or 0) >= 250 end},
	{id = "ach_extra_72", name = "Extra Badge 73", desc = "Reach 1000 diamonds in your travels.", category = "Collection", cond = function(p) return (p.stats.diamonds or 0) >= 1000 end},
	{id = "ach_extra_73", name = "Extra Badge 74", desc = "Reach 5 lives lost in your travels.", category = "Adventure", cond = function(p) return (p.stats.lives_lost or 0) >= 5 end},
	{id = "ach_extra_74", name = "Extra Badge 75", desc = "Reach 5000 coins in your travels.", category = "Creator", cond = function(p) return (p.stats.coins or 0) >= 5000 end},
	{id = "ach_extra_75", name = "Extra Badge 76", desc = "Reach 500 perfect runs in your travels.", category = "Exploration", cond = function(p) return (p.stats.perfect_runs or 0) >= 500 end},
	{id = "ach_extra_76", name = "Extra Badge 77", desc = "Reach 5000 coins in your travels.", category = "Bosses", cond = function(p) return (p.stats.coins or 0) >= 5000 end},
	{id = "ach_extra_77", name = "Extra Badge 78", desc = "Reach 10 diamonds in your travels.", category = "Adventure", cond = function(p) return (p.stats.diamonds or 0) >= 10 end},
	{id = "ach_extra_78", name = "Extra Badge 79", desc = "Reach 100 enemies in your travels.", category = "Exploration", cond = function(p) return (p.stats.enemies or 0) >= 100 end},
	{id = "ach_extra_79", name = "Extra Badge 80", desc = "Reach 500 tutorials in your travels.", category = "Creator", cond = function(p) return (p.stats.tutorials or 0) >= 500 end},
	{id = "ach_extra_80", name = "Extra Badge 81", desc = "Reach 1000 total score in your travels.", category = "Exploration", cond = function(p) return (p.stats.total_score or 0) >= 1000 end},
	{id = "ach_extra_81", name = "Extra Badge 82", desc = "Reach 2000 diamonds in your travels.", category = "Creator", cond = function(p) return (p.stats.diamonds or 0) >= 2000 end},
	{id = "ach_extra_82", name = "Extra Badge 83", desc = "Reach 100 coins in your travels.", category = "Bosses", cond = function(p) return (p.stats.coins or 0) >= 100 end},
	{id = "ach_extra_83", name = "Extra Badge 84", desc = "Reach 1000 diamonds in your travels.", category = "Bosses", cond = function(p) return (p.stats.diamonds or 0) >= 1000 end},
	{id = "ach_extra_84", name = "Extra Badge 85", desc = "Reach 10 playtime in your travels.", category = "Adventure", cond = function(p) return (p.stats.playtime or 0) >= 10 end},
	{id = "ach_extra_85", name = "Extra Badge 86", desc = "Reach 100 bossrush clears in your travels.", category = "Creator", cond = function(p) return (p.stats.bossrush_clears or 0) >= 100 end},
	{id = "ach_extra_86", name = "Extra Badge 87", desc = "Reach 100 best combo in your travels.", category = "Adventure", cond = function(p) return (p.stats.best_combo or 0) >= 100 end},
	{id = "ach_extra_87", name = "Extra Badge 88", desc = "Reach 2000 blocks in your travels.", category = "Combat", cond = function(p) return (p.stats.blocks or 0) >= 2000 end},
	{id = "ach_extra_88", name = "Extra Badge 89", desc = "Reach 1000 tutorials in your travels.", category = "Combat", cond = function(p) return (p.stats.tutorials or 0) >= 1000 end},
	{id = "ach_extra_89", name = "Extra Badge 90", desc = "Reach 250 playtime in your travels.", category = "Creator", cond = function(p) return (p.stats.playtime or 0) >= 250 end},
	{id = "ach_extra_90", name = "Extra Badge 91", desc = "Reach 50 editor saves in your travels.", category = "Creator", cond = function(p) return (p.stats.editor_saves or 0) >= 50 end},
	{id = "ach_extra_91", name = "Extra Badge 92", desc = "Reach 50 lives lost in your travels.", category = "Exploration", cond = function(p) return (p.stats.lives_lost or 0) >= 50 end},
	{id = "ach_extra_92", name = "Extra Badge 93", desc = "Reach 50 perfect runs in your travels.", category = "Combat", cond = function(p) return (p.stats.perfect_runs or 0) >= 50 end},
	{id = "ach_extra_93", name = "Extra Badge 94", desc = "Reach 50 tutorials in your travels.", category = "Bosses", cond = function(p) return (p.stats.tutorials or 0) >= 50 end},
	{id = "ach_extra_94", name = "Extra Badge 95", desc = "Reach 1000 stomps in your travels.", category = "Combat", cond = function(p) return (p.stats.stomps or 0) >= 1000 end},
	{id = "ach_extra_95", name = "Extra Badge 96", desc = "Reach 10 silver in your travels.", category = "Collection", cond = function(p) return (p.stats.silver or 0) >= 10 end},
	{id = "ach_extra_96", name = "Extra Badge 97", desc = "Reach 10 jumps in your travels.", category = "Collection", cond = function(p) return (p.stats.jumps or 0) >= 10 end},
	{id = "ach_extra_97", name = "Extra Badge 98", desc = "Reach 100 bossrush clears in your travels.", category = "Creator", cond = function(p) return (p.stats.bossrush_clears or 0) >= 100 end},
	{id = "ach_extra_98", name = "Extra Badge 99", desc = "Reach 500 lives lost in your travels.", category = "Combat", cond = function(p) return (p.stats.lives_lost or 0) >= 500 end},
	{id = "ach_extra_99", name = "Extra Badge 100", desc = "Reach 250 bossrush clears in your travels.", category = "Exploration", cond = function(p) return (p.stats.bossrush_clears or 0) >= 250 end},
}

Achievements.by_id = {}
for _, item in ipairs(Achievements.list) do
	Achievements.by_id[item.id] = item
end

function Achievements.init()
	Save.on("achievement", function(data)
		local achievement = Achievements.by_id[data.id]
		UI.toast("Achievement unlocked: " .. (achievement and achievement.name or data.id), {
			sub = achievement and achievement.desc or nil,
			kind = "achievement",
			icon = "star",
		})
		Audio.play("unlock")
	end)
end

function Achievements.refresh()
	local profile = Save.get_profile()
	if not profile then
		return 0
	end
	local unlocked = 0
	for _, achievement in ipairs(Achievements.list) do
		if not profile.achievements[achievement.id] then
			local ok, result = pcall(achievement.cond, profile)
			if ok and result then
				if Save.unlock_achievement(achievement.id, achievement.name) then
					unlocked = unlocked + 1
				end
			end
		end
	end
	return unlocked
end

function Achievements.get(id)
	return Achievements.by_id[id]
end

function Achievements.is_unlocked(profile, id)
	return profile ~= nil and profile.achievements[id] ~= nil
end

function Achievements.unlocked_count(profile)
	if not profile then
		return 0
	end
	local count = 0
	for _, achievement in ipairs(Achievements.list) do
		if profile.achievements[achievement.id] then
			count = count + 1
		end
	end
	return count
end

function Achievements.preview_progress(achievement, profile)
	-- A short hint of how close a locked achievement is.
	if not profile then
		return ""
	end
	if achievement.id == "monster_hunter" then
		return math.min(100, profile.stats.enemies or 0) .. " / 100"
	elseif achievement.id == "coin_purse" then
		return math.min(500, profile.stats.coins or 0) .. " / 500"
	elseif achievement.id == "treasure_hoarder" then
		return math.min(2000, (profile.stats.coins or 0) + (profile.stats.silver or 0) + (profile.stats.diamonds or 0)) .. " / 2000"
	elseif achievement.id == "star_gazer" then
		return math.min(50, total_stars(profile)) .. " / 10"
	elseif achievement.id == "star_master" then
		return math.min(50, total_stars(profile)) .. " / 50"
	elseif achievement.id == "explorer" then
		return math.min(10, completed_count(profile)) .. " / 10"
	elseif achievement.id == "globetrotter" then
		return math.min(20, completed_count(profile)) .. " / 20"
	elseif achievement.id == "legend" then
		return completed_count(profile) .. " / " .. all_levels_count()
	elseif achievement.id == "acrobat" then
		return math.min(500, profile.stats.jumps or 0) .. " / 500"
	elseif achievement.id == "master_builder" then
		return math.min(3, profile.stats.editor_saves or 0) .. " / 3"
	elseif achievement.id == "graduate" then
		return math.min(3, profile.stats.tutorials or 0) .. " / 3"
	elseif achievement.id == "pirate_tycoon" then
		return math.min(100000, profile.stats.total_score or 0) .. " / 100000"
	elseif achievement.id == "dread_pirate" then
		return bosses_beaten(profile) .. " / 6"
	end
	return ""
end

return Achievements
