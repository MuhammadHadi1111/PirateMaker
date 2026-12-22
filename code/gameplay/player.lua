-- The player pirate: platforming physics with coyote time, jump buffering,
-- variable jump height, water swimming, ice friction, power-ups, health,
-- lives, costumes and animation.

local settings = require("settings")
local support = require("support")
local Input = require("core.input")
local Audio = require("core.audio")
local Skins = require("core.skins")
local Effects = require("core.effects")
local Save = require("core.save")

local TILE = settings.TILE_SIZE
local Player = {}
Player.__index = Player

local BASE_SPEED = 275
local RUN_SPEED = 355
local ACCEL_GROUND = 2600
local ACCEL_AIR = 1900
local FRICTION_GROUND = 2400
local FRICTION_ICE = 420
local FRICTION_AIR = 520
local JUMP_SPEED = 655
local DOUBLE_JUMP_SPEED = 585
local GRAVITY = 1900
local GRAVITY_HOLD = 1500
local MAX_FALL = 920
local COYOTE_TIME = 0.1
local JUMP_BUFFER = 0.13

function Player.new(world, feet_x, feet_y, skin_id)
	local self = setmetatable({}, Player)
	self.world = world
	self.w = 44
	self.h = 60
	self.x = feet_x - self.w / 2
	self.y = feet_y - self.h
	self.vx = 0
	self.vy = 0
	self.facing = 1
	self.on_ground = false
	self.was_on_ground = false
	self.on_platform = nil
	self.on_ice = false
	self.in_water = false
	self.was_in_water = false
	self.coyote = 0
	self.jump_buffer = 0
	self.jumps_left = 1
	self.jumping = false
	self.max_hp = settings.MAX_HEARTS or 3
	self.hp = self.max_hp
	self.invul = 0
	self.hurt_lock = 0
	self.dead = false
	self.dead_timer = 0
	self.dead_vy = 0
	self.powerups = {feather = false, boots = false, shield = false, magnet = false}
	self.stomp_combo = 0
	self.anim_time = 0
	self.status = "idle"
	self.frame_index = 1
	self.skin = skin_id or "classic"
	self.land_squash = 0
	self.rect = {x = self.x, y = self.y, w = self.w, h = self.h}
	self.trail_timer = 0
	self.swim_timer = 0
	self.dash_ok = true
	return self
end

function Player:set_skin(skin_id)
	self.skin = skin_id or "classic"
end

function Player:get_center()
	return self.x + self.w / 2, self.y + self.h / 2
end

function Player:sync_rect()
	self.rect.x, self.rect.y = self.x, self.y
end

function Player:col()
	return math.floor(self.x / TILE) + 1, math.floor(self.y / TILE) + 1
end

local function cell_solid(world, col, row)
	return world:cell_solid(col, row)
end

function Player:resolve_horizontal()
	local world = self.world
	local top = math.floor(self.y / TILE) + 1
	local bottom = math.floor((self.y + self.h - 0.01) / TILE) + 1
	local hit = false
	if self.vx > 0 then
		local col = math.floor((self.x + self.w - 0.01) / TILE) + 1
		for row = top, bottom do
			if cell_solid(world, col, row) then
				self.x = (col - 1) * TILE - self.w
				self.vx = 0
				hit = true
				break
			end
		end
	elseif self.vx < 0 then
		local col = math.floor(self.x / TILE) + 1
		for row = top, bottom do
			if cell_solid(world, col, row) then
				self.x = col * TILE
				self.vx = 0
				hit = true
				break
			end
		end
	end
	return hit
end

