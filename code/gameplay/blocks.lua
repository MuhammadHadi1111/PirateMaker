-- Interactive blocks and platforms: brick, item blocks, crates, gates,
-- switches, one-way platforms, moving platforms, crumbling platforms and
-- springboards.

local settings = require("settings")
local support = require("support")
local Audio = require("core.audio")
local Save = require("core.save")

local TILE = settings.TILE_SIZE
local Blocks = {}
local Block = {}
Block.__index = Block

local PLATFORM_KINDS = {oneway = true, moveh = true, movev = true, crumble = true, spring = true}

local function pingpong(value)
	local t = value % 2
	if t > 1 then
		t = 2 - t
	end
	return t * 2 - 1
end

function Blocks.new(world, kind, col, row, opts)
	opts = opts or {}
	local self = setmetatable({}, Block)
	self.world = world
	self.kind = kind
	self.col = col
	self.row = row
	self.x = (col - 1) * TILE
	self.y = (row - 1) * TILE
	self.w, self.h = TILE, TILE
	self.alive = true
	self.active = true
	self.collides = true
	self.bump_t = 0
	self.used = false
	self.broken = false
	self.t = love.math.random() * 6.28
	self.alpha = 1
	self.item = opts.item
	self.state = "idle"
	self.state_t = 0
	self.shake = 0
	self.vx, self.vy = 0, 0
	self.move_t = 0
	self.range = (opts.range or 2.5) * TILE
	self.speed = opts.speed or 85
	self.bounce_t = 0

	if kind == "oneway" or kind == "moveh" or kind == "movev" or kind == "crumble" then
		self.h = 18
		if kind == "moveh" or kind == "movev" then
			self.w = 96
			self.x = (col - 1) * TILE - 16
		end
	elseif kind == "spring" then
		self.h = 22
		self.y = row * TILE - self.h
	end
	self.base_x, self.base_y = self.x, self.y
	self.dx, self.dy = 0, 0
	self.rect = {x = self.x, y = self.y, w = self.w, h = self.h}
	return self
end

function Blocks.is_platform(kind)
	return PLATFORM_KINDS[kind] == true
end

function Block:sync_rect()
	self.rect.x, self.rect.y, self.rect.w, self.rect.h = self.x, self.y, self.w, self.h
end

function Block:bounce()
	self.bounce_t = 1
end

function Block:step_on()
	if self.state == "idle" then
		self.state = "shake"
		self.state_t = 0.55
		Audio.play("bump", {volume = 0.5, pitch = 1.3})
	end
end

function Block:update(dt)
	self.t = self.t + dt
	if self.bump_t > 0 then
		self.bump_t = math.max(0, self.bump_t - dt)
	end
	if self.bounce_t > 0 then
		self.bounce_t = math.max(0, self.bounce_t - dt * 4)
	end
	self.dx, self.dy = 0, 0
	local kind = self.kind
	if kind == "moveh" then
		self.move_t = self.move_t + dt * self.speed / self.range
		local new_x = self.base_x + pingpong(self.move_t) * self.range
		self.dx = new_x - self.x
		self.x = new_x
		self:sync_rect()
	elseif kind == "movev" then
		self.move_t = self.move_t + dt * self.speed / self.range
		local new_y = self.base_y + pingpong(self.move_t + 0.5) * self.range * 0.8
		self.dy = new_y - self.y
		self.y = new_y
		self:sync_rect()
	elseif kind == "crumble" then
		if self.state == "shake" then
			self.state_t = self.state_t - dt
			self.shake = math.sin(self.t * 60) * 3
			if self.state_t <= 0 then
				self.state = "fall"
				self.collides = false
				self.vy = 0
				self.shake = 0
				self.world:emit("dust", self.x + self.w / 2, self.y, {count = 8})
				Audio.play("break_block", {volume = 0.35, pitch = 1.2})
			end
		elseif self.state == "fall" then
			self.vy = self.vy + 1500 * dt
			self.y = self.y + self.vy * dt
			self.alpha = math.max(0, 1 - (self.y - self.base_y) / 360)
			if self.y > self.base_y + 480 then
				self.state = "gone"
				self.state_t = 2.2
				self.active = false
				self.alpha = 0
			end
		elseif self.state == "gone" then
			self.state_t = self.state_t - dt
			if self.state_t <= 0 then
				self.state = "idle"
				self.x, self.y = self.base_x, self.base_y
				self.alpha = 1
				self.active = true
				self.collides = true
				self:sync_rect()
			end
		end
	elseif kind == "gate" then
		local should_solid = not self.world.gates_open
		if should_solid ~= self.collides then
			self.collides = should_solid
			self.world:set_cell_solid(self.col, self.row, should_solid)
		end
		self.alpha = support.approach(self.alpha, should_solid and 1 or 0.22, dt * 6)
	elseif kind == "switch" then
		local player = self.world.player
		if self.state_t > 0 then
			self.state_t = self.state_t - dt
		elseif player and not player.dead then
			if support.overlap(player.rect, {x = self.x, y = self.y, w = self.w, h = self.h}) then
				self.state_t = 0.6
				self.world:toggle_gates()
				Audio.play("switch")
				self.world:emit("spark", self.x + self.w / 2, self.y + 20, {count = 8, color = {1, 0.6, 0.5, 1}})
			end
		end
	end
