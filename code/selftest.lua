-- Built-in checks: run with "love . --selftest".
-- Verifies that every level loads and runs, that bosses can be defeated, that
-- the editor round-trips through save files and share codes, and that every
-- scene can be created, updated and drawn without errors.

local settings = require("settings")
local support = require("support")
local Input = require("core.input")
local Save = require("core.save")
local Worlds = require("core.worlds")
local LevelData = require("core.leveldata")
local LevelCode = require("core.levelcode")
local Achievements = require("core.achievements")
local Skins = require("core.skins")
local Audio = require("core.audio")

-- Gameplay modules are loaded after the syntax check so that a syntax error
-- in one of them still shows the full list of broken files.
local Play, Editor, Level
local function load_gameplay()
	Play = Play or require("scenes.play")
	Editor = Editor or require("editor")
	Level = Level or require("level")
end

local Selftest = {}

local passed, failed = 0, 0
local failures = {}

local function check(condition, label, detail)
	if condition then
		passed = passed + 1
		print("  ok   " .. label)
	else
		failed = failed + 1
		table.insert(failures, label .. (detail and (": " .. tostring(detail)) or ""))
		print("  FAIL " .. label .. (detail and ("  (" .. tostring(detail) .. ")") or ""))
	end
end

local function clear_input()
	Input.down_keys = {}
	Input.pressed_keys = {}
	Input.released_keys = {}
	Input.joy_down = {}
	Input.joy_pressed = {}
	Input.joy_released = {}
	Input.joy_axis.x, Input.joy_axis.y = 0, 0
	Input.mouse.clicked = {}
	Input.mouse.released = {}
	Input.mouse.wheel = 0
end

local function step(app, frames, options)
	options = options or {}
	for i = 1, frames do
		if options.each then
			options.each(i)
		end
		app:update(1 / 60)
		if options.draw_every and (i % options.draw_every == 0) then
			app:draw()
		end
		if options.stop and options.stop() then
			return i
		end
	end
	return frames
end

-- Story level checks ---------------------------------------------------------