function Player:resolve_vertical(prev_bottom, dt)
	local world = self.world
	local left = math.floor((self.x + 4) / TILE) + 1
	local right = math.floor((self.x + self.w - 4 - 0.01) / TILE) + 1
	local landed = false
	local platform_landed = nil
	if self.vy >= 0 then
		local row = math.floor((self.y + self.h) / TILE) + 1
		for col = left, right do
			if cell_solid(world, col, row) then
				self.y = (row - 1) * TILE - self.h
				self.vy = 0
				landed = true
				local kind = world:cell_block_kind(col, row)
				if kind == "crate" then
					world:stomp_cell(col, row, self)
					self.vy = -240
					landed = false
				elseif kind == "ice" then
					self.on_ice = true
				end
				break
			end
		end
		-- one-way and moving platforms
		for _, platform in ipairs(world.platforms) do
			if platform.active and platform.collides and not landed then
				local px, py, pw, ph = platform.rect.x, platform.rect.y, platform.rect.w, platform.rect.h
				if self.x + self.w > px + 6 and self.x < px + pw - 6 then
					local new_bottom = self.y + self.h
					if prev_bottom <= py + 12 and new_bottom >= py and new_bottom <= py + ph + 14 then
						self.y = py - self.h
						self.vy = 0
						landed = true
						platform_landed = platform
						break
					end
				end
			end
		end
	else
		local row = math.floor(self.y / TILE) + 1
		for col = left, right do
			if cell_solid(world, col, row) then
				self.y = row * TILE
				self.vy = 0
				world:bump_block(col, row, self)
				break
			end
		end
	end
	return landed, platform_landed
end

function Player:check_liquid()
	local world = self.world
	local cx = self.x + self.w / 2
	local liquid_feet = world:liquid_at_point(cx, self.y + self.h - 8)
	local liquid_mid = world:liquid_at_point(cx, self.y + self.h / 2)
	self.in_water = (liquid_feet == "water") or (liquid_mid == "water" and self.vy > 0 and false)
	if liquid_feet == "lava" or liquid_mid == "lava" then
		self.world:emit("fire", cx, self.y + self.h, {count = 8})
		self.world:emit("spark", cx, self.y + self.h, {count = 6})
		Audio.play("splash", {pitch = 0.7})
		if self:damage(1, cx) then
			self.vy = -560
		else
			self.vy = -420
		end
		self.on_ground = false
	end
	if self.in_water and not self.was_in_water then
		self.world:emit("splash", cx, self.y + self.h, {count = 10})
		Audio.play("splash", {volume = 0.6})
	end
	self.was_in_water = self.in_water
end

