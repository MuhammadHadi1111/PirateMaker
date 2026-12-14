-- The game objects: sprites, coins, enemies and the player.

local settings = require("settings")
local support = require("support")
local Timer = require("timer")

local Z = settings.LEVEL_LAYERS

local function add_to_groups(sprite, groups)
	sprite.groups = {}
	for _, group in ipairs(groups or {}) do
		group:add(sprite)
	end
end

local Generic = {}
Generic.__index = Generic

function Generic.new(pos, image, groups, z)
	local self = setmetatable({}, Generic)
	self.image = image
	self.z = z or Z.main
	local w, h = 0, 0
	if image then
		w, h = image:getDimensions()
	end
	self.rect = support.rect(pos[1], pos[2], w, h)
	self.alive = true
	add_to_groups(self, groups)
	return self
end

function Generic:update(dt) end

function Generic:draw()
	if not self.image then
		return
	end
	love.graphics.setColor(1, 1, 1, self.alpha or 1)
	love.graphics.draw(self.image, self.rect.x, self.rect.y)
end

function Generic:kill()
	self.alive = false
	for i = #self.groups, 1, -1 do
		self.groups[i]:remove(self)
	end
	self.groups = {}
end

-- A block with no image. It only stops the player.
local Block = setmetatable({}, {__index = Generic})
Block.__index = Block

function Block.new(pos, w, h, groups)
	local self = Generic.new(pos, nil, groups)
	setmetatable(self, Block)
	self.rect.w, self.rect.h = w, h
	return self
end

function Block:draw() end

local Cloud = setmetatable({}, {__index = Generic})
Cloud.__index = Cloud

function Cloud.new(pos, image, groups, left_limit)
	local self = Generic.new(pos, image, groups, Z.clouds)
	setmetatable(self, Cloud)
	self.left_limit = left_limit
	self.speed = love.math.random(20, 30)
	return self
end

function Cloud:update(dt)
	self.rect.x = self.rect.x - self.speed * dt
	if self.rect.x <= self.left_limit then
		self:kill()
	end
end

function Cloud:draw()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(self.image, self.rect.x, self.rect.y, 0, self.scale or 1, self.scale or 1)
end

local Animated = setmetatable({}, {__index = Generic})
Animated.__index = Animated

function Animated.new(frames, pos, groups, z)
	local self = Generic.new(pos, frames[1], groups, z)
	setmetatable(self, Animated)
	self.frames = frames
	self.frame_index = 0
	return self
end

function Animated:animate(dt)
	self.frame_index = self.frame_index + settings.ANIMATION_SPEED * dt
	if self.frame_index >= #self.frames then
		self.frame_index = 0
	end
	self.image = self.frames[math.floor(self.frame_index) + 1]
end

function Animated:update(dt)
	self:animate(dt)
end

local Particle = setmetatable({}, {__index = Animated})
Particle.__index = Particle

function Particle.new(frames, pos, groups)
	local self = Animated.new(frames, pos, groups)
	setmetatable(self, Particle)
	support.set_center(self.rect, pos[1], pos[2])
	return self
end

function Particle:animate(dt)
	self.frame_index = self.frame_index + settings.ANIMATION_SPEED * dt
	if self.frame_index < #self.frames then
		self.image = self.frames[math.floor(self.frame_index) + 1]
	else
		self:kill()
	end
end

local Coin = setmetatable({}, {__index = Animated})
Coin.__index = Coin

function Coin.new(coin_type, frames, pos, groups)
	local self = Animated.new(frames, pos, groups)
	setmetatable(self, Coin)
	self.coin_type = coin_type
	support.set_center(self.rect, pos[1], pos[2])
	return self
end

local Spikes = setmetatable({}, {__index = Generic})
Spikes.__index = Spikes

function Spikes.new(image, pos, groups)
	return setmetatable(Generic.new(pos, image, groups), Spikes)
end

local Tooth = setmetatable({}, {__index = Generic})
Tooth.__index = Tooth

function Tooth.new(assets, pos, groups, collision_sprites)
	local self = Generic.new(pos, assets.run_right[1], groups)
	setmetatable(self, Tooth)
	self.assets = assets
	self.frame_index = 0
	self.rect.h = settings.TILE_SIZE
	self.direction = love.math.random(2) == 1 and 1 or -1
	self.orientation = self.direction < 0 and "left" or "right"
	self.speed = 120
	self.collision_sprites = collision_sprites

	local floor_point = {x = self.rect.x + self.rect.w / 2, y = self.rect.y + self.rect.h + 10}
	local has_floor = false
	for _, sprite in ipairs(collision_sprites.items) do
		if support.contains(sprite.rect, floor_point.x, floor_point.y) then
			has_floor = true
			break
		end
	end
	if not has_floor then
		self:kill()
	end
	return self
