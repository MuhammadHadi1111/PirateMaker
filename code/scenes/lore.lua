-- Lore scene: browse the lore codex and the deep archive.

local settings = require("settings")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Lore = require("core.lore")
local Codex = require("core.codex")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local LoreScene = {}
LoreScene.__index = LoreScene

function LoreScene.new(app)
	local self = setmetatable({}, LoreScene)
	self.app = app
	self.time = 0
	self.tab = 1
	self.index = 1
	self.scroll = 0
	Audio.play_music("title")
	return self
end

function LoreScene:current_list()
	if self.tab == 1 then
		return Lore.entries
	end
	return Codex.entries
end

function LoreScene:update(dt)
	self.time = self.time + dt
	if Input.pressed("left") then
		self.tab = 1
		self.index = 1
		self.scroll = 0
		Audio.play("select")
	elseif Input.pressed("right") then
		self.tab = 2
		self.index = 1
		self.scroll = 0
		Audio.play("select")
	elseif Input.pressed("up") then
		self.index = math.max(1, self.index - 1)
	elseif Input.pressed("down") then
		self.index = self.index + 1
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
	local list = self:current_list()
	if self.index > #list then self.index = #list end
	if self.index < 1 then self.index = 1 end
end

function LoreScene:draw()
	Common.backdrop(self.app, "cove", 0.6)
	Common.header("Lore", "Stories, people, places and the deep archive.")
	local tabs = {"Lore Codex", "Deep Archive"}
	for i, name in ipairs(tabs) do
		local x = 60 + (i - 1) * 220
		UI.panel(x, 100, 200, 36, {color = i == self.tab and UI.colors.panel_light or UI.colors.panel, border = i == self.tab and UI.colors.gold or UI.colors.border, radius = 8})
		UI.print(name, x + 100, 108, 16, i == self.tab and UI.colors.gold or UI.colors.cream, "center")
	end
	local list = self:current_list()
	local start = math.max(1, self.index - 8)
	local y = 160
	for i = start, math.min(#list, start + 14) do
		local e = list[i]
		local sel = i == self.index
		if sel then
			UI.panel(60, y - 4, W - 120, 28, {color = UI.colors.panel_light, border = UI.colors.gold, radius = 6})
		end
		UI.print((e.name or e.id) .. "  -  " .. (e.desc or ""), 72, y, 14, sel and UI.colors.gold or UI.colors.cream)
		y = y + 28
	end
	UI.print("Entries: " .. #list, W - 60, H - 34, 14, UI.colors.gold, "right")
	Common.footer({{action = "left", text = "Tab"}, {action = "right", text = "Tab"}, {action = "back", text = "Title"}})
end

function LoreScene:keypressed(key) end

return LoreScene