function Player:update(dt)
	local world = self.world
	self:sync_rect()
	self.anim_time = self.anim_time + dt
	if self.dead then
		self.dead_timer = self.dead_timer - dt
		self.dead_vy = self.dead_vy + 1700 * dt
		self.y = self.y + self.dead_vy * dt
		return
	end

	if self.invul > 0 then
		self.invul = math.max(0, self.invul - dt)
	end
	if self.hurt_lock > 0 then
		self.hurt_lock = math.max(0, self.hurt_lock - dt)
	end
	if self.land_squash > 0 then
		self.land_squash = math.max(0, self.land_squash - dt * 5)
	end

	-- Carry the player with a moving platform.
	if self.on_platform and self.on_platform.active then
		local platform = self.on_platform
		if platform.dx and platform.kind == "moveh" then
			self.x = self.x + platform.dx
		end
		if platform.dy and platform.kind == "movev" then
			self.y = self.y + platform.dy
		end
	end

	-- Horizontal input
	local move = 0
	if self.hurt_lock <= 0 then
		if Input.down("left") then
			move = move - 1
		end
		if Input.down("right") then
			move = move + 1
		end
	end
	local running = Input.down("run")
	local max_speed = (running and RUN_SPEED or BASE_SPEED) * (self.powerups.boots and 1.3 or 1)
	if self.in_water then
		max_speed = max_speed * 0.72
	end
	local accel = self.on_ground and ACCEL_GROUND or ACCEL_AIR
	local friction = self.on_ground and (self.on_ice and FRICTION_ICE or FRICTION_GROUND) or FRICTION_AIR
	if move ~= 0 then
		self.vx = support.approach(self.vx, move * max_speed, accel * dt)
		if self.hurt_lock <= 0 then
			self.facing = move
		end
	else
		self.vx = support.approach(self.vx, 0, friction * dt)
	end

	-- Jumping
	if Input.pressed("jump") then
		self.jump_buffer = JUMP_BUFFER
	else
		self.jump_buffer = math.max(0, self.jump_buffer - dt)
	end
	if self.on_ground then
		self.coyote = COYOTE_TIME
		self.jumps_left = self.powerups.feather and 1 or 0
		self.jumping = false
	else
		self.coyote = math.max(0, self.coyote - dt)
	end

	if self.in_water then
		if Input.down("jump") or self.jump_buffer > 0 then
			self.vy = support.approach(self.vy, -230, 1300 * dt)
			self.jump_buffer = 0
		end
		self.swim_timer = self.swim_timer + dt
		if self.swim_timer > 0.6 then
			self.swim_timer = 0
			world:emit("bubble", self.x + self.w / 2, self.y + 10, {})
		end
	elseif self.jump_buffer > 0 then
		if self.coyote > 0 then
			self.vy = -JUMP_SPEED
			self.on_ground = false
			self.on_platform = nil
			self.coyote = 0
			self.jump_buffer = 0
			self.jumping = true
			self.land_squash = -0.5
			Audio.play(self.powerups.boots and "jump" or "jump", {random_pitch = 0.08, pitch = self.powerups.boots and 1.15 or nil})
			world:emit("dust", self.x + self.w / 2, self.y + self.h, {count = 5})
			Save.add_stat("jumps", 1)
			world:on_player_jump()
		elseif self.powerups.feather and self.jumps_left > 0 then
			self.vy = -DOUBLE_JUMP_SPEED
			self.jumps_left = self.jumps_left - 1
			self.jump_buffer = 0
			self.jumping = true
			Audio.play("jump2")
			world:emit("ring", self.x + self.w / 2, self.y + self.h, {size = 10, size_end = 70, color = {0.6, 0.9, 1, 0.8}})
			world:emit("magic", self.x + self.w / 2, self.y + self.h, {count = 6, color = {0.6, 0.9, 1, 1}})
			world:on_player_jump()
		end
	end
	-- Variable jump height: let go early for a shorter hop.
	if Input.released("jump") and self.vy < -220 and self.jumping then
		self.vy = self.vy * 0.48
		self.jumping = false
	end
	if self.vy >= 0 then
		self.jumping = false
	end

	-- Gravity
	if self.in_water then
		self.vy = self.vy + 420 * dt
		if self.vy > 190 then
			self.vy = support.approach(self.vy, 190, 900 * dt)
		end
	else
		local gravity = GRAVITY
		if self.vy < 0 and Input.down("jump") then
			gravity = GRAVITY_HOLD
		end
		self.vy = self.vy + gravity * dt
		if self.vy > MAX_FALL then
			self.vy = MAX_FALL
		end
	end

	-- Move and collide
	local prev_bottom = self.y + self.h
	self.x = self.x + self.vx * dt
	self:resolve_horizontal()
	self.y = self.y + self.vy * dt
	local landed, platform_landed = self:resolve_vertical(prev_bottom, dt)

	self.was_on_ground = self.on_ground
	self.on_ground = landed
	self.on_platform = platform_landed
	if not landed then
		self.on_ice = false
	end

	if landed then
		if not self.was_on_ground then
			self.land_squash = 1
			if self.vy >= 0 then
				world:emit("dust", self.x + self.w / 2, self.y + self.h, {count = 4})
			end
			world:on_player_land(self)
			if self.stomp_combo > 0 then
				self.stomp_combo = 0
			end
		end
		if platform_landed then
			local kind = platform_landed.kind
			if kind == "spring" then
				self.vy = -980
				self.on_ground = false
				self.on_platform = nil
				self.jumping = true
				Audio.play("spring")
				platform_landed:bounce()
				world:emit("ring", platform_landed.rect.x + platform_landed.rect.w / 2, platform_landed.rect.y, {size = 10, size_end = 80, color = {1, 0.8, 0.4, 0.8}})
			elseif kind == "crumble" then
				platform_landed:step_on()
			end
		end
	elseif self.was_on_ground and self.vy >= 0 and self.coyote > 0 then
		-- walked off a ledge; coyote time covers the short gap
	end

	-- Liquids, pits, hazards
	self:check_liquid()
	if self.y > world.pit_y then
		self:die(true)
		return
	end

	-- Speed boots trail
	if self.powerups.boots and math.abs(self.vx) > 320 then
		self.trail_timer = self.trail_timer - dt
		if self.trail_timer <= 0 then
			self.trail_timer = 0.045
			world:emit("trail", self.x + self.w / 2 - self.facing * 16, self.y + self.h - 8, {
				size = 8, life = 0.22, color = {1, 0.7, 0.3, 0.5},
			})
		end
	end

	-- Animation status
	if not self.on_ground then
		if self.vy < -40 then
			self.status = "jump"
		else
			self.status = "fall"
		end
	else
		if math.abs(self.vx) > 24 then
			self.status = "run"
		else
			self.status = "idle"
		end
	end
	self:sync_rect()
