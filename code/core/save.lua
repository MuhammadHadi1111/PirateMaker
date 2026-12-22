-- Save data: three save slots, options, progress, statistics, achievements,
-- local leaderboards and custom editor levels. Everything is stored as one
-- JSON file in the LÖVE save folder.

local json = require("core.json")
local Input = require("core.input")

local Save = {}

Save.FILE_NAME = "piratemaker_save.json"
Save.VERSION = 2
Save.SLOT_COUNT = 3
Save.LEVEL_DIR = "levels"

Save.slots = {nil, nil, nil}
Save.active = 1
Save.options = {}
Save.loaded = false
Save.dirty = false
Save.listeners = {}

local default_options = {
	master_volume = 0.8,
	music_volume = 0.65,
	sfx_volume = 0.8,
	fullscreen = false,
	screen_shake = true,
	screen_flash = true,
	particles = true,
	weather = true,
	show_fps = false,
	show_hints = true,
	high_contrast = false,
}

local default_stats = {
	jumps = 0,
	coins = 0,
	silver = 0,
	diamonds = 0,
	stars = 0,
	enemies = 0,
	stomps = 0,
	deaths = 0,
	levels = 0,
	bosses = 0,
	powerups = 0,
	checkpoints = 0,
	damage = 0,
	blocks = 0,
	playtime = 0,
	editor_saves = 0,
	playtests = 0,
	tutorials = 0,
	best_combo = 0,
	perfect_runs = 0,
	lives_lost = 0,
	total_score = 0,
	bossrush_clears = 0,
	bossrush_best_time = 0,
}

local function make_profile(name)
	local profile = {
		name = name or "Captain",
		created = os.time(),
		last_played = os.time(),
		playtime = 0,
		levels = {},
		worlds = {[1] = {unlocked = true}},
		achievements = {},
		stats = {},
		leaderboard = {},
		guide = {},
		bossrush = {clears = 0, best_time = 0, best_score = 0},
		skin = "classic",
		skins = {classic = true},
		tutorial = {},
		seen_intro = false,
		version = Save.VERSION,
	}
	for key, value in pairs(default_stats) do
		profile.stats[key] = value
	end
	return profile
end

Save.make_profile = make_profile

local function copy_table(source)
	if type(source) ~= "table" then
		return source
	end
	local result = {}
	for k, v in pairs(source) do
		result[k] = copy_table(v)
	end
	return result
end

local function fill_defaults(target, defaults)
	for key, value in pairs(defaults) do
		if target[key] == nil then
			target[key] = value
		end
	end
end

local function repair_profile(profile)
	if type(profile) ~= "table" then
		return nil
	end
	profile.levels = profile.levels or {}
	profile.worlds = profile.worlds or {[1] = {unlocked = true}}
	profile.achievements = profile.achievements or {}
	profile.leaderboard = profile.leaderboard or {}
	profile.guide = profile.guide or {}
	profile.bossrush = profile.bossrush or {clears = 0, best_time = 0, best_score = 0}
	profile.bossrush.clears = profile.bossrush.clears or 0
	profile.bossrush.best_time = profile.bossrush.best_time or 0
	profile.bossrush.best_score = profile.bossrush.best_score or 0
	profile.skins = profile.skins or {classic = true}
	profile.skins.classic = true
	profile.skin = profile.skin or "classic"
	profile.tutorial = profile.tutorial or {}
	profile.stats = profile.stats or {}
	fill_defaults(profile.stats, default_stats)
	profile.name = profile.name or "Captain"
	profile.playtime = profile.playtime or 0
	profile.created = profile.created or os.time()
	profile.last_played = profile.last_played or os.time()
	return profile
end

function Save.load()
	Save.options = copy_table(default_options)
	Save.slots = {nil, nil, nil}
	Save.active = 1
	local contents = love.filesystem.read(Save.FILE_NAME)
	if contents then
		local data = json.decode(contents)
		if type(data) == "table" then
			if type(data.options) == "table" then
				for key, value in pairs(default_options) do
					if data.options[key] ~= nil then
						Save.options[key] = data.options[key]
					end
				end
			end
			if type(data.slots) == "table" then
				for i = 1, Save.SLOT_COUNT do
					Save.slots[i] = repair_profile(data.slots[i] or data.slots[tostring(i)])
				end
			end
			if type(data.active) == "number" then
				Save.active = math.max(1, math.min(Save.SLOT_COUNT, math.floor(data.active)))
			end
			if type(data.bindings) == "table" then
				Input.set_bindings(data.bindings)
			end
		end
	end
	if not Save.slots[1] and not Save.slots[2] and not Save.slots[3] then
		Save.slots[1] = make_profile("Captain")
		Save.active = 1
	end
	if not Save.slots[Save.active] then
		for i = 1, Save.SLOT_COUNT do
			if Save.slots[i] then
				Save.active = i
				break
			end
		end
	end
	Save.loaded = true
	return Save
