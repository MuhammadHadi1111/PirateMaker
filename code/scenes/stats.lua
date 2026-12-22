-- Statistics screen: a full record of the active profile.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Skins = require("core.skins")
local Achievements = require("core.achievements")
local LevelData = require("core.leveldata")
local Worlds = require("core.worlds")
local Medals = require("core.medals")
local Guide = require("core.guide")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Stats = {}
Stats.__index = Stats

local function stat_rows(profile)
	local stats = profile.stats or {}
	local rows = {
		{"Levels cleared", tostring(stats.levels or 0) .. " / " .. #LevelData.level_order},
		{"Bosses defeated", tostring(stats.bosses or 0) .. " / 6"},
		{"Gold coins", tostring(stats.coins or 0)},
		{"Silver coins", tostring(stats.silver or 0)},
		{"Diamond coins", tostring(stats.diamonds or 0)},
		{"Star coins", tostring(stats.stars or 0)},
		{"Total score", tostring(stats.total_score or 0)},
		{"Enemies defeated", tostring(stats.enemies or 0)},
		{"Stomps", tostring(stats.stomps or 0)},
		{"Best stomp combo", tostring(stats.best_combo or 0)},
		{"Jumps", tostring(stats.jumps or 0)},
		{"Blocks broken", tostring(stats.blocks or 0)},
		{"Power-ups taken", tostring(stats.powerups or 0)},
		{"Checkpoints touched", tostring(stats.checkpoints or 0)},
		{"Damage taken", tostring(stats.damage or 0)},
		{"Deaths", tostring(stats.deaths or 0)},
		{"Perfect runs", tostring(stats.perfect_runs or 0)},
		{"Speed runs", tostring(stats.speed_runs or 0)},
		{"Close calls", tostring(stats.close_calls or 0)},
		{"Editor saves", tostring(stats.editor_saves or 0)},
		{"Playtests", tostring(stats.playtests or 0)},
		{"Tutorials finished", tostring(stats.tutorials or 0) .. " / " .. #require("levels.tutorial")},
		{"Time medals", Medals.summary_text(profile)},
		{"Field Guide", Guide.discovered_total() .. " / " .. Guide.total_count()},
		{"Boss Rush clears", tostring((profile.bossrush and profile.bossrush.clears) or 0)},
		{"Boss Rush best time", (profile.bossrush and (profile.bossrush.best_time or 0) > 0) and support.format_time(profile.bossrush.best_time, true) or "--"},
	}
	return rows
end

function Stats.new(app)
	local self = setmetatable({}, Stats)
	self.app = app
	self.time = 0
	self.scroll = 0
	self.rows = stat_rows(Save.get_profile())
	self.visible = 12
	Audio.play_music("title")
	return self
end

function Stats:update(dt)
	self.time = self.time + dt
	if Input.pressed("down") then
		self.scroll = math.min(math.max(0, #self.rows - self.visible), self.scroll + 1)
		Audio.play("move")
	elseif Input.pressed("up") then
		self.scroll = math.max(0, self.scroll - 1)
		Audio.play("move")
	elseif Input.pressed("back") or Input.pressed("confirm") then
		Audio.play("back")
		self.app:go("title")
	end
	if Input.mouse.wheel ~= 0 then
		self.scroll = math.max(0, math.min(math.max(0, #self.rows - self.visible), self.scroll - Input.mouse.wheel))
	end
end

function Stats:draw()
	Common.backdrop(self.app, "marsh", 0.68)
	Common.header("Statistics", "Everything you have done in this save slot.")
	local profile = Save.get_profile()

	-- top summary cards
	local cards = {
		{"Play time", support.format_time(profile and profile.playtime or 0), UI.colors.teal},
		{"Levels", tostring(profile and profile.stats.levels or 0) .. "/" .. #LevelData.level_order, UI.colors.gold},
		{"Star coins", tostring(profile and profile.stats.stars or 0), UI.colors.gold},
		{"Achievements", Achievements.unlocked_count(profile) .. "/" .. #Achievements.list, UI.colors.purple},
		{"Costumes", Skins.unlocked_count(profile) .. "/" .. #Skins.list, UI.colors.green},
	}
	local cw = (W - 112 - 4 * 12) / 5
	for i, card in ipairs(cards) do
		Common.stat_card(56 + (i - 1) * (cw + 12), 104, cw, 78, card[1], card[2], card[3])
	end

	-- stat table (two columns of rows)
	local table_x, table_y, table_w = 56, 200, W - 112
	local row_h = 36
	local col_w = (table_w - 40) / 2
	for row = 1, self.visible do
		local i = self.scroll + row
		local data = self.rows[i]
		if not data then
			break
		end
		local col = (row - 1) % 2
		local line = math.floor((row - 1) / 2)
		local x = table_x + col * (col_w + 40)
		local y = table_y + line * (row_h + 4)
		love.graphics.setColor(col == 0 and 0.10 or 0.09, col == 0 and 0.13 or 0.115, col == 0 and 0.21 or 0.19, 0.9)
		love.graphics.rectangle("fill", x, y, col_w, row_h, 8, 8)
		UI.print(data[1], x + 16, y + 8, 16, UI.colors.muted)
		UI.print(data[2], x + col_w - 16, y + 8, 17, UI.colors.cream, "right")
	end
	if #self.rows > self.visible then
		local max_scroll = #self.rows - self.visible
		UI.print("Rows " .. (self.scroll + 1) .. "-" .. math.min(#self.rows, self.scroll + self.visible) .. " of " .. #self.rows, table_x, H - 76, 14, UI.colors.muted)
		UI.bar(table_x + 240, H - 66, 300, 8, self.scroll / max_scroll, UI.colors.gold)
	end

	-- world progress on the right edge
	local wx = W - 240
	UI.print("World progress", wx, 302, 16, UI.colors.gold)
	for i, world in ipairs(Worlds.list) do
		local progress = Worlds.world_progress(profile, world.id)
		local y = 334 + (i - 1) * 46
		UI.print(world.name, wx, y, 14, UI.colors.cream)
		UI.bar(wx, y + 22, 176, 8, progress.percent, world.accent)
		UI.print(progress.completed .. "/" .. progress.total, wx + 182, y, 13, UI.colors.muted, "right")
	end

	Common.footer({
		{action = "up", text = "Scroll"},
		{action = "back", text = "Back"},
	})
end

return Stats
