-- PirateMaker entry point: imports, save loading, scene switching with
-- transitions, global keys and the LÖVE callbacks.

local settings = require("settings")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Effects = require("core.effects")
local Assets = require("core.assets")
local Achievements = require("core.achievements")
local Skins = require("core.skins")
local LevelData = require("core.leveldata")
local Worlds = require("core.worlds")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local SCENES = {
	title = "scenes.title",
	saveslots = "scenes.saveslots",
	worldmap = "scenes.worldmap",
	levelselect = "scenes.levelselect",
	play = "scenes.play",
	tutorial = "scenes.tutorial",
	bossrush = "scenes.bossrush",
	guide = "scenes.guide",
	lore = "scenes.lore",
	quests = "scenes.quests",
	challenges = "scenes.challenges",
	options = "scenes.options",
	jukebox = "scenes.jukebox",
	controls = "scenes.controls",
	achievements = "scenes.achievements",
	stats = "scenes.stats",
	leaderboard = "scenes.leaderboard",
	costumes = "scenes.costumes",
	credits = "scenes.credits",
	custom = "scenes.custom",
	editor = "editor",
}

local App = {}
App.__index = App
App.SCENES = SCENES

local function has_arg(args, flag)
	for _, value in ipairs(args or {}) do
		if value == flag then
			return true
		end
	end
	return false
end

function App.new(args)
	local self = setmetatable({}, App)
	self.args = args or {}
	self.time = 0
	self.scene = nil
	self.scene_name = nil
	self.transition = nil
	self.autosave_t = 0
	self.initial = "title"
	if has_arg(self.args, "--editor") then
		self.initial = "editor"
	elseif has_arg(self.args, "--worldmap") then
		self.initial = "worldmap"
	end
	return self
end

function App:boot()
	love.graphics.setDefaultFilter("nearest", "nearest")
	UI.init()
	Input.reset_bindings()
	Save.load()
	Assets.load()
	Effects.init()
	Audio.load()
	Audio.apply_volumes()
	Achievements.init()
	Skins.refresh(Save.get_profile())
	LevelData.load_all()
	-- load the extra content modules so they are part of the running game
	require("core.lore")
	require("core.codex")
	require("core.quests")
	require("core.challenges")
	require("core.biomes")
	require("core.weather")
	require("core.recipes")
	require("core.dialogue")
	require("core.tales")
	require("core.songs")
	require("core.legends")
	require("core.proverbs")
	-- custom mouse cursor from the original art pack (a browser may refuse it)
	if love.mouse and love.mouse.isCursorSupported and love.mouse.isCursorSupported() then
		pcall(function()
			local data = love.image.newImageData("graphics/cursors/mouse.png")
			love.mouse.setCursor(love.mouse.newCursor(data, 0, 0))
		end)
	end
	self:set_scene(self.initial, nil)
end

function App:go(name, params, style)
	if not SCENES[name] then
		error("Unknown scene: " .. tostring(name))
	end
	if self.transition then
		return
	end
	self.transition = Effects.Transition.new(function()
		self:set_scene(name, params)
	end, style or "circle", 3.0)
end

function App:set_scene(name, params)
	local module_path = SCENES[name]
	local Builder = require(module_path)
	self.scene_name = name
	self.scene = Builder.new(self, params or {})
	self.transition_grace = 0.25
end

function App:quit()
	Save.save()
	love.event.quit(0)
end

function App:update(dt)
	dt = math.min(dt, 1 / 30)
	self.time = self.time + dt
	Input.update(dt)
	Effects.update(dt)
	UI.update_toasts(dt)
	if self.transition then
		self.transition:update(dt)
		if not self.transition.active then
			self.transition = nil
		end
	end
	if self.scene and self.scene.update then
		self.scene:update(dt)
	end
	-- finish the frame's input edges after the scene has read them
	Input.end_frame()
	self.autosave_t = self.autosave_t + dt
	if self.autosave_t > 10 then
		self.autosave_t = 0
		Save.flush()
	end
end

