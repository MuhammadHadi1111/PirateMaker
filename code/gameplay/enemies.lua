-- Enemies. Every kind is described by a definition table with its size,
-- score, stomp rule, update and draw function. One Enemy class runs them all.

local settings = require("settings")
local support = require("support")
local Audio = require("core.audio")
local Assets = require("core.assets")

local TILE = settings.TILE_SIZE
local Enemies = {}
local Enemy = {}
Enemy.__index = Enemy

local function rnd(low, high)
	return low + love.math.random() * (high - low)
end

local function draw_eyes(cx, cy, gap, size, look_x, pupil_color)
	pupil_color = pupil_color or {0.08, 0.08, 0.12}
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.circle("fill", cx - gap, cy, size)
	love.graphics.circle("fill", cx + gap, cy, size)
	love.graphics.setColor(pupil_color[1], pupil_color[2], pupil_color[3], 1)
	local lx = look_x or 0
	love.graphics.circle("fill", cx - gap + lx, cy, size * 0.52)
	love.graphics.circle("fill", cx + gap + lx, cy, size * 0.52)
end

local function flash_color(self, base)
	if self.hurt_flash > 0 then
		local k = math.min(1, self.hurt_flash * 6)
		return {base[1] + (1 - base[1]) * k, base[2] + (1 - base[2]) * k, base[3] + (1 - base[3]) * k, 1}
	end
	return {base[1], base[2], base[3], 1}
end

-- Basic walking body with gravity, wall turns and optional ledge turns. ------
local function walker_step(self, dt, speed, turn_edges)
	local world = self.world
	self.vy = self.vy + 1700 * dt
	if self.vy > 900 then
		self.vy = 900
	end
	self.vx = self.dir * speed
	self.x = self.x + self.vx * dt
	local probe_x = self.dir > 0 and (self.x + self.w + 1) or (self.x - 1)
	local mid_y = self.y + self.h * 0.45
	if world:solid_at(probe_x, mid_y) or world:solid_at(probe_x, self.y + self.h - 6) then
		self.dir = -self.dir
		self.vx = 0
		self.x = self.x - self.dir * 0 + 0
	end
	local prev_bottom = self.y + self.h
	self.y = self.y + self.vy * dt
	self.grounded = false
	if self.vy >= 0 then
		if world:solid_at(self.x + 4, self.y + self.h) or world:solid_at(self.x + self.w - 4, self.y + self.h) then
			local row = math.floor((self.y + self.h) / TILE) + 1
			local top = (row - 1) * TILE
			if top < self.y + self.h and prev_bottom <= top + 24 then
				self.y = top - self.h
				self.vy = 0
				self.grounded = true
			end
		end
	else
		local head_y = self.y
		if world:solid_at(self.x + 4, head_y) or world:solid_at(self.x + self.w - 4, head_y) then
			self.vy = 0
		end
	end
	if turn_edges and self.grounded then
		local ahead_x = self.dir > 0 and (self.x + self.w + 6) or (self.x - 6)
		local foot_y = self.y + self.h + 6
		if not world:solid_at(ahead_x, foot_y) then
			self.dir = -self.dir
		end
	end
end

-- Definitions ---------------------------------------------------------------

Enemies.defs = {}

