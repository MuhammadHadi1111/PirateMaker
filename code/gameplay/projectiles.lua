-- Projectiles fired by enemies and bosses: pearls, ink, bones, cannonballs,
-- fireballs, boulders, icicles, homing orbs, shockwaves and lightning.

local support = require("support")
local Audio = require("core.audio")
local Assets = require("core.assets")

local Projectiles = {}
local Projectile = {}
Projectile.__index = Projectile

Projectiles.DEFS = {
	pearl = {w = 26, h = 26, gravity = 0, life = 6},
	ink = {w = 20, h = 20, gravity = 240, life = 4.5},
	bone = {w = 24, h = 14, gravity = 520, life = 4.5, spin = 9},
	cannonball = {w = 26, h = 26, gravity = 1100, life = 6, bounce = 1},
	fireball = {w = 26, h = 26, gravity = 0, life = 5, trail = "fire"},
	ember = {w = 16, h = 16, gravity = 160, life = 4.5, trail = "spark"},
	orb = {w = 30, h = 30, gravity = 0, life = 7, homing = 2.6, trail = "magic"},
	boulder = {w = 46, h = 46, gravity = 1000, life = 7, bounce = 1, spin = 4},
	icicle = {w = 22, h = 36, gravity = 950, life = 6},
	bubble = {w = 26, h = 26, gravity = -70, life = 6},
	shockwave = {w = 46, h = 58, gravity = 0, life = 2.4, ground = true},
	lightning = {w = 56, h = 430, gravity = 0, life = 1.0, delay = 0.72, active = 0.24},
	spike = {w = 20, h = 20, gravity = 420, life = 4},
}

function Projectiles.new(world, kind, x, y, opts)
	opts = opts or {}
	local def = Projectiles.DEFS[kind] or Projectiles.DEFS.pearl
	local self = setmetatable({}, Projectile)
	self.world = world
	self.kind = kind
	self.w = opts.w or def.w
	self.h = opts.h or def.h
	self.x = x
	self.y = y
	self.vx = opts.vx or 0
	self.vy = opts.vy or 0
	self.gravity = opts.gravity or def.gravity
	self.life = opts.life or def.life
	self.delay = opts.delay or def.delay or 0
	self.active_time = opts.active_time or def.active or 0
	self.homing = opts.homing or def.homing or 0
	self.bounce = opts.bounce or def.bounce or 0
	self.spin = opts.spin or def.spin or 0
	self.damage = opts.damage or 1
	self.pierce = opts.pierce or false
	self.ground = opts.ground or def.ground or false
	self.owner = opts.owner or "enemy"
	self.color = opts.color
	self.trail = opts.trail or def.trail
	self.dead = false
	self.t = 0
	self.rot = opts.rot or 0
	self.ground_y = opts.ground_y or y
	self.hit_player = opts.hit_player ~= false
	self.solid = opts.solid ~= false
	self.scale = opts.scale or 1
	self.triggered = false
	return self
end

function Projectile:rect()
	return {x = self.x - self.w / 2, y = self.y - self.h / 2, w = self.w, h = self.h}
end

function Projectile:kill(silent)
	if self.dead then
		return
	end
	self.dead = true
	if not silent then
		local world = self.world
		if self.kind == "icicle" then
			world:emit("icicle", self.x, self.y, {count = 8})
			Audio.play("ice", {volume = 0.4, random_pitch = 0.1})
		elseif self.kind == "cannonball" or self.kind == "boulder" then
			world:emit("poof", self.x, self.y, {color = {0.7, 0.7, 0.72, 0.8}})
			world:emit("smoke", self.x, self.y, {})
		else
			world:emit("poof", self.x, self.y, {color = {0.95, 0.85, 0.95, 0.7}})
		end
	end
end

