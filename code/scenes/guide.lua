-- Field Guide scene: browse the Pirate Almanac by category. Entries unlock
-- when the player meets them in the world.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Guide = require("core.guide")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local GuideScene = {}
GuideScene.__index = GuideScene

local ROWS = 9
local ROW_H = 46

local function wrap_lines(text, font, width)
	local lines = {}
	local words = {}
	for word in tostring(text or ""):gmatch("%S+") do
		table.insert(words, word)
	end
	local current = ""
	for _, word in ipairs(words) do
		local try = current == "" and word or (current .. " " .. word)
		if font:getWidth(try) <= width or current == "" then
			current = try
		else
			table.insert(lines, current)
			current = word
		end
	end
	if current ~= "" then
		table.insert(lines, current)
	end
	return lines
end

function GuideScene.new(app)
	local self = setmetatable({}, GuideScene)
	self.app = app
	self.time = 0
	self.tab = 1
	self.index = 1
	self.scroll = 0
	self.tab_rects = {}
	self.row_rects = {}
	Audio.play_music("title")
	return self
end

function GuideScene:category()
	return Guide.categories[self.tab]
end

function GuideScene:entries()
	local cat = self:category()
	return Guide.by_category[cat.id] or {}
end

function GuideScene:select_tab(tab)
	tab = support.clamp(tab, 1, #Guide.categories)
	if tab == self.tab then
		return
	end
	self.tab = tab
	self.index = 1
	self.scroll = 0
	Audio.play("select")
end

function GuideScene:move_selection(delta)
	local list = self:entries()
	if #list == 0 then
		return
	end
	local next_index = support.clamp(self.index + delta, 1, #list)
	if next_index ~= self.index then
		self.index = next_index
		Audio.play("move")
		if self.index > self.scroll + ROWS then
			self.scroll = self.index - ROWS
		elseif self.index <= self.scroll then
			self.scroll = self.index - 1
		end
	end
end

function GuideScene:update(dt)
	self.time = self.time + dt
	if Input.pressed("left") then
		self:select_tab(self.tab - 1)
	elseif Input.pressed("right") then
		self:select_tab(self.tab + 1)
	elseif Input.pressed("up") then
		self:move_selection(-1)
	elseif Input.pressed("down") then
		self:move_selection(1)
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
end

function GuideScene:draw_tabs()
	local total = #Guide.categories
	local gap = 8
	local x0 = 64
	local width = (W - 128 - gap * (total - 1)) / total
	self.tab_rects = {}
	for i, cat in ipairs(Guide.categories) do
		local x = x0 + (i - 1) * (width + gap)
		local selected = i == self.tab
		local found = Guide.discovered_in(cat.id)
		local all = #(Guide.by_category[cat.id] or {})
		table.insert(self.tab_rects, {x = x, y = 100, w = width, h = 46, tab = i})
		UI.panel(x, 100, width, 46, {
			color = selected and UI.colors.panel_light or UI.colors.panel,
			border = selected and UI.colors.gold or UI.colors.border,
			border_width = selected and 2 or 1,
			radius = 8,
		})
		UI.print(cat.title, x + width / 2, 107, 16, selected and UI.colors.gold or UI.colors.cream, "center")
		UI.print(string.format("%d / %d", found, all), x + width / 2, 128, 12, UI.colors.muted, "center")
	end
end

function GuideScene:draw_badge(entry, cx, cy, radius, locked)
	if locked then
		love.graphics.setColor(0.22, 0.25, 0.34, 1)
		love.graphics.circle("fill", cx, cy, radius)
		UI.print("?", cx, cy - radius * 0.62, radius * 1.3, {0.55, 0.6, 0.72, 1}, "center")
		return
	end
	local c = entry.color or {0.8, 0.8, 0.9}
	love.graphics.setColor(c[1], c[2], c[3], 0.22)
	love.graphics.circle("fill", cx, cy, radius * 1.22)
	love.graphics.setColor(c[1] * 0.32, c[2] * 0.32, c[3] * 0.32, 0.96)
	love.graphics.circle("fill", cx, cy, radius)
	love.graphics.setColor(c[1], c[2], c[3], 1)
	love.graphics.setLineWidth(math.max(1.5, radius * 0.1))
	love.graphics.circle("line", cx, cy, radius)
	love.graphics.setLineWidth(1)
	UI.print(entry.glyph or "?", cx, cy - radius * 0.62, radius * 1.3, {1, 1, 1, 0.96}, "center")
end

function GuideScene:draw_list()
	local px, py, pw, ph = 64, 160, 512, 500
	UI.panel(px, py, pw, ph, {gradient = true})
	local cat = self:category()
	UI.print(cat.title, px + 20, py + 12, 20, UI.colors.gold)
	UI.divider(px + 16, py + 42, pw - 32)
	local list = self:entries()
	local found = Guide.discovered_in(cat.id)
	UI.print(string.format("%d of %d found", found, #list), px + pw - 20, py + 18, 14, UI.colors.muted, "right")
	self.row_rects = {}
	for row = 1, ROWS do
		local index = self.scroll + row
		local entry = list[index]
		if not entry then
			break
		end
		local y = py + 52 + (row - 1) * ROW_H
		local selected = index == self.index
		local unlocked = Guide.is_unlocked(entry.id)
		table.insert(self.row_rects, {x = px + 10, y = y, w = pw - 20, h = ROW_H - 4, index = index})
		if selected then
			UI.panel(px + 10, y, pw - 20, ROW_H - 4, {
				color = UI.colors.panel_light,
				border = UI.colors.gold,
				border_width = 2,
				radius = 8,
			})
		end
		self:draw_badge(entry, px + 40, y + 20, 14, not unlocked)
		if unlocked then
			UI.print(entry.name, px + 68, y + 11, 17, selected and UI.colors.gold or UI.colors.cream)
			UI.print(entry.where or "", px + pw - 26, y + 14, 12, UI.colors.muted, "right")
		else
			UI.print("? ? ?", px + 68, y + 11, 17, {0.5, 0.54, 0.64, 1})
			UI.print("Not found yet", px + pw - 26, y + 14, 12, {0.45, 0.48, 0.58, 1}, "right")
		end
	end
	-- scroll markers
	if self.scroll > 0 then
		UI.print("^", px + pw / 2, py + ph - 22, 14, UI.colors.gold, "center")
	end
	if self.scroll + ROWS < #list then
		UI.print("v", px + pw / 2, py + ph - 20, 14, UI.colors.gold, "center")
	end
end

function GuideScene:draw_detail()
	local px, py, pw, ph = 600, 160, 616, 500
	UI.panel(px, py, pw, ph, {gradient = true, border = UI.colors.gold, border_width = 2})
	local list = self:entries()
	local entry = list[self.index]
	if not entry then
		UI.print("Pick an entry from the list.", px + pw / 2, py + 120, 18, UI.colors.muted, "center")
		return
	end
	local unlocked = Guide.is_unlocked(entry.id)
	if not unlocked then
		self:draw_badge(entry, px + pw / 2, py + 130, 46, true)
		UI.print("Undiscovered", px + pw / 2, py + 200, 30, UI.colors.cream, "center")
		UI.print("Meet this in a level to unlock its page in the Field Guide.", px + pw / 2, py + 250, 17, UI.colors.muted, "center", pw - 120)
		UI.print("Check the " .. (entry.where or "world") .. " and keep your eyes open.", px + pw / 2, py + 290, 15, UI.colors.teal, "center", pw - 120)
		return
	end
	local bob = math.sin(self.time * 2.2) * 3
	self:draw_badge(entry, px + 78, py + 82 + bob, 36, false)
	UI.print(entry.name, px + 136, py + 46, 30, UI.colors.gold)
	UI.print(entry.where or "", px + 138, py + 90, 15, UI.colors.teal)
	local cat = Guide.category(entry.cat)
	if cat then
		UI.print(cat.title, px + pw - 26, py + 48, 13, UI.colors.muted, "right")
	end
	UI.divider(px + 26, py + 134, pw - 52)

	-- description
	local font = UI.font(17)
	local lines = wrap_lines(entry.desc, font, pw - 76)
	local y = py + 150
	for _, line in ipairs(lines) do
		UI.print(line, px + 34, y, 17, UI.colors.cream)
		y = y + 25
	end

	-- facts table
	if entry.stats and #entry.stats > 0 then
		y = y + 12
		local col_w = (pw - 68) / 2
		for i, row in ipairs(entry.stats) do
			local col = (i - 1) % 2
			local line_no = math.floor((i - 1) / 2)
			local sx = px + 34 + col * col_w
			local sy = y + line_no * 42
			UI.panel(sx, sy, col_w - 12, 36, {color = {0.09, 0.11, 0.17, 0.9}, radius = 7, border = {1, 1, 1, 0.08}})
			UI.print(row[1], sx + 10, sy + 9, 13, UI.colors.muted)
			UI.print(row[2], sx + col_w - 22, sy + 8, 14, UI.colors.cream, "right")
		end
		y = y + math.ceil(#entry.stats / 2) * 42 + 14
	end

	-- tips
	if entry.tips and #entry.tips > 0 then
		if y > py + ph - 110 then
			y = py + ph - 110
		end
		UI.print("Tips", px + 34, y, 16, UI.colors.gold)
		y = y + 24
		local tip_font = UI.font(14)
		for _, tip in ipairs(entry.tips) do
			local tip_lines = wrap_lines(tip, tip_font, pw - 110)
			love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 1)
			UI.star(px + 42, y + 9, 6, UI.colors.gold)
			for _, line in ipairs(tip_lines) do
				if y < py + ph - 20 then
					UI.print(line, px + 56, y, 14, {0.9, 0.92, 0.96, 0.92})
				end
				y = y + 19
			end
			y = y + 4
		end
	end
end

function GuideScene:draw()
	Common.backdrop(self.app, "caves", 0.7)
	Common.header("Field Guide", "The Pirate Almanac. Entries unlock when you meet them in the world.")
	self:draw_tabs()
	self:draw_list()
	self:draw_detail()
	local total = Guide.discovered_total()
	local all = Guide.total_count()
	UI.print(string.format("Field Guide %d / %d", total, all), W - 66, H - 34, 15, UI.colors.gold, "right")
	Common.footer({
		{action = "left", text = "Tab"},
		{action = "right", text = "Tab"},
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Select"},
		{action = "back", text = "Title"},
	})
end

function GuideScene:mousepressed(x, y, button)
	if button ~= 1 then
		return
	end
	for _, rect in ipairs(self.tab_rects) do
		if x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h then
			self:select_tab(rect.tab)
			return
		end
	end
	for _, rect in ipairs(self.row_rects) do
		if x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h then
			if self.index == rect.index then
				Audio.play("select")
			else
				self.index = rect.index
				Audio.play("move")
			end
			return
		end
	end
end

return GuideScene
