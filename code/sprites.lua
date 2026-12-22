-- Basic sprite primitives shared by the editor, the level runtime and the
-- menu backgrounds: still images, frame animations, clouds and burst effects.

local settings = require("settings")
local support = require("support")

local Z = settings.LEVEL_LAYERS

local function add_to_groups(sprite, groups)
	sprite.groups = sprite.groups or {}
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
	local x, y
	if type(pos) == "table" then
		x, y = pos[1] or pos.x or 0, pos[2] or pos.y or 0
	end
	self.rect = support.rect(x or 0, y or 0, w, h)
	self.alive = true
	self.alpha = 1
	self.tint = {1, 1, 1}
	self.flip_x = false
	self.scale = 1
	self.rotation = 0
	add_to_groups(self, groups)
	return self
end

function Generic:update(dt) end

function Generic:draw()
	if not self.image then
		return
	end
	local tint = self.tint or {1, 1, 1}
	local alpha = self.alpha or 1
	love.graphics.setColor(tint[1], tint[2], tint[3], alpha * (tint[4] or 1))
	if self.rotation ~= 0 then
		local cx, cy = support.center(self.rect)
		love.graphics.draw(self.image, cx, cy, self.rotation, self.flip_x and -(self.scale or 1) or (self.scale or 1), self.scale or 1, self.rect.w / 2, self.rect.h / 2)
	elseif self.flip_x then
		love.graphics.draw(self.image, self.rect.x + self.rect.w, self.rect.y, 0, -(self.scale or 1), self.scale or 1)
	elseif self.scale ~= 1 then
		love.graphics.draw(self.image, self.rect.x, self.rect.y, 0, self.scale, self.scale)
	else
		love.graphics.draw(self.image, self.rect.x, self.rect.y)
	end
end

function Generic:kill()
	self.alive = false
	for i = #(self.groups or {}), 1, -1 do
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

-- A cloud that drifts left and removes itself at the edge.
local Cloud = setmetatable({}, {__index = Generic})
Cloud.__index = Cloud

function Cloud.new(pos, image, groups, left_limit)
	local self = Generic.new(pos, image, groups, Z.clouds)
	setmetatable(self, Cloud)
	self.left_limit = left_limit
	self.speed = love.math.random(20, 30)
	self.scale = 1
	return self
end

function Cloud:update(dt)
	self.rect.x = self.rect.x - self.speed * dt
	if self.rect.x <= self.left_limit then
		self:kill()
	end
end

function Cloud:draw()
	local tint = self.tint or {1, 1, 1}
	love.graphics.setColor(tint[1], tint[2], tint[3], self.alpha or 1)
	local scale = self.scale or 1
	love.graphics.draw(self.image, self.rect.x, self.rect.y, 0, scale, scale)
end

-- A sprite that cycles through a list of frames.
local Animated = setmetatable({}, {__index = Generic})
Animated.__index = Animated

function Animated.new(frames, pos, groups, z, speed)
	local self = Generic.new(pos, frames[1], groups, z)
	setmetatable(self, Animated)
	self.frames = frames
	self.frame_index = 0
	self.speed = speed or settings.ANIMATION_SPEED
	self.image = frames[1]
	if self.image then
		self.rect.w, self.rect.h = self.image:getDimensions()
	end
	return self
end

function Animated:set_frames(frames)
	self.frames = frames
	self.frame_index = 0
	self.image = frames[1]
end

function Animated:animate(dt)
	if not self.frames or #self.frames == 0 then
		return
	end
	self.frame_index = self.frame_index + self.speed * dt
	if self.frame_index >= #self.frames then
		self.frame_index = self.frame_index % #self.frames
	end
	self.image = self.frames[math.floor(self.frame_index) + 1]
end

function Animated:update(dt)
	self:animate(dt)
end

-- A one-shot animation that removes itself after the last frame.
local Particle = setmetatable({}, {__index = Animated})
Particle.__index = Particle

function Particle.new(frames, pos, groups)
	local self = Animated.new(frames, pos, groups)
	setmetatable(self, Particle)
	support.set_center(self.rect, pos[1] or pos.x or 0, pos[2] or pos.y or 0)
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

return {
	Generic = Generic,
	Block = Block,
	Cloud = Cloud,
	Animated = Animated,
	Particle = Particle,
}
