-- The gameplay scene: runs a Level, draws the HUD, pause menu, results and
-- the game over screen, and reports progress back to the save file.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Effects = require("core.effects")
local Save = require("core.save")
local Worlds = require("core.worlds")
local LevelData = require("core.leveldata")
local Medals = require("core.medals")
local Achievements = require("core.achievements")
local Skins = require("core.skins")
local Level = require("level")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Play = {}
Play.__index = Play

local function build_level_opts(params, callbacks)
	local mode = params.mode or "story"
	local opts = {mode = mode, callbacks = callbacks}
	if mode == "story" then
		opts.levelId = params.level_id
		opts.lives = settings.STORY_LIVES
	elseif mode == "tutorial" then
		opts.levelDef = params.levelDef
		opts.world_id = 1
		opts.lives = settings.STORY_LIVES
	elseif mode == "custom" then
		local payload = Save.load_custom_level(params.custom_name)
		if payload then
			opts.grid = payload.grid
			opts.meta = {name = payload.name, world_id = payload.world_id}
			opts.world_id = payload.world_id or 1
		end
		opts.lives = settings.STORY_LIVES
	elseif mode == "playtest" then
		opts.grid = params.grid
		opts.meta = params.meta or {}
		opts.world_id = (params.meta and params.meta.world_id) or 1
		opts.lives = settings.STORY_LIVES
	elseif mode == "bossrush" then
		local index = support.clamp(tonumber(params.index) or 1, 1, #Worlds.list)
		opts.levelId = Worlds.list[index].id .. "-B"
		opts.lives = settings.STORY_LIVES
	end
	return opts
end

function Play.new(app, params)
	local self = setmetatable({}, Play)
	self.app = app
	self.params = params or {}
	self.mode = self.params.mode or "story"
	self.time = 0
	self.state = "playing"
	self.banner = nil
	self.banner_t = 0
	self.boss_banner_t = 0
	self.refresh_timer = 0
	self.rush_index = support.clamp(tonumber(self.params.index) or 1, 1, #Worlds.list)
	self.carry = self.params.carry or {}
	self.rush_timer = 0
	self.rush_done = false

	local callbacks = {
		on_complete = function(result, world) self:level_complete(result, world) end,
		on_gameover = function(result, world) self:game_over(result, world) end,
		on_boss_start = function(boss, world)
			self.boss_banner = {text = boss.name:upper(), sub = boss.title or "Weak point opens after each attack"}
			self.boss_banner_t = 2.6
		end,
	}
	local opts = build_level_opts(self.params, callbacks)
	if self.mode == "story" and not opts.levelId then
		opts.levelId = Worlds.first_unfinished_level(Save.get_profile())
	end
	self.world = Level.new(opts)
	self.level_id = self.world.levelId
	self.title = (self.world.def and self.world.def.name) or (self.world.layout.meta and self.world.layout.meta.name) or (self.mode == "custom" and self.params.custom_name) or "Custom Level"
	if self.mode == "playtest" then
		self.title = (self.params.meta and self.params.meta.name) or self.params.return_name or "Playtest"
		Save.add_stat("playtests", 1)
		Save.dirty = true
	elseif self.mode == "custom" then
		self.title = self.params.custom_name or self.title
	elseif self.mode == "bossrush" then
		local world_def = Worlds.list[self.rush_index]
		self.title = string.format("Boss Rush %d/%d: %s", self.rush_index, #Worlds.list, world_def.boss_name)
		self.world.level_time = self.carry.time or 0
		self.world.score = self.carry.score or 0
	end
	self.world.play_scene = self
	self:show_intro_banner()
	Audio.play_music(self.world.level_music, {restart = true})
	Effects.set_weather(self.world.theme.weather)
	return self
end

function Play:show_intro_banner()
	if self.mode == "bossrush" then
		self.banner = {text = self.title, sub = "Beat every boss in a row. The clock and your score keep running."}
		self.banner_t = 4.2
		return
	end
	local intro = self.world.def and self.world.def.intro or nil
	if self.mode == "custom" or self.mode == "playtest" then
		intro = nil
	end
	if intro and Save.get_option("show_hints") then
		self.banner = {text = self.title, sub = intro}
		self.banner_t = 6.5
	else
		self.banner = nil
		self.banner_t = 0
	end
end

-- State changes --------------------------------------------------------------

function Play:pause()
	if self.state ~= "playing" then
		return
	end
	self.state = "paused"
	Audio.play("pause")
	Audio.pause_music()
	local exit_label = "Exit to Level"
	if self.mode == "story" then
		exit_label = "Exit to World Map"
	elseif self.mode == "tutorial" then
		exit_label = "Exit to Tutorials"
	elseif self.mode == "bossrush" then
		exit_label = "Exit Boss Rush"
	elseif self.mode == "custom" or self.mode == "playtest" then
		exit_label = "Back to Editor"
	end
	self.pause_menu = UI.new_menu({
		x = W / 2 - 250, y = 190, width = 500, item_height = 48, max_rows = 6,
		title = "Paused",
		items = {
			{label = "Resume", desc = "Back to the action.", action = function() self:resume() end},
			{label = "Restart Level", desc = "Start this level again from the beginning.", action = function()
				self.app:go("play", self.params, "fade")
			end},
			{label = "Restart from Checkpoint", desc = "Go back to the last flag you touched. Costs no life.", enabled = self.world.state == "playing" and not self.world.player.dead, action = function()
				self:pause_respawn()
			end},
			{label = "Toggle Screen Shake", desc = "Turn camera shake on or off for this session.", value_text = function()
				return Save.get_option("screen_shake") and "On" or "Off"
			end, action = function()
				Save.set_option("screen_shake", not Save.get_option("screen_shake"))
				Audio.play("select")
			end},
			{label = "Show Controls", desc = self.controls_text or "Arrows / WASD move, Space jumps, Shift runs, Esc pauses.", action = function()
				self.show_controls = not self.show_controls
				Audio.play("select")
			end},
			{label = exit_label, desc = "Leave this level. Progress in this run is lost.", action = function() self:exit_level() end},
		},
		on_back = function() self:resume() end,
	})
end

function Play:resume()
	if self.state ~= "paused" then
		return
	end
	self.state = "playing"
	Audio.resume_music()
	Audio.play("back")
end

function Play:pause_respawn()
	self.state = "playing"
	Audio.resume_music()
	local world = self.world
	if not world.player.dead then
		local point = world.respawn_point or world.spawn_point
		world.player:revive(point.x, point.y)
		world:clear_enemy_projectiles()
		world.camera:follow({x = point.x, y = point.y - 90, facing = 0, instant = true}, 0)
	end
end

function Play:exit_level()
	Audio.play("back")
	if self.mode == "tutorial" then
		self.app:go("tutorial", nil, "slide")
	elseif self.mode == "custom" then
		self.app:go("custom", nil, "slide")
	elseif self.mode == "playtest" then
		self.app:go("editor", {grid = self.params.grid, meta = self.params.meta, load_name = self.params.return_name}, "slide")
	elseif self.mode == "bossrush" then
		self.app:go("bossrush", nil, "slide")
	else
		self.app:go("worldmap", nil, "slide")
	end
end

-- Boss Rush: add this boss to the running total and either start the next
-- boss or finish the whole run on the last one.
function Play:rush_advance()
	local world = self.world
	local result = world:build_result()
	local carry = self.carry
	local merged = {
		time = (carry.time or 0) + (result.time or 0),
		score = (carry.score or 0) + (result.score or 0),
		coins = (carry.coins or 0) + (result.coins or 0),
		deaths = (carry.deaths or 0) + (result.deaths or 0),
		damage_taken = (carry.damage_taken or 0) + (result.damage_taken or 0),
		enemies = (carry.enemies or 0) + (result.enemies or 0),
		star_coins = (carry.star_coins or 0) + (result.star_coins or 0),
	}
	if self.rush_index < #Worlds.list then
		Audio.play("select")
		self.app:go("play", {mode = "bossrush", index = self.rush_index + 1, carry = merged}, "fade")
	else
		world.level_time = merged.time
		world.score = merged.score
		world.deaths = merged.deaths
		world:complete()
	end
end

function Play:next_story_id()
	if self.level_id then
		local nxt = Worlds.next_level(self.level_id)
		if nxt then
			local profile = Save.get_profile()
			if Worlds.is_level_unlocked(profile, nxt) then
				return nxt
			end
		end
	end
	return nil
end

function Play:level_complete(result, world)
	self:record_run(result, world)
	self.state = "results"
	self.result = result
	Audio.play("goal")
	local items = {}
	if self.mode == "story" then
		local next_id = self:next_story_id()
		if next_id then
			local def = LevelData.get(next_id)
			table.insert(items, {label = "Next Level", desc = "Sail on to " .. next_id .. " " .. (def and def.name or "") .. ".", action = function()
				self.app:go("play", {level_id = next_id, mode = "story"})
			end})
		end
		table.insert(items, {label = "Replay Level", desc = "Try for a better time, score or more star coins.", action = function()
			self.app:go("play", {level_id = self.level_id, mode = "story"})
		end})
		table.insert(items, {label = "World Map", desc = "Back to the map to pick another level.", action = function()
			self.app:go("worldmap", nil, "slide")
		end})
	elseif self.mode == "tutorial" then
		local index = self.params.tutorial_index or 0
		local defs = require("levels.tutorial")
		if index < #defs then
			local next_def = defs[index + 1]
			table.insert(items, {label = "Next Lesson", desc = next_def.name .. ".", action = function()
				self.app:go("play", {levelDef = next_def, mode = "tutorial", tutorial_id = next_def.id, tutorial_index = index + 1})
			end})
		end
		table.insert(items, {label = "Tutorials", desc = "Back to the lesson list.", action = function()
			self.app:go("tutorial", nil, "slide")
		end})
	elseif self.mode == "custom" then
		table.insert(items, {label = "Replay Level", desc = "Play this custom level again.", action = function()
			self.app:go("play", self.params)
		end})
		table.insert(items, {label = "Custom Levels", desc = "Back to your custom level list.", action = function()
			self.app:go("custom", nil, "slide")
		end})
	elseif self.mode == "bossrush" then
		table.insert(items, {label = "Boss Rush Again", desc = "Back to the boss list to pick another start.", action = function()
			self.app:go("bossrush", nil, "slide")
		end})
		table.insert(items, {label = "Title Screen", desc = "Back to the main menu.", action = function()
			self.app:go("title", nil, "slide")
		end})
	else
		table.insert(items, {label = "Back to Editor", desc = "Return to the editor with your level intact.", action = function() self:exit_level() end})
	end
	self.results_menu = UI.new_menu({
		x = 792, y = 200, width = 430, item_height = 52, max_rows = 4,
		show_desc = true, desc_height = 54,
		items = items,
		on_back = function() self:exit_level() end,
	})
end

function Play:record_run(result, world)
	local profile = Save.get_profile()
	if self.mode == "story" then
		self.summary = Save.record_level(self.level_id, result) or {}
		if profile then
			profile.playtime = (profile.playtime or 0) + world.level_time
		end
		Save.add_stat("playtime", world.level_time)
		Achievements.refresh()
		Skins.refresh(profile)
		Save.save()
	elseif self.mode == "tutorial" then
		Save.mark_tutorial(self.params.tutorial_id)
		if profile then
			profile.playtime = (profile.playtime or 0) + world.level_time
		end
		Save.add_stat("playtime", world.level_time)
		Achievements.refresh()
		Skins.refresh(profile)
		Save.save()
	elseif self.mode == "custom" then
		if profile then
			profile.playtime = (profile.playtime or 0) + world.level_time
		end
		Save.add_stat("playtime", world.level_time)
		Achievements.refresh()
		Save.save()
	elseif self.mode == "bossrush" then
		self.summary = Save.record_bossrush(result) or {}
		if profile then
			profile.playtime = (profile.playtime or 0) + world.level_time
		end
		Save.add_stat("playtime", world.level_time)
		Achievements.refresh()
		Skins.refresh(profile)
		Save.save()
	else
		-- playtest: count as playtest only, nothing else is recorded
		Save.save()
	end
end

function Play:game_over(result, world)
	self.state = "gameover"
	self.result = result
	local exit_label = "Exit"
	if self.mode == "story" then
		exit_label = "World Map"
	elseif self.mode == "tutorial" then
		exit_label = "Tutorials"
	elseif self.mode == "playtest" then
		exit_label = "Back to Editor"
	elseif self.mode == "custom" then
		exit_label = "Custom Levels"
	elseif self.mode == "bossrush" then
		exit_label = "Boss Rush"
	end
	self.gameover_menu = UI.new_menu({
		x = W / 2 - 220, y = 340, width = 440, item_height = 50, max_rows = 3, show_desc = false,
		items = {
			{label = "Try Again", desc = "", action = function()
				self.app:go("play", self.params, "fade")
			end},
			{label = exit_label, desc = "", action = function() self:exit_level() end},
		},
		on_back = function() self:exit_level() end,
	})
	Save.add_stat("deaths", 0)
	Save.dirty = true
end

-- Update ---------------------------------------------------------------------

function Play:update(dt)
	self.time = self.time + dt
	local world = self.world

	if self.state == "paused" then
		self.pause_menu:update(dt)
		return
	elseif self.state == "results" then
		self.results_menu:update(dt)
		world:update(dt)
		return
	elseif self.state == "gameover" then
		self.gameover_menu:update(dt)
		world:update(dt)
		return
	end

	if Input.pressed("pause") then
		self:pause()
		return
	end

	if self.banner_t > 0 then
		self.banner_t = self.banner_t - dt
		if Input.pressed("jump") and self.banner_t < 6.0 then
			self.banner_t = 0
		end
	end
	if self.boss_banner_t > 0 then
		self.boss_banner_t = self.boss_banner_t - dt
	end

	local scaled_dt = dt
	if Effects.is_hitstop() then
		scaled_dt = 0
	else
		scaled_dt = dt * Effects.time_scale()
	end
	world:update(scaled_dt)

	-- Boss Rush: after a boss falls, give a short pause, then move on.
	if self.mode == "bossrush" and not self.rush_done then
		local boss = world.boss
		if boss and boss.defeated then
			world.player.invul = math.max(world.player.invul, 2)
			self.rush_timer = self.rush_timer + dt
			if self.rush_timer > 2.4 then
				self.rush_done = true
				self:rush_advance()
			end
		end
	end

	-- periodic achievement checks while playing (multi-kills, combos, etc.)
	self.refresh_timer = self.refresh_timer + dt
	if self.refresh_timer > 4 then
		self.refresh_timer = 0
		Achievements.refresh()
		Save.dirty = true
	end
end

-- HUD ------------------------------------------------------------------------

function Play:draw_hud()
	local world = self.world
	local player = world.player

	-- left panel: hearts, lives and power-ups
	UI.panel(16, 14, 372, 78, {color = {0.06, 0.085, 0.14, 0.86}, radius = 12})
	for i = 1, player.max_hp do
		UI.heart(42 + (i - 1) * 38, 40, 26, UI.colors.red, i <= player.hp)
	end
	UI.print("Lives", 28, 62, 13, UI.colors.muted)
	UI.print("x " .. math.max(0, world.lives), 78, 58, 18, UI.colors.cream)
	-- power-up chips
	local chips = {
		{key = "feather", label = "Feather", color = {0.45, 0.8, 0.98}},
		{key = "shield", label = "Shield", color = {0.4, 0.85, 0.9}},
		{key = "boots", label = "Boots", color = {0.95, 0.65, 0.3}},
		{key = "magnet", label = "Magnet", color = {0.9, 0.4, 0.45}},
	}
	local cx = 130
	for _, chip in ipairs(chips) do
		if player.powerups[chip.key] then
			local c = chip.color
			love.graphics.setColor(c[1], c[2], c[3], 0.22)
			love.graphics.rectangle("fill", cx, 30, 54, 24, 6, 6)
			love.graphics.setColor(c[1], c[2], c[3], 0.9)
			love.graphics.setLineWidth(1.5)
			love.graphics.rectangle("line", cx, 30, 54, 24, 6, 6)
			love.graphics.setLineWidth(1)
			UI.print(chip.label, cx + 27, 34, 12, c, "center")
			cx = cx + 58
		end
	end
	love.graphics.setColor(1, 1, 1, 1)

	-- center panel: level name, timer, coins, stars, score
	local pw = 470
	local px = W / 2 - pw / 2
	UI.panel(px, 14, pw, 78, {color = {0.06, 0.085, 0.14, 0.86}, radius = 12})
	UI.print(Common.fit_text(self.title, 17, pw - 20), px + pw / 2, 20, 17, UI.colors.cream, "center")
	-- timer with par marker
	local time_text = support.format_time(world.level_time)
	local par_text = world.par and (" / par " .. support.format_time(world.par)) or ""
	local time_color = (world.par and world.level_time > world.par) and UI.colors.red or UI.colors.cream
	UI.print(time_text .. par_text, px + 18, 48, 16, time_color)
	-- star coins
	if world.stars_total > 0 then
		for i = 1, world.stars_total do
			UI.star(px + pw / 2 - 30 + (i - 1) * 30, 58, 11, i <= world.star_coins and UI.colors.gold or {0.5, 0.54, 0.64}, i <= world.star_coins)
		end
	end
	UI.coin(px + pw - 96, 58, 9, UI.colors.gold)
	UI.print(tostring(world.coins), px + pw - 82, 48, 16, UI.colors.gold)
	UI.print(tostring(world.score), px + pw - 18, 48, 16, UI.colors.cream, "right")

	-- boss bar
	local boss = world.boss
	if boss and boss.started and not boss.defeated then
		local bw = 520
		local bx = W / 2 - bw / 2
		local by = 100
		UI.panel(bx - 14, by - 8, bw + 28, 58, {color = {0.08, 0.05, 0.08, 0.88}, radius = 10, border = {1, 0.5, 0.4, 0.7}})
		UI.print(boss.name, bx, by - 2, 16, UI.colors.cream)
		UI.print("Phase " .. boss.phase .. " / " .. boss.max_phases, bx + bw, by - 2, 14, UI.colors.orange, "right")
		local total = boss.max_hp
		local pip_w = (bw - (total - 1) * 4) / total
		for i = 1, total do
			local x = bx + (i - 1) * (pip_w + 4)
			love.graphics.setColor(0.16, 0.12, 0.14, 1)
			love.graphics.rectangle("fill", x, by + 24, pip_w, 14, 4, 4)
			if i <= boss.hp then
				local c = boss.def.color or {0.9, 0.3, 0.3}
				love.graphics.setColor(c[1], c[2], c[3], 1)
				love.graphics.rectangle("fill", x, by + 24, pip_w, 14, 4, 4)
			end
		end
		love.graphics.setColor(1, 1, 1, 1)
		if boss.state == "rest" then
			UI.print("WEAK POINT OPEN - JUMP ON IT!", W / 2, by + 56, 17, UI.colors.gold, "center")
		end
	end

	-- bottom-left control reminder
	if Save.get_option("show_hints") then
		local hint = "Esc: Pause   |   " .. Input.binding_label("left") .. " " .. Input.binding_label("right") .. ": Move   |   " ..
			Input.binding_label("jump") .. ": Jump   |   " .. Input.binding_label("run") .. ": Run"
		UI.print(hint, 20, H - 26, 13, {0.9, 0.92, 0.97, 0.55})
	end
end

function Play:draw_banners()
	if self.banner_t > 0 and self.banner then
		local alpha = math.min(1, self.banner_t / 0.5) * math.min(1, (6.5 - self.banner_t) / 0.4 + 0.2)
		local bw, bh = 760, 78
		local bx, by = W / 2 - bw / 2, H - 190
		love.graphics.setColor(0.05, 0.07, 0.12, 0.86 * alpha)
		love.graphics.rectangle("fill", bx, by, bw, bh, 14, 14)
		love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 0.8 * alpha)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", bx, by, bw, bh, 14, 14)
		love.graphics.setLineWidth(1)
		UI.print(self.banner.text, W / 2, by + 8, 20, {1, 0.95, 0.85, alpha}, "center")
		UI.print(self.banner.sub, W / 2, by + 36, 15, {0.85, 0.88, 0.94, alpha}, "center", bw - 30)
		UI.print("Press Jump to close", bx + bw - 14, by + bh - 20, 12, {0.7, 0.74, 0.82, alpha * 0.9}, "right")
	end
	if self.boss_banner_t > 0 and self.boss_banner then
		local t = self.boss_banner_t
		local alpha = math.min(1, t / 0.4) * math.min(1, (2.6 - t) / 0.3 + 0.2)
		local slide = (1 - math.min(1, (2.6 - t) / 0.3 + 0.2)) * -60
		love.graphics.setColor(0.08, 0.03, 0.04, 0.82 * alpha)
		love.graphics.rectangle("fill", 0, 236 + slide, W, 96)
		love.graphics.setColor(1, 0.45, 0.4, 0.9 * alpha)
		love.graphics.rectangle("fill", 0, 236 + slide, W, 3)
		love.graphics.rectangle("fill", 0, 329 + slide, W, 3)
		UI.print(self.boss_banner.text, W / 2, 246 + slide, 44, {1, 0.9, 0.82, alpha}, "center")
		UI.print(self.boss_banner.sub, W / 2, 300 + slide, 17, {0.95, 0.78, 0.72, alpha}, "center")
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Play:draw_results()
	love.graphics.setColor(0.02, 0.03, 0.06, 0.72)
	love.graphics.rectangle("fill", 0, 0, W, H)
	local result = self.result or {}
	local px, py, pw, ph = 74, 96, 660, H - 150
	UI.panel(px, py, pw, ph, {gradient = true, border = UI.colors.gold, border_width = 3})
	local heading = self.mode == "tutorial" and "LESSON COMPLETE!" or "LEVEL COMPLETE!"
	if self.mode == "playtest" then
		heading = "PLAYTEST CLEARED!"
	elseif self.mode == "bossrush" then
		heading = "BOSS RUSH CLEARED!"
	end
	UI.print(heading, px + pw / 2, py + 22, 38, UI.colors.gold, "center")
	UI.print(self.title, px + pw / 2, py + 72, 20, UI.colors.cream, "center")

	-- star coins row
	local stars = result.star_coins or 0
	local total_stars = result.stars_total or 3
	if total_stars > 0 then
		for i = 1, total_stars do
			local sx = px + pw / 2 + (i - (total_stars + 1) / 2) * 74
			UI.star(sx, py + 138, 26, i <= stars and UI.colors.gold or {0.4, 0.44, 0.55}, i <= stars)
		end
	end

	local medal = Medals.for_time(result.time or 0, self.world.par)
	local time_text = support.format_time(result.time or 0, true) .. (self.world.par and ("  (par " .. support.format_time(self.world.par) .. ")") or "")
	if medal and self.mode == "story" then
		time_text = time_text .. "  -  " .. medal.name .. " medal"
	end
	local rows = {
		{"Time", time_text, medal and self.mode == "story" and medal.color or UI.colors.cream},
		{"Time bonus", "+" .. tostring(result.time_bonus or 0)},
		{"Score", tostring(result.score or 0), UI.colors.gold},
		{"Coins", tostring(result.coins or 0), UI.colors.gold},
		{"Deaths", tostring(result.deaths or 0), (result.deaths or 0) == 0 and UI.colors.green or UI.colors.cream},
		{"Damage taken", tostring(result.damage_taken or 0), (result.damage_taken or 0) == 0 and UI.colors.green or UI.colors.cream},
		{"Enemies defeated", tostring(result.enemies or 0)},
	}
	local summary = self.summary or {}
	if summary.rank then
		table.insert(rows, {"Leaderboard rank", "#" .. tostring(summary.rank), UI.colors.teal})
	end
	for i, row in ipairs(rows) do
		local y = py + 190 + (i - 1) * 36
		UI.print(row[1], px + 60, y, 18, UI.colors.muted)
		UI.print(row[2], px + pw - 60, y, 19, row[3] or UI.colors.cream, "right")
		UI.divider(px + 54, y + 29, pw - 108, {1, 1, 1, 0.08})
	end
	-- badges
	local by = py + ph - 74
	local badges = {}
	if result.perfect then
		table.insert(badges, "PERFECT RUN - no damage!")
	end
	if self.world.par and (result.time or 0) <= self.world.par then
		table.insert(badges, "UNDER PAR!")
	end
	if summary.first_clear then
		table.insert(badges, "FIRST CLEAR!")
	end
	if summary.new_best_time then
		table.insert(badges, "NEW BEST TIME!")
	end
	if self.mode == "tutorial" then
		table.insert(badges, "Lesson saved.")
	end
	local badge_text = #badges > 0 and table.concat(badges, "   ") or "Well sailed, Captain!"
	UI.print(badge_text, px + pw / 2, by, 18, UI.colors.teal, "center")

	if self.results_menu then
		self.results_menu:draw()
	end
	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Select"},
		{action = "back", text = "Leave"},
	})
