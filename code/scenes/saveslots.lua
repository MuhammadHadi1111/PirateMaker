-- Save slot screen: three profiles, create, choose, rename or erase.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Achievements = require("core.achievements")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Slots = {}
Slots.__index = Slots

local function format_date(stamp)
	if not stamp or stamp <= 0 then
		return "never"
	end
	return os.date("%Y-%m-%d %H:%M", stamp)
end

function Slots.new(app)
	local self = setmetatable({}, Slots)
	self.app = app
	self.index = Save.active
	self.time = 0
	self.mode = "choose" -- "choose" or "name"
	self.name_text = ""
	self.confirm_delete = 0
	self.rects = {}
	Audio.play_music("title")
	return self
end

function Slots:card_rect(i)
	local w, h, gap = 380, 400, 28
	local total = w * 3 + gap * 2
	local x0 = (W - total) / 2
	return {x = x0 + (i - 1) * (w + gap), y = 142, w = w, h = h}
end

function Slots:activate(i)
	self.index = i
	self.confirm_delete = 0
	local profile = Save.slots[i]
	if profile then
		Save.select_slot(i)
		Audio.play("select")
		self.app:go("worldmap")
	else
		self.mode = "name"
		self.name_text = "Captain " .. i
		Audio.play("select")
	end
end

function Slots:delete(i)
	local profile = Save.slots[i]
	if not profile then
		return
	end
	if self.confirm_delete == i then
		Save.erase_slot(i)
		self.confirm_delete = 0
		Audio.play("back")
	else
		self.confirm_delete = i
		Audio.play("warning")
	end
end

function Slots:update(dt)
	self.time = self.time + dt
	if self.mode == "name" then
		if Input.pressed("confirm") then
			local name = self.name_text:match("^%s*(.-)%s*$")
			if name == "" then
				name = "Captain " .. self.index
			end
			Save.create_slot(self.index, name)
			Audio.play("unlock")
			UI.toast("Welcome aboard, " .. name .. "!", {kind = "good"})
			self.app:go("worldmap")
		elseif Input.raw_pressed("escape") then
			self.mode = "choose"
		end
		return
	end
	if Input.pressed("left") then
		self.index = (self.index - 2) % 3 + 1
		self.confirm_delete = 0
		Audio.play("move")
	elseif Input.pressed("right") then
		self.index = self.index % 3 + 1
		self.confirm_delete = 0
		Audio.play("move")
	elseif Input.pressed("confirm") then
		self:activate(self.index)
	elseif Input.raw_pressed("delete") or Input.raw_pressed("x") then
		self:delete(self.index)
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
end

function Slots:draw()
	Common.backdrop(self.app, "cove")
	Common.header("Save Slots", "Choose a slot to play. Each slot keeps its own progress, achievements and leaderboards.")

	for i = 1, 3 do
		local rect = self:card_rect(i)
		local profile = Save.slots[i]
		local selected = i == self.index
		local accent = selected and UI.colors.gold or UI.colors.border
		UI.panel(rect.x, rect.y, rect.w, rect.h, {
			color = selected and UI.colors.panel_light or UI.colors.panel,
			border = accent,
			border_width = selected and 3 or 2,
			gradient = true,
		})
		UI.print("SLOT " .. i, rect.x + 24, rect.y + 20, 24, selected and UI.colors.gold or UI.colors.muted)
		if profile then
			UI.print(Common.fit_text(profile.name or "Captain", 26, rect.w - 48), rect.x + 24, rect.y + 62, 26, UI.colors.cream)
			UI.divider(rect.x + 22, rect.y + 104, rect.w - 44)
			local summary = Save.slot_summary(i)
			local rows = {
				{"Levels cleared", summary.levels .. " / 36"},
				{"Star coins", tostring(summary.stars)},
				{"Best scores", tostring(summary.score)},
				{"Achievements", tostring(summary.achievements) .. " / " .. #Achievements.list},
				{"Play time", support.format_time(summary.playtime)},
				{"Last played", format_date(summary.last_played)},
			}
			for r, row in ipairs(rows) do
				local y = rect.y + 122 + (r - 1) * 36
				UI.print(row[1], rect.x + 24, y, 15, UI.colors.muted)
				UI.print(row[2], rect.x + rect.w - 24, y, 16, UI.colors.cream, "right")
			end
			if i == Save.active then
				UI.panel(rect.x + 24, rect.y + rect.h - 56, 140, 32, {color = UI.colors.teal, radius = 8, shadow = false, border = nil})
				UI.print("ACTIVE", rect.x + 94, rect.y + rect.h - 49, 15, {0.03, 0.08, 0.1, 1}, "center")
			end
			if self.confirm_delete == i then
				UI.print("Press Delete again to erase", rect.x + 24, rect.y + rect.h - 84, 15, UI.colors.red)
			end
		else
			UI.print("Empty slot", rect.x + 24, rect.y + 68, 22, UI.colors.muted)
			UI.divider(rect.x + 22, rect.y + 104, rect.w - 44)
			UI.print("Press Enter to create a new captain here.", rect.x + 24, rect.y + 126, 16, UI.colors.muted, "left", rect.w - 48)
		end
	end

	Common.footer({
		{action = "left", text = "Slot"},
		{action = "confirm", text = "Choose / Create"},
		{key = "Del", text = "Erase (twice)"},
		{action = "back", text = "Back"},
	})

	if self.mode == "name" then
		love.graphics.setColor(0, 0, 0, 0.6)
		love.graphics.rectangle("fill", 0, 0, W, H)
		local pw, ph = 560, 220
		local px, py = (W - pw) / 2, (H - ph) / 2
		UI.panel(px, py, pw, ph, {border = UI.colors.gold, border_width = 3, gradient = true})
		UI.print("Name your captain", px + pw / 2, py + 26, 24, UI.colors.gold, "center")
		UI.print("Slot " .. self.index, px + pw / 2, py + 60, 15, UI.colors.muted, "center")
		love.graphics.setColor(0.04, 0.06, 0.1, 1)
		love.graphics.rectangle("fill", px + 50, py + 96, pw - 100, 56, 8, 8)
		love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 0.9)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", px + 50, py + 96, pw - 100, 56, 8, 8)
		love.graphics.setLineWidth(1)
		local caret = (math.floor(self.time * 2) % 2 == 0) and "_" or " "
		UI.print(self.name_text .. caret, px + pw / 2, py + 110, 26, UI.colors.cream, "center")
		UI.print("Type a name, then press Enter", px + pw / 2, py + 170, 15, UI.colors.muted, "center")
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Slots:textinput(text)
	if self.mode == "name" then
		if #self.name_text < 16 and text:match("^[%w _%-%.]+$") then
			self.name_text = self.name_text .. text
		end
	end
end

function Slots:keypressed(key)
	if self.mode == "name" and key == "backspace" then
		self.name_text = self.name_text:sub(1, -2)
	end
end

function Slots:mousepressed(x, y, button)
	if self.mode ~= "choose" then
		return
	end
	for i = 1, 3 do
		local rect = self:card_rect(i)
		if support.contains(rect, x, y) then
			self.index = i
			if button == 2 then
				self:delete(i)
			else
				self:activate(i)
			end
		end
	end
end

return Slots
