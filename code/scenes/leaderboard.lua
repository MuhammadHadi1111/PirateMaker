-- Local leaderboards: the ten best runs for each level on this save slot.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Worlds = require("core.worlds")
local LevelData = require("core.leveldata")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Leaderboard = {}
Leaderboard.__index = Leaderboard

function Leaderboard.new(app)
	local self = setmetatable({}, Leaderboard)
	self.app = app
	self.time = 0
	self.world_index = 1
	self.level_index = 1
	Audio.play_music("title")
	return self
end

function Leaderboard:levels()
	return LevelData.for_world(Worlds.list[self.world_index].id)
end

function Leaderboard:def()
	return self:levels()[self.level_index]
end

function Leaderboard:update(dt)
	self.time = self.time + dt
	if Input.pressed("up") then
		self.world_index = (self.world_index - 2) % #Worlds.list + 1
		self.level_index = math.min(self.level_index, #self:levels())
		Audio.play("move")
	elseif Input.pressed("down") then
		self.world_index = self.world_index % #Worlds.list + 1
		self.level_index = math.min(self.level_index, #self:levels())
		Audio.play("move")
	elseif Input.pressed("left") then
		self.level_index = (self.level_index - 2) % 6 + 1
		Audio.play("move")
	elseif Input.pressed("right") then
		self.level_index = self.level_index % 6 + 1
		Audio.play("move")
	elseif Input.pressed("back") or Input.pressed("confirm") then
		Audio.play("back")
		self.app:go("title")
	end
end

function Leaderboard:draw()
	local world = Worlds.list[self.world_index]
	Common.backdrop(self.app, world.theme.key, 0.68)
	Common.header("Leaderboards", "Best runs are saved for each level on every save slot.")

	-- selector
	local def = self:def()
	UI.panel(56, 104, W - 112, 70, {gradient = true})
	UI.print("<", 84, 122, 26, UI.colors.gold, "center")
	UI.print(">", W - 84, 122, 26, UI.colors.gold, "center")
	UI.print(def.id .. "  " .. def.name, W / 2, 114, 24, UI.colors.cream, "center")
	UI.print("World " .. world.id .. " · " .. world.name .. "  (Up/Down: world, Left/Right: level)", W / 2, 146, 14, UI.colors.muted, "center")

	-- board
	local board = Save.get_leaderboard(def.id)
	local px, py, pw, ph = 56, 190, W - 112, H - 190 - 56
	UI.panel(px, py, pw, ph, {gradient = true})
	local headers = {"Rank", "Captain", "Score", "Time", "Coins", "Star coins", "Deaths", "Date"}
	local cols = {82, 372, 612, 762, 892, 1004, 1094, 1196}
	for i, header in ipairs(headers) do
		UI.print(header, cols[i], py + 16, 14, UI.colors.muted, i == 1 and "left" or "right")
	end
	UI.divider(px + 20, py + 40, pw - 40)
	if #board == 0 then
		UI.print("No runs recorded for this level yet.", W / 2, py + 120, 20, UI.colors.muted, "center")
		UI.print("Clear it to set the first record!", W / 2, py + 150, 16, UI.colors.muted, "center")
	else
		for i, entry in ipairs(board) do
			local y = py + 52 + (i - 1) * 44
			local row_color = i == 1 and {0.25, 0.21, 0.10, 0.9} or UI.colors.panel_dark
			if i == 1 then
				love.graphics.setColor(row_color)
				love.graphics.rectangle("fill", px + 16, y - 4, pw - 32, 38, 8, 8)
				love.graphics.setColor(1, 1, 1, 1)
			end
			local rank_color = i == 1 and UI.colors.gold or (i <= 3 and UI.colors.cream or UI.colors.muted)
			UI.print("#" .. i, cols[1] + 8, y + 4, 18, rank_color)
			UI.print(Common.fit_text(entry.name or "Captain", 17, 200), cols[2], y + 4, 17, UI.colors.cream, "right")
			UI.print(tostring(entry.score or 0), cols[3], y + 4, 18, UI.colors.gold, "right")
			UI.print(support.format_time(entry.time or 0, true), cols[4], y + 4, 17, UI.colors.cream, "right")
			UI.print(tostring(entry.coins or 0), cols[5], y + 4, 17, UI.colors.cream, "right")
			UI.print(tostring(entry.star_coins or 0) .. "/3", cols[6], y + 4, 17, UI.colors.cream, "right")
			UI.print(tostring(entry.deaths or 0), cols[7], y + 4, 17, UI.colors.cream, "right")
			UI.print(os.date("%m-%d %H:%M", entry.date or 0), cols[8], y + 4, 15, UI.colors.muted, "right")
		end
	end

	Common.footer({
		{action = "up", text = "World"},
		{action = "left", text = "Level"},
		{action = "back", text = "Back"},
	})
end

return Leaderboard