Enemies.defs.tooth = {
	w = 46, h = 44, score = 100, stompable = true, name = "Tooth",
	init = function(self)
		self.dir = love.math.random(2) == 1 and 1 or -1
	end,
	update = function(self, dt)
		walker_step(self, dt, 92, true)
	end,
	draw = function(self)
		local frames = Assets.get("tooth")
		local list = frames["run_" .. (self.dir < 0 and "left" or "right")] or frames.idle
		local image = list[math.floor(self.t * 8) % #list + 1]
		local w, h = image:getDimensions()
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(image, self.x + self.w / 2 - w / 2, self.y + self.h - h + 2)
	end,
}

local function make_shell(orientation)
	return {
		w = 52, h = 46, score = 200, stompable = false, name = "Pearl Shell",
		init = function(self)
			self.orientation = orientation
			self.fire_timer = rnd(0.4, 1.6)
			self.attacking = 0
			self.fired = false
		end,
		update = function(self, dt)
			local player = self.world.player
			self.fire_timer = self.fire_timer - dt
			if self.attacking > 0 then
				self.attacking = self.attacking - dt
				if self.attacking < 0.26 and not self.fired then
					self.fired = true
					local dir = self.orientation == "left" and -1 or 1
					self.world:spawn_projectile("pearl", self.x + self.w / 2 + dir * 26, self.y + 20, {
						vx = dir * 210, vy = 0,
					})
					Audio.play("shoot", {volume = 0.45, random_pitch = 0.1})
				end
			end
			if player and not player.dead and self.fire_timer <= 0 then
				local px, py = player:get_center()
				local cx, cy = self.x + self.w / 2, self.y + self.h / 2
				local dx = px - cx
				local direction_ok = (self.orientation == "left" and dx < 0) or (self.orientation == "right" and dx > 0)
				if direction_ok and math.abs(dx) < 520 and math.abs(py - cy) < 260 then
					self.attacking = 0.52
					self.fired = false
					self.fire_timer = 2.2
				elseif math.abs(dx) > 700 then
					self.fire_timer = 0.3
				end
			end
		end,
		draw = function(self)
			local shell = Assets.get("shell")
			local list = shell[self.attacking > 0 and "attack" or "idle"] or shell.idle
			local index = 1
			if self.attacking > 0 then
				index = math.min(#list, math.floor((0.52 - self.attacking) / 0.52 * #list) + 1)
			end
			local image = list[index] or list[1]
			local w, h = image:getDimensions()
			love.graphics.setColor(1, 1, 1, 1)
			if self.orientation == "right" then
				love.graphics.draw(image, self.x + self.w / 2 + w / 2, self.y + self.h - h + 2, 0, -1, 1)
			else
				love.graphics.draw(image, self.x + self.w / 2 - w / 2, self.y + self.h - h + 2)
			end
		end,
	}
end
Enemies.defs.shell_left = make_shell("left")
Enemies.defs.shell_right = make_shell("right")

Enemies.defs.crab = {
	w = 54, h = 36, score = 150, stompable = true, name = "Charger Crab",
	init = function(self)
		self.dir = love.math.random(2) == 1 and 1 or -1
		self.state = "walk"
		self.state_t = 0
		self.charge_dir = self.dir
	end,
	update = function(self, dt)
		local player = self.world.player
		self.state_t = self.state_t - dt
		local speed = 66
		if self.state == "walk" then
			if player and not player.dead then
				local px, py = player:get_center()
				local cx, cy = self.x + self.w / 2, self.y + self.h / 2
				if math.abs(px - cx) < 320 and math.abs(py - cy) < 90 then
					self.charge_dir = px >= cx and 1 or -1
					self.dir = self.charge_dir
					self.state = "wind"
					self.state_t = 0.42
					Audio.play("warning", {volume = 0.3, pitch = 1.4})
				end
			end
		elseif self.state == "wind" then
			speed = 0
			if self.state_t <= 0 then
				self.state = "charge"
				self.state_t = 0.95
				self.dir = self.charge_dir
				self.world:emit("dust", self.x + self.w / 2, self.y + self.h, {count = 6})
			end
		elseif self.state == "charge" then
			speed = 255
			if self.state_t <= 0 then
				self.state = "rest"
				self.state_t = 0.65
			end
		elseif self.state == "rest" then
			speed = 0
			if self.state_t <= 0 then
				self.state = "walk"
				self.dir = love.math.random(2) == 1 and 1 or -1
			end
		end
		if self.state == "charge" then
			local probe_x = self.dir > 0 and (self.x + self.w + 2) or (self.x - 2)
			if self.world:solid_at(probe_x, self.y + self.h - 10) then
				self.state = "rest"
				self.state_t = 0.7
				speed = 0
				self.world:emit("dust", probe_x, self.y + self.h - 8, {count = 6})
			end
		end
		walker_step(self, dt, speed, self.state == "walk")
		self.vx = self.dir * speed
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local body = flash_color(self, self.state == "charge" and {0.95, 0.25, 0.2} or (self.state == "wind" and {1.0, 0.6, 0.3} or {0.92, 0.42, 0.3}))
		love.graphics.setColor(body)
		love.graphics.ellipse("fill", cx, cy + 3, 24, 15)
		-- legs
		love.graphics.setColor(body[1] * 0.7, body[2] * 0.7, body[3] * 0.7, 1)
		for i = -1, 1 do
			local swing = math.sin(self.t * 12 + i * 2) * 4
			love.graphics.rectangle("fill", cx + i * 12 - 2 + swing, cy + 12, 4, 8, 2, 2)
		end
		-- claws
		local raise = self.state == "wind" and -8 or 0
		local lx = cx - 28 + (self.dir < 0 and -4 or 0)
		local rx = cx + 28 + (self.dir > 0 and 4 or 0)
		love.graphics.setColor(body[1], body[2] * 0.9, body[3] * 0.9, 1)
		love.graphics.circle("fill", lx, cy - 2 + raise, 9)
		love.graphics.circle("fill", rx, cy - 2 + raise, 9)
		love.graphics.setColor(0.3, 0.1, 0.1, 1)
		love.graphics.polygon("fill", lx - 9, cy - 8 + raise, lx - 2, cy - 2 + raise, lx - 9, cy + 2 + raise)
		love.graphics.polygon("fill", rx + 9, cy - 8 + raise, rx + 2, cy - 2 + raise, rx + 9, cy + 2 + raise)
		draw_eyes(cx, cy - 6, 7, 5, self.dir * 2)
	end,
}

Enemies.defs.slime = {
	w = 44, h = 38, score = 120, stompable = true, name = "Bog Slime",
	init = function(self)
		self.vy = 0
		self.hop_timer = rnd(0.5, 1.3)
		self.squash = 1
	end,
	update = function(self, dt)
		local world = self.world
		local player = world.player
		self.vy = self.vy + 1700 * dt
		self.y = self.y + self.vy * dt
		local prev_bottom = self.y + self.h
		self.grounded = false
		if self.vy >= 0 then
			if world:solid_at(self.x + 4, self.y + self.h) or world:solid_at(self.x + self.w - 4, self.y + self.h) then
				local row = math.floor((self.y + self.h) / TILE) + 1
				local top = (row - 1) * TILE
				if prev_bottom <= top + 30 then
					self.y = top - self.h
					self.vy = 0
					self.grounded = true
				end
			end
		end
		self.x = self.x + self.vx * dt
		if world:rect_solid(self.x, self.y + 6, self.w, self.h - 10) then
			self.x = self.x - self.vx * dt
			self.vx = -self.vx * 0.5
		end
		if self.grounded then
			self.vx = support.approach(self.vx, 0, 600 * dt)
			self.squash = support.approach(self.squash, 0.72, dt * 4)
			self.hop_timer = self.hop_timer - dt
			if self.hop_timer <= 0 then
				self.hop_timer = rnd(1.0, 1.5)
				local dir = 1
				if player and not player.dead then
					dir = player.x + player.w / 2 >= self.x + self.w / 2 and 1 or -1
				else
					dir = love.math.random(2) == 1 and 1 or -1
				end
				self.vx = dir * rnd(110, 170)
				self.vy = -520
				self.squash = 1.35
				world:emit("dust", self.x + self.w / 2, self.y + self.h, {count = 4, color = {0.6, 0.85, 0.5, 0.7}})
			end
		else
			self.squash = support.approach(self.squash, 1.25, dt * 3)
		end
	end,
	draw = function(self)
		local cx = self.x + self.w / 2
		local bottom = self.y + self.h
		local sy = self.squash
		local sx = 2 - sy
		local color = flash_color(self, {0.5, 0.82, 0.38})
		love.graphics.setColor(color)
		love.graphics.ellipse("fill", cx, bottom - 19 * sy, 22 * sx, 19 * sy)
		love.graphics.setColor(0.7, 0.95, 0.55, 0.75)
		love.graphics.ellipse("fill", cx - 7, bottom - 26 * sy, 7 * sx, 5 * sy)
		draw_eyes(cx, bottom - 22 * sy, 8 * sx, 5 * sx, self.vx > 20 and 2 or (self.vx < -20 and -2 or 0))
		love.graphics.setColor(0.2, 0.4, 0.2, 0.8)
		love.graphics.arc("line", "open", cx, bottom - 14 * sy, 6 * sx, 0.2, math.pi - 0.2)
	end,
}

Enemies.defs.squid = {
	w = 42, h = 46, score = 150, stompable = true, name = "Sky Squid",
	init = function(self)
		self.home_y = self.y
		self.state = "hover"
		self.leap_timer = rnd(0.8, 1.6)
		self.vy = 0
		self.vx = 0
	end,
	update = function(self, dt)
		local player = self.world.player
		if self.state == "hover" then
			self.y = self.home_y + math.sin(self.t * 2.4) * 8
			self.vx = 0
			self.vy = 0
			self.leap_timer = self.leap_timer - dt
			if self.leap_timer <= 0 then
				self.leap_timer = rnd(1.4, 2.1)
				self.state = "leap"
				self.vy = -430
				local dir = 0
				if player and not player.dead then
					dir = player.x + player.w / 2 >= self.x + self.w / 2 and 1 or -1
				end
				self.vx = dir * rnd(70, 120)
				self.world:emit("bubble", self.x + self.w / 2, self.y + self.h, {})
			end
		else
			self.vy = self.vy + 950 * dt
			self.x = self.x + self.vx * dt
			self.y = self.y + self.vy * dt
			if self.world:rect_solid(self.x, self.y, self.w, self.h) then
				self.x = self.x - self.vx * dt
				self.vx = -self.vx
			end
			if self.y >= self.home_y and self.vy > 0 then
				local home_x = self.x
				self.y = self.home_y
				self.vy = 0
				self.vx = 0
				self.state = "hover"
			end
		end
		self.x = math.max(TILE, math.min(self.world.width - TILE - self.w, self.x))
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local body = flash_color(self, {0.72, 0.5, 0.88})
		-- tentacles
		love.graphics.setColor(body[1] * 0.8, body[2] * 0.8, body[3] * 0.9, 1)
		for i = -2, 2 do
			local wave = math.sin(self.t * 8 + i) * 5
			love.graphics.setLineWidth(4)
			love.graphics.line(cx + i * 7, cy + 10, cx + i * 8 + wave, cy + 24)
		end
		love.graphics.setLineWidth(1)
		love.graphics.setColor(body)
		love.graphics.ellipse("fill", cx, cy - 4, 18, 18)
		love.graphics.setColor(0.9, 0.75, 1, 0.6)
		love.graphics.ellipse("fill", cx - 6, cy - 11, 6, 4)
		draw_eyes(cx, cy - 2, 8, 5, self.vx > 0 and 2 or (self.vx < 0 and -2 or 0))
	end,
}

Enemies.defs.gull = {
	w = 46, h = 28, score = 120, stompable = true, name = "Reef Gull",
	init = function(self)
		self.home_y = self.y - 70
		self.y = self.home_y
		self.base_x = self.x
		self.dir = -1
	end,
	update = function(self, dt)
		self.y = self.home_y + math.sin(self.t * 3) * 18
		self.x = self.x + self.dir * 115 * dt
		local probe_x = self.dir > 0 and (self.x + self.w + 2) or (self.x - 2)
		if self.world:solid_at(probe_x, self.y + self.h / 2) then
			self.dir = -self.dir
		end
		if self.x < self.base_x - 300 then
			self.dir = 1
		elseif self.x > self.base_x + 300 then
			self.dir = -1
		end
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local flap = math.sin(self.t * 11) * 10
		love.graphics.setColor(0.96, 0.96, 0.98, 1)
		love.graphics.polygon("fill", cx - 2, cy, cx - 26, cy - 8 - flap, cx - 6, cy + 6)
		love.graphics.polygon("fill", cx + 6, cy, cx - 12, cy - 12 - flap * 0.6, cx + 12, cy + 5)
		love.graphics.ellipse("fill", cx, cy, 16, 10)
		love.graphics.setColor(0.96, 0.96, 0.98, 1)
		love.graphics.circle("fill", cx + self.dir * 12, cy - 5, 8)
		love.graphics.setColor(1, 0.65, 0.2, 1)
		love.graphics.polygon("fill", cx + self.dir * 19, cy - 6, cx + self.dir * 29, cy - 3, cx + self.dir * 19, cy - 1)
		draw_eyes(cx + self.dir * 12, cy - 6, 3, 2.6, self.dir)
	end,
}

Enemies.defs.jelly = {
	w = 40, h = 52, score = 150, stompable = false, invincible = true, name = "Spark Jelly",
	init = function(self)
		self.home_y = self.y - 30
		self.y = self.home_y
		self.home_x = self.x
	end,
	update = function(self, dt)
		local player = self.world.player
		self.y = self.home_y + math.sin(self.t * 1.9) * 34
		local target_x = self.home_x
		if player and not player.dead then
			local px = player.x + player.w / 2
			local dx = px - self.home_x
			if math.abs(dx) < 150 then
				target_x = self.home_x + support.clamp(dx, -80, 80)
			end
		end
		self.x = self.x + (target_x - self.x) * math.min(1, dt * 1.5)
	end,
	draw = function(self)
		local cx = self.x + self.w / 2
		local cy = self.y + self.h / 2
		local pulse = 1 + math.sin(self.t * 5) * 0.08
		love.graphics.setBlendMode("add")
		love.graphics.setColor(0.6, 0.45, 1, 0.22)
		love.graphics.circle("fill", cx, cy, 28 * pulse)
		love.graphics.setBlendMode("alpha")
		love.graphics.setColor(0.72, 0.6, 1, 0.85)
		love.graphics.arc("fill", cx, cy - 2, 19 * pulse, math.pi, math.pi * 2)
		love.graphics.setColor(0.9, 0.85, 1, 0.7)
		love.graphics.arc("line", "open", cx, cy - 2, 19 * pulse, math.pi, math.pi * 2)
		love.graphics.setColor(0.72, 0.6, 1, 0.8)
		love.graphics.setLineWidth(3)
		for i = -1, 1 do
			local wave = math.sin(self.t * 6 + i * 1.4) * 6
			love.graphics.line(cx + i * 9, cy + 2, cx + i * 9 + wave, cy + 22)
		end
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.92, 0.8, 0.5, 0.9)
		love.graphics.circle("fill", cx - 5, cy - 8, 2.6)
		love.graphics.circle("fill", cx + 5, cy - 8, 2.6)
	end,
}

Enemies.defs.bat = {
	w = 40, h = 28, score = 130, stompable = true, name = "Cave Bat",
	init = function(self)
		self.home_x = self.x
		self.home_y = self.y - 90
		self.y = self.home_y
		self.state = "hang"
		self.vx, self.vy = 0, 0
		self.state_t = 0
	end,
	update = function(self, dt)
		local player = self.world.player
		if self.state == "hang" then
			self.y = self.home_y + math.sin(self.t * 2.5) * 4
			if player and not player.dead then
				local px, py = player:get_center()
				local cx, cy = self.x + self.w / 2, self.y + self.h / 2
				local dx, dy = px - cx, py - cy
				local dist = math.sqrt(dx * dx + dy * dy)
				if dist < 270 and dist > 20 then
					self.state = "swoop"
					self.state_t = 1.05
					self.vx = dx / dist * 235
					self.vy = dy / dist * 235
					Audio.play("shoot", {volume = 0.25, pitch = 1.6})
				end
			end
		elseif self.state == "swoop" then
			self.state_t = self.state_t - dt
			self.x = self.x + self.vx * dt
			self.y = self.y + self.vy * dt
			if self.state_t <= 0 or self.world:rect_solid(self.x, self.y, self.w, self.h) then
				self.state = "return"
			end
		else
			local dx = self.home_x - self.x
			local dy = self.home_y - self.y
			local dist = math.sqrt(dx * dx + dy * dy)
			if dist < 14 then
				self.x, self.y = self.home_x, self.home_y
				self.state = "hang"
			else
				self.x = self.x + dx / dist * 170 * dt
				self.y = self.y + dy / dist * 170 * dt
			end
		end
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local flap = math.sin(self.t * 16) * 8
		local body = flash_color(self, {0.34, 0.26, 0.5})
		love.graphics.setColor(body)
		love.graphics.polygon("fill", cx - 4, cy, cx - 24, cy - 10 - flap, cx - 10, cy + 6)
		love.graphics.polygon("fill", cx + 4, cy, cx + 24, cy - 10 - flap, cx + 10, cy + 6)
		love.graphics.ellipse("fill", cx, cy, 11, 10)
		love.graphics.circle("fill", cx - 6, cy - 11, 5)
		love.graphics.circle("fill", cx + 6, cy - 11, 5)
		love.graphics.setColor(1, 0.35, 0.3, 1)
		love.graphics.circle("fill", cx - 4, cy - 2, 2.4)
		love.graphics.circle("fill", cx + 4, cy - 2, 2.4)
	end,
}

Enemies.defs.octopus = {
	w = 50, h = 46, score = 200, stompable = true, name = "Ink Octopus",
	init = function(self)
		self.shoot_timer = rnd(0.8, 1.8)
		self.pulse = 0
	end,
	update = function(self, dt)
		local player = self.world.player
		self.pulse = math.max(0, self.pulse - dt * 3)
		if not player or player.dead then
			return
		end
		self.shoot_timer = self.shoot_timer - dt
		local px, py = player:get_center()
		local cx, cy = self.x + self.w / 2, self.y + 16
		local dx, dy = px - cx, py - cy
		local dist = math.sqrt(dx * dx + dy * dy)
		if self.shoot_timer <= 0 and dist < 580 then
			self.shoot_timer = 2.3
			self.pulse = 1
			local base = math.atan2(dy, dx)
			for i = -1, 1 do
				local angle = base + i * 0.24
				self.world:spawn_projectile("ink", cx, cy, {
					vx = math.cos(angle) * 225, vy = math.sin(angle) * 225 - 40, gravity = 220,
				})
			end
			Audio.play("ink", {volume = 0.55, random_pitch = 0.1})
		end
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local body = flash_color(self, {0.85, 0.45, 0.68})
		love.graphics.setColor(body[1] * 0.8, body[2] * 0.8, body[3] * 0.85, 1)
		for i = -2, 2 do
			local wave = math.sin(self.t * 5 + i) * 4
			love.graphics.setLineWidth(5)
			love.graphics.line(cx + i * 10, cy + 8, cx + i * 11 + wave, cy + 22)
		end
		love.graphics.setLineWidth(1)
		local squash = 1 + self.pulse * 0.15
		love.graphics.setColor(body)
		love.graphics.ellipse("fill", cx, cy - 4, 22 / squash, 18 * squash)
		love.graphics.setColor(1, 0.75, 0.85, 0.5)
		love.graphics.ellipse("fill", cx - 7, cy - 12, 7, 4)
		draw_eyes(cx, cy - 4, 9, 5.5, 0)
		love.graphics.setColor(0.3, 0.1, 0.25, 0.8)
		love.graphics.circle("fill", cx, cy + 1, 3)
	end,
}

Enemies.defs.cannon = {
	w = 50, h = 44, score = 200, stompable = true, name = "Cannon Turret",
	init = function(self)
		self.shoot_timer = rnd(0.7, 1.6)
		self.recoil = 0
		self.angle = -0.6
	end,
	update = function(self, dt)
		local player = self.world.player
		self.recoil = math.max(0, self.recoil - dt * 4)
		if not player or player.dead then
			return
		end
		local px, py = player:get_center()
		local cx, cy = self.x + self.w / 2, self.y + 12
		local dx, dy = px - cx, py - cy
		local dist = math.sqrt(dx * dx + dy * dy)
		self.angle = support.approach(self.angle, math.atan2(dy, dx), dt * 1.6)
		self.shoot_timer = self.shoot_timer - dt
		if self.shoot_timer <= 0 and dist < 640 then
			self.shoot_timer = 2.7
			self.recoil = 1
			local dir = dx >= 0 and 1 or -1
			local speed = 300
			self.world:spawn_projectile("cannonball", cx + dir * 22, cy, {
				vx = support.clamp(dx * 0.85, -360, 360), vy = -480,
				gravity = 1050,
			})
			Audio.play("shoot", {volume = 0.55, pitch = 0.7})
			self.world:emit("smoke", cx + dir * 26, cy, {})
		end
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local body = flash_color(self, {0.42, 0.44, 0.52})
		-- barrel
		local bx, by = cx, self.y + 14
		local dir = math.cos(self.angle) >= 0 and 1 or -1
		local angle = dir == 1 and self.angle or (self.angle - math.pi)
		love.graphics.push()
		love.graphics.translate(bx, by)
		love.graphics.rotate(angle)
		love.graphics.setColor(body[1] * 0.8, body[2] * 0.8, body[3] * 0.85, 1)
		love.graphics.rectangle("fill", 0, -8 + self.recoil * 5, 30, 16, 5, 5)
		love.graphics.setColor(0.2, 0.21, 0.26, 1)
		love.graphics.rectangle("fill", 27 + self.recoil * 5, -10, 6, 20, 3, 3)
		love.graphics.pop()
		-- base
		love.graphics.setColor(body)
		love.graphics.rectangle("fill", cx - 20, cy - 2, 40, 24, 8, 8)
		love.graphics.setColor(0.25, 0.26, 0.32, 1)
		love.graphics.circle("fill", cx - 12, cy + 20, 7)
		love.graphics.circle("fill", cx + 12, cy + 20, 7)
		love.graphics.setColor(0.8, 0.82, 0.9, 1)
		love.graphics.circle("fill", cx - 12, cy + 20, 3)
		love.graphics.circle("fill", cx + 12, cy + 20, 3)
		draw_eyes(cx, cy + 8, 8, 4, dir)
	end,
}

Enemies.defs.skeleton = {
	w = 42, h = 52, score = 170, stompable = true, name = "Bone Thrower",
	init = function(self)
		self.dir = love.math.random(2) == 1 and 1 or -1
		self.throw_timer = rnd(1.2, 2.4)
		self.throwing = 0
	end,
	update = function(self, dt)
		local player = self.world.player
		local speed = 70
		if self.throwing > 0 then
			self.throwing = self.throwing - dt
			speed = 0
			if self.throwing < 0.22 and not self.threw then
				self.threw = true
				if player and not player.dead then
					local px, py = player:get_center()
					local cx, cy = self.x + self.w / 2, self.y + 14
					local dir = px >= cx and 1 or -1
					self.dir = dir
					self.world:spawn_projectile("bone", cx + dir * 14, cy, {
						vx = dir * 280, vy = -200 + (py - cy) * 0.35, gravity = 560,
					})
					Audio.play("throw", {volume = 0.5, random_pitch = 0.1})
					self.world:emit("poof", cx + dir * 12, cy, {color = {0.95, 0.93, 0.85, 0.6}})
				end
			end
		end
		walker_step(self, dt, speed, true)
		if player and not player.dead then
			local px, py = player:get_center()
			local cx, cy = self.x + self.w / 2, self.y + self.h / 2
			self.throw_timer = self.throw_timer - dt
			if self.throw_timer <= 0 and math.abs(px - cx) < 480 and math.abs(py - cy) < 220 then
				self.throw_timer = 2.5
				self.throwing = 0.55
				self.threw = false
				self.dir = px >= cx and 1 or -1
			end
		end
	end,
	draw = function(self)
		local cx = self.x + self.w / 2
		local top = self.y
		self.dir = self.dir or 1
		local body = flash_color(self, {0.93, 0.91, 0.84})
		love.graphics.setColor(body)
		love.graphics.circle("fill", cx, top + 12, 13)
		-- jaw
		love.graphics.setColor(body[1] * 0.9, body[2] * 0.9, body[3] * 0.88, 1)
		love.graphics.rectangle("fill", cx - 7, top + 20, 14, 5, 2, 2)
		-- ribs
		love.graphics.setColor(body)
		love.graphics.rectangle("fill", cx - 7, top + 27, 14, 18, 4, 4)
		love.graphics.setColor(0.16, 0.14, 0.12, 1)
		for i = 0, 2 do
			love.graphics.rectangle("fill", cx - 6, top + 30 + i * 5, 12, 2)
		end
		love.graphics.setColor(body)
		local stride = math.sin(self.t * 10) * (self.vx ~= 0 and 4 or 0)
		love.graphics.rectangle("fill", cx - 6, top + 44, 4, 9 + stride, 2, 2)
		love.graphics.rectangle("fill", cx + 2, top + 44, 4, 9 - stride, 2, 2)
		-- throwing arm
		love.graphics.setLineWidth(4)
		love.graphics.line(cx + self.dir * 7, top + 30, cx + self.dir * (self.throwing > 0 and 20 or 14), top + (self.throwing > 0 and 14 or 36))
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.15, 0.15, 0.2, 1)
		love.graphics.circle("fill", cx - 5, top + 11, 3.2)
		love.graphics.circle("fill", cx + 5, top + 11, 3.2)
		love.graphics.setColor(1, 0.3, 0.25, 0.9)
		love.graphics.circle("fill", cx - 5 + self.dir, top + 11, 1.4)
		love.graphics.circle("fill", cx + 5 + self.dir, top + 11, 1.4)
	end,
}