end

function Save.save()
	local data = {
		version = Save.VERSION,
		active = Save.active,
		options = Save.options,
		slots = {},
		bindings = Input.get_bindings(),
	}
	for i = 1, Save.SLOT_COUNT do
		data.slots[tostring(i)] = Save.slots[i]
	end
	local text = json.encode(data)
	local ok, err = love.filesystem.write(Save.FILE_NAME, text)
	if not ok then
		print("Save failed: " .. tostring(err))
	end
	Save.dirty = false
	return ok
end

function Save.flush()
	if Save.dirty then
		Save.save()
	end
end

function Save.get_profile()
	return Save.slots[Save.active]
end

function Save.has_profile()
	return Save.get_profile() ~= nil
end

function Save.select_slot(index)
	index = math.max(1, math.min(Save.SLOT_COUNT, index))
	if Save.slots[index] then
		Save.active = index
		Save.slots[index].last_played = os.time()
		Save.save()
		return true
	end
	return false
end

function Save.create_slot(index, name)
	index = math.max(1, math.min(Save.SLOT_COUNT, index))
	Save.slots[index] = make_profile(name or ("Captain " .. index))
	Save.active = index
	Save.save()
	return Save.slots[index]
end

function Save.erase_slot(index)
	Save.slots[index] = nil
	if not Save.slots[Save.active] then
		for i = 1, Save.SLOT_COUNT do
			if Save.slots[i] then
				Save.active = i
				break
			end
		end
	end
	if not Save.get_profile() then
		Save.create_slot(1, "Captain")
	end
	Save.save()
end

function Save.slot_summary(index)
	local profile = Save.slots[index]
	if not profile then
		return nil
	end
	local levels_done, stars, score = 0, 0, 0
	for _, record in pairs(profile.levels) do
		if record.completed then
			levels_done = levels_done + 1
		end
		stars = stars + (record.stars or 0)
		score = score + (record.best_score or 0)
	end
	return {
		name = profile.name,
		levels = levels_done,
		stars = stars,
		score = score,
		playtime = profile.playtime or 0,
		last_played = profile.last_played or profile.created or 0,
		achievements = Save.count_achievements(profile),
	}
end

function Save.count_achievements(profile)
	local count = 0
	for _ in pairs(profile.achievements or {}) do
		count = count + 1
	end
	return count
end

-- Options

function Save.get_option(key)
	local value = Save.options[key]
	if value == nil then
		value = default_options[key]
	end
	return value
end

function Save.set_option(key, value)
	Save.options[key] = value
	Save.dirty = true
	Save.save()
end

function Save.reset_options()
	Save.options = copy_table(default_options)
	Save.save()
end

-- Stats

function Save.add_stat(key, amount)
	local profile = Save.get_profile()
	if not profile then
		return
	end
	amount = amount or 1
	profile.stats[key] = (profile.stats[key] or 0) + amount
	if key == "total_score" then
		profile.stats[key] = math.max(0, profile.stats[key])
	end
	if (key == "best_combo") then
		profile.stats.best_combo = math.max(profile.stats.best_combo or 0, amount)
	elseif key == "total_score" then
		profile.stats.total_score = math.max(0, profile.stats.total_score or 0)
	end
	Save.dirty = true
end

function Save.set_stat_max(key, value)
	local profile = Save.get_profile()
	if not profile then
		return
	end
	if value > (profile.stats[key] or 0) then
		profile.stats[key] = value
		Save.dirty = true
	end
end

function Save.get_stat(key)
	local profile = Save.get_profile()
	if not profile then
		return 0
	end
	return profile.stats[key] or 0
end

-- Level records

function Save.get_level_record(level_id)
	local profile = Save.get_profile()
	if not profile then
		return nil
	end
	return profile.levels[level_id]
end

function Save.level_completed(level_id)
	local record = Save.get_level_record(level_id)
	return record ~= nil and record.completed == true
end

