-- Screen effects: shake, flashes, hit stop, slow motion, weather layers,
-- vignette and the scene transition wipes.

local Input = require("core.input")
local Save = require("core.save")

local Effects = {}

local WIDTH = 1280
local HEIGHT = 720

Effects.trauma = 0
Effects.shake_time = 0
Effects.shake_peak = 0
Effects.shake_x = 0
Effects.shake_y = 0
Effects.flashes = {}
Effects.hitstop_time = 0
Effects.slowmo_time = 0
Effects.slowmo_scale = 1
Effects.weather_kind = "none"
Effects.weather_particles = {}
Effects.weather_time = 0
Effects.damage_alpha = 0
Effects.vignette_image = nil
Effects.vignette_strength = 0.35
Effects.time = 0

function Effects.init()
	local size = 48
	local data = love.image.newImageData(size, size)
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			local nx = (x + 0.5) / size * 2 - 1
			local ny = (y + 0.5) / size * 2 - 1
			local dist = math.sqrt(nx * nx + ny * ny)
			local alpha = math.max(0, math.min(1, (dist - 0.55) / 0.75))
			data:setPixel(x, y, 0, 0, 0, alpha)
		end
	end
	Effects.vignette_image = love.graphics.newImage(data)
	Effects.vignette_image:setFilter("linear", "linear")
	local w, h = love.graphics.getDimensions()
	if w and h and w > 0 then
		WIDTH, HEIGHT = w, h
	end
end

function Effects.reset()
	Effects.trauma = 0
	Effects.flashes = {}
	Effects.hitstop_time = 0
	Effects.slowmo_time = 0
	Effects.slowmo_scale = 1
	Effects.damage_alpha = 0
	Effects.weather_particles = {}
end

function Effects.shake(amount, duration)
	if not Save.get_option("screen_shake") then
		return
	end
	Effects.shake_peak = math.max(Effects.shake_peak, amount or 6)
	Effects.shake_time = math.max(Effects.shake_time, duration or 0.25)
	Effects.trauma = math.min(1, Effects.trauma + (amount or 6) / 20)
end

function Effects.flash(color, alpha, duration)
	if not Save.get_option("screen_flash") then
		return
	end
	table.insert(Effects.flashes, {
		color = color or {1, 1, 1},
		alpha = alpha or 0.5,
		duration = duration or 0.25,
		time = 0,
	})
end

function Effects.hitstop(duration)
	Effects.hitstop_time = math.max(Effects.hitstop_time, duration or 0.06)
end

function Effects.slowmo(scale, duration)
	Effects.slowmo_scale = scale or 0.4
	Effects.slowmo_time = math.max(Effects.slowmo_time, duration or 0.6)
end

function Effects.is_hitstop()
	return Effects.hitstop_time > 0
end

function Effects.time_scale()
	if Effects.slowmo_time > 0 then
		return Effects.slowmo_scale
	end
	return 1
end

function Effects.damage_flash()
	Effects.damage_alpha = 0.75
end

function Effects.get_shake()
	return Effects.shake_x, Effects.shake_y
end

function Effects.update(dt)
	Effects.time = Effects.time + dt
	if Effects.hitstop_time > 0 then
		Effects.hitstop_time = math.max(0, Effects.hitstop_time - dt)
	end
	if Effects.slowmo_time > 0 then
		Effects.slowmo_time = math.max(0, Effects.slowmo_time - dt)
	end
	if Effects.shake_time > 0 then
		Effects.shake_time = math.max(0, Effects.shake_time - dt)
		local power = Effects.shake_peak * (Effects.shake_time > 0 and math.min(1, Effects.shake_time * 4) or 0)
		Effects.shake_x = (love.math.random() * 2 - 1) * power
		Effects.shake_y = (love.math.random() * 2 - 1) * power * 0.7
	else
		Effects.shake_peak = 0
		Effects.shake_x = 0
		Effects.shake_y = 0
	end
	Effects.trauma = math.max(0, Effects.trauma - dt * 2)
	for i = #Effects.flashes, 1, -1 do
		local flash = Effects.flashes[i]
		flash.time = flash.time + dt
		if flash.time >= flash.duration then
			table.remove(Effects.flashes, i)
		end
	end
	Effects.damage_alpha = math.max(0, Effects.damage_alpha - dt * 2.2)
	Effects.update_weather(dt)
end