end

function Block:break_block(with_coin)
	if self.broken then
		return
	end
	self.broken = true
	self.alive = false
	self.collides = false
	self.world:set_cell_solid(self.col, self.row, false)
	local cx, cy = self.x + TILE / 2, self.y + TILE / 2
	self.world:emit("poof", cx, cy, {color = {0.85, 0.7, 0.5, 0.9}})
	self.world:emit("spark", cx, cy, {count = 8})
	Audio.play("break_block", {volume = 0.6, random_pitch = 0.1})
	self.world:add_score(50, cx, cy)
	Save.add_stat("blocks", 1)
	if with_coin == true or (with_coin == nil and math.random() < 0.45) then
		self.world:spawn_reward(self.col, self.row, "gold")
	end
end

function Block:bump(player)
	local kind = self.kind
	if kind == "brick" then
		Audio.play("bump", {volume = 0.5})
		self.bump_t = 0.2
		self:break_block(nil)
	elseif kind == "crate" then
		self.bump_t = 0.2
		self:break_block(true)
	elseif kind == "itemblock" then
		self.bump_t = 0.24
		if not self.used then
			self.used = true
			self.world:block_reward(self.col, self.row, self)
		else
			Audio.play("bump", {volume = 0.5})
		end
	end
end

function Block:stomp_cell(player)
	if self.kind == "crate" then
		self:break_block(true)
		return true
	end
	return false
end

-- Drawing --------------------------------------------------------------------

local function draw_brick(self, ox, oy)
	local x, y = self.x + ox, self.y + oy
	love.graphics.setColor(0.72, 0.38, 0.24, 1)
	love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 6, 6)
	love.graphics.setColor(0.86, 0.52, 0.34, 1)
	love.graphics.rectangle("fill", x + 5, y + 5, 54, 25, 4, 4)
	love.graphics.rectangle("fill", x + 5, y + 34, 26, 25, 4, 4)
	love.graphics.rectangle("fill", x + 33, y + 34, 26, 25, 4, 4)
	love.graphics.setColor(0.5, 0.24, 0.16, 0.8)
	love.graphics.setLineWidth(2)
	love.graphics.line(x + 4, y + 32, x + 60, y + 32)
	love.graphics.line(x + 31, y + 33, x + 31, y + 59)
	love.graphics.rectangle("line", x + 2, y + 2, 60, 60, 6, 6)
	love.graphics.setLineWidth(1)
end

