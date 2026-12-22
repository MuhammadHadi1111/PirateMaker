-- Pickups: coins, gems, star coins, hearts, extra lives and power-ups.
-- Each pickup bobs in place and is pulled toward the player by the magnet.

local settings = require("settings")
local support = require("support")
local Audio = require("core.audio")
local Save = require("core.save")
local Assets = require("core.assets")
local UI = require("core.ui")

local TILE = settings.TILE_SIZE
local Pickups = {}
local Pickup = {}
Pickup.__index = Pickup

local POWERUP_CYCLE = {"feather", "shield", "boots", "magnet"}

Pickups.INFO = {
	gold = {score = 100, stat = "coins", sound = "coin", color = {1.0, 0.84, 0.25}},
	silver = {score = 250, stat = "silver", sound = "coin_silver", color = {0.82, 0.86, 0.94}},
	diamond = {score = 500, stat = "diamonds", sound = "coin_diamond", color = {0.45, 0.9, 1.0}},
	star = {score = 1000, stat = "stars", sound = "star", color = {1.0, 0.86, 0.3}},
	heart = {score = 0, sound = "heal", color = {0.92, 0.32, 0.36}},
	life = {score = 500, sound = "oneup", color = {0.45, 0.9, 0.45}},
	powerup = {score = 100, sound = "powerup", color = {0.4, 0.85, 0.55}},
	magnet = {score = 100, sound = "powerup", color = {0.9, 0.35, 0.4}},
	boots = {score = 100, sound = "powerup", color = {0.95, 0.65, 0.3}},
	feather = {score = 100, sound = "powerup", color = {0.45, 0.8, 0.98}},
	shield = {score = 100, sound = "powerup", color = {0.4, 0.85, 0.9}},
}

Pickups.GLYPH = {
	powerup = "?",
	magnet = "M",
	boots = ">",
	feather = "^",
	shield = "U",
	life = "1",
}

function Pickups.new(world, kind, cx, cy, opts)
	opts = opts or {}
	local self = setmetatable({}, Pickup)
	self.world = world
	self.kind = kind
	self.x = cx
	self.y = cy
	self.base_x = cx
	self.base_y = cy
	self.w = 34
	self.h = 34
	self.t = love.math.random() * 6.28
	self.alive = true
	self.collected = false
	self.pulled = false
	self.vx = opts.vx or 0
	self.vy = opts.vy or 0
	self.flying = opts.flying or false
	self.delay = opts.delay or 0
	self.info = Pickups.INFO[kind] or Pickups.INFO.gold
	if kind == "star" then
		self.w, self.h = 44, 44
	end
	return self
end

function Pickup:rect()
	local half = self.w / 2
	return {x = self.x - half, y = self.y - half + math.sin(self.t * 3) * 4, w = self.w, h = self.h}
end

function Pickup:update(dt)
	self.t = self.t + dt
	if self.delay > 0 then
		self.delay = self.delay - dt
		return
	end
	-- Flying rewards pop up out of item blocks.
	if self.flying then
		self.vy = self.vy + 1500 * dt
		self.x = self.x + self.vx * dt
		self.y = self.y + self.vy * dt
		if self.vy > 0 then
			self.flying = false
			self.base_x, self.base_y = self.x, self.y
		end
		return
	end
	local player = self.world.player
	local coin_like = self.kind == "gold" or self.kind == "silver" or self.kind == "diamond" or self.kind == "star"
	if coin_like and player and not player.dead then
		local px, py = player:get_center()
		local dx, dy = px - self.x, py - self.y
		local dist_sq = dx * dx + dy * dy
		local radius = player.powerups.magnet and 270 or 62
		if dist_sq < radius * radius and (player.powerups.magnet or dist_sq < 62 * 62) then
			local dist = math.sqrt(dist_sq) + 0.001
			local pull = player.powerups.magnet and 760 or 420
			self.x = self.x + dx / dist * pull * dt
			self.y = self.y + dy / dist * pull * dt
			self.pulled = true
		elseif self.pulled then
			-- drift back to the base position
			self.x = support.approach(self.x, self.base_x, 120 * dt)
			self.y = support.approach(self.y, self.base_y, 120 * dt)
		end
	end
end