function Effects.draw_flashes()
	for _, flash in ipairs(Effects.flashes) do
		local t = 1 - flash.time / flash.duration
		love.graphics.setColor(flash.color[1], flash.color[2], flash.color[3], flash.alpha * t)
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Effects.draw_vignette(strength)
	if not Effects.vignette_image then
		return
	end
	local w, h = love.graphics.getDimensions()
	love.graphics.setColor(0, 0, 0, strength or Effects.vignette_strength)
	love.graphics.draw(Effects.vignette_image, 0, 0, 0, w / 48, h / 48)
	love.graphics.setColor(1, 1, 1, 1)
end

function Effects.draw_damage()
	if Effects.damage_alpha <= 0.01 or not Effects.vignette_image then
		return
	end
	local w, h = love.graphics.getDimensions()
	love.graphics.setColor(0.9, 0.1, 0.12, Effects.damage_alpha * 0.85)
	love.graphics.draw(Effects.vignette_image, 0, 0, 0, w / 48, h / 48)
	love.graphics.setColor(1, 1, 1, 1)
end

function Effects.draw_overlay()
	Effects.draw_damage()
	Effects.draw_flashes()
end

-- Weather --------------------------------------------------------------------

local weather_settings = {
	snow = {count = 90, speed = 55, drift = 28, size = 3, color = {0.95, 0.97, 1, 0.85}, shape = "circle"},
	rain = {count = 140, speed = 520, drift = -90, size = 10, color = {0.65, 0.82, 1, 0.55}, shape = "line"},
	embers = {count = 70, speed = -70, drift = 24, size = 3.5, color = {1, 0.55, 0.2, 0.9}, shape = "glow"},
	leaves = {count = 36, speed = 46, drift = 42, size = 7, color = {0.56, 0.82, 0.42, 0.85}, shape = "leaf"},
	bubbles = {count = 40, speed = -42, drift = 12, size = 5, color = {0.65, 0.9, 1, 0.5}, shape = "ring"},
	sparks = {count = 55, speed = 30, drift = 18, size = 3, color = {1, 0.9, 0.6, 0.8}, shape = "glow"},
	petals = {count = 44, speed = 52, drift = 30, size = 6, color = {1, 0.75, 0.85, 0.85}, shape = "leaf"},
	ash = {count = 60, speed = 36, drift = 20, size = 4, color = {0.72, 0.7, 0.68, 0.6}, shape = "circle"},
}

function Effects.set_weather(kind, tint)
	if Effects.weather_kind == (kind or "none") then
		return
	end
	Effects.weather_kind = kind or "none"
	Effects.weather_particles = {}
	Effects.weather_time = 0
	if kind == "fog" then
		return
	end
	local settings = weather_settings[kind]
	if not settings or not Save.get_option("weather") then
		return
	end
	for i = 1, settings.count do
		table.insert(Effects.weather_particles, {
			x = love.math.random(0, WIDTH),
			y = love.math.random(0, HEIGHT),
			phase = love.math.random() * 6.28,
			speed = settings.speed * (0.7 + love.math.random() * 0.6),
			size = settings.size * (0.7 + love.math.random() * 0.6),
			drift = settings.drift,
		})
	end
end

function Effects.update_weather(dt)
	local settings = weather_settings[Effects.weather_kind]
	if not settings then
		return
	end
	Effects.weather_time = Effects.weather_time + dt
	for i, p in ipairs(Effects.weather_particles) do
		p.y = p.y + p.speed * dt
		p.x = p.x + (p.drift + math.sin(Effects.weather_time * 1.3 + p.phase) * 26) * dt
		if p.y > HEIGHT + 20 then
			p.y = -20
			p.x = love.math.random(0, WIDTH)
		elseif p.y < -20 then
			p.y = HEIGHT + 20
			p.x = love.math.random(0, WIDTH)
		end
		if p.x > WIDTH + 20 then
			p.x = -20
		elseif p.x < -20 then
			p.x = WIDTH + 20
		end
	end
end

