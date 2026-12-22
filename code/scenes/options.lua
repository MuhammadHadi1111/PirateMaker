-- Options: sound, screen effects, accessibility and display.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Effects = require("core.effects")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Options = {}
Options.__index = Options

local function toggle_item(label, key, desc, on_change)
	return {
		kind = "toggle", label = label, desc = desc,
		get = function() return Save.get_option(key) == true end,
		set = function(value)
			Save.set_option(key, value)
			if on_change then
				on_change(value)
			end
		end,
	}
end

local function volume_item(label, key, desc)
	return {
		kind = "slider", label = label, desc = desc,
		min = 0, max = 1, step = 0.05,
		get = function() return Save.get_option(key) or 0 end,
		set = function(value)
			Save.options[key] = value
		end,
		on_change = function()
			Audio.apply_volumes()
			Save.dirty = true
			if key == "sfx_volume" then
				Audio.play("coin")
			end
		end,
		format = function(value) return math.floor(value * 100 + 0.5) .. "%" end,
	}
end

function Options.new(app)
	local self = setmetatable({}, Options)
	self.app = app
	self.time = 0
	self.menu = UI.new_menu({
		x = 110, y = 106, width = 680, item_height = 44, max_rows = 11, title = "Options",
		items = {
			{kind = "header", label = "SOUND"},
			volume_item("Master Volume", "master_volume", "Overall loudness of the whole game."),
			volume_item("Music Volume", "music_volume", "Background music level. The music changes with danger."),
			volume_item("Sound Effects", "sfx_volume", "Jumps, coins, hits and all other effects."),
			{kind = "header", label = "SCREEN"},
			toggle_item("Fullscreen", "fullscreen", "Switch between windowed and fullscreen.", function(value)
				pcall(love.window.setFullscreen, value, "desktop")
			end),
			toggle_item("Screen Shake", "screen_shake", "Camera shake on stomps, hits and explosions."),
			toggle_item("Screen Flash", "screen_flash", "Bright flashes on boss hits and level clear."),
			toggle_item("Weather", "weather", "Snow, rain, embers, leaves and fog in levels."),
			toggle_item("Show FPS", "show_fps", "Show the frame rate in the top left corner."),
			toggle_item("Show Hints", "show_hints", "Show control hints at the bottom of menus."),
			toggle_item("High Contrast", "high_contrast", "Dim the background more so text is easier to read."),
			{kind = "header", label = "CONTROLS"},
			{label = "Key Bindings", desc = "Change which keys jump, run and move.", action = function()
				Audio.play("select")
				app:go("controls")
			end},
			{label = "Music Room & Sound Test", desc = "Listen to every music track and preview every sound effect.", action = function()
				Audio.play("select")
				app:go("jukebox")
			end},
			{label = "Reset Options", desc = "Return every option on this screen to its default value.", action = function()
				Save.reset_options()
				Audio.apply_volumes()
				pcall(love.window.setFullscreen, false, "desktop")
				Audio.play("back")
				UI.toast("Options reset to defaults.", {kind = "good"})
				app:go("options")
			end},
			{label = "Back", desc = "Return to the title screen.", action = function()
				app:go("title")
			end},
		},
		on_back = function()
			Audio.play("back")
			app:go("title")
		end,
	})
	Audio.play_music("title")
	return self
end

function Options:update(dt)
	self.time = self.time + dt
	self.menu:update(dt)
end

function Options:draw()
	Common.backdrop(self.app, "cave", 0.66)
	Common.header("Options", "Sound, screen and display settings are saved the moment you change them.")
	self.menu:draw()

	-- preview panel on the right
	local x, y = 850, 112
	UI.panel(x, y, 350, 330, {gradient = true})
	UI.print("Current Settings", x + 20, y + 16, 19, UI.colors.gold)
	UI.divider(x + 18, y + 48, 314)
	local items = {
		{"Master", tostring(math.floor((Save.get_option("master_volume") or 0) * 100 + 0.5)) .. "%"},
		{"Music", tostring(math.floor((Save.get_option("music_volume") or 0) * 100 + 0.5)) .. "%"},
		{"Effects", tostring(math.floor((Save.get_option("sfx_volume") or 0) * 100 + 0.5)) .. "%"},
		{"Fullscreen", Save.get_option("fullscreen") and "On" or "Off"},
		{"Screen shake", Save.get_option("screen_shake") and "On" or "Off"},
		{"Screen flash", Save.get_option("screen_flash") and "On" or "Off"},
		{"Weather", Save.get_option("weather") and "On" or "Off"},
		{"Show FPS", Save.get_option("show_fps") and "On" or "Off"},
	}
	for i, row in ipairs(items) do
		local ly = y + 60 + (i - 1) * 31
		UI.print(row[1], x + 20, ly, 15, UI.colors.muted)
		UI.print(row[2], x + 330, ly, 15, UI.colors.cream, "right")
	end
	UI.print("Controller: " .. (Input.has_joystick() and "connected" or "not connected"), x + 20, y + 344, 14, UI.colors.teal)
	UI.print("Items: " .. #require("settings").EDITOR_DATA .. " editor pieces", x + 20, y + 368, 14, UI.colors.muted)

	Common.footer({
		{action = "up", text = "Choose"},
		{action = "left", text = "Change"},
		{action = "confirm", text = "Toggle"},
		{action = "back", text = "Back"},
	})
end

return Options
