-- Challenges scene: browse daily challenges.

local settings = require("settings")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Challenges = require("core.challenges")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local ChallengesScene = {}
ChallengesScene.__index = ChallengesScene

function ChallengesScene.new(app)
	local self = setmetatable({}, ChallengesScene)
	self.app = app
	self.time = 0
	self.index = 1
	Audio.play_music("title")
	return self
end

function ChallengesScene:update(dt)
	self.time = self.time + dt
	if Input.pressed("up") then self.index = math.max(1, self.index - 1) end
	if Input.pressed("down") then self.index = self.index + 1 end
	if self.index > #Challenges.list then self.index = #Challenges.list end
	if Input.pressed("back") then Audio.play("back"); self.app:go("title") end
end

function ChallengesScene:draw()
	Common.backdrop(self.app, "volcano", 0.6)
	Common.header("Challenges", "Short goals that refresh each day.")
	local start = math.max(1, self.index - 10)
	local y = 120
	for i = start, math.min(#Challenges.list, start + 18) do
		local c = Challenges.list[i]
		local sel = i == self.index
		if sel then UI.panel(60, y - 4, W - 120, 26, {color = UI.colors.panel_light, border = UI.colors.gold, radius = 6}) end
		UI.print(c.diff .. "  -  " .. c.text, 72, y, 14, sel and UI.colors.gold or UI.colors.cream)
		y = y + 28
	end
	UI.print("Challenges: " .. #Challenges.list, W - 60, H - 34, 14, UI.colors.gold, "right")
	Common.footer({{action = "back", text = "Title"}})
end

function ChallengesScene:keypressed(key) end

return ChallengesScene