function Effects.draw_weather()
	if Effects.weather_kind == "fog" then
		local t = Effects.time
		for i = 0, 3 do
			local y = 380 + i * 90 + math.sin(t * 0.3 + i) * 20
			local alpha = 0.10 + 0.03 * math.sin(t * 0.4 + i)
			love.graphics.setColor(0.78, 0.84, 0.86, alpha)
			love.graphics.ellipse("fill", 300 + ((t * (12 + i * 4)) % (WIDTH + 500)) - 250, y, 420, 70)
			love.graphics.ellipse("fill", WIDTH - 200 - ((t * (9 + i * 3)) % (WIDTH + 500)) + 250, y + 30, 380, 60)
		end
		love.graphics.setColor(1, 1, 1, 1)
		return
	end
	local settings = weather_settings[Effects.weather_kind]
	if not settings or #Effects.weather_particles == 0 then
		return
	end
	local c = settings.color
	love.graphics.setColor(c[1], c[2], c[3], c[4])
	for _, p in ipairs(Effects.weather_particles) do
		if settings.shape == "circle" then
			love.graphics.circle("fill", p.x, p.y, p.size)
		elseif settings.shape == "line" then
			love.graphics.setLineWidth(1.5)
			love.graphics.line(p.x, p.y, p.x + 3, p.y + p.size)
		elseif settings.shape == "ring" then
			love.graphics.setLineWidth(1.5)
			love.graphics.circle("line", p.x, p.y, p.size)
		elseif settings.shape == "glow" then
			love.graphics.setBlendMode("add")
			love.graphics.circle("fill", p.x, p.y, p.size)
			love.graphics.setBlendMode("alpha")
			love.graphics.setColor(c[1], c[2], c[3], c[4])
		elseif settings.shape == "leaf" then
			love.graphics.push()
			love.graphics.translate(p.x, p.y)
			love.graphics.rotate(Effects.weather_time * 1.5 + p.phase)
			love.graphics.ellipse("fill", 0, 0, p.size, p.size * 0.5)
			love.graphics.pop()
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- Scene transitions ----------------------------------------------------------

local Transition = {}
Transition.__index = Transition

-- style: "circle" (original), "fade", "bars", "iris"
function Transition.new(callback, style, speed)
	local self = setmetatable({}, Transition)
	self.callback = callback
	self.style = style or "circle"
	self.speed = speed or 2.6
	self.active = true
	self.phase = "close"
	self.t = 0
	self.switched = false
	self.w, self.h = WIDTH, HEIGHT
	self.radius = math.sqrt((WIDTH / 2) ^ 2 + (HEIGHT / 2) ^ 2)
	self.border_width = 0
	self.direction = 1
	self.threshold = self.radius + 100
	return self
end

function Transition:update(dt)
	if not self.active then
		return
	end
	if self.style == "circle" then
		self.border_width = self.border_width + 1000 * dt * self.direction
		if self.border_width >= self.threshold and self.phase == "close" then
			self.direction = -1
			self.phase = "open"
			if not self.switched then
				self.switched = true
				self.callback()
			end
		end
		if self.border_width < 0 then
			self.active = false
			self.border_width = 0
		end
		return
	end
	local half = 1 / self.speed
	self.t = self.t + dt
	if self.phase == "close" and self.t >= half then
		self.phase = "open"
		if not self.switched then
			self.switched = true
			self.callback()
		end
	end
	if self.phase == "open" and self.t >= half * 2 then
		self.active = false
	end
end

function Transition:draw()
	if not self.active then
		return
	end
	local progress
	if self.style == "circle" then
		progress = math.min(1, self.border_width / self.threshold)
		local hole = math.max(self.radius - self.border_width, 0)
		love.graphics.stencil(function()
			love.graphics.circle("fill", WIDTH / 2, HEIGHT / 2, hole)
		end, "replace", 1)
		love.graphics.setStencilTest("equal", 0)
		love.graphics.setColor(0, 0, 0, 1)
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
		love.graphics.setStencilTest()
		love.graphics.setColor(1, 1, 1, 1)
		return
	end
	local half = 1 / self.speed
	if self.phase == "close" then
		progress = math.min(1, self.t / half)
	else
		progress = math.max(0, 1 - (self.t - half) / half)
	end
	love.graphics.setColor(0, 0, 0, 1)
	if self.style == "fade" then
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT * progress)
	elseif self.style == "iris" then
		local radius = progress * self.radius
		love.graphics.stencil(function()
			love.graphics.circle("fill", WIDTH / 2, HEIGHT / 2, radius)
		end, "replace", 1)
		love.graphics.setStencilTest("equal", 0)
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
		love.graphics.setStencilTest()
	elseif self.style == "bars" then
		local bar = WIDTH / 2 * progress
		love.graphics.rectangle("fill", 0, 0, bar, HEIGHT)
		love.graphics.rectangle("fill", WIDTH - bar, 0, bar, HEIGHT)
	elseif self.style == "slide" then
		love.graphics.rectangle("fill", WIDTH * (1 - progress), 0, WIDTH, HEIGHT)
	else
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT * progress)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

Effects.Transition = Transition

return Effects
