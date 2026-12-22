-- Quests scene: browse the quest log.

local settings = require("settings")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Quests = require("core.quests")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local QuestsScene = {}
QuestsScene.__index = QuestsScene

function QuestsScene.new(app)
	local self = setmetatable({}, QuestsScene)
	self.app = app
	self.time = 0
	self.index = 1
	Audio.play_music("title")
	return self
end

function QuestsScene:update(dt)
	self.time = self.time + dt
	if Input.pressed("up") then self.index = math.max(1, self.index - 1) end
	if Input.pressed("down") then self.index = self.index + 1 end
	if self.index > #Quests.list then self.index = #Quests.list end
	if Input.pressed("back") then Audio.play("back"); self.app:go("title") end
end

function QuestsScene:draw()
	Common.backdrop(self.app, "marsh", 0.6)
	Common.header("Quests", "Long tasks for patient pirates.")
	local start = math.max(1, self.index - 10)
	local y = 120
	for i = start, math.min(#Quests.list, start + 18) do
		local q = Quests.list[i]
		local sel = i == self.index
		if sel then UI.panel(60, y - 4, W - 120, 26, {color = UI.colors.panel_light, border = UI.colors.gold, radius = 6}) end
		UI.print(q.name .. "  -  " .. q.desc, 72, y, 14, sel and UI.colors.gold or UI.colors.cream)
		y = y + 28
	end
	UI.print("Quests: " .. #Quests.list, W - 60, H - 34, 14, UI.colors.gold, "right")
	Common.footer({{action = "back", text = "Title"}})
end

function QuestsScene:keypressed(key) end

return QuestsScene