Enemies.defs.mummy = {
	w = 46, h = 52, score = 180, stompable = true, name = "Dune Mummy",
	init = function(self)
		self.dir = love.math.random(2) == 1 and 1 or -1
	end,
	update = function(self, dt)
		walker_step(self, dt, 160, true)
	end,
	draw = function(self)
		local cx = self.x + self.w / 2
		local top = self.y
		local body = flash_color(self, {0.82, 0.75, 0.55})
		love.graphics.setColor(body)
		love.graphics.rectangle("fill", cx - 15, top + 4, 30, 46, 10, 10)
		-- loose bandage tails
		love.graphics.setColor(body[1] + 0.08, body[2] + 0.08, body[3] + 0.08, 0.9)
		local wave = math.sin(self.t * 8) * 6
		love.graphics.polygon("fill", cx + self.dir * 12, top + 18, cx + self.dir * (26 + wave), top + 28, cx + self.dir * 13, top + 34)
		-- wrap lines
		love.graphics.setColor(0.5, 0.42, 0.28, 0.75)
		for i = 0, 4 do
			love.graphics.rectangle("fill", cx - 14, top + 14 + i * 8, 28, 2)
		end
		love.graphics.setColor(0.12, 0.1, 0.08, 1)
		love.graphics.rectangle("fill", cx - 10, top + 12, 20, 8, 3, 3)
		love.graphics.setColor(0.55, 1, 0.55, 0.95)
		love.graphics.circle("fill", cx - 5 + self.dir * 1.5, top + 16, 2.4)
		love.graphics.circle("fill", cx + 5 + self.dir * 1.5, top + 16, 2.4)
	end,
}