-- Record a finished level. Returns a table describing what is new:
-- {new_best_score, new_best_time, new_stars, rank}
function Save.record_level(level_id, result)
	local profile = Save.get_profile()
	if not profile then
		return {}
	end
	local record = profile.levels[level_id]
	local first_clear = record == nil or not record.completed
	if not record then
		record = {
			completed = false,
			attempts = 0,
			best_time = math.huge,
			best_score = 0,
			stars = 0,
			total_coins = 0,
			deaths = 0,
			first_clear_time = nil,
		}
		profile.levels[level_id] = record
	end
	record.attempts = record.attempts + 1
	local summary = {
		first_clear = first_clear,
		new_best_score = false,
		new_best_time = false,
		new_stars = 0,
	}
	if result.completed then
		record.completed = true
		if not record.first_clear_time then
			record.first_clear_time = os.time()
		end
		if result.time and result.time < (record.best_time or math.huge) then
			record.best_time = result.time
			summary.new_best_time = true
		end
		if (result.score or 0) > (record.best_score or 0) then
			record.best_score = result.score
			summary.new_best_score = true
		end
		if (result.star_coins or 0) > 0 then
			record.stars = math.max(record.stars or 0, result.star_coins)
			summary.new_stars = result.star_coins
		end
		local best_deaths = record.best_deaths
		if best_deaths == nil then
			best_deaths = result.deaths or 0
		elseif result.deaths and result.deaths < best_deaths then
			best_deaths = result.deaths
		end
		record.best_deaths = best_deaths
		record.total_coins = (record.total_coins or 0) + (result.coins or 0)
		record.deaths = (record.deaths or 0) + (result.deaths or 0)
		record.last_play = os.time()
		profile.stats.levels = Save.count_completed_levels(profile)
		profile.stats.total_score = Save.total_score(profile)
		profile.stats.stars = Save.total_stars(profile)
		Save.sync_world_unlocks(profile)
	end
	summary.rank = result.completed and Save.submit_run(level_id, result) or nil
	Save.dirty = true
	Save.save()
	return summary
end

function Save.count_completed_levels(profile)
	local count = 0
	for _, record in pairs(profile.levels) do
		if record.completed then
			count = count + 1
		end
	end
	return count
end

function Save.total_score(profile)
	local total = 0
	for _, record in pairs(profile.levels) do
		total = total + (record.best_score or 0)
	end
	return total
end

function Save.total_stars(profile)
	local total = 0
	for _, record in pairs(profile.levels) do
		total = total + (record.stars or 0)
	end
	return total
end

function Save.total_star_coins(profile, total_per_level)
	local total = 0
	local needed = 0
	for _, record in pairs(profile.levels) do
		total = total + (record.stars or 0)
		if record.completed and total_per_level then
			needed = needed + total_per_level
		end
	end
	return total
end

function Save.sync_world_unlocks(profile)
	-- World 1 is always open. A world opens when the boss of the world before
	-- it is beaten. The world table is filled by the Worlds module.
	local worlds = package.loaded["core.worlds"]
	if not worlds then
		return
	end
	profile.worlds = profile.worlds or {}
	for _, world in ipairs(worlds.list) do
		local prev = worlds.list[world.id - 1]
		if world.id == 1 then
			profile.worlds[world.id] = profile.worlds[world.id] or {}
			profile.worlds[world.id].unlocked = true
		elseif prev then
			local boss_level = worlds.boss_level_id(prev.id)
			if boss_level and Save.level_completed(boss_level) then
				profile.worlds[world.id] = profile.worlds[world.id] or {}
				profile.worlds[world.id].unlocked = true
				profile.worlds[prev.id] = profile.worlds[prev.id] or {}
				profile.worlds[prev.id].completed = true
			end
		end
	end
end

-- Achievements and skins

function Save.has_achievement(id)
	local profile = Save.get_profile()
	return profile ~= nil and profile.achievements[id] ~= nil
end

function Save.unlock_achievement(id, title)
	local profile = Save.get_profile()
	if not profile or profile.achievements[id] then
		return false
	end
	profile.achievements[id] = {time = os.time()}
	Save.dirty = true
	Save.save()
	Save.emit("achievement", {id = id, title = title})
	return true
end

function Save.unlock_skin(id)
	local profile = Save.get_profile()
	if not profile then
		return false
	end
	if profile.skins[id] then
		return false
	end
	profile.skins[id] = true
	Save.dirty = true
	Save.save()
	return true
end

function Save.set_skin(id)
	local profile = Save.get_profile()
	if profile and profile.skins[id] then
		profile.skin = id
		Save.dirty = true
		Save.save()
		return true
	end
	return false
end

function Save.mark_tutorial(id)
	local profile = Save.get_profile()
	if profile and not profile.tutorial[id] then
		profile.tutorial[id] = true
		Save.add_stat("tutorials", 1)
		Save.dirty = true
		Save.save()
		return true
	end
	return false
end

function Save.is_tutorial_done(id)
	local profile = Save.get_profile()
	return profile ~= nil and profile.tutorial[id] == true
end

-- Field Guide sightings

function Save.is_guide_seen(id)
	local profile = Save.get_profile()
	return profile ~= nil and profile.guide ~= nil and profile.guide[id] == true
end

