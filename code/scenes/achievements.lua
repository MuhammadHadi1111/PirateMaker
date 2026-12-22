-- Achievements screen: browse every badge, filter by category and see progress.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Achievements = require("core.achievements")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local AchievementsScene = {}
AchievementsScene.__index = AchievementsScene

local CATEGORIES = {"All", "Adventure", "Bosses", "Combat", "Collection", "Creator"}

function AchievementsScene.new(app)
	local self = setmetatable({}, AchievementsScene)
	self.app = app
	self.time = 0
	self.category_index = 1
	self.index = 1
	self.scroll = 0
	self.rows_visible = 8
	self:filter()
	Audio.play_music("title")
	return self
end

function AchievementsScene:filter()
	local category = CATEGORIES[self.category_index]
	self.filtered = {}
	for _, achievement in ipairs(Achievements.list) do
		if category == "All" or achievement.category == category then
			table.insert(self.filtered, achievement)
		end
	end
	self.index = math.min(self.index, math.max(1, #self.filtered))
	self.scroll = 0
end

function AchievementsScene:update(dt)
	self.time = self.time + dt
	local profile = Save.get_profile()
	if Input.pressed("left") then
		self.category_index = (self.category_index - 2) % #CATEGORIES + 1
		self.index = 1
		self:filter()
		Audio.play("move")
	elseif Input.pressed("right") then
		self.category_index = self.category_index % #CATEGORIES + 1
		self.index = 1
		self:filter()
		Audio.play("move")
	elseif Input.pressed("up") then
		self.index = math.max(1, self.index - 1)
		Audio.play("move")
	elseif Input.pressed("down") then
		self.index = math.min(#self.filtered, self.index + 1)
		Audio.play("move")
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
	if #self.filtered > 0 then
		if self.index > self.scroll + self.rows_visible then
			self.scroll = self.index - self.rows_visible
		elseif self.index <= self.scroll then
			self.scroll = self.index - 1
		end
		if Input.pressed("confirm") then
			local achievement = self.filtered[self.index]
			if achievement then
				local unlocked = Achievements.is_unlocked(profile, achievement.id)
				if unlocked then
					Audio.play("star")
				else
					Audio.play("error")
				end
			end
		end
	end
end

function AchievementsScene:draw()
	Common.backdrop(self.app, "volcano", 0.68)
	Common.header("Achievements", "Badges unlock as you play. Pick a category with Left and Right.")
	local profile = Save.get_profile()
	local unlocked = Achievements.unlocked_count(profile)

	-- category tabs
	local x = 56
	for i, category in ipairs(CATEGORIES) do
		local selected = i == self.category_index
		local label_w = UI.font(17):getWidth(category) + 34
		UI.panel(x, 104, label_w, 36, {
			color = selected and {0.30, 0.24, 0.12, 0.95} or UI.colors.panel,
			border = selected and UI.colors.gold or UI.colors.border,
			border_width = selected and 2 or 1,
			radius = 18, shadow = false,
		})
		UI.print(category, x + label_w / 2, 113, 17, selected and UI.colors.gold or UI.colors.muted, "center")
		x = x + label_w + 10
	end
	UI.print(unlocked .. " / " .. #Achievements.list .. " unlocked", W - 56, 113, 18, UI.colors.gold, "right")

	-- list
	local list_x, list_y, list_w = 56, 156, W - 112
	local row_h = 58
	for row = 1, self.rows_visible do
		local i = self.scroll + row
		local achievement = self.filtered[i]
		if not achievement then
			break
		end
		local y = list_y + (row - 1) * (row_h + 8)
		local selected = i == self.index
		local is_unlocked = Achievements.is_unlocked(profile, achievement.id)
		UI.panel(list_x, y, list_w, row_h, {
			color = selected and UI.colors.panel_light or UI.colors.panel,
			border = selected and UI.colors.gold or UI.colors.border,
			border_width = selected and 2 or 1,
			radius = 10,
			shadow = false,
		})
		-- badge icon
		local ix, iy = list_x + 34, y + row_h / 2
		if is_unlocked then
			UI.star(ix, iy, 17, UI.colors.gold)
		else
			UI.star(ix, iy, 17, {0.48, 0.52, 0.62}, false)
		end
		UI.print(achievement.name, list_x + 66, y + 8, 19, is_unlocked and UI.colors.cream or UI.colors.muted)
		UI.print(achievement.desc, list_x + 66, y + 32, 14, UI.colors.muted)
		UI.print(achievement.category, list_x + list_w - 20, y + 8, 13, UI.colors.teal, "right")
		if is_unlocked then
			UI.print("UNLOCKED", list_x + list_w - 20, y + 30, 15, UI.colors.green, "right")
		else
			local progress = Achievements.preview_progress(achievement, profile)
			UI.print(progress ~= "" and progress or "Locked", list_x + list_w - 20, y + 30, 15, UI.colors.muted, "right")
		end
	end
	-- scroll bar
	if #self.filtered > self.rows_visible then
		local track_h = self.rows_visible * (row_h + 8) - 8
		local frac = self.scroll / math.max(1, #self.filtered - self.rows_visible)
		love.graphics.setColor(1, 1, 1, 0.12)
		love.graphics.rectangle("fill", W - 44, list_y, 5, track_h, 2, 2)
		love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 0.85)
		love.graphics.rectangle("fill", W - 44, list_y + (track_h - 60) * frac, 5, 60, 2, 2)
		love.graphics.setColor(1, 1, 1, 1)
	end

	Common.footer({
		{action = "left", text = "Category"},
		{action = "up", text = "Choose"},
		{action = "back", text = "Back"},
	})
end

return AchievementsScene