Enemies.defs.keg = {
	w = 38, h = 44, score = 150, stompable = true, passive = true, name = "Powder Keg",
	init = function(self)
		self.lit = false
		self.fuse = 0
		self.vy = 0
	end,
	update = function(self, dt)
		local world = self.world
		self.vy = self.vy + 1700 * dt
		self.y = self.y + self.vy * dt
		if self.vy >= 0 and (world:solid_at(self.x + 4, self.y + self.h) or world:solid_at(self.x + self.w - 4, self.y + self.h)) then
			local row = math.floor((self.y + self.h) / TILE) + 1
			local top = (row - 1) * TILE
			if self.y + self.h - self.vy * dt <= top + 30 then
				self.y = top - self.h
				self.vy = 0
			end
		end
		if not self.lit then
			local player = world.player
			if player and not player.dead then
				local px, py = player:get_center()
				local cx, cy = self.x + self.w / 2, self.y + self.h / 2
				if math.abs(px - cx) < 95 and math.abs(py - cy) < 80 then
					self:light()
				end
			end
		else
			self.fuse = self.fuse - dt
			if math.random() < 0.4 then
				world:emit("spark", self.x + self.w / 2, self.y - 2, {count = 1})
			end
			if self.fuse <= 0 then
				self:explode()
			end
		end
	end,
	light = function(self)
		if self.lit then
			return
		end
		self.lit = true
		self.fuse = 0.85
		Audio.play("warning", {volume = 0.4, pitch = 1.5, random_pitch = 0.1})
	end,
	explode = function(self)
		if not self.alive then
			return
		end
		self.alive = false
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		Audio.play("explosion")
		self.world:emit("explosion", cx, cy, {count = 34})
		self.world:emit("ring", cx, cy, {size = 20, size_end = 170, color = {1, 0.6, 0.25, 0.9}})
		self.world:shake(10, 0.35)
		self.world:explode(cx, cy, 150, self)
	end,
	stomp = function(self, player)
		self:light()
		self.fuse = math.min(self.fuse or 0.85, 0.35)
	end,
	draw = function(self)
		local cx, cy = self.x + self.w / 2, self.y + self.h / 2
		local body = flash_color(self, {0.55, 0.36, 0.2})
		if self.lit and math.floor(self.t * 20) % 2 == 0 then
			body = {1.0, 0.5, 0.3, 1}
		end
		love.graphics.setColor(body)
		love.graphics.rectangle("fill", cx - 17, self.y + 8, 34, 34, 9, 9)
		love.graphics.setColor(0.3, 0.3, 0.34, 0.95)
		love.graphics.rectangle("fill", cx - 18, self.y + 14, 36, 5, 2, 2)
		love.graphics.rectangle("fill", cx - 18, self.y + 32, 36, 5, 2, 2)
		love.graphics.setColor(0.95, 0.85, 0.5, 0.9)
		love.graphics.rectangle("fill", cx - 8, self.y + 21, 16, 6, 2, 2)
		if self.lit then
			love.graphics.setColor(1, 0.85, 0.3, 0.9)
			love.graphics.circle("fill", cx, self.y + 4, 4 + math.sin(self.t * 30) * 2)
		end
	end,
}