local function draw_itemblock(self, ox, oy)
	local x, y = self.x + ox, self.y + oy
	if self.used then
		love.graphics.setColor(0.4, 0.42, 0.48, 1)
		love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 7, 7)
		love.graphics.setColor(0.3, 0.32, 0.38, 1)
		love.graphics.rectangle("line", x + 8, y + 8, 48, 48, 5, 5)
	else
		local shine = 0.85 + 0.15 * math.sin(self.t * 4)
		love.graphics.setColor(0.94, 0.72, 0.2, 1)
		love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 7, 7)
		love.graphics.setColor(0.7, 0.48, 0.12, 1)
		love.graphics.rectangle("line", x + 7, y + 7, 50, 50, 5, 5)
		love.graphics.setColor(1, 0.95, 0.7, shine)
		love.graphics.circle("fill", x + 16, y + 14, 3)
		love.graphics.circle("fill", x + 48, y + 14, 3)
		love.graphics.circle("fill", x + 16, y + 50, 3)
		love.graphics.circle("fill", x + 48, y + 50, 3)
		love.graphics.setColor(1, 0.98, 0.85, 1)
		love.graphics.rectangle("fill", x + 20, y + 16, 24, 6, 3, 3)
		love.graphics.circle("fill", x + 36, y + 22, 6)
		love.graphics.rectangle("fill", x + 26, y + 30, 12, 6, 3, 3)
		love.graphics.circle("fill", x + 32, y + 42, 5)
	end
end

local function draw_crate(self, ox, oy)
	local x, y = self.x + ox, self.y + oy
	love.graphics.setColor(0.62, 0.44, 0.24, 1)
	love.graphics.rectangle("fill", x + 3, y + 3, 58, 58, 5, 5)
	love.graphics.setColor(0.78, 0.58, 0.34, 1)
	love.graphics.rectangle("fill", x + 8, y + 8, 48, 48, 3, 3)
	love.graphics.setColor(0.52, 0.36, 0.2, 1)
	love.graphics.setLineWidth(5)
	love.graphics.line(x + 10, y + 10, x + 54, y + 54)
	love.graphics.line(x + 54, y + 10, x + 10, y + 54)
	love.graphics.setLineWidth(2)
	love.graphics.rectangle("line", x + 3, y + 3, 58, 58, 5, 5)
	love.graphics.setLineWidth(1)
end

local function draw_gate(self, ox, oy)
	local x, y = self.x + ox, self.y + oy
	love.graphics.setColor(0.42, 0.3, 0.66, self.alpha)
	love.graphics.rectangle("fill", x + 4, y, 56, 64, 4, 4)
	love.graphics.setColor(0.78, 0.62, 1.0, self.alpha)
	for i = 0, 3 do
		love.graphics.rectangle("fill", x + 9 + i * 13, y + 4, 5, 56, 2, 2)
	end
	love.graphics.setColor(0.3, 0.2, 0.48, self.alpha)
	love.graphics.rectangle("fill", x + 4, y + 26, 56, 8, 2, 2)
end

local function draw_switch(self, ox, oy)
	local x, y = self.x + ox, self.y + oy
	local open = self.world.gates_open
	love.graphics.setColor(0.3, 0.32, 0.38, 1)
	love.graphics.rectangle("fill", x + 14, y + 44, 36, 14, 4, 4)
	love.graphics.setColor(0.55, 0.58, 0.66, 1)
	love.graphics.rectangle("fill", x + 18, y + 48, 28, 5, 2, 2)
	local angle = open and -0.7 or 0.7
	love.graphics.push()
	love.graphics.translate(x + 32, y + 46)
	love.graphics.rotate(angle)
	love.graphics.setColor(0.85, 0.86, 0.92, 1)
	love.graphics.rectangle("fill", -4, -28, 8, 28, 3, 3)
	love.graphics.setColor(open and 0.4 or 0.95, open and 0.95 or 0.35, 0.4, 1)
	love.graphics.circle("fill", 0, -30, 8)
	love.graphics.pop()
	love.graphics.setColor(open and 0.4 or 0.95, open and 0.95 or 0.35, 0.45, 0.35 + 0.2 * math.sin(self.t * 5))
	love.graphics.circle("fill", x + 32, y + 30, 16)
