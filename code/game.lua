-- The program start: the window, the assets, the scene switch and the round wipe.

local settings = require("settings")
local support = require("support")
local Editor = require("editor")
local Level = require("level")

local WIDTH = settings.WINDOW_WIDTH
local HEIGHT = settings.WINDOW_HEIGHT

local Transition = {}
Transition.__index = Transition

function Transition.new(toggle)
	local self = setmetatable({}, Transition)
	self.toggle = toggle
	self.active = false
	self.border_width = 0
	self.direction = 1
	self.center = {x = WIDTH / 2, y = HEIGHT / 2}
	self.radius = math.sqrt((WIDTH / 2) ^ 2 + (HEIGHT / 2) ^ 2)
	self.threshold = self.radius + 100
	return self
end

function Transition:update(dt)
	if not self.active then
		return
	end
	self.border_width = self.border_width + 1000 * dt * self.direction

	if self.border_width >= self.threshold then
		self.direction = -1
		self.toggle()
	end

	if self.border_width < 0 then
		self.active = false
		self.border_width = 0
		self.direction = 1
	end
end

function Transition:draw()
	if not self.active then
		return
	end
	-- The hole shrinks to zero, so the screen goes black from the edge in.
	local hole = math.max(self.radius - self.border_width, 0)
	love.graphics.stencil(function()
		love.graphics.circle("fill", self.center.x, self.center.y, hole)
	end, "replace", 1)
	love.graphics.setStencilTest("equal", 0)
	love.graphics.setColor(0, 0, 0, 1)
	love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
	love.graphics.setStencilTest()
end

local Main = {}
Main.__index = Main

function Main.new()
	local self = setmetatable({}, Main)
	self:imports()

	self.editor_active = true
	self.transition = Transition.new(function() self:toggle() end)
	self.editor = Editor.new(self.land_tiles, function(grid) self:switch(grid) end)

	self.paused = false
	self.show_fps = false
	self.fullscreen = false
	self.font = love.graphics.newFont(28)

	-- A browser does not always allow a custom mouse cursor.
	if not love.mouse.isCursorSupported or love.mouse.isCursorSupported() then
		pcall(function()
			local cursor_image = love.image.newImageData("graphics/cursors/mouse.png")
			love.mouse.setCursor(love.mouse.newCursor(cursor_image, 0, 0))
		end)
	end

	return self
end

function Main:imports()
	self.land_tiles = support.import_folder_dict("graphics/terrain/land")
	self.water_bottom = support.load_image("graphics/terrain/water/water_bottom.png")
	self.water_top_animation = support.import_folder("graphics/terrain/water/animation")

	self.gold = support.import_folder("graphics/items/gold")
	self.silver = support.import_folder("graphics/items/silver")
	self.diamond = support.import_folder("graphics/items/diamond")
	self.particle = support.import_folder("graphics/items/particle")

	self.palms = {}
	for _, folder in ipairs(support.folder_names("graphics/terrain/palm")) do
		self.palms[folder] = support.import_folder("graphics/terrain/palm/" .. folder)
	end

	self.spikes = support.load_image("graphics/enemies/spikes/spikes.png")

	self.tooth = {}
	for _, folder in ipairs(support.folder_names("graphics/enemies/tooth")) do
		self.tooth[folder] = support.import_folder("graphics/enemies/tooth/" .. folder)
	end

	self.shell = {}
	for _, folder in ipairs(support.folder_names("graphics/enemies/shell_left")) do
		self.shell[folder] = support.import_folder("graphics/enemies/shell_left/" .. folder)
	end

	self.pearl = support.load_image("graphics/enemies/pearl/pearl.png")

	self.player_graphics = {}
	for _, folder in ipairs(support.folder_names("graphics/player")) do
		self.player_graphics[folder] = support.import_folder("graphics/player/" .. folder)
	end

	self.clouds = support.import_folder("graphics/clouds")

	self.level_sounds = {
		coin = love.audio.newSource("audio/coin.wav", "static"),
		hit = love.audio.newSource("audio/hit.wav", "static"),
		jump = love.audio.newSource("audio/jump.wav", "static"),
		music = love.audio.newSource("audio/SuperHero.ogg", "stream"),
	}
	self.level_sounds.music:setLooping(true)

	self.assets = {
		land = self.land_tiles,
		water_bottom = self.water_bottom,
		water_top = self.water_top_animation,
		gold = self.gold,
		silver = self.silver,
		diamond = self.diamond,
		particle = self.particle,
		palms = self.palms,
		spikes = self.spikes,
		tooth = self.tooth,
		shell = self.shell,
		player = self.player_graphics,
		pearl = self.pearl,
		clouds = self.clouds,
	}
end

function Main:toggle()
	self.editor_active = not self.editor_active
	if self.editor_active then
		self.editor.editor_music:play()
	end
end

function Main:switch(grid)
	self.transition.active = true
	if grid then
		self.level = Level.new(grid, function() self:switch() end, self.assets, self.level_sounds)
	end
end

function Main:toggle_display_mode()
	self.fullscreen = not self.fullscreen
	-- A browser can refuse fullscreen. Then the window stays as it is.
	local ok = pcall(love.window.setFullscreen, self.fullscreen, "desktop")
	if not ok then
		self.fullscreen = not self.fullscreen
	end
end

function Main:update(dt)
	self.transition:update(dt)

	if self.paused then
		return
	end

	if self.editor_active then
		self.editor:update(dt)
	else
		self.level:update(dt)
	end
end

function Main:draw_pause()
	love.graphics.setColor(0, 0, 0, 130 / 255)
	love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setFont(self.font)
	local text = "PAUSED - press P to continue"
	local font = love.graphics.getFont()
	love.graphics.print(text, (WIDTH - font:getWidth(text)) / 2, (HEIGHT - font:getHeight()) / 2)
end

function Main:draw_fps()
	if not self.show_fps then
		return
	end
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setFont(self.font)
	love.graphics.print("FPS: " .. love.timer.getFPS(), 10, 10)
end

function Main:draw()
	love.graphics.setColor(1, 1, 1, 1)
	if self.editor_active then
		self.editor:draw()
	else
		self.level:draw()
	end
	self.transition:draw()
	if self.paused then
		self:draw_pause()
	end
	self:draw_fps()
end

function Main:keypressed(key)
	if key == "p" then
		self.paused = not self.paused
	elseif key == "f3" then
		self.show_fps = not self.show_fps
	elseif key == "f11" then
		self:toggle_display_mode()
	elseif self.paused then
		return
	elseif self.editor_active then
		self.editor:keypressed(key)
	else
		self.level:keypressed(key)
	end
end

function Main:mousepressed(x, y, button)
	if not self.paused and self.editor_active then
		self.editor:mousepressed(x, y, button)
	end
end

function Main:mousereleased(x, y, button)
	if not self.paused and self.editor_active then
		self.editor:mousereleased(button)
	end
end

function Main:wheelmoved(dy)
	if not self.paused and self.editor_active then
		self.editor:wheelmoved(dy)
	end
end

local game

function love.load()
	love.graphics.setDefaultFilter("nearest", "nearest")
	game = Main.new()
end

function love.update(dt)
	game:update(math.min(dt, 1 / 30))
end

function love.draw()
	game:draw()
end

function love.keypressed(key)
	game:keypressed(key)
end

function love.mousepressed(x, y, button)
	game:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
	game:mousereleased(x, y, button)
end

function love.wheelmoved(dx, dy)
	game:wheelmoved(dy)
end