function Projectile:update(dt)
	self.t = self.t + dt
	local world = self.world
	if self.delay > 0 then
		self.delay = self.delay - dt
		if self.delay <= 0 then
			if self.kind == "lightning" then
				Audio.play("thunder", {volume = 0.6})
				world:emit("spark", self.x, self.ground_y, {count = 14, color = {0.85, 0.9, 1, 1}})
				world:emit("ring", self.x, self.ground_y, {size = 12, size_end = 130, color = {0.8, 0.85, 1, 0.8}})
				world:damage_area(self.x - self.w / 2, self.ground_y - 40, self.w, 80, 1)
			end
		end
		return
	end
	if self.active_time > 0 then
		self.active_time = self.active_time - dt
		if self.active_time <= 0 then
			self.dead = true
		end
		return
	end
	self.life = self.life - dt
	if self.life <= 0 then
		self:kill(true)
		return
	end

	local player = world.player
	if self.homing > 0 and player and not player.dead then
		local px, py = player:get_center()
		local dx, dy = px - self.x, py - self.y
		local dist = math.sqrt(dx * dx + dy * dy) + 0.001
		local speed = math.max(120, math.sqrt(self.vx * self.vx + self.vy * self.vy))
		local steer = math.min(1, self.homing * dt)
		local target_vx, target_vy = dx / dist * speed, dy / dist * speed
		self.vx = self.vx + (target_vx - self.vx) * steer
		self.vy = self.vy + (target_vy - self.vy) * steer
	end

	if self.ground then
		self.y = self.ground_y - self.h / 2
		self.x = self.x + self.vx * dt
		self.rot = self.rot + dt * 8
		if math.random() < 0.35 then
			world:emit("trail", self.x - self.vx * 0.02, self.ground_y - 4, {size = 9, life = 0.25, color = {1, 0.85, 0.5, 0.5}})
		end
	else
		self.vy = self.vy + self.gravity * dt
		self.x = self.x + self.vx * dt
		self.y = self.y + self.vy * dt
		self.rot = self.rot + self.spin * dt
	end

	if self.trail and self.t < self.life and math.random() < 0.5 then
		if self.trail == "fire" then
			world:emit("trail", self.x, self.y, {size = 10, life = 0.28, color = {1, 0.5, 0.15, 0.7}})
		elseif self.trail == "magic" then
			world:emit("trail", self.x, self.y, {size = 9, life = 0.3, color = {0.7, 0.5, 1, 0.6}})
		elseif self.trail == "spark" then
			world:emit("trail", self.x, self.y, {size = 5, life = 0.2, color = {1, 0.8, 0.4, 0.7}})
		end
	end

	if self.solid and not self.ground then
		local r = self:rect()
		if world:rect_solid(r.x, r.y, r.w, r.h) then
			if self.bounce > 0 and self.kind ~= "lightning" then
				self.bounce = self.bounce - 1
				self.vy = -math.abs(self.vy) * 0.45
				self.vx = self.vx * 0.65
				self.y = self.y - 6
				world:emit("dust", self.x, self.y + self.h / 2, {count = 4})
			else
				self:kill()
				return
			end
		end
	end

	if self.hit_player and self.owner == "enemy" and player and not player.dead then
		if support.overlap(self:rect(), player.rect) then
			local damaged = player:damage(self.damage, self.x)
			if damaged or player.invul > 0 then
				if not self.pierce then
					self:kill()
				end
			end
		end
	end
end

