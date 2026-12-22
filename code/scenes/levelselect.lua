-- Level select: a scrollable list of all story levels with records.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Worlds = require("core.worlds")
local LevelData = require("core.leveldata")
local Medals = require("core.medals")
local Guide = require("core.guide")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local LevelSelect = {}
LevelSelect.__index = LevelSelect

function LevelSelect.new(app)
	local self = setmetatable({}, LevelSelect)
	self.app = app
	self.time = 0
	local profile = Save.get_profile()
	local items = {}
	for _, world in ipairs(Worlds.list) do
		table.insert(items, {kind = "header", label = "WORLD " .. world.id .. " · " .. world.name .. " · " .. world.boss_name})
		for _, def in ipairs(LevelData.for_world(world.id)) do
			local unlocked = Worlds.is_level_unlocked(profile, def.id)
			local record = profile and profile.levels[def.id]
			table.insert(items, {
				kind = "action",
				label = def.id .. "  " .. def.name,
				enabled = unlocked,
				value_text = function()
					if record and record.completed then
						local medal = Medals.for_level(def.id, profile)
						return support.format_time(record.best_time or 0) .. "  ★" .. (record.stars or 0) .. (medal and ("  " .. medal.name) or "")
					end
					if unlocked then
						return "new"
					end
					return "locked"
				end,
				desc = def.intro or "",
				def = def,
				action = function(item)
					if not item.enabled then
						Audio.play("error")
						return
					end
					app:go("play", {level_id = item.def.id, mode = "story"})
				end,
			})
		end
	end
	self.menu = UI.new_menu({
		x = 90, y = 106, width = W - 180, item_height = 40, max_rows = 11,
		title = "All Levels",
		items = items,
		on_back = function()
			Audio.play("back")
			app:go("title")
		end,
	})
	Audio.play_music("title")
	return self
end

function LevelSelect:update(dt)
	self.time = self.time + dt
	self.menu:update(dt)
end

function LevelSelect:draw()
	Common.backdrop(self.app, "citadel", 0.6)
	Common.header("Level Select", "Every story level and your best records. Pick any unlocked level to replay.")
	self.menu:draw()

	-- progress summary on the right
	local profile = Save.get_profile()
	local x, y = W - 380, 112
	UI.panel(x, y, 300, 286, {gradient = true})
	UI.print("Voyage Record", x + 18, y + 14, 18, UI.colors.gold)
	UI.divider(x + 16, y + 44, 268)
	local done, stars, bosses = 0, 0, 0
	for id, record in pairs(profile and profile.levels or {}) do
		if record.completed then
			done = done + 1
		end
		stars = stars + (record.stars or 0)
		if tostring(id):match("^%d+%-B$") and record.completed then
			bosses = bosses + 1
		end
	end
	local rows = {
		{"Levels cleared", done .. " / " .. #LevelData.level_order},
		{"Bosses beaten", bosses .. " / 6"},
		{"Star coins", stars .. " / " .. (#LevelData.level_order * 3)},
		{"Time medals", Medals.count(profile).total .. " / " .. #LevelData.level_order},
		{"Field Guide", Guide.discovered_total() .. " / " .. Guide.total_count()},
		{"Total score", tostring(Save.total_score(profile or {levels = {}}))},
		{"Play time", support.format_time(profile and profile.playtime or 0)},
	}
	for i, row in ipairs(rows) do
		local ly = y + 58 + (i - 1) * 31
		UI.print(row[1], x + 18, ly, 15, UI.colors.muted)
		UI.print(row[2], x + 282, ly, 16, UI.colors.cream, "right")
	end
	UI.print("Gold: under par. Silver: +20%. Bronze: +50%.", x + 18, y + 292, 13, UI.colors.teal)
	UI.print("Tip: a level opens when the one before it is cleared.", x + 18, y + 312, 13, UI.colors.muted)

	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Play"},
		{action = "back", text = "Back"},
	})
end

return LevelSelect