end

function Player:animate()
	local orientation = self.facing < 0 and "left" or "right"
	local key = self.status .. "_" .. orientation
	local frames = Skins.frames(self.skin)
	local list = frames[key] or frames["idle_" .. orientation]
	if not list or #list == 0 then
		return nil
	end
	local speed = 10
	if self.status == "run" then
		speed = 8 + math.abs(self.vx) / 55
	elseif self.status == "idle" then
		speed = 5
	elseif self.status == "jump" or self.status == "fall" then
		speed = 0.001
	end
	local index = math.floor(self.anim_time * speed) % #list + 1
	self.frame_index = index
	return list[index]
end

function Player:draw()
	local image = self:animate()
	if not image then
		return
	end
	local cx = self.x + self.w / 2
	local feet = self.y + self.h + 4
	local alpha = 1
	if self.invul > 0 and not self.dead then
		alpha = 0.45 + 0.35 * math.abs(math.sin(self.anim_time * 26))
	end
	-- Squash and stretch
	local squash_y = 1
	local squash_x = 1
	if self.land_squash > 0 then
		squash_y = 1 - self.land_squash * 0.18
		squash_x = 1 + self.land_squash * 0.12
	elseif not self.on_ground then
		local stretch = math.max(-0.12, math.min(0.14, -self.vy / 4200))
		squash_y = 1 + stretch
		squash_x = 1 - stretch * 0.7
	end

	-- Shield bubble behind the pirate
	if self.powerups.shield and not self.dead then
		local pulse = 1 + math.sin(self.anim_time * 5) * 0.06
		love.graphics.setColor(0.35, 0.85, 0.95, 0.16)
		love.graphics.circle("fill", cx, self.y + self.h / 2, 44 * pulse)
		love.graphics.setColor(0.55, 0.95, 1, 0.65)
		love.graphics.setLineWidth(2.5)
		love.graphics.circle("line", cx, self.y + self.h / 2, 44 * pulse)
		love.graphics.setLineWidth(1)
	end
	if self.powerups.magnet and not self.dead then
		love.graphics.setColor(0.95, 0.4, 0.45, 0.5 + 0.2 * math.sin(self.anim_time * 6))
		love.graphics.setLineWidth(2)
		love.graphics.arc("line", "open", cx, self.y + self.h / 2, 54, -0.9, 0.9)
		love.graphics.setLineWidth(1)
	end

	love.graphics.setColor(1, 1, 1, alpha)
	if self.dead then
		love.graphics.draw(image, cx, self.y + self.h / 2, self.anim_time * 4 * -self.facing, squash_x, squash_y, 50, 32)
	else
		love.graphics.push()
		love.graphics.translate(cx, feet - 32)
		love.graphics.scale(squash_x, squash_y)
		love.graphics.draw(image, 0, 0, 0, 1, 1, 50, 32)
		love.graphics.pop()
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Player:damage(amount, source_x, silent)
	if self.dead or self.world.state ~= "playing" then
		return false
	end
	if self.invul > 0 then
		return false
	end
	amount = amount or 1
	-- A shield power-up eats one hit.
	if self.powerups.shield and not self.in_water then
		self.powerups.shield = false
		self.invul = 0.9
		self.hurt_lock = 0.18
		if source_x then
			self.vx = support.sign(self.x + self.w / 2 - source_x) * 240
			self.vy = -260
		end
		Audio.play("shield_break")
		self.world:emit("ring", self.x + self.w / 2, self.y + self.h / 2, {size = 20, size_end = 96, color = {0.5, 0.9, 1, 0.9}})
		self.world:emit("magic", self.x + self.w / 2, self.y + self.h / 2, {count = 10, color = {0.5, 0.9, 1, 1}})
		Effects.shake(4, 0.2)
		return false
	end
	self.hp = self.hp - amount
	self.invul = 1.7
	self.hurt_lock = 0.24
	self.stomp_combo = 0
	if source_x then
		self.vx = support.sign(self.x + self.w / 2 - source_x) * 280
	end
	self.vy = -380
	self.on_ground = false
	self.on_platform = nil
	if not silent then
		Audio.play("hurt")
		Effects.damage_flash()
		Effects.shake(7, 0.3)
	end
	self.world:emit("hurt", self.x + self.w / 2, self.y + self.h / 2, {})
	self.world:on_player_hurt(amount)
	if self.hp <= 0 then
		self:die()
	end
	return true
