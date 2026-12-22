-- Credits: the people and tools behind PirateMaker, plus controls summary.

local settings = require("settings")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Credits = {}
Credits.__index = Credits

local LINES = {
	{"PIRATEMAKER", 30, "gold"},
	{"Build it. Sail it. Conquer the seas.", 18, "cream"},
	{"", 12, "muted"},
	{"DESIGN AND CODE", 16, "teal"},
	{"The PirateMaker crew", 17, "cream"},
	{"Built on the original Level Loom editor idea", 15, "muted"},
	{"and grown into a full platform adventure.", 15, "muted"},
	{"", 10, "muted"},
	{"ART AND SOUND", 16, "teal"},
	{"Original pirate, enemy, terrain and item sprites", 15, "muted"},
	{"Original music tracks Explorer and SuperHero", 15, "muted"},
	{"New music and sound effects are synthesized live", 15, "muted"},
	{"by the audio engine in code/core/audio.lua.", 15, "muted"},
	{"", 10, "muted"},
	{"WORLDS", 16, "teal"},
	{"1  Palm Cove  -  The Kraken", 15, "cream"},
	{"2  Coral Caves  -  Coral Colossus", 15, "cream"},
	{"3  Foggy Marsh  -  The Mire Hag", 15, "cream"},
	{"4  Frostbite Cliffs  -  Rime Behemoth", 15, "cream"},
	{"5  Ember Volcano  -  Cinder Wyrm", 15, "cream"},
	{"6  Tempest Citadel  -  Tempest Admiral", 15, "cream"},
	{"", 10, "muted"},
	{"POWER-UPS", 16, "teal"},
	{"Feather  -  double jump", 15, "muted"},
	{"Shield  -  blocks one hit", 15, "muted"},
	{"Speed Boots  -  faster running", 15, "muted"},
	{"Magnet  -  pulls in nearby coins", 15, "muted"},
	{"", 10, "muted"},
	{"CONTROLS", 16, "teal"},
	{"Move with the arrow keys or A and D", 15, "muted"},
	{"Jump with Space or Z, run with Shift or X", 15, "muted"},
	{"Pause with Esc or P, fullscreen with F11", 15, "muted"},
	{"Gamepads work everywhere", 15, "muted"},
	{"", 10, "muted"},
	{"BUILT WITH", 16, "teal"},
	{"LOVE 11.4  -  LuaJIT", 15, "muted"},
	{"Thank you for sailing with us!", 18, "gold"},
}

function Credits.new(app)
	local self = setmetatable({}, Credits)
	self.app = app
	self.scroll = 0
	self.speed = 46
	self.total = 0
	for _, line in ipairs(LINES) do
		self.total = self.total + line[2] + 12
	end
	Audio.play_music("map")
	return self
end

function Credits:update(dt)
	self.scroll = self.scroll + self.speed * dt
	if self.scroll > self.total + H * 0.4 then
		self:leave()
		return
	end
	if Input.pressed("back") or Input.pressed("confirm") then
		self:leave()
	end
end

function Credits:leave()
	Audio.play("back")
	self.app:go("title")
end

function Credits:draw()
	Common.backdrop(self.app, "citadel", 0.7)
	Common.header("Credits", "PirateMaker is a complete pirate platformer and level maker.")
	local y = H - 80 - self.scroll + 80
	local colors = {
		gold = UI.colors.gold, cream = UI.colors.cream, muted = UI.colors.muted, teal = UI.colors.teal,
	}
	love.graphics.setScissor(0, 92, W, H - 92 - 44)
	for _, line in ipairs(LINES) do
		local h = line[2] + 12
		if y + h > 92 and y < H - 44 then
			if line[1] ~= "" then
				UI.print(line[1], W / 2, y, line[2], colors[line[3]] or UI.colors.cream, "center")
			end
		end
		y = y + h
	end
	love.graphics.setScissor()
	love.graphics.setColor(1, 1, 1, 1)
	Common.footer({
		{action = "back", text = "Back"},
	})
end

return Credits