-- Enemy class ----------------------------------------------------------------

function Enemies.new(world, kind, feet_x, feet_y, opts)
	local def = Enemies.defs[kind] or Enemies.defs.tooth
	local self = setmetatable({}, Enemy)
	self.world = world
	self.kind = kind
	self.def = def
	self.w = def.w
	self.h = def.h
	self.x = feet_x - self.w / 2
	self.y = feet_y - self.h
	self.vx = 0
	self.vy = 0
	self.dir = -1
	self.t = love.math.random() * 5
	self.alive = true
	self.grounded = false
	self.hurt_flash = 0
	self.spawn_x = self.x
	self.spawn_y = self.y
	if type(def.init) == "function" then
		def.init(self, opts or {})
	end
	return self
end

function Enemy:rect()
	return {x = self.x, y = self.y, w = self.w, h = self.h}
end

function Enemy:update(dt)
	self.t = self.t + dt
	if self.hurt_flash > 0 then
		self.hurt_flash = math.max(0, self.hurt_flash - dt)
	end
	if self.y > self.world.pit_y + 150 then
		self.alive = false
		return
	end
	if self.def.update then
		self.def.update(self, dt)
	end
end

function Enemy:draw()
	if self.def.draw then
		self.def.draw(self)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Enemy:stomp(player)
	if self.def.stomp then
		self.def.stomp(self, player)
		return
	end
	if self.def.passive then
		self:light()
		return
	end
	self:kill("stomp")
end

function Enemy:kill(by)
	if not self.alive then
		return
	end
	self.alive = false
	local cx, cy = self.x + self.w / 2, self.y + self.h / 2
	self.world:emit("poof", cx, cy, {color = {0.95, 0.9, 0.85, 0.8}})
	self.world:emit("sparkle", cx, cy, {count = 5, color = {1, 0.9, 0.6, 1}})
	Audio.play("enemy_die", {volume = 0.5, random_pitch = 0.12})
	self.world:on_enemy_defeated(self, by or "hit")
end

function Enemy:damage(amount)
	if self.def.invincible then
		return
	end
	self.hurt_flash = 0.3
	self:kill("hit")
end

return Enemies