end

function Player:heal(amount)
	if self.dead then
		return false
	end
	amount = amount or 1
	if self.hp >= self.max_hp then
		return false
	end
	self.hp = math.min(self.max_hp, self.hp + amount)
	Audio.play("heal")
	self.world:emit("heal", self.x + self.w / 2, self.y + self.h / 2, {})
	return true
end

function Player:give_powerup(kind)
	if self.dead then
		return
	end
	if kind == "shield" then
		self.powerups.shield = true
		Audio.play("shield")
		self.world:emit("ring", self.x + self.w / 2, self.y + self.h / 2, {size = 14, size_end = 80, color = {0.5, 0.9, 1, 0.9}})
	elseif kind == "feather" then
		self.powerups.feather = true
		self.jumps_left = 1
		Audio.play("powerup")
		self.world:emit("magic", self.x + self.w / 2, self.y + self.h / 2, {count = 12, color = {0.5, 0.85, 1, 1}})
	elseif kind == "boots" then
		self.powerups.boots = true
		Audio.play("powerup")
		self.world:emit("magic", self.x + self.w / 2, self.y + self.h / 2, {count = 12, color = {1, 0.7, 0.3, 1}})
	elseif kind == "magnet" then
		self.powerups.magnet = true
		Audio.play("powerup")
		self.world:emit("magic", self.x + self.w / 2, self.y + self.h / 2, {count = 12, color = {1, 0.45, 0.5, 1}})
	end
	self.world:on_powerup(kind)
end

function Player:die(silent)
	if self.dead then
		return
	end
	self.dead = true
	self.dead_timer = silent and 0.8 or 1.25
	self.dead_vy = silent and -200 or -560
	self.vx = 0
	self.vy = 0
	self.hp = 0
	self.stomp_combo = 0
	if not silent then
		Audio.play("die")
	end
	self.world:on_player_died(silent)
end

function Player:revive(feet_x, feet_y)
	self.dead = false
	self.dead_timer = 0
	self.dead_vy = 0
	self.hp = self.max_hp
	self.x = feet_x - self.w / 2
	self.y = feet_y - self.h
	self.vx, self.vy = 0, 0
	self.invul = 2.0
	self.hurt_lock = 0
	self.on_ground = false
	self.on_platform = nil
	self.on_ice = false
	self.in_water = false
	self.was_in_water = false
	self.jumps_left = 1
	self.jumping = false
	self.powerups = {feather = false, boots = false, shield = false, magnet = false}
	self.stomp_combo = 0
	self.status = "idle"
	self.facing = 1
	self:sync_rect()
end

function Player:bounce(power)
	self.vy = -(power or 420)
	self.on_ground = false
	self.on_platform = nil
	self.jumping = false
	if self.powerups.feather then
		self.jumps_left = 1
	end
end

function Player:is_invulnerable()
	return self.invul > 0
end

return Player