-- Mark a Field Guide entry as seen. Returns true when it is new.
function Save.mark_guide(id)
	local profile = Save.get_profile()
	if not profile or id == nil then
		return false
	end
	profile.guide = profile.guide or {}
	if profile.guide[id] then
		return false
	end
	profile.guide[id] = true
	Save.dirty = true
	return true
end

-- Boss Rush

function Save.get_bossrush()
	local profile = Save.get_profile()
	return (profile and profile.bossrush) or {clears = 0, best_time = 0, best_score = 0}
end

function Save.bossrush_unlocked()
	local profile = Save.get_profile()
	if not profile then
		return false
	end
	for world_id = 1, 6 do
		local record = profile.levels[world_id .. "-B"]
		if record and record.completed then
			return true
		end
	end
	return false
end

-- Record a finished Boss Rush run. Returns what improved.
function Save.record_bossrush(result)
	local profile = Save.get_profile()
	if not profile then
		return {}
	end
	profile.bossrush = profile.bossrush or {clears = 0, best_time = 0, best_score = 0}
	local rush = profile.bossrush
	local summary = {first_clear = (rush.clears or 0) == 0, new_best_time = false, new_best_score = false}
	rush.clears = (rush.clears or 0) + 1
	local time = result.time or 0
	local score = result.score or 0
	if time > 0 and ((rush.best_time or 0) == 0 or time < rush.best_time) then
		rush.best_time = time
		summary.new_best_time = true
	end
	if score > (rush.best_score or 0) then
		rush.best_score = score
		summary.new_best_score = true
	end
	local deaths = result.deaths or 0
	if rush.best_deaths == nil or deaths < rush.best_deaths then
		rush.best_deaths = deaths
	end
	Save.add_stat("bossrush_clears", 1)
	if rush.best_time and rush.best_time > 0 then
		Save.set_stat_max("bossrush_best_time", rush.best_time)
		profile.stats.bossrush_best_time = rush.best_time
	end
	Save.add_stat("total_score", score)
	Save.dirty = true
	Save.save()
	return summary
end

-- Local leaderboards

function Save.submit_run(level_id, result)
	local profile = Save.get_profile()
	if not profile then
		return nil
	end
	profile.leaderboard[level_id] = profile.leaderboard[level_id] or {}
	local board = profile.leaderboard[level_id]
	local entry = {
		name = profile.name or "Captain",
		score = result.score or 0,
		time = result.time or 0,
		coins = result.coins or 0,
		star_coins = result.star_coins or 0,
		deaths = result.deaths or 0,
		date = os.time(),
		skin = profile.skin or "classic",
	}
	entry.rank = nil
	table.insert(board, entry)
	table.sort(board, function(a, b)
		if a.score ~= b.score then
			return a.score > b.score
		end
		return a.time < b.time
	end)
	while #board > 10 do
		table.remove(board)
	end
	for i, item in ipairs(board) do
		item.rank = i
		if item == entry then
			entry.rank = i
		end
	end
	Save.dirty = true
	return entry.rank
end

function Save.get_leaderboard(level_id)
	local profile = Save.get_profile()
	if not profile then
		return {}
	end
	return profile.leaderboard[level_id] or {}
end

function Save.reset_profile()
	local profile = Save.get_profile()
	if profile then
		local index = Save.active
		Save.slots[index] = make_profile(profile.name or "Captain")
		Save.save()
	end
end

-- Listeners (toasts and sound hooks)

function Save.on(event, callback)
	Save.listeners[event] = Save.listeners[event] or {}
	table.insert(Save.listeners[event], callback)
end

function Save.emit(event, data)
	local list = Save.listeners[event]
	if not list then
		return
	end
	for _, callback in ipairs(list) do
		callback(data)
	end
end

-- Custom levels stored by the editor

function Save.custom_level_path(name)
	return Save.LEVEL_DIR .. "/" .. name .. ".json"
end

function Save.save_custom_level(name, payload)
	love.filesystem.createDirectory(Save.LEVEL_DIR)
	local ok, err = love.filesystem.write(Save.custom_level_path(name), json.encode(payload))
	if ok then
		Save.add_stat("editor_saves", 1)
		Save.dirty = true
		Save.save()
	end
	return ok, err
end

function Save.load_custom_level(name)
	local text = love.filesystem.read(Save.custom_level_path(name))
	if not text then
		return nil
	end
	return json.decode(text)
end

function Save.list_custom_levels()
	local names = {}
	if love.filesystem.getInfo(Save.LEVEL_DIR, "directory") then
		for _, item in ipairs(love.filesystem.getDirectoryItems(Save.LEVEL_DIR)) do
			if item:sub(-5) == ".json" then
				table.insert(names, item:sub(1, -6))
			end
		end
	end
	table.sort(names)
	return names
end

function Save.delete_custom_level(name)
	return love.filesystem.remove(Save.custom_level_path(name))
end

return Save
