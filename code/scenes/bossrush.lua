-- Boss Rush: fight the six story bosses in a row. The clock and the score
-- keep running between fights. Pick the boss where the rush starts.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Worlds = require("core.worlds")
local Guide = require("core.guide")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local BossRush = {}
BossRush.__index = BossRush

local COLS = 2
local CARD_W = 566
local CARD_H = 136
local CARD_X = 64
local CARD_Y = 156
local GAP_X = 20
local GAP_Y = 14

local function card_rect(index)
	local col = (index - 1) % COLS
	local row = math.floor((index - 1) / COLS)
	return CARD_X + col * (CARD_W + GAP_X), CARD_Y + row * (CARD_H + GAP_Y)
end

function BossRush.new(app)
	local self = setmetatable({}, BossRush)
	self.app = app
	self.time = 0
	self.index = 1
	self.cards = {}
	local profile = Save.get_profile()
	for i, world in ipairs(Worlds.list) do
		local record = profile and profile.levels[i .. "-B"]
		local beaten = record ~= nil and record.completed == true
		local x, y = card_rect(i)
		table.insert(self.cards, {
			world = world,
			guide = Guide.entry("boss_" .. world.boss),
			beaten = beaten,
			best_time = record and record.best_time or nil,
			x = x,
			y = y,
		})
		-- Start on the first boss the player has already beaten.
		if beaten then
			self.index = i
		end
	end
	Audio.play_music("title")
	return self
end

function BossRush:start_rush()
	local card = self.cards[self.index]
	if not card then
		return
	end
	if not card.beaten then
		Audio.play("error")
		UI.toast("Beat " .. card.world.boss_name .. " in the story first.", {kind = "warn", duration = 2.2})
		return
	end
	Audio.play("select")
	self.app:go("play", {mode = "bossrush", index = self.index}, "fade")
end

function BossRush:move(dx, dy)
	local col = (self.index - 1) % COLS
	local row = math.floor((self.index - 1) / COLS)
	if dx ~= 0 then
		col = support.clamp(col + dx, 0, COLS - 1)
	elseif dy ~= 0 then
		local rows = math.ceil(#self.cards / COLS)
		row = (row + dy) % rows
	end
	local next_index = row * COLS + col + 1
	if next_index > #self.cards then
		next_index = next_index - 1
	end
	if next_index ~= self.index then
		self.index = next_index
		Audio.play("move")
	end
end

function BossRush:update(dt)
	self.time = self.time + dt
	if Input.pressed("left") then
		self:move(-1, 0)
	elseif Input.pressed("right") then
		self:move(1, 0)
	elseif Input.pressed("up") then
		self:move(0, -1)
	elseif Input.pressed("down") then
		self:move(0, 1)
	elseif Input.pressed("confirm") then
		self:start_rush()
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
end

function BossRush:draw_card(i, card)
	local x, y = card.x, card.y
	local selected = i == self.index
	UI.panel(x, y, CARD_W, CARD_H, {
		color = selected and UI.colors.panel_light or UI.colors.panel,
		border = selected and UI.colors.gold or UI.colors.border,
		border_width = selected and 3 or 1,
		gradient = true,
	})
	-- number badge
	local guide = card.guide
	local c = (guide and guide.color) or {0.8, 0.82, 0.9}
	if card.beaten then
		love.graphics.setColor(c[1], c[2], c[3], 0.25)
		love.graphics.circle("fill", x + 58, y + CARD_H / 2, 44)
		love.graphics.setColor(c[1] * 0.34, c[2] * 0.34, c[3] * 0.34, 0.96)
		love.graphics.circle("fill", x + 58, y + CARD_H / 2, 34)
		love.graphics.setColor(c[1], c[2], c[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.circle("line", x + 58, y + CARD_H / 2, 34)
		love.graphics.setLineWidth(1)
		UI.print(guide and guide.glyph or tostring(i), x + 58, y + CARD_H / 2 - 20, 38, {1, 1, 1, 0.95}, "center")
	else
		love.graphics.setColor(0.2, 0.23, 0.32, 1)
		love.graphics.circle("fill", x + 58, y + CARD_H / 2, 34)
		UI.print(tostring(i), x + 58, y + CARD_H / 2 - 18, 34, {0.5, 0.54, 0.66, 1}, "center")
	end
	-- texts
	UI.print(string.format("%d-B  %s", card.world.id, card.world.boss_name), x + 112, y + 18, 22, card.beaten and UI.colors.cream or UI.colors.muted)
	UI.print(card.world.name .. "  -  " .. card.world.subtitle, x + 112, y + 50, 13, UI.colors.muted)
	if card.beaten then
		local best = card.best_time and card.best_time > 0 and support.format_time(card.best_time) or "--"
		UI.print("Defeated    Best time " .. best, x + 112, y + 78, 15, UI.colors.green)
		UI.print(selected and "Press Confirm to start here" or "Ready", x + 112, y + 102, 13, selected and UI.colors.gold or UI.colors.muted)
	else
		UI.print("Locked", x + 112, y + 78, 16, UI.colors.red)
		UI.print("Beat this boss in the story to open it.", x + 112, y + 102, 13, UI.colors.muted)
	end
	UI.print(tostring(card.world.id) .. " / 6", x + CARD_W - 18, y + 16, 14, UI.colors.muted, "right")
end

function BossRush:draw()
	Common.backdrop(self.app, "volcano", 0.68)
	Common.header("Boss Rush", "Fight every boss from your start to the Tempest Admiral without a break.")
	for i, card in ipairs(self.cards) do
		self:draw_card(i, card)
	end

	-- record strip
	local rush = Save.get_bossrush()
	local px, py, pw, ph = 64, 606, W - 128, 62
	UI.panel(px, py, pw, ph, {color = UI.colors.panel_dark, radius = 10})
	local best_time = (rush.best_time and rush.best_time > 0) and support.format_time(rush.best_time, true) or "No clear yet"
	UI.print("Rush record", px + 20, py + 12, 15, UI.colors.gold)
	UI.print("Clears: " .. tostring(rush.clears or 0), px + 160, py + 12, 15, UI.colors.cream)
	UI.print("Best time: " .. best_time, px + 300, py + 12, 15, UI.colors.cream)
	UI.print("Best score: " .. tostring(rush.best_score or 0), px + 550, py + 12, 15, UI.colors.cream)
	UI.print("Rules: 3 lives per boss. Beating a boss adds its time and score to the run. Losing all lives ends the rush.", px + 20, py + 36, 13, UI.colors.muted)

	if not Save.bossrush_unlocked() then
		UI.print("Beat any story boss to unlock Boss Rush.", W / 2, 132, 16, UI.colors.orange, "center")
	end
	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Start rush"},
		{action = "back", text = "Back"},
	})
end

function BossRush:mousepressed(x, y, button)
	if button ~= 1 then
		return
	end
	for i, card in ipairs(self.cards) do
		if x >= card.x and x <= card.x + CARD_W and y >= card.y and y <= card.y + CARD_H then
			if self.index == i then
				self:start_rush()
			else
				self.index = i
				Audio.play("move")
			end
			return
		end
	end
end

return BossRush