function App:draw_fps()
	local profile = Save.get_profile()
	local text = string.format("FPS %d", love.timer.getFPS())
	if self.scene_name == "play" and self.scene and self.scene.world then
		local world = self.scene.world
		text = text .. string.format("  |  %s  |  entities %d  |  cols %d rows %d", tostring(world.levelId or world.layout.meta and world.layout.meta.name or "custom"),
			#world.enemies + #world.pickups + #world.blocks, world.cols, world.rows)
	end
	love.graphics.setFont(UI.font(13))
	local width = UI.font(13):getWidth(text) + 16
	love.graphics.setColor(0, 0, 0, 0.55)
	love.graphics.rectangle("fill", 8, H - 30, width, 22, 5, 5)
	love.graphics.setColor(0.6, 1, 0.7, 1)
	love.graphics.print(text, 16, H - 26)
	love.graphics.setColor(1, 1, 1, 1)
end

function App:draw()
	love.graphics.setColor(1, 1, 1, 1)
	if self.scene then
		self.scene:draw()
	end
	UI.draw_toasts()
	if self.transition then
		self.transition:draw()
	end
	if Save.get_option("show_fps") then
		self:draw_fps()
	end
	if Save.get_option("high_contrast") and self.scene_name ~= "play" then
		-- a gentle darkening keeps menu text readable on bright backdrops
		love.graphics.setColor(0.02, 0.03, 0.06, 0.18)
		love.graphics.rectangle("fill", 0, 0, W, H)
		love.graphics.setColor(1, 1, 1, 1)
	end
end

function App:toggle_fullscreen()
	local value = not Save.get_option("fullscreen")
	local ok = pcall(love.window.setFullscreen, value, "desktop")
	if ok then
		Save.set_option("fullscreen", value)
	else
		UI.toast("Fullscreen is not available here.", {kind = "warn", duration = 2})
	end
	Audio.play("select")
end

function App:keypressed(key)
	if key == "f11" then
		self:toggle_fullscreen()
		return
	end
	if key == "f3" then
		Save.set_option("show_fps", not Save.get_option("show_fps"))
		return
	end
	if self.scene and self.scene.keypressed then
		self.scene:keypressed(key)
	end
end

function App:keyreleased(key)
	if self.scene and self.scene.keyreleased then
		self.scene:keyreleased(key)
	end
end

function App:mousepressed(x, y, button)
	if self.scene and self.scene.mousepressed then
		self.scene:mousepressed(x, y, button)
	end
end

function App:mousereleased(x, y, button)
	if self.scene and self.scene.mousereleased then
		self.scene:mousereleased(x, y, button)
	end
end

function App:wheelmoved(dx, dy)
	if self.scene and self.scene.wheelmoved then
		self.scene:wheelmoved(dy)
	end
end

function App:textinput(text)
	if self.scene and self.scene.textinput then
		self.scene:textinput(text)
	end
end

-- LÖVE callbacks --------------------------------------------------------------

local game = nil

function love.load(args)
	love.graphics.setDefaultFilter("nearest", "nearest")
	local app = App.new(args or {})
	app:boot()
	if has_arg(args or {}, "--selftest") then
		game = nil
		local ok, result = xpcall(function()
			return require("selftest").run(app)
		end, debug.traceback)
		if not ok then
			print("[selftest] ERROR: " .. tostring(result))
			love.event.quit(1)
			return
		end
		print("[selftest] finished with code " .. tostring(result))
		love.event.quit(tonumber(result) or 0)
		return
	end
	game = app
	print("PirateMaker ready: 6 worlds, " .. #LevelData.level_order .. " story levels, " .. #settings.EDITOR_DATA .. " editor pieces.")
end

function love.update(dt)
	if not game then
		return
	end
	local ok, err = xpcall(function() game:update(dt) end, debug.traceback)
	if not ok then
		print("Update error: " .. tostring(err))
		game = nil
	end
end

function love.draw()
	if game and game.scene then
		local ok, err = xpcall(function() game:draw() end, debug.traceback)
		if not ok then
			print("Draw error: " .. tostring(err))
			love.graphics.setColor(0, 0, 0, 1)
			love.graphics.rectangle("fill", 0, 0, W, H)
			love.graphics.setColor(1, 0.6, 0.6, 1)
			love.graphics.setFont(UI.font(14))
			love.graphics.printf("Draw error:\n" .. tostring(err), 20, 20, W - 40)
			love.graphics.setColor(1, 1, 1, 1)
			game = nil
		end
	end
end

function love.keypressed(key, scancode, isrepeat)
	Input.keypressed(key)
	if isrepeat then
		return
	end
	if game then
		game:keypressed(key)
	end
end

function love.keyreleased(key)
	Input.keyreleased(key)
	if game then
		game:keyreleased(key)
	end
end

function love.mousepressed(x, y, button)
	Input.mousepressed(x, y, button)
	if game then
		game:mousepressed(x, y, button)
	end
end

function love.mousereleased(x, y, button)
	Input.mousereleased(x, y, button)
	if game then
		game:mousereleased(x, y, button)
	end
end

function love.mousemoved(x, y, dx, dy)
	Input.mousemoved(x, y)
end

function love.wheelmoved(dx, dy)
	Input.wheelmoved(dx, dy)
	if game then
		game:wheelmoved(dx, dy)
	end
end

function love.textinput(text)
	if game then
		game:textinput(text)
	end
end

function love.focus(f)
	if not f then
		Input.focus_lost()
	end
end

function love.joystickadded(joystick)
	Input.joystick_added(joystick)
end

function love.joystickremoved(joystick)
	Input.joystick_removed(joystick)
end

function love.gamepadpressed(joystick, button)
	Input.gamepadpressed(joystick, button)
end

function love.gamepadreleased(joystick, button)
	Input.gamepadreleased(joystick, button)
end

function love.joystickpressed(joystick, button)
	Input.gamepadpressed(joystick, button)
end

function love.joystickreleased(joystick, button)
	Input.gamepadreleased(joystick, button)
end

function love.quit()
	if Save.loaded then
		Save.save()
	end
	return false
end

return App