end

function Tooth:animate(dt)
	local frames = self.assets["run_" .. self.orientation]
	self.frame_index = self.frame_index + settings.ANIMATION_SPEED * dt
	if self.frame_index >= #frames then
		self.frame_index = 0
	end
	self.image = frames[math.floor(self.frame_index) + 1]
end

function Tooth:move(dt)
	local right_gap = {x = self.rect.x + self.rect.w + 1, y = self.rect.y + self.rect.h + 1}
	local right_block = {x = self.rect.x + self.rect.w + 1, y = self.rect.y + self.rect.h / 2}
	local left_gap = {x = self.rect.x - 1, y = self.rect.y + self.rect.h + 1}
	local left_block = {x = self.rect.x - 1, y = self.rect.y + self.rect.h / 2}

	local function solid_at(point)
		for _, sprite in ipairs(self.collision_sprites.items) do
			if support.contains(sprite.rect, point.x, point.y) then
				return true
			end
		end
		return false
	end

	if self.direction > 0 then
		if solid_at(right_block) or not solid_at(right_gap) then
			self.direction = -1
			self.orientation = "left"
		end
	end

	if self.direction < 0 then
		if not solid_at(left_gap) or solid_at(left_block) then
			self.direction = 1
			self.orientation = "right"
		end
	end

	self.rect.x = self.rect.x + self.direction * self.speed * dt
end

function Tooth:update(dt)
	self:animate(dt)
	self:move(dt)
end

local Pearl

local Shell = setmetatable({}, {__index = Generic})
Shell.__index = Shell

function Shell.new(orientation, assets, pos, groups, pearl_image, damage_sprites)
	local self = Generic.new(pos, assets.idle[1], groups)
	setmetatable(self, Shell)
	self.orientation = orientation
	self.frames = assets
	self.flip = orientation == "right"
	self.frame_index = 0
	self.status = "idle"
	self.pearl_image = pearl_image
	self.has_shot = false
	self.attack_cooldown = Timer.new(2000)
	self.damage_sprites = damage_sprites
	self.rect.h = settings.TILE_SIZE
	return self
end

function Shell:draw()
	love.graphics.setColor(1, 1, 1, 1)
	if self.flip then
		love.graphics.draw(self.image, self.rect.x + self.rect.w, self.rect.y, 0, -1, 1)
	else
		love.graphics.draw(self.image, self.rect.x, self.rect.y)
	end
end

function Shell:animate(dt)
	local frames = self.frames[self.status]
	self.frame_index = self.frame_index + settings.ANIMATION_SPEED * dt
	if self.frame_index >= #frames then
		self.frame_index = 0
		if self.has_shot then
			self.attack_cooldown:activate()
			self.has_shot = false
		end
	end
	self.image = frames[math.floor(self.frame_index) + 1]

	if math.floor(self.frame_index) == 2 and self.status == "attack" and not self.has_shot then
		local pearl_direction = {x = self.orientation == "left" and -1 or 1, y = 0}
		local reach = self.orientation == "left" and 50 or 20
		local cx, cy = support.center(self.rect)
		local pos = {cx + pearl_direction.x * reach, cy - 10}
		Pearl.new(pos, pearl_direction, self.pearl_image, {self.groups[1], self.damage_sprites})
		self.has_shot = true
	end
end

function Shell:get_status()
	if not self.player then
		return
	end
	local px, py = support.center(self.player.rect)
	local sx, sy = support.center(self.rect)
	local distance = math.sqrt((px - sx) ^ 2 + (py - sy) ^ 2)
	if distance < 500 and not self.attack_cooldown.active then
		self.status = "attack"
	else
		self.status = "idle"
	end
end

function Shell:update(dt)
	self:get_status()
	self:animate(dt)
	self.attack_cooldown:update()
end

Pearl = setmetatable({}, {__index = Generic})
Pearl.__index = Pearl

function Pearl.new(pos, direction, image, groups)
	local self = Generic.new(pos, image, groups)
	setmetatable(self, Pearl)
	support.set_center(self.rect, pos[1], pos[2])
	self.direction = direction
	self.speed = 150
	self.timer = Timer.new(6000)
	self.timer:activate()
	return self
end

function Pearl:update(dt)
	self.rect.x = self.rect.x + self.direction.x * self.speed * dt
	self.timer:update()
	if not self.timer.active then
		self:kill()
	end
end

local Player = setmetatable({}, {__index = Generic})
Player.__index = Player