function Pickup:collect(player)
	if self.collected then
		return
	end
	self.collected = true
	self.alive = false
	local world = self.world
	local info = self.info
	local kind = self.kind
	if kind == "gold" or kind == "silver" or kind == "diamond" then
		Audio.play(info.sound, {random_pitch = 0.06})
		world:emit("coin", self.x, self.y, {color = info.color})
		Save.add_stat(info.stat, 1)
	elseif kind == "star" then
		Audio.play("star")
		world:emit("sparkle", self.x, self.y, {count = 16})
		world:emit("ring", self.x, self.y, {size = 16, size_end = 110, color = {1, 0.86, 0.3, 0.9}})
		Save.add_stat("stars", 1)
		world:on_star_coin(self.x, self.y)
	elseif kind == "heart" then
		if not player:heal(1) then
			world:add_score(50, self.x, self.y)
		end
	elseif kind == "life" then
		world.lives = world.lives + 1
		Audio.play("oneup")
		world:emit("heal", self.x, self.y, {})
		world:add_score(info.score, self.x, self.y)
		UI.toast("Extra life!", {kind = "good", duration = 1.6})
	elseif kind == "powerup" then
		local pick = POWERUP_CYCLE[(world.powerup_cycle % #POWERUP_CYCLE) + 1]
		world.powerup_cycle = world.powerup_cycle + 1
		player:give_powerup(pick)
		world:add_score(info.score, self.x, self.y)
	elseif kind == "magnet" or kind == "boots" or kind == "feather" or kind == "shield" then
		player:give_powerup(kind)
		world:emit("magic", self.x, self.y, {count = 12, color = info.color})
		world:add_score(info.score, self.x, self.y)
	end
	if (info.score or 0) > 0 and kind ~= "powerup" and kind ~= "magnet" and kind ~= "boots" and kind ~= "feather" and kind ~= "shield" then
		world:add_score(info.score, self.x, self.y)
	end
	world:on_pickup(self)
end

local function draw_star_coin(self, half)
	local pulse = 1 + math.sin(self.t * 4) * 0.08
	love.graphics.setColor(1, 0.85, 0.3, 0.18)
	love.graphics.circle("fill", self.x, self.y, 26 * pulse)
	UI.star(self.x, self.y, 15 * pulse, {1.0, 0.86, 0.32})
	love.graphics.setColor(1, 1, 1, 0.5 + 0.3 * math.sin(self.t * 7))
	love.graphics.circle("fill", self.x - 12, self.y - 12, 2)
end

local function draw_heart(self)
	UI.heart(self.x, self.y + math.sin(self.t * 3) * 4, 28, {0.95, 0.32, 0.38})
end

local function draw_badge(self, kind)
	local info = Pickups.INFO[kind] or Pickups.INFO.powerup
	local glyph = Pickups.GLYPH[kind] or "?"
	local y = self.y + math.sin(self.t * 3) * 4
	local pulse = 1 + math.sin(self.t * 5) * 0.06
	love.graphics.setColor(info.color[1], info.color[2], info.color[3], 0.22)
	love.graphics.circle("fill", self.x, y, 24 * pulse)
	love.graphics.setColor(info.color[1] * 0.35, info.color[2] * 0.35, info.color[3] * 0.35, 0.95)
	love.graphics.circle("fill", self.x, y, 16)
	love.graphics.setColor(info.color)
	love.graphics.setLineWidth(2.5)
	love.graphics.circle("line", self.x, y, 16)
	love.graphics.setLineWidth(1)
	UI.print(glyph, self.x, y - 10, 18, {1, 1, 1, 0.95}, "center")
end

function Pickup:draw()
	if self.collected then
		return
	end
	local kind = self.kind
	local y = self.y
	if not self.flying and not self.pulled then
		y = self.y + math.sin(self.t * 3) * 4
	end
	local bob = y - self.y
	if kind == "gold" or kind == "silver" or kind == "diamond" then
		local frames = kind == "gold" and Assets.get("gold") or (kind == "silver" and Assets.get("silver") or Assets.get("diamond"))
		if frames then
			local frame = frames[math.floor(self.t * 8) % #frames + 1]
			if kind == "diamond" then
				love.graphics.setColor(0.5, 0.9, 1, 0.16)
				love.graphics.circle("fill", self.x, y, 22)
				love.graphics.setColor(1, 1, 1, 1)
			end
			love.graphics.draw(frame, self.x - 16, y - 16)
		end
	elseif kind == "star" then
		local kept = self.y
		self.y = y
		draw_star_coin(self, 22)
		self.y = kept
	elseif kind == "heart" then
		local kept = self.y
		self.y = y
		draw_heart(self)
		self.y = kept
	else
		local kept = self.y
		self.y = y
		draw_badge(self, kind)
		self.y = kept
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- A single-block reward that flies up out of an item block.
function Pickups.spawn_from_block(world, kind, col, row)
	local cx = (col - 0.5) * TILE
	local cy = (row - 0.5) * TILE - 10
	local pickup = Pickups.new(world, kind, cx, cy, {flying = true, vy = -520, vx = 0})
	if kind == "gold" or kind == "silver" or kind == "diamond" or kind == "star" then
		pickup.flying = true
		pickup.vy = -560
	else
		pickup.flying = true
		pickup.vy = -420
	end
	world:add_pickup(pickup)
	return pickup
end

return Pickups
