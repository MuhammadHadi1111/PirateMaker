-- Tutorial hub: six short lessons that teach the basics and the special blocks.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Tutorial = {}
Tutorial.__index = Tutorial

local LESSON_HINTS = {
	move = {"Move: Left / Right or A / D", "Jump: Space or Z (hold for a higher jump)", "Run: Shift or X"},
	combat = {"Stomp: land on an enemy from above", "Bump: jump into ? blocks from below", "Combos: stomp several enemies in one jump"},
	power = {"Feather: press Jump again in the air", "Shield: blocks one hit, then breaks", "Checkpoints: touch the flag pole to save your spot"},
	platform = {"One-way platform: jump up through it from below", "Springboard: land on it to bounce high", "Crumbling platform: it falls half a second after you step on it"},
	traps = {"Water: hold Jump to swim upward", "Lava: costs one heart and throws you back up", "Geyser: cross right after the flames stop"},
	blocks = {"Switch: step on the red switch to open every gate", "Crate: stomp it from above to break it", "Keg: lights up when you come close, then explodes"},
}

function Tutorial.new(app)
	local self = setmetatable({}, Tutorial)
	self.app = app
	self.time = 0
	self.index = 1
	local defs = require("levels.tutorial")
	self.lessons = {}
	for _, def in ipairs(defs) do
		table.insert(self.lessons, def)
	end
	self.done_count = 0
	for _, def in ipairs(self.lessons) do
		if Save.is_tutorial_done(def.id) then
			self.done_count = self.done_count + 1
		end
	end
	Audio.play_music("tutorial")
	return self
end

function Tutorial:start()
	local def = self.lessons[self.index]
	if not def then
		return
	end
	Audio.play("select")
	self.app:go("play", {
		levelDef = def,
		mode = "tutorial",
		tutorial_id = def.id,
		tutorial_index = self.index,
	})
end

function Tutorial:update(dt)
	self.time = self.time + dt
	if Input.pressed("up") then
		self.index = (self.index - 2) % #self.lessons + 1
		Audio.play("move")
	elseif Input.pressed("down") then
		self.index = self.index % #self.lessons + 1
		Audio.play("move")
	elseif Input.pressed("confirm") then
		self:start()
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
end

function Tutorial:draw()
	Common.backdrop(self.app, "cove", 0.62)
	Common.header("Tutorials", "Six short lessons. Finish all six to earn the Tutorial Graduate badge.")
	local def = self.lessons[self.index]
	for i, lesson in ipairs(self.lessons) do
		local y = 124 + (i - 1) * 150
		local selected = i == self.index
		local done = Save.is_tutorial_done(lesson.id)
		UI.panel(64, y, W - 128, 130, {
			color = selected and UI.colors.panel_light or UI.colors.panel,
			border = selected and UI.colors.gold or UI.colors.border,
			border_width = selected and 3 or 1,
			gradient = true,
		})
		-- number disc
		love.graphics.setColor(selected and UI.colors.gold[1] or 0.3, selected and UI.colors.gold[2] or 0.36, selected and UI.colors.gold[3] or 0.5, 1)
		love.graphics.circle("fill", 112, y + 65, 34)
		UI.print(tostring(i), 112, y + 42, 34, {0.08, 0.08, 0.1, 1}, "center")
		UI.print(lesson.name, 170, y + 16, 24, UI.colors.cream)
		UI.print(lesson.intro or "", 170, y + 52, 15, UI.colors.muted, "left", W - 420)
		if done then
			UI.print("COMPLETED", W - 96, y + 20, 17, UI.colors.green, "right")
			Common.rating(W - 150, y + 62, 3, 3, 12)
		else
			UI.print("Not finished", W - 96, y + 20, 15, UI.colors.muted, "right")
		end
		-- control hints for the selected lesson
		if selected then
			local hints = LESSON_HINTS[lesson.lesson] or {}
			for h, text in ipairs(hints) do
				UI.print("- " .. text, 170, y + 80 + (h - 1) * 15, 13, UI.colors.teal)
			end
		end
	end
	UI.print(string.format("Finished %d of %d lessons", self.done_count, #self.lessons), 66, H - 72, 16, UI.colors.gold)
	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Start lesson"},
		{action = "back", text = "Back"},
	})
end

function Tutorial:mousepressed(x, y, button)
	if button ~= 1 then
		return
	end
	for i, _ in ipairs(self.lessons) do
		local top = 124 + (i - 1) * 150
		if y >= top and y <= top + 130 then
			if self.index == i then
				self:start()
			else
				self.index = i
				Audio.play("move")
			end
			return
		end
	end
end

return Tutorial