function Player.new(pos, assets, groups, collision_sprites, jump_sound)
	local self = Generic.new(pos, assets.idle_right[1], groups)
	setmetatable(self, Player)
	self.assets = assets
	self.frame_index = 0
	self.status = "idle"
	self.orientation = "right"
	self.direction = {x = 0, y = 0}
	local cx, cy = support.center(self.rect)
	self.pos = {x = cx, y = cy}
	self.speed = 300
	self.gravity = 4
	self.on_floor = false
	self.collision_sprites = collision_sprites
	self.hitbox = support.inflate(self.rect, -50, 0)
	self.invul_timer = Timer.new(200)
	self.jump_sound = jump_sound
	self.jump_sound:setVolume(0.2)
	return self
end

function Player:damage()
	if not self.invul_timer.active then
		self.invul_timer:activate()
		self.direction.y = self.direction.y - 1.5
	end
end

function Player:get_status()
	if self.direction.y < 0 then
		self.status = "jump"
	elseif self.direction.y > 1 then
		self.status = "fall"
	else
		self.status = self.direction.x ~= 0 and "run" or "idle"
	end
end

function Player:animate(dt)
	local frames = self.assets[self.status .. "_" .. self.orientation]
	self.frame_index = self.frame_index + settings.ANIMATION_SPEED * dt
	if self.frame_index >= #frames then
		self.frame_index = 0
	end
	self.image = frames[math.floor(self.frame_index) + 1]
	self.alpha = self.invul_timer.active and 0.5 or 1
end

function Player:input()
	if love.keyboard.isDown("right") then
		self.direction.x = 1
		self.orientation = "right"
	elseif love.keyboard.isDown("left") then
		self.direction.x = -1
		self.orientation = "left"
	else
		self.direction.x = 0
	end

	if love.keyboard.isDown("space") and self.on_floor then
		self.direction.y = -2
		self.jump_sound:play()
	end
end

function Player:collision(direction)
	for _, sprite in ipairs(self.collision_sprites.items) do
		if support.overlap(sprite.rect, self.hitbox) then
			if direction == "horizontal" then
				if self.direction.x > 0 then
					self.hitbox.x = sprite.rect.x - self.hitbox.w
				elseif self.direction.x < 0 then
					self.hitbox.x = sprite.rect.x + sprite.rect.w
				end
				local cx = self.hitbox.x + self.hitbox.w / 2
				self.rect.x = cx - self.rect.w / 2
				self.pos.x = cx
			else
				if self.direction.y < 0 then
					self.hitbox.y = sprite.rect.y + sprite.rect.h
				elseif self.direction.y > 0 then
					self.hitbox.y = sprite.rect.y - self.hitbox.h
				end
				local cy = self.hitbox.y + self.hitbox.h / 2
				self.rect.y = cy - self.rect.h / 2
				self.pos.y = cy
				self.direction.y = 0
			end
		end
	end
end

function Player:move(dt)
	self.pos.x = self.pos.x + self.direction.x * self.speed * dt
	self.hitbox.x = math.floor(self.pos.x + 0.5) - self.hitbox.w / 2
	self.rect.x = self.hitbox.x + self.hitbox.w / 2 - self.rect.w / 2
	self:collision("horizontal")

	self.pos.y = self.pos.y + self.direction.y * self.speed * dt
	self.hitbox.y = math.floor(self.pos.y + 0.5) - self.hitbox.h / 2
	self.rect.y = self.hitbox.y + self.hitbox.h / 2 - self.rect.h / 2
	self:collision("vertical")
end

function Player:apply_gravity(dt)
	self.direction.y = self.direction.y + self.gravity * dt
	self.rect.y = self.rect.y + self.direction.y
end

function Player:check_on_floor()
	local floor_rect = support.rect(self.hitbox.x, self.hitbox.y + self.hitbox.h, self.hitbox.w, 2)
	self.on_floor = false
	for _, sprite in ipairs(self.collision_sprites.items) do
		if support.overlap(sprite.rect, floor_rect) then
			self.on_floor = true
			break
		end
	end
end

function Player:update(dt)
	self:input()
	self:apply_gravity(dt)
	self:move(dt)
	self:check_on_floor()
	self.invul_timer:update()

	self:get_status()
	self:animate(dt)
end

return {
	Generic = Generic,
	Block = Block,
	Cloud = Cloud,
	Animated = Animated,
	Particle = Particle,
	Coin = Coin,
	Spikes = Spikes,
	Tooth = Tooth,
	Shell = Shell,
	Pearl = Pearl,
	Player = Player,
}
