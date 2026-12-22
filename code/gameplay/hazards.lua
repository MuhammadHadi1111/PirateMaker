-- Moving hazards: saw blades that patrol a row and fire geysers that blast
-- flames up from the floor after a short warning.

local settings = require("settings")
local support = require("support")
local Audio = require("core.audio")

local TILE = settings.TILE_SIZE
local Hazards = {}
local Hazard = {}
Hazard.__index = Hazard

function Hazards.new(world, kind, col, row, opts)
	opts = opts or {}
	local self = setmetatable({}, Hazard)
	self.world = world
	self.kind = kind
	self.col = col
	self.row = row
	self.alive = true
	self.t = love.math.random() * 4
	self.x = (col - 1) * TILE + TILE / 2
	self.y = (row - 1) * TILE + TILE / 2
	self.w, self.h = 48, 48
	if kind == "saw" then
		self.radius = 26
		self.dir = (opts.dir or ((col % 2 == 0) and 1 or -1))
		self.speed = opts.speed or 150
		self.x = (col - 1) * TILE + TILE / 2
		self.y = (row - 1) * TILE + TILE / 2
		self.rot = 0
		self.left_limit = (col - 1) * TILE + TILE / 2 - (opts.range or 4) * TILE
		self.right_limit = (col - 1) * TILE + TILE / 2 + (opts.range or 4) * TILE
	elseif kind == "geyser" then
		self.w, self.h = 36, 3.5 * TILE
		self.base_x = (col - 1) * TILE + TILE / 2
		self.base_y = row * TILE
		self.x = self.base_x
		self.y = self.base_y - self.h / 2
		self.cycle = opts.cycle or 3.0
		self.phase = opts.phase or (love.math.random() * self.cycle)
		self.active = false
		self.warning = false
		self.strength = 0
	end
	return self
end

function Hazard:rect()
	if self.kind == "saw" then
		return {x = self.x - 24, y = self.y - 24, w = 48, h = 48}
	end
	return {x = self.base_x - 18, y = self.base_y - self.h, w = 36, h = self.h}
end

function Hazard:damages_player()
	if self.kind == "saw" then
		return true
	end
	return self.active and self.strength > 0.25
end

function Hazard:update(dt)
	self.t = self.t + dt
	local world = self.world
	if self.kind == "saw" then
		self.rot = self.rot + dt * 9 * self.dir
		local new_x = self.x + self.dir * self.speed * dt
		if world:rect_solid(new_x - 24, self.y - 24, 48, 48) or new_x < self.left_limit or new_x > self.right_limit then
			self.dir = -self.dir
		else
			self.x = new_x
		end
		if math.random() < 0.25 then
			world:emit("spark", self.x - self.dir * 20, self.y + 14, {count = 1, vx = -self.dir * 80})
		end
	elseif self.kind == "geyser" then
		local phase = (self.t + self.phase) % self.cycle
		local warning_start = self.cycle - 1.6
		local blast_start = self.cycle - 0.95
		if phase >= blast_start then
			if not self.active then
				Audio.play("fireball", {volume = 0.45, pitch = 0.6, random_pitch = 0.1})
			end
			self.active = true
			self.warning = false
			self.strength = support.approach(self.strength, 1, dt * 8)
			world:emit("fire", self.base_x + love.math.random(-12, 12), self.base_y - 8, {count = 1, vy = -140})
			if math.random() < 0.3 then
				world:emit("trail", self.base_x + love.math.random(-14, 14), self.base_y - love.math.random(20, self.h), {
					size = 8, life = 0.25, color = {1, 0.55, 0.15, 0.7},
				})
			end
		elseif phase >= warning_start then
			self.active = false
			self.warning = true
			self.strength = support.approach(self.strength, 0, dt * 6)
			if math.random() < 0.2 then
				world:emit("smoke", self.base_x + love.math.random(-10, 10), self.base_y - 8, {vy = -40})
			end
		else
			if self.active then
				Audio.play("ice", {volume = 0.15, pitch = 0.5})
			end
			self.active = false
			self.warning = false
			self.strength = support.approach(self.strength, 0, dt * 6)
		end
		self.y = self.base_y - self.h / 2
	end
end

function Hazard:draw()
	if self.kind == "saw" then
		local x, y = self.x, self.y
		love.graphics.push()
		love.graphics.translate(x, y)
		love.graphics.rotate(self.rot)
		love.graphics.setColor(0.82, 0.85, 0.92, 1)
		for i = 0, 11 do
			local angle = i / 12 * math.pi * 2
			local r1 = 22
			local r2 = 31
			local a0 = angle - 0.16
			local a1 = angle + 0.16
			love.graphics.polygon("fill",
				math.cos(a0) * r1, math.sin(a0) * r1,
				math.cos(angle) * r2, math.sin(angle) * r2,
				math.cos(a1) * r1, math.sin(a1) * r1)
		end
		love.graphics.setColor(0.62, 0.66, 0.74, 1)
		love.graphics.circle("fill", 0, 0, 23)
		love.graphics.setColor(0.3, 0.32, 0.38, 1)
		love.graphics.circle("fill", 0, 0, 10)
		love.graphics.setColor(0.8, 0.82, 0.9, 1)
		love.graphics.circle("fill", 0, 0, 4)
		love.graphics.pop()
		love.graphics.setColor(0.9, 0.3, 0.3, 0.5 + 0.3 * math.sin(self.t * 9))
		love.graphics.setLineWidth(2)
		love.graphics.circle("line", x, y, 29)
		love.graphics.setLineWidth(1)
	elseif self.kind == "geyser" then
		local bx, by = self.base_x, self.base_y
		-- vent
		love.graphics.setColor(0.22, 0.2, 0.22, 1)
		love.graphics.rectangle("fill", bx - 22, by - 10, 44, 12, 4, 4)
		love.graphics.setColor(0.42, 0.38, 0.36, 1)
		for i = -1, 1 do
			love.graphics.rectangle("fill", bx + i * 12 - 3, by - 8, 6, 8, 2, 2)
		end
		love.graphics.setColor(1, 0.45, 0.15, 0.25 + self.strength * 0.45 + (self.warning and 0.25 * math.abs(math.sin(self.t * 16)) or 0))
		love.graphics.ellipse("fill", bx, by - 4, 26, 8)
		if self.strength > 0.02 then
			local s = self.strength
			local h = self.h * s
			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 0.32, 0.08, 0.45)
			love.graphics.polygon("fill", bx - 24, by - 6, bx - 12, by - h, bx + 12, by - h, bx + 24, by - 6)
			love.graphics.setColor(1, 0.55, 0.15, 0.7)
			local wobble = math.sin(self.t * 18) * 5
			love.graphics.polygon("fill", bx - 16, by - 6, bx - 6 + wobble, by - h * 0.92, bx + 8 + wobble, by - h * 0.95, bx + 16, by - 6)
			love.graphics.setColor(1, 0.9, 0.55, 0.85)
			love.graphics.polygon("fill", bx - 7, by - 6, bx + wobble * 0.5, by - h * 0.72, bx + 7, by - 6)
			love.graphics.setBlendMode("alpha")
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Hazards