function Projectile:draw()
	local kind = self.kind
	local x, y = self.x, self.y
	if kind == "pearl" then
		local image = Assets.get("pearl")
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(image, x, y, self.t * 2, self.scale, self.scale, image:getWidth() / 2, image:getHeight() / 2)
		return
	elseif kind == "ink" then
		love.graphics.setColor(0.22, 0.08, 0.32, 0.95)
		love.graphics.circle("fill", x, y, 10)
		love.graphics.setColor(0.55, 0.3, 0.75, 0.7)
		love.graphics.circle("fill", x - 3, y - 3, 4)
	elseif kind == "spike" then
		love.graphics.push()
		love.graphics.translate(x, y)
		love.graphics.rotate(self.rot)
		love.graphics.setColor(0.7, 0.72, 0.8, 1)
		love.graphics.polygon("fill", 0, -10, 8, 0, 0, 10, -8, 0)
		love.graphics.pop()
	elseif kind == "bone" then
		love.graphics.push()
		love.graphics.translate(x, y)
		love.graphics.rotate(self.rot)
		love.graphics.setColor(0.95, 0.94, 0.88, 1)
		love.graphics.rectangle("fill", -10, -3, 20, 6, 3, 3)
		love.graphics.circle("fill", -11, -4, 5)
		love.graphics.circle("fill", -11, 4, 5)
		love.graphics.circle("fill", 11, -4, 5)
		love.graphics.circle("fill", 11, 4, 5)
		love.graphics.pop()
	elseif kind == "cannonball" then
		love.graphics.setColor(0.16, 0.17, 0.2, 1)
		love.graphics.circle("fill", x, y, 13)
		love.graphics.setColor(0.45, 0.48, 0.55, 0.8)
		love.graphics.circle("fill", x - 4, y - 4, 4)
	elseif kind == "boulder" then
		love.graphics.push()
		love.graphics.translate(x, y)
		love.graphics.rotate(self.rot)
		love.graphics.setColor(0.82, 0.5, 0.42, 1)
		love.graphics.polygon("fill", -22, -6, -12, -20, 10, -22, 22, -6, 18, 16, -4, 22, -20, 12)
		love.graphics.setColor(0.95, 0.72, 0.62, 0.8)
		love.graphics.circle("fill", -6, -8, 5)
		love.graphics.circle("fill", 8, 4, 4)
		love.graphics.pop()
	elseif kind == "fireball" or kind == "ember" then
		local r = kind == "fireball" and 13 or 8
		love.graphics.setBlendMode("add")
		love.graphics.setColor(1, 0.45, 0.1, 0.5)
		love.graphics.circle("fill", x, y, r * 1.7)
		love.graphics.setColor(1, 0.72, 0.25, 0.95)
		love.graphics.circle("fill", x, y, r)
		love.graphics.setColor(1, 0.96, 0.7, 1)
		love.graphics.circle("fill", x + self.vx * 0.01, y + self.vy * 0.01, r * 0.5)
		love.graphics.setBlendMode("alpha")
	elseif kind == "orb" then
		local pulse = 1 + math.sin(self.t * 8) * 0.12
		love.graphics.setBlendMode("add")
		love.graphics.setColor(0.6, 0.35, 1, 0.35)
		love.graphics.circle("fill", x, y, 22 * pulse)
		love.graphics.setColor(0.85, 0.65, 1, 0.95)
		love.graphics.circle("fill", x, y, 11 * pulse)
		love.graphics.setBlendMode("alpha")
		love.graphics.setColor(1, 1, 1, 0.8)
		love.graphics.circle("fill", x - 3, y - 3, 3)
	elseif kind == "icicle" then
		love.graphics.setColor(0.72, 0.9, 1, 0.95)
		love.graphics.polygon("fill", x - 10, y - 18, x + 10, y - 18, x + 6, y + 4, x, y + 20, x - 6, y + 4)
		love.graphics.setColor(1, 1, 1, 0.6)
		love.graphics.polygon("fill", x - 4, y - 16, x + 1, y - 16, x, y + 6)
	elseif kind == "bubble" then
		love.graphics.setColor(0.6, 0.9, 1, 0.55)
		love.graphics.setLineWidth(2)
		love.graphics.circle("line", x, y + math.sin(self.t * 4) * 4, 11)
		love.graphics.setLineWidth(1)
		love.graphics.circle("fill", x - 4, y - 4, 2)
	elseif kind == "shockwave" then
		local h = self.h
		love.graphics.setColor(1, 0.9, 0.75, 0.35)
		love.graphics.polygon("fill", x - 18, y + h / 2, x, y - h / 2, x + 18, y + h / 2)
		love.graphics.setColor(1, 0.96, 0.85, 0.9)
		love.graphics.setLineWidth(3)
		love.graphics.line(x - 16, y + h / 2 - 4, x, y - h / 2 + 6, x + 16, y + h / 2 - 4)
		love.graphics.setLineWidth(1)
	elseif kind == "lightning" then
		local bottom = self.ground_y or (y + self.h / 2)
		if self.delay > 0 then
			local alpha = 0.35 + 0.4 * math.abs(math.sin(self.t * 22))
			love.graphics.setColor(0.8, 0.85, 1, alpha)
			love.graphics.setLineWidth(2)
			for seg = 0, 6 do
				local yy = y - self.h / 2 + seg * (bottom - (y - self.h / 2)) / 7
				love.graphics.line(x - 6, yy, x + 6, yy)
			end
			love.graphics.setLineWidth(1)
			love.graphics.setColor(0.85, 0.9, 1, 0.25 + alpha * 0.3)
			love.graphics.ellipse("fill", x, bottom, 34, 8)
		else
			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.55, 0.6, 1, 0.5)
			love.graphics.setLineWidth(14)
			love.graphics.line(x, y - self.h / 2, x, bottom)
			love.graphics.setColor(1, 1, 1, 0.95)
			love.graphics.setLineWidth(4)
			local points = {}
			for seg = 0, 8 do
				local yy = y - self.h / 2 + seg * (bottom - (y - self.h / 2)) / 8
				local offset = (seg % 2 == 0) and -12 or 12
				points[#points + 1] = x + offset
				points[#points + 1] = yy
			end
			love.graphics.line(points)
			love.graphics.setLineWidth(1)
			love.graphics.setBlendMode("alpha")
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Projectiles