end

function Play:draw_gameover()
	love.graphics.setColor(0.05, 0.015, 0.02, 0.78)
	love.graphics.rectangle("fill", 0, 0, W, H)
	local px, py, pw, ph = W / 2 - 300, 130, 600, 210
	UI.panel(px, py, pw, ph, {gradient = true, border = UI.colors.red, border_width = 3})
	UI.print("OUT OF LIVES", px + pw / 2, py + 28, 44, UI.colors.red, "center")
	UI.print(self.title, px + pw / 2, py + 88, 19, UI.colors.cream, "center")
	UI.print("Score: " .. tostring((self.result and self.result.score) or self.world.score) ..
		"     Star coins: " .. self.world.star_coins .. "/" .. self.world.stars_total, px + pw / 2, py + 126, 16, UI.colors.muted, "center")
	UI.print("The crew is waiting back at the ship.", px + pw / 2, py + 158, 15, UI.colors.muted, "center")
	if self.gameover_menu then
		self.gameover_menu:draw()
	end
	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Select"},
		{action = "back", text = "Leave"},
	})
end

function Play:draw()
	local world = self.world
	world:draw()
	Effects.draw_damage()
	Effects.draw_flashes()
	Effects.draw_vignette(world.theme.vignette or 0.25)
	self:draw_hud()
	self:draw_banners()

	if self.state == "paused" then
		love.graphics.setColor(0.02, 0.03, 0.06, 0.7)
		love.graphics.rectangle("fill", 0, 0, W, H)
		love.graphics.setColor(1, 1, 1, 1)
		self.pause_menu:draw()
		UI.print("Level: " .. self.title .. "   Time: " .. support.format_time(world.level_time) .. "   Score: " .. world.score, W / 2, 660, 16, UI.colors.muted, "center")
		Common.footer({
			{action = "up", text = "Choose"},
			{action = "confirm", text = "Select"},
			{action = "back", text = "Resume"},
		})
	elseif self.state == "results" then
		self:draw_results()
	elseif self.state == "gameover" then
		self:draw_gameover()
	end
	if self.state == "paused" and self.show_controls then
		UI.panel(W / 2 - 250, 470, 500, 130, {color = UI.colors.panel_dark, radius = 10})
		UI.print("Controls", W / 2, 480, 18, UI.colors.gold, "center")
		UI.print("Move: " .. Input.binding_label("left") .. " / " .. Input.binding_label("right") ..
			"   Jump: " .. Input.binding_label("jump") .. "   Run: " .. Input.binding_label("run"), W / 2, 512, 15, UI.colors.cream, "center")
		UI.print("Hold Jump for a higher jump. Stomp enemies from above.", W / 2, 540, 15, UI.colors.muted, "center")
		UI.print("Checkpoints heal one heart and save your respawn point.", W / 2, 564, 15, UI.colors.muted, "center")
	end
end

return Play