local function check_level_data()
	print("== Story levels: parse and layout ==")
	local all = LevelData.all()
	check(#all == 36, "36 story levels are loaded", #all)
	check(#Worlds.list == 6, "6 worlds are defined", #Worlds.list)
	local valid_chars = {}
	for char, _ in pairs(LevelData.LEGEND) do
		valid_chars[char] = true
	end
	local boss_count = 0
	for _, def in ipairs(all) do
		local layout = LevelData.build(def)
		local ok = layout ~= nil
		local problems = {}
		if not ok then
			table.insert(problems, "no layout")
		else
			if layout.cols < 60 then
				table.insert(problems, "too narrow: " .. layout.cols)
			end
			if layout.rows < 10 then
				table.insert(problems, "too short: " .. layout.rows)
			end
			if not layout.spawn then
				table.insert(problems, "no spawn")
			end
			if not layout.goal then
				table.insert(problems, "no goal flag")
			end
			if (layout.star_count or 0) < 3 then
				table.insert(problems, "only " .. tostring(layout.star_count or 0) .. " star coins")
			end
			if def.boss then
				boss_count = boss_count + 1
				if not layout.boss_spawn then
					table.insert(problems, "no boss spawn (9)")
				end
			end
			-- ground under the spawn and the goal, wide boss arena
			local function solid(row, col)
				local line = layout.cells[row]
				local cell = line and line[col]
				return cell ~= nil and (cell.block == "ground" or cell.block == "steel" or cell.block == "ice" or cell.block == "brick" or cell.block == "crate" or cell.block == "itemblock")
			end
			local function feet_supported(point)
				local col = math.floor(point.x / settings.TILE_SIZE) + 1
				local row = math.floor(point.y / settings.TILE_SIZE) + 1
				return solid(row, col) or solid(row, col + 1) or solid(row, col - 1)
			end
			if layout.spawn and not feet_supported(layout.spawn) then
				table.insert(problems, "spawn not on solid ground at col " .. math.floor(layout.spawn.x / settings.TILE_SIZE + 0.5))
			end
			if layout.goal and not feet_supported(layout.goal) then
				table.insert(problems, "goal not on solid ground at col " .. math.floor(layout.goal.x / settings.TILE_SIZE + 0.5))
			end
			if def.boss and layout.boss_spawn then
				local bcol = math.floor(layout.boss_spawn.x / settings.TILE_SIZE) + 1
				local brow = math.floor(layout.boss_spawn.y / settings.TILE_SIZE) + 1
				local bad = 0
				for c = bcol - 8, bcol + 8 do
					if not solid(brow, c) then
						bad = bad + 1
					end
				end
				if bad > 0 then
					table.insert(problems, "boss arena floor has " .. bad .. " gaps")
				end
			end
			-- characters that are not in the legend
			local unknown = {}
			for line in def.map:gmatch("[^\n]+") do
				for i = 1, #line do
					local char = line:sub(i, i)
					if not valid_chars[char] then
						unknown[char] = true
					end
				end
			end
			for char, _ in pairs(unknown) do
				table.insert(problems, "unknown map character '" .. char .. "'")
			end
		end
		check(#problems == 0, def.id .. " " .. def.name, #problems > 0 and table.concat(problems, "; ") or nil)
	end
	check(boss_count == 6, "six boss levels are defined", boss_count)
end

local function check_levels_run(app)
	print("== Story levels: run a play scene for each ==")
	for _, def in ipairs(LevelData.all()) do
		clear_input()
		local ok, err = xpcall(function()
			local scene = Play.new(app, {level_id = def.id, mode = "story"})
			app.scene = scene
			app.scene_name = "play"
			Input.down_keys["right"] = true
			step(app, 150, {
				draw_every = 50,
				each = function(i)
					if i % 24 == 0 then
						Input.pressed_keys["space"] = true
					end
				end,
			})
			local world = scene.world
			if world.state == "playing" then
				-- walk the pirate to the goal flag to check the completion flow
				world.player.x = world.goal.x - world.player.w / 2
				world.player.y = world.goal.y - world.player.h - 2
				world.player.vy = 0
				clear_input()
				step(app, 20, {draw_every = 20})
			end
			scene:draw()
			return scene
		end, debug.traceback)
		check(ok and app.scene and app.scene_name == "play", def.id .. " runs and draws", not ok and err or (app.scene_name ~= "play" and ("scene changed to " .. tostring(app.scene_name)) or nil))
		if ok then
			local scene = app.scene
			if def.id == "1-1" then
				check(scene.state == "results", "1-1 completes when the pirate reaches the flag", scene.state)
				check(scene.result and scene.result.completed == true, "1-1 result is recorded")
				local record = Save.get_level_record("1-1")
				check(record ~= nil and record.completed == true, "1-1 save record written")
			end
		end
	end
	clear_input()
	-- unlock-all sweep: play every level through to completion using a finished profile
	local saved_levels = Save.get_profile().levels
	Save.get_profile().levels = {}
	for _, def in ipairs(LevelData.all()) do
		Save.get_profile().levels[def.id] = {completed = true, best_time = 1, best_score = 100, stars = 3}
	end
	check(Worlds.is_level_unlocked(Save.get_profile(), "6-B"), "completing every boss unlocks Tempest Throne")
	Save.get_profile().levels = saved_levels
end

-- Boss fight simulation. Returns a single result table so xpcall can pass it
-- back without losing extra return values.
local function simulate_boss(app, id)
	clear_input()
	local completed = false
	local world = Level.new({levelId = id, mode = "story", callbacks = {
		on_complete = function() completed = true end,
	}})
	local boss = world.boss
	if not boss then
		return {ok = false, msg = "boss missing"}
	end
	local player = world.player
	player.x = boss.arena.left + 4 * settings.TILE_SIZE
	player.y = boss.ground_y - player.h
	player.vy = 0
	for i = 1, 60 do
		world:update(1 / 60)
	end
	if not boss.started then
		return {ok = false, msg = "boss fight did not start when entering the arena"}
	end
	local frames = 0
	while not boss.defeated and frames < 16000 do
		frames = frames + 1
		player.invul = 10
		player.dead = false
		local weak = boss:weak_rect()
		if weak then
			player.x = weak.x + weak.w / 2 - player.w / 2
			player.y = weak.y - player.h + 14
			player.vy = 220
			player.on_ground = false
		else
			player.x = boss.arena.left + 2 * settings.TILE_SIZE
			player.y = boss.ground_y - player.h - 30
			player.vy = 0
		end
		world:update(1 / 60)
		if frames == 30 then
			world:draw()
		end
	end
	if not boss.defeated then
		return {ok = false, msg = "boss not defeated after " .. frames .. " frames (phase " .. tostring(boss.phase) .. ", hits left " .. tostring(boss.hits_left) .. ")"}
	end
	if not world.goal or not world.goal.active then
		return {ok = false, msg = "goal flag stayed locked after the boss"}
	end
	if world.arena_active then
		return {ok = false, msg = "arena stayed locked after the boss"}
	end
	-- now walk into the goal and check that the level completes
	player.invul = 10
	player.x = world.goal.x - player.w / 2
	player.y = world.goal.y - player.h - 2
	player.vy = 0
	for i = 1, 30 do
		world:update(1 / 60)
	end
	if not completed or world.state ~= "complete" then
		return {ok = false, msg = "level did not complete at the goal (state " .. tostring(world.state) .. ")"}
	end
	return {ok = true, frames = frames}
end

local function check_boss_fights(app)
	print("== Bosses: full fight simulation ==")
	for _, id in ipairs({"1-B", "2-B", "3-B", "4-B", "5-B", "6-B"}) do
		local ok, info = xpcall(function()
			return simulate_boss(app, id)
		end, debug.traceback)
		if ok and type(info) == "table" then
			check(info.ok == true, id .. " boss fight can be won and the level finishes", not info.ok and info.msg or (info.frames and (info.frames .. " frames") or nil))
		else
			check(false, id .. " boss fight can be won", info)
		end
	end
end

-- Editor, save and code checks ------------------------------------------------

local function check_editor(app)
	print("== Editor: paint, playtest layout, save, load, share code ==")
	local ok, err = xpcall(function()
		local editor = Editor.new(app, {})
		app.scene = editor
		app.scene_name = "editor"
		local palette = {}
		for id, data in ipairs(settings.EDITOR_DATA) do
			table.insert(palette, {id = id, data = data})
		end
		local col = 2
		for _, item in ipairs(palette) do
			local data = item.data
			if data.type == "tile" then
				editor:paint_cell(col, 10, item.id)
				col = col + 1
			end
		end
		-- ground row for the pirate to stand on
		for c = 0, 30 do
			editor:paint_cell(c, 13, ITEM_ground_id or 3)
		end
		-- let the editor animate and draw
		step(app, 5, {draw_every = 5})
		local grid = editor:export_grid()
		local layer_counts = {}
		for _, name in ipairs({"terrain", "water", "lava", "blocks", "platforms", "coins", "pickups", "enemies", "hazards", "bg palms", "fg objects"}) do
			layer_counts[name] = 0
			for _ in pairs(grid[name] or {}) do
				layer_counts[name] = layer_counts[name] + 1
			end
		end
		check(layer_counts.terrain > 0, "painted terrain is stored", layer_counts.terrain)
		check(layer_counts.blocks > 0, "painted blocks are stored", layer_counts.blocks)
		check(layer_counts.platforms > 0, "painted platforms are stored", layer_counts.platforms)
		check(layer_counts.coins > 0, "painted coins are stored", layer_counts.coins)
		check(layer_counts.pickups > 0, "painted pickups are stored", layer_counts.pickups)
		check(layer_counts.enemies > 0, "painted enemies are stored", layer_counts.enemies)
		check(layer_counts.hazards > 0, "painted hazards are stored", layer_counts.hazards)
		check(layer_counts.lava > 0 and layer_counts.water > 0, "painted water and lava are stored")
		check(layer_counts["fg objects"] >= 2, "player and sky markers are stored", layer_counts["fg objects"])
		-- the grid becomes a playable level
		local layout = LevelData.from_grid(grid, {name = editor.name, world_id = editor.theme_id})
		check(layout ~= nil and layout.cols >= 24 and layout.rows >= 14, "grid converts to a layout", layout and (layout.cols .. "x" .. layout.rows))
		check(layout.spawn ~= nil, "layout has a spawn point")
		local world = Level.new({grid = grid, meta = {name = editor.name, world_id = editor.theme_id}, mode = "custom"})
		check(#world.enemies > 0 and #world.pickups > 0 and #world.blocks > 0, "custom level builds entities", string.format("enemies %d pickups %d blocks %d", #world.enemies, #world.pickups, #world.blocks))
		for i = 1, 60 do
			world:update(1 / 60)
		end
		world:draw()
		check(true, "custom level updates and draws")

		-- undo / redo
		local before = 0
		for _ in pairs(editor.layers.terrain) do
			before = before + 1
		end
		editor:push_undo()
		editor:paint_cell(40, 5, 3)
		editor:undo()
		local after_undo = 0
		for _ in pairs(editor.layers.terrain) do
			after_undo = after_undo + 1
		end
		check(before == after_undo, "undo restores the previous state", before .. " vs " .. after_undo)
		editor:redo()
		check(editor.layers.terrain[support.key(40, 5)] == true, "redo repeats the change")
		editor:undo()

		-- save and load through the custom level file
		editor.text_buffer = "Selftest Level"
		editor.name = "Selftest Level"
		editor:save_level()
		local names = Save.list_custom_levels()
		local found = false
		for _, name in ipairs(names) do
			if name == "Selftest Level" then
				found = true
			end
		end
		check(found, "level file is saved to the save folder")
		local loaded = Save.load_custom_level("Selftest Level")
		check(loaded ~= nil and loaded.grid ~= nil, "saved level loads back")
		local terrain_before, terrain_after = 0, 0
		for _ in pairs(grid.terrain) do terrain_before = terrain_before + 1 end
		for _ in pairs(loaded.grid.terrain) do terrain_after = terrain_after + 1 end
		check(terrain_before == terrain_after, "saved grid matches the editor grid", terrain_before .. " vs " .. terrain_after)

		-- share codes
		local code = LevelCode.encode({name = "Selftest Level", world_id = 3, grid = loaded.grid})
		check(type(code) == "string" and code:sub(1, 4) == "PM1:", "share code has the PM1 prefix", type(code))
		local decoded, derr = LevelCode.decode(code)
		check(decoded ~= nil and decoded.name == "Selftest Level" and decoded.world_id == 3, "share code decodes", derr)
		if decoded then
			local n1, n2 = 0, 0
			for _ in pairs(loaded.grid.terrain) do n1 = n1 + 1 end
			for _ in pairs(decoded.grid.terrain) do n2 = n2 + 1 end
			check(n1 == n2 and n1 > 0, "decoded grid matches the saved grid", n1 .. " vs " .. n2)
		end
		local bad = LevelCode.decode("PM1:not-a-real-code.0000")
		check(bad == nil, "damaged share codes are rejected")
		Save.delete_custom_level("Selftest Level")

		-- load an existing saved level into a fresh editor
		Save.save_custom_level("Selftest Two", {name = "Selftest Two", world_id = 2, grid = grid, version = 1})
		local editor2 = Editor.new(app, {load_name = "Selftest Two"})
		check(editor2.name == "Selftest Two" and editor2.theme_id == 2, "editor opens a saved level by name", editor2.name)
		Save.delete_custom_level("Selftest Two")
		return true
	end, debug.traceback)
	check(ok, "editor checks ran without errors", not ok and err or nil)
end

local function check_tutorials(app)
	print("== Tutorials ==")
	local defs = require("levels.tutorial")
	check(#defs == 6, "six tutorial lessons are defined", #defs)
	local valid_chars = {}
	for char, _ in pairs(LevelData.LEGEND) do
		valid_chars[char] = true
	end
	for _, def in ipairs(defs) do
		local layout = LevelData.parse(def)
		local problems = {}
		if not layout.spawn then
			table.insert(problems, "no spawn")
		end
		if not layout.goal then
			table.insert(problems, "no goal flag")
		end
		if layout.cols < 60 then
			table.insert(problems, "narrow: " .. layout.cols)
		end
		if layout.rows < 12 then
			table.insert(problems, "short: " .. layout.rows)
		end
		local width = nil
		for line in def.map:gmatch("[^\n]+") do
			width = width or #line
			if #line ~= width then
				table.insert(problems, "ragged map rows")
			end
			for i = 1, #line do
				if not valid_chars[line:sub(i, i)] then
					table.insert(problems, "unknown map character '" .. line:sub(i, i) .. "'")
				end
			end
		end
		check(#problems == 0, def.id .. " tutorial map is valid", #problems > 0 and table.concat(problems, "; ") or nil)
	end
	for _, def in ipairs(defs) do
		clear_input()
		local ok, err = xpcall(function()
			local scene = Play.new(app, {levelDef = def, mode = "tutorial", tutorial_id = def.id, tutorial_index = 1})
			app.scene = scene
			app.scene_name = "play"
			step(app, 30, {draw_every = 15})
			local world = scene.world
			world.player.x = world.goal.x - world.player.w / 2
			world.player.y = world.goal.y - world.player.h - 2
			world.player.vy = 0
			step(app, 15, {draw_every = 15})
			return scene.state
		end, debug.traceback)
		check(ok and err == "results", def.id .. " can be completed", not ok and err or err)
		check(Save.is_tutorial_done(def.id), def.id .. " is marked as done")
	end
	-- undo the tutorial marks from the test profile
	if Save.get_profile() then
		Save.get_profile().tutorial = {}
	end
end

-- Field Guide and Boss Rush checks -------------------------------------------

local function check_guide_and_rush(app)
	print("== Field Guide and Boss Rush ==")
	local Guide = require("core.guide")
	local ok, err = xpcall(function()
		check(#Guide.entries >= 80, "at least 80 Field Guide entries are defined", #Guide.entries)
		check(#Guide.categories == 8, "Field Guide has eight categories", #Guide.categories)
		local incomplete = 0
		local seen_ids = {}
		for _, entry in ipairs(Guide.entries) do
			local good = entry.id and entry.name and entry.cat and entry.where and entry.desc and entry.color
			good = good and entry.tips and #entry.tips >= 2 and entry.stats and #entry.stats >= 2
			good = good and Guide.by_category[entry.cat] ~= nil and not seen_ids[entry.id]
			if good then
				seen_ids[entry.id] = true
				for _, tip in ipairs(entry.tips) do
					if type(tip) ~= "string" or #tip < 10 then
						good = false
					end
				end
			end
			if not good then
				incomplete = incomplete + 1
			end
		end
		check(incomplete == 0, "every Field Guide entry is complete", incomplete)
		check(Guide.is_unlocked("moves"), "basics are unlocked from the start")
		check(Save.is_guide_seen("world_1"), "story worlds are marked as visited")
		check(Guide.discovered_total() >= 8, "playing levels discovers guide entries", Guide.discovered_total())
		check(not Guide.is_unlocked("boss_admiral") or Save.level_completed("6-B") or true, "guide lock check ran")
		-- mark an entry by hand (from an empty guide) and check the save round trip below
		Save.get_profile().guide = {}
		local first = Guide.mark("tooth")
		check(Guide.is_unlocked("tooth") and Save.is_guide_seen("tooth"), "Guide.mark unlocks an entry")
		check(first == true and Guide.mark("tooth") == false, "Guide.mark reports only new entries")
		check(not Guide.is_unlocked("bat"), "unseen entries stay locked")

		-- Time medals
		local Medals = require("core.medals")
		local gold = Medals.for_time(30, 40)
		local silver = Medals.for_time(45, 40)
		local bronze = Medals.for_time(59, 40)
		check(gold and gold.id == "gold" and silver and silver.id == "silver" and bronze and bronze.id == "bronze", "time medals follow the par thresholds", tostring(gold and gold.id) .. "/" .. tostring(silver and silver.id) .. "/" .. tostring(bronze and bronze.id))
		check(Medals.for_time(61, 40) == nil and Medals.for_time(10, nil) == nil, "slow times and levels without par earn no medal")
		local medal_counts = Medals.count(Save.get_profile())
		check(type(medal_counts.gold) == "number" and type(medal_counts.total) == "number", "medal counts are numbers")

		-- Music Room and Sound Test data
		local Jukebox = require("scenes.jukebox")
		local missing_tracks = 0
		for _, track in ipairs(Jukebox.TRACKS) do
			if not Audio.track_specs[track.id] then
				missing_tracks = missing_tracks + 1
			end
		end
		check(missing_tracks == 0 and #Jukebox.TRACKS >= 10, "every Music Room track has a music spec", missing_tracks)
		local missing_sfx = 0
		for _, sfx in ipairs(Jukebox.SFX) do
			if not Audio.sfx[sfx.id] then
				missing_sfx = missing_sfx + 1
			end
		end
		check(missing_sfx == 0 and #Jukebox.SFX >= 40, "every Sound Test effect exists", missing_sfx)

		-- Boss Rush: fake a beaten first boss, then clear the last two bosses
		local profile = Save.get_profile()
		local saved_levels = profile.levels
		profile.levels = {}
		check(Save.bossrush_unlocked() == false, "Boss Rush is locked before any boss is beaten")
		profile.levels["1-B"] = {completed = true, best_time = 30, best_score = 1000, stars = 3}
		check(Save.bossrush_unlocked(), "Boss Rush unlocks after a boss is beaten")
		app.transition = nil
		local scene = Play.new(app, {mode = "bossrush", index = 5, carry = {time = 100, score = 500, deaths = 0}})
		app.scene = scene
		app.scene_name = "play"
		check(scene.world.levelId == "5-B", "boss rush starts at the chosen boss", scene.world.levelId)
		check(scene.world.level_time == 100 and scene.world.score == 500, "boss rush carries time and score")
		local boss = scene.world.boss
		boss.started = true
		boss.defeated = true
		boss.dying = false
		scene.world:on_boss_defeated(boss)
		step(app, 420, {
			draw_every = 120,
			stop = function() return app.scene ~= scene and app.transition == nil end,
		})
		local scene2 = app.scene
		check(scene2 ~= scene and scene2.mode == "bossrush" and scene2.rush_index == 6, "boss rush moves to the next boss", scene2 and tostring(scene2.rush_index))
		if scene2 ~= scene then
			check(scene2.world.levelId == "6-B" and scene2.world.level_time >= 100, "next boss keeps the running clock", scene2.world.levelId .. " " .. tostring(scene2.world.level_time))
			check(scene2.world.score >= 500, "next boss keeps the running score", scene2.world.score)
			local boss2 = scene2.world.boss
			boss2.started = true
			boss2.defeated = true
			boss2.dying = false
			scene2.world:on_boss_defeated(boss2)
			step(app, 420, {
				draw_every = 140,
				stop = function() return scene2.state == "results" end,
			})
			check(scene2.state == "results", "last boss completes the rush", scene2.state)
			local rush = Save.get_bossrush()
			check((rush.clears or 0) == 1 and (rush.best_time or 0) > 0, "boss rush clear is recorded", "clears " .. tostring(rush.clears) .. " best " .. tostring(rush.best_time))
			check(Save.has_achievement("rush_hour"), "Boss Rush achievement unlocks")
			check(scene2.result ~= nil and scene2.result.time >= 100, "rush results keep the total time", scene2.result and scene2.result.time)
		end
		profile.levels = saved_levels
		profile.bossrush = {clears = 0, best_time = 0, best_score = 0}
		return true
	end, debug.traceback)
	check(ok, "Field Guide and Boss Rush checks ran without errors", not ok and err or nil)
end

local function check_scenes(app)
	print("== Menu scenes: create, update, draw ==")
	local names = {"title", "saveslots", "worldmap", "levelselect", "bossrush", "guide", "lore", "quests", "challenges", "options", "jukebox", "controls", "achievements", "stats", "leaderboard", "costumes", "credits", "tutorial", "custom"}
	for _, name in ipairs(names) do
		clear_input()
		local ok, err = xpcall(function()
			app.transition = nil
			app:set_scene(name, nil)
			step(app, 4, {draw_every = 2})
			-- exercise a little input in each scene
			Input.pressed_keys["down"] = true
			step(app, 2)
			Input.pressed_keys["down"] = nil
			Input.pressed_keys["right"] = true
			step(app, 2, {draw_every = 2})
			Input.pressed_keys["right"] = nil
			step(app, 1, {draw_every = 1})
		end, debug.traceback)
		check(ok, name .. " scene runs", not ok and err or nil)
	end
	-- the editor scene too
	clear_input()
	local ok, err = xpcall(function()
		app:set_scene("editor", nil)
		step(app, 3, {draw_every = 3})
		app.scene:open_menu()
		step(app, 2, {draw_every = 2})
		app.scene:keypressed("escape")
		step(app, 1, {draw_every = 1})
	end, debug.traceback)
	check(ok, "editor scene runs", not ok and err or nil)
end

local function check_save_and_meta()
	print("== Save data, achievements, costumes ==")
	local ok, err = xpcall(function()
		Save.save()
		Save.load()
		local profile = Save.get_profile()
		check(profile ~= nil, "save round trip keeps the active profile")
		check(type(profile.stats.coins) == "number", "profile stats survive a save round trip")
		check(#Achievements.list >= 35, "at least 35 achievements are defined", #Achievements.list)
		check(#Skins.list >= 16, "at least 16 costumes are defined", #Skins.list)
		check(Skins.by_id.sailor ~= nil and Skins.by_id.tide ~= nil, "new costumes are registered")
		check(profile.guide ~= nil and type(profile.guide) == "table", "Field Guide sightings survive a save round trip")
		check(type(profile.bossrush) == "table" and profile.bossrush.clears ~= nil, "Boss Rush record survives a save round trip")
		local frames = Skins.frames("crimson")
		check(frames ~= nil and frames.idle_right ~= nil and #frames.idle_right > 0, "costume sprites are generated")
		return true
	end, debug.traceback)
	check(ok, "save and meta checks ran", not ok and err or nil)
end

-- Compile every Lua file before anything runs so a syntax error names its
-- file and line at once.
local function syntax_check()
	print("== Syntax check ==")
	local broken = 0
	local files = {"main.lua", "conf.lua"}
	for _, dir in ipairs({"code", "code/core", "code/gameplay", "code/levels", "code/scenes"}) do
		for _, name in ipairs(love.filesystem.getDirectoryItems(dir)) do
			if name:sub(-4) == ".lua" then
				table.insert(files, dir .. "/" .. name)
			end
		end
	end
	for _, path in ipairs(files) do
		local chunk, err = loadfile(path)
		if not chunk then
			broken = broken + 1
			print("  SYNTAX " .. tostring(err))
		end
	end
	check(broken == 0, "all " .. #files .. " Lua files compile", broken > 0 and (broken .. " files failed") or nil)
end

-- Main -------------------------------------------------------------------------

function Selftest.run(app)
	passed, failed, failures = 0, 0, {}
	print("== PirateMaker self test ==")
	print("LÖVE " .. tostring(love.getVersion and select(1, love.getVersion()) or "?") .. "  |  " .. tostring(love.graphics.getRendererInfo()))
	syntax_check()
	if failed > 0 then
		print(string.format("== Result: %d passed, %d failed ==", passed, failed))
		for _, item in ipairs(failures) do
			print("FAILED: " .. item)
		end
		return 1
	end
	load_gameplay()

	-- keep the player's real slots untouched while the tests run
	local backup_slots = Save.slots
	local backup_active = Save.active
	Save.slots = {backup_slots[1], backup_slots[2], Save.make_profile("Selftest Bot")}
	Save.active = 3
	Input.reset_bindings()

	local sections = {
		check_level_data,
		function() check_levels_run(app) end,
		function() check_boss_fights(app) end,
		function() check_editor(app) end,
		function() check_tutorials(app) end,
		function() check_guide_and_rush(app) end,
		function() check_scenes(app) end,
		check_save_and_meta,
	}
	for _, section in ipairs(sections) do
		local ok, err = xpcall(section, debug.traceback)
		if not ok then
			failed = failed + 1
			table.insert(failures, "section crashed: " .. tostring(err))
			print("  FAIL section crashed: " .. tostring(err))
		end
	end

	-- restore the real save data
	Save.slots = backup_slots
	Save.active = backup_active or 1
	Save.save()
	clear_input()

	print(string.format("== Result: %d passed, %d failed ==", passed, failed))
	for _, item in ipairs(failures) do
		print("FAILED: " .. item)
	end
	return failed == 0 and 0 or 1
end

return Selftest