end

function Block:draw()
	local kind = self.kind
	local ox, oy = 0, 0
	if self.bump_t > 0 then
		oy = -math.sin(self.bump_t / 0.24 * math.pi) * 10
	end
	if kind == "brick" then
		draw_brick(self, ox, oy)
	elseif kind == "itemblock" then
		draw_itemblock(self, ox, oy)
	elseif kind == "crate" then
		draw_crate(self, ox, oy)
	elseif kind == "gate" then
		draw_gate(self, ox, oy)
	elseif kind == "switch" then
		draw_switch(self, ox, oy)
	elseif kind == "oneway" then
		local x, y = self.x, self.y
		love.graphics.setColor(0.56, 0.4, 0.24, 1)
		love.graphics.rectangle("fill", x, y, self.w, 14, 4, 4)
		love.graphics.setColor(0.78, 0.6, 0.38, 1)
		love.graphics.rectangle("fill", x + 2, y + 2, self.w - 4, 6, 3, 3)
		love.graphics.setColor(0.42, 0.3, 0.18, 0.8)
		love.graphics.rectangle("fill", x + 10, y + 12, 5, 6)
		love.graphics.rectangle("fill", x + self.w - 15, y + 12, 5, 6)
	elseif kind == "moveh" or kind == "movev" then
		local x, y = self.x, self.y
		love.graphics.setColor(0.26, 0.46, 0.62, 1)
		love.graphics.rectangle("fill", x, y, self.w, self.h, 7, 7)
		love.graphics.setColor(0.55, 0.82, 0.98, 1)
		love.graphics.rectangle("fill", x + 3, y + 3, self.w - 6, 5, 3, 3)
		love.graphics.setColor(0.95, 0.85, 0.4, 0.6 + 0.4 * math.sin(self.t * 5))
		love.graphics.circle("fill", x + 12, y + 11, 3)
		love.graphics.circle("fill", x + self.w - 12, y + 11, 3)
		love.graphics.setColor(0.4, 0.7, 0.9, 0.25)
		love.graphics.rectangle("fill", x + 8, y + self.h, self.w - 16, 6, 3, 3)
	elseif kind == "crumble" then
		if self.alpha <= 0.02 then
			return
		end
		local x, y = self.x + (self.shake or 0), self.y
		love.graphics.setColor(0.62, 0.56, 0.44, self.alpha)
		love.graphics.rectangle("fill", x, y, self.w, self.h, 5, 5)
		love.graphics.setColor(0.8, 0.74, 0.6, self.alpha)
		love.graphics.rectangle("fill", x + 2, y + 2, self.w - 4, 5, 3, 3)
		love.graphics.setColor(0.3, 0.26, 0.2, self.alpha * 0.8)
		love.graphics.setLineWidth(2)
		love.graphics.line(x + 16, y + 3, x + 22, y + 12, x + 18, y + 16)
		love.graphics.line(x + 42, y + 3, x + 38, y + 11, x + 44, y + 16)
		love.graphics.setLineWidth(1)
	elseif kind == "spring" then
		local squash = self.bounce_t * 8
		local x, y = self.x, self.y + squash
		love.graphics.setColor(0.32, 0.32, 0.38, 1)
		love.graphics.rectangle("fill", x + 8, self.y + self.h - 6, 48, 6, 3, 3)
		love.graphics.setColor(0.85, 0.35, 0.32, 1)
		love.graphics.setLineWidth(4)
		for i = 0, 2 do
			local yy = y + 6 + i * 6
			love.graphics.line(x + 12, yy + 4, x + 52, yy)
			love.graphics.line(x + 12, yy, x + 52, yy + 4)
		end
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.95, 0.95, 0.98, 1)
		love.graphics.rectangle("fill", x + 4, y - 2, 56, 9, 4, 4)
		love.graphics.setColor(0.8, 0.82, 0.9, 0.8)
		love.graphics.rectangle("fill", x + 8, y - 2, 48, 3, 2, 2)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Blocks
