-- Six multi-phase bosses. Each boss has three phases with three weak-point
-- hits per phase. Bosses attack in patterns, then open a rest window where
-- their glowing weak point can be stomped.

local settings = require("settings")
local support = require("support")
local Audio = require("core.audio")
local Effects = require("core.effects")

local TILE = settings.TILE_SIZE
local Bosses = {}
local Boss = {}
Boss.__index = Boss

local function rnd(low, high)
	return low + love.math.random() * (high - low)
end

local function player_center(boss)
	local player = boss.world.player
	if player then
		return player:get_center()
	end
	return boss.arena.center or boss.x, boss.ground_y
end

-- Return the velocity that sends a projectile from (x, y) to the player's
-- position with the given horizontal speed and gravity.
local function lob_velocity(boss, from_x, from_y, speed, gravity)
	local px, py = player_center(boss)
	local dx = px - from_x
	local dy = py - from_y
	local dir = dx >= 0 and 1 or -1
	local vx = dir * speed
	local time = math.max(0.35, math.abs(dx) / speed)
	local vy = dy / time - 0.5 * gravity * time
	return vx, vy
end

-- Base boss state machine ----------------------------------------------------

function Bosses.new(world, kind, feet_x, feet_y, opts)
	local def = Bosses.defs[kind]
	if not def then
		return nil
	end
	local self = setmetatable({}, Boss)
	self.world = world
	self.kind = kind
	self.def = def
	self.name = def.name
	self.title = def.title
	self.w = def.w
	self.h = def.h
	self.x = feet_x
	self.y = feet_y - def.raise
	self.ground_y = feet_y
	self.spawn_x = feet_x
	self.t = 0
	self.started = false
	self.defeated = false
	self.dying = false
	self.phase = 1
	self.max_phases = def.phases or 3
	self.hits_per_phase = def.hits_per_phase or 3
	self.hits_left = self.hits_per_phase
	self.vulnerable = false
	self.invulnerable = true
	self.state = "idle"
	self.state_t = 0
	self.timer = 1.6
	self.attack_index = 0
	self.attack_name = nil
	self.attack_timer = 0
	self.flash = 0
	self.bob = 0
	self.move_target = nil
	self.dir = -1
	self.dying_t = 0
	self.arena = {
		left = feet_x - 8 * TILE,
		right = feet_x + 8 * TILE,
		top = feet_y - 8 * TILE,
		bottom = feet_y + TILE,
		center = feet_x,
	}
	self.max_hp = self.max_phases * self.hits_per_phase
	self.hp = self.max_hp
	if def.init then
		def.init(self, opts or {})
	end
	return self
end

function Boss:body_rect()
	local def = self.def
	return {x = self.x - self.w / 2, y = self.y - self.h / 2, w = self.w, h = self.h}
end

function Boss:weak_rect()
	if not self.vulnerable or self.dying or self.defeated then
		return nil
	end
	return self.def.weak_rect(self)
end

function Boss:start()
	if self.started then
		return
	end
	self.started = true
	self.state = "idle"
	self.timer = 1.4
	self.invulnerable = true
	self.vulnerable = false
	Audio.play("boss_phase", {volume = 0.7})
	self.world:emit("ring", self.x, self.y, {size = 30, size_end = 260, color = {1, 0.6, 0.6, 0.7}})
	if self.def.on_start then
		self.def.on_start(self)
	end
end

function Boss:rest_time()
	return ({2.5, 2.1, 1.75})[self.phase] or 1.7
end

function Boss:enter_rest()
	self.state = "rest"
	self.vulnerable = true
	self.invulnerable = false
	self.state_t = self:rest_time()
	self.attack_name = nil
	if self.def.on_rest then
		self.def.on_rest(self)
	end
end

function Boss:begin_attack(name, duration)
	self.state = "attack"
	self.attack_name = name
	self.state_t = duration
	self.attack_timer = 0
	self.vulnerable = false
	if self.def.start_attack then
		self.def.start_attack(self, name)
	end
end

function Boss:hit(player)
	if self.defeated or self.dying or not self.vulnerable or self.invulnerable then
		return false
	end
	self.hits_left = self.hits_left - 1
	self.hp = math.max(0, self.hp - 1)
	self.flash = 0.25
	local cx = player.x + player.w / 2
	local cy = player.y + player.h
	player:bounce(600)
	Audio.play("boss_hit")
	Effects.hitstop(0.09)
	Effects.shake(9, 0.35)
	self.world:emit("burst", cx, cy, {count = 16, color = self.def.color})
	self.world:emit("ring", cx, cy, {size = 16, size_end = 120, color = {1, 0.9, 0.6, 0.9}})
	self.world:add_score(500, cx, cy)
	if self.hits_left <= 0 then
		if self.phase < self.max_phases then
			self.phase = self.phase + 1
			self.hits_left = self.hits_per_phase
			self.state = "transition"
			self.state_t = 1.7
			self.vulnerable = false
			self.invulnerable = true
			self.attack_name = nil
			Audio.play("boss_phase")
			Effects.shake(12, 0.5)
			Effects.flash({1, 0.85, 0.75}, 0.35, 0.35)
			self.world:emit("ring", self.x, self.y, {size = 30, size_end = 320, color = {1, 0.7, 0.5, 0.8}})
			self.world:emit("explosion", self.x, self.y, {count = 22})
			self.world:clear_enemy_projectiles()
			self.world:on_boss_phase(self)
		else
			self:begin_death()
		end
	end
	return true
end

function Boss:begin_death()
	self.dying = true
	self.state = "dying"
	self.state_t = 2.2
	self.dying_t = 0
	self.vulnerable = false
	self.invulnerable = true
	self.attack_name = nil
	Audio.play("boss_die")
	Effects.hitstop(0.12)
	Effects.shake(14, 1.0)
	self.world:clear_enemy_projectiles()
	self.world:on_boss_start_death(self)
end

function Boss:update(dt)
	self.t = self.t + dt
	if self.flash > 0 then
		self.flash = math.max(0, self.flash - dt)
	end
	if self.defeated then
		return
	end
	if self.dying then
		self.dying_t = self.dying_t + dt
		self.state_t = self.state_t - dt
		if math.random() < 0.35 then
			self.world:emit("explosion", self.x + rnd(-self.w / 2, self.w / 2), self.y + rnd(-self.h / 2, self.h / 2), {count = 8})
			Effects.shake(6, 0.2)
			if math.random() < 0.4 then
				Audio.play("explosion", {volume = 0.35, random_pitch = 0.2})
			end
		end
		if self.state_t <= 0 then
			self.defeated = true
			self.world:emit("explosion", self.x, self.y, {count = 40})
			self.world:emit("confetti", self.x, self.y, {count = 40})
			Effects.flash({1, 0.95, 0.8}, 0.5, 0.5)
			self.world:on_boss_defeated(self)
		end
		return
	end
	if not self.started then
		if self.def.idle_update then
			self.def.idle_update(self, dt)
		end
		return
	end

	if self.state == "transition" then
		self.state_t = self.state_t - dt
		if math.random() < 0.4 then
			self.world:emit("fire", self.x + rnd(-self.w / 2, self.w / 2), self.y + rnd(-self.h / 2, self.h / 2), {count = 2})
		end
		if self.state_t <= 0 then
			self.state = "idle"
			self.timer = 0.35
			self.invulnerable = false
			self.world:clear_enemy_projectiles()
		end
		return
	end

	if self.def.update_position then
		self.def.update_position(self, dt)
	end

	if self.state == "rest" then
		self.state_t = self.state_t - dt
		if self.def.rest_update then
			self.def.rest_update(self, dt)
		end
		if self.state_t <= 0 then
			self.vulnerable = false
			self.state = "idle"
			self.timer = ({0.7, 0.5, 0.35})[self.phase] or 0.5
		end
		return
	end

	if self.state == "attack" then
		self.state_t = self.state_t - dt
		if self.def.tick_attack then
			self.def.tick_attack(self, dt)
		end
		if self.state_t <= 0 then
			self:enter_rest()
		end
		return
	end

	-- Idle: pick the next attack.
	self.timer = self.timer - dt
	if self.timer <= 0 then
		self.def.choose_attack(self)
	end
end

function Boss:draw()
	if self.defeated then
		return
	end
	local def = self.def
	if def.draw then
		def.draw(self)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- Helper draws ---------------------------------------------------------------

local function draw_weak_point(self, cx, cy, radius)
	if not self.vulnerable then
		return
	end
	local pulse = 1 + math.sin(self.t * 9) * 0.12
	love.graphics.setBlendMode("add")
	love.graphics.setColor(1, 0.85, 0.35, 0.35)
	love.graphics.circle("fill", cx, cy, radius * 1.6 * pulse)
	love.graphics.setBlendMode("alpha")
	love.graphics.setColor(1, 0.92, 0.55, 0.95)
	love.graphics.circle("fill", cx, cy, radius * 0.55 * pulse)
	love.graphics.setColor(1, 1, 1, 0.9)
	love.graphics.circle("fill", cx - radius * 0.15, cy - radius * 0.15, radius * 0.2)
end

local function body_color(self, base)
	if self.flash > 0 then
		local k = math.min(1, self.flash * 4)
		return {base[1] + (1 - base[1]) * k, base[2] + (1 - base[2]) * k, base[3] + (1 - base[3]) * k, 1}
	end
	return {base[1], base[2], base[3], 1}
end

local function eyes(cx, cy, gap, size, look_x, pupil)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.circle("fill", cx - gap, cy, size)
	love.graphics.circle("fill", cx + gap, cy, size)
	pupil = pupil or {0.08, 0.08, 0.12}
	love.graphics.setColor(pupil[1], pupil[2], pupil[3], 1)
	love.graphics.circle("fill", cx - gap + (look_x or 0), cy, size * 0.5)
	love.graphics.circle("fill", cx + gap + (look_x or 0), cy, size * 0.5)
end

-- Boss definitions -----------------------------------------------------------

Bosses.defs = {}

-- 1. The Kraken --------------------------------------------------------------
Bosses.defs.kraken = {
	name = "The Kraken", title = "Queen of the Shallows",
	w = 150, h = 130, raise = 150, color = {0.76, 0.32, 0.62},
	init = function(self)
		self.arms = {}
		for i = 1, 6 do
			table.insert(self.arms, {phase = i * 0.9, length = 100 + (i % 3) * 30})
		end
		self.float_base = self.y
	end,
	idle_update = function(self, dt)
		self.y = self.float_base + math.sin(self.t * 1.6) * 12
	end,
	update_position = function(self, dt)
		local px = player_center(self)
		local target_x = support.clamp(px * 0.55 + self.spawn_x * 0.45, self.arena.left + 160, self.arena.right - 160)
		self.x = support.approach(self.x, target_x, 70 * dt)
		self.y = self.float_base + math.sin(self.t * 1.8) * 14 - (self.phase - 1) * 10
	end,
	weak_rect = function(self)
		return {x = self.x - 50, y = self.y - self.h / 2 - 12, w = 100, h = 46}
	end,
	choose_attack = function(self)
		local px = player_center(self)
		self.attack_index = self.attack_index + 1
		local roll = (self.attack_index + self.phase) % 3
		if roll == 0 then
			-- Sweeping ink volley
			self:begin_attack("ink", 0.6)
			local count = 2 + self.phase
			for i = 1, count do
				local spread = (i - (count + 1) / 2) * 0.2
				local vx, vy = lob_velocity(self, self.x, self.y, 240, 260)
				local angle = math.atan2(vy, vx) + spread
				local speed = math.sqrt(vx * vx + vy * vy)
				self.world:spawn_projectile("ink", self.x, self.y + 20, {
					vx = math.cos(angle) * speed, vy = math.sin(angle) * speed - 40, gravity = 260,
				})
			end
			Audio.play("ink", {volume = 0.6, pitch = 0.8})
		elseif roll == 1 then
			-- Tentacle slams from the floor
			self:begin_attack("tentacles", 0.55)
			local count = 2 + self.phase
			for i = 0, count - 1 do
				local offset = (i - (count - 1) / 2) * rnd(90, 130)
				local tx = support.clamp(px + offset, self.arena.left + 40, self.arena.right - 40)
				self.world:add_zone({
					kind = "tentacle", x = tx, y = self.ground_y, w = 62, h = 200,
					delay = 0.65 + i * 0.12, duration = 0.5,
				})
			end
			Audio.play("warning", {volume = 0.45, pitch = 0.6})
		else
			-- Ink rain from above
			self:begin_attack("rain", 0.7)
			local count = 4 + self.phase * 2
			for i = 1, count do
				local x = rnd(self.arena.left + 60, self.arena.right - 60)
				self.world:spawn_projectile("ink", x, self.arena.top + 40, {
					vx = rnd(-30, 30), vy = rnd(120, 220), gravity = 300, delay = i * 0.09,
				})
			end
			Audio.play("ink", {volume = 0.5, pitch = 1.1})
		end
	end,
	tick_attack = function(self, dt)
		if self.attack_name == "tentacles" and self.phase >= 3 and self.attack_timer <= 0 then
			self.attack_timer = 0.9
			local px = player_center(self)
			self.world:add_zone({kind = "tentacle", x = px, y = self.ground_y, w = 56, h = 190, delay = 0.6, duration = 0.45})
		end
	end,
	draw = function(self)
		local cx, cy = self.x, self.y + math.sin(self.t * 2.2) * 6
		local base = body_color(self, self.def.color)
		-- tentacles reaching down
		love.graphics.setLineWidth(18)
		for i, arm in ipairs(self.arms) do
			local wave = math.sin(self.t * 2.4 + arm.phase) * 26
			local base_x = cx + (i - 3.5) * 26
			love.graphics.setColor(base[1] * 0.72, base[2] * 0.68, base[3] * 0.85, 1)
			love.graphics.line(base_x, cy + 30, base_x + wave, cy + 80, base_x - wave * 0.6, cy + 120 + (arm.length - 100))
		end
		love.graphics.setLineWidth(1)
		-- head
		love.graphics.setColor(base)
		love.graphics.ellipse("fill", cx, cy, 78, 64)
		love.graphics.setColor(base[1] * 1.25, base[2] * 1.25, base[3] * 1.2, 1)
		love.graphics.ellipse("fill", cx - 22, cy - 24, 30, 16)
		-- fins
		love.graphics.setColor(base[1] * 0.8, base[2] * 0.8, base[3] * 0.95, 1)
		love.graphics.polygon("fill", cx - 70, cy - 6, cx - 112, cy - 34, cx - 84, cy + 16)
		love.graphics.polygon("fill", cx + 70, cy - 6, cx + 112, cy - 34, cx + 84, cy + 16)
		local look = support.sign(player_center(self) - cx)
		eyes(cx, cy - 4, 26, 15, look * 4, {0.12, 0.04, 0.12})
		-- beak
		love.graphics.setColor(0.95, 0.85, 0.6, 1)
		love.graphics.polygon("fill", cx - 12, cy + 24, cx + 12, cy + 24, cx, cy + 38)
		draw_weak_point(self, cx, cy - 58, 26)
	end,
}

-- 2. Coral Colossus ----------------------------------------------------------
Bosses.defs.golem = {
	name = "Coral Colossus", title = "Guardian of the Deep",
	w = 150, h = 170, raise = 85, color = {0.82, 0.48, 0.42},
	init = function(self)
		self.charge_dir = 1
		self.charge_t = 0
		self.walk_t = 0
	end,
	update_position = function(self, dt)
		if self.charge_t > 0 then
			self.charge_t = self.charge_t - dt
			self.x = self.x + self.charge_dir * 420 * dt
			if self.x < self.arena.left + 90 or self.x > self.arena.right - 90 then
				self.x = support.clamp(self.x, self.arena.left + 90, self.arena.right - 90)
				self.charge_t = 0
				Effects.shake(10, 0.35)
				self.world:emit("dust", self.x, self.ground_y, {count = 14})
				Audio.play("explosion", {volume = 0.4, pitch = 1.4})
				self.world:spawn_projectile("shockwave", self.x - 60, self.ground_y - 29, {vx = -300, ground = true, ground_y = self.ground_y})
				self.world:spawn_projectile("shockwave", self.x + 60, self.ground_y - 29, {vx = 300, ground = true, ground_y = self.ground_y})
			else
				self.world:emit("dust", self.x, self.ground_y, {count = 2, size = 8})
			end
		else
			self.walk_t = self.walk_t + dt
			local px = player_center(self)
			if math.abs(px - self.x) > 150 then
				self.x = support.approach(self.x, px, 34 * dt)
			end
		end
		self.x = support.clamp(self.x, self.arena.left + 90, self.arena.right - 90)
	end,
	weak_rect = function(self)
		return {x = self.x - 42, y = self.y - self.h / 2 - 10, w = 84, h = 44}
	end,
	choose_attack = function(self)
		self.attack_index = self.attack_index + 1
		local roll = (self.attack_index + self.phase) % 4
		if roll == 0 then
			self:begin_attack("boulders", 0.55)
			local count = 1 + self.phase
			for i = 1, count do
				local vx, vy = lob_velocity(self, self.x - 30, self.y - 80, 300 + i * 20, 1000)
				self.world:spawn_projectile("boulder", self.x - 30, self.y - 80, {
					vx = vx + rnd(-30, 30), vy = vy, gravity = 1000, delay = (i - 1) * 0.18,
				})
			end
			Audio.play("throw", {volume = 0.6, pitch = 0.5})
		elseif roll == 1 then
			self:begin_attack("slam", 0.6)
			Effects.shake(11, 0.4)
			Audio.play("boss_hit", {volume = 0.6, pitch = 0.6})
			self.world:emit("dust", self.x, self.ground_y, {count = 16, size = 9})
			self.world:spawn_projectile("shockwave", self.x - 50, self.ground_y - 29, {vx = -360, ground = true, ground_y = self.ground_y, speed = 360})
			self.world:spawn_projectile("shockwave", self.x + 50, self.ground_y - 29, {vx = 360, ground = true, ground_y = self.ground_y})
		elseif roll == 2 then
			self:begin_attack("spires", 0.55)
			local px = player_center(self)
			local count = 2 + self.phase
			for i = 0, count - 1 do
				local tx = support.clamp(px + (i - (count - 1) / 2) * 130, self.arena.left + 40, self.arena.right - 40)
				self.world:add_zone({kind = "coral", x = tx, y = self.ground_y, w = 54, h = 150, delay = 0.75 + i * 0.1, duration = 0.55})
			end
			Audio.play("warning", {volume = 0.45, pitch = 0.5})
		else
			self:begin_attack("charge", 0.9)
			local px = player_center(self)
			self.charge_dir = px >= self.x and 1 or -1
			self.charge_t = 0.85
			Audio.play("warning", {volume = 0.5, pitch = 0.4, duration = 0.3})
		end
	end,
	draw = function(self)
		local cx, cy = self.x, self.y
		local base = body_color(self, self.def.color)
		local top = cy - self.h / 2
		local bottom = cy + self.h / 2
		-- legs
		love.graphics.setColor(base[1] * 0.75, base[2] * 0.72, base[3] * 0.75, 1)
		local step = math.sin(self.walk_t * 6) * 8
		love.graphics.rectangle("fill", cx - 52, bottom - 44 + step, 38, 44, 10, 10)
		love.graphics.rectangle("fill", cx + 14, bottom - 44 - step, 38, 44, 10, 10)
		-- torso
		love.graphics.setColor(base)
		love.graphics.polygon("fill", cx - 62, top + 50, cx - 44, top + 16, cx + 44, top + 16, cx + 62, top + 50, cx + 52, bottom - 38, cx - 52, bottom - 38)
		love.graphics.setColor(base[1] * 1.2, base[2] * 1.2, base[3] * 1.15, 1)
		love.graphics.polygon("fill", cx - 34, top + 26, cx + 10, top + 20, cx + 26, top + 44, cx - 20, top + 52)
		-- arms
		love.graphics.setColor(base[1] * 0.85, base[2] * 0.85, base[3] * 0.85, 1)
		local swing = math.sin(self.t * 2.6) * 10
		love.graphics.rectangle("fill", cx - 92, top + 56 + swing, 34, 86, 14, 14)
		love.graphics.rectangle("fill", cx + 58, top + 56 - swing, 34, 86, 14, 14)
		-- fist
		love.graphics.circle("fill", cx - 76, top + 146 + swing, 22)
		love.graphics.circle("fill", cx + 76, top + 146 - swing, 22)
		-- coral growths
		love.graphics.setColor(0.95, 0.55, 0.62, 0.95)
		for i = 0, 3 do
			local bx = cx - 40 + i * 28
			local h = 16 + (i % 2) * 12
			love.graphics.rectangle("fill", bx - 4, top + 12 - h, 8, h + 8, 4, 4)
			love.graphics.circle("fill", bx, top + 12 - h, 6)
		end
		local look = support.sign(player_center(self) - cx) * 5
		love.graphics.setColor(0.25, 0.12, 0.1, 1)
		love.graphics.rectangle("fill", cx - 34, top + 44, 26, 12, 4, 4)
		love.graphics.rectangle("fill", cx + 8, top + 44, 26, 12, 4, 4)
		love.graphics.setColor(1, 0.75, 0.3, 1)
		love.graphics.circle("fill", cx - 21 + look, top + 50, 5)
		love.graphics.circle("fill", cx + 21 + look, top + 50, 5)
		draw_weak_point(self, cx, top - 6, 26)
	end,
}

-- 3. The Mire Hag ------------------------------------------------------------
Bosses.defs.witch = {
	name = "The Mire Hag", title = "Hex of the Hollow",
	w = 92, h = 120, raise = 210, color = {0.5, 0.72, 0.42},
	init = function(self)
		self.float_base = self.y
		self.target_x = self.x
		self.target_y = self.float_base
		self.teleport_t = 0
		self.rest_low_y = self.ground_y - 120
		self.ground_y = self.ground_y
	end,
	update_position = function(self, dt)
		if self.state == "rest" then
			self.target_y = self.rest_low_y
		else
			self.target_y = self.float_base + math.sin(self.t * 2) * 20
		end
		self.x = support.approach(self.x, self.target_x, 260 * dt)
		self.y = support.approach(self.y, self.target_y, 300 * dt)
		self.bob = math.sin(self.t * 3) * 6
	end,
	weak_rect = function(self)
		return {x = self.x - 34, y = self.y - self.h / 2 - 16, w = 68, h = 46}
	end,
	choose_attack = function(self)
		self.attack_index = self.attack_index + 1
		local roll = (self.attack_index + self.phase) % 4
		local px = player_center(self)
		if roll == 0 then
			self:begin_attack("bubbles", 0.65)
			local count = 4 + self.phase * 2
			for i = 1, count do
				local x = rnd(self.arena.left + 50, self.arena.right - 50)
				self.world:spawn_projectile("bubble", x, self.arena.top + 60, {
					vx = rnd(-20, 20), vy = rnd(90, 170), gravity = 130, delay = i * 0.08,
				})
			end
			Audio.play("splash", {volume = 0.4, pitch = 1.4})
		elseif roll == 1 then
			self:begin_attack("orbs", 0.6)
			local count = 1 + self.phase
			for i = 1, count do
				local angle = rnd(0.3, math.pi - 0.3)
				self.world:spawn_projectile("orb", self.x, self.y, {
					vx = math.cos(angle) * 130, vy = math.sin(angle) * 110 + 40,
					homing = 1.5 + self.phase * 0.3, delay = (i - 1) * 0.25,
					color = {0.5, 0.95, 0.45},
				})
			end
			Audio.play("magic", {volume = 0.4, pitch = 0.8})
		elseif roll == 2 then
			self:begin_attack("summon", 0.7)
			local count = self.phase >= 3 and 3 or 2
			for i = 1, count do
				local x = rnd(self.arena.left + 120, self.arena.right - 120)
				self.world:spawn_enemy("slime", x, self.ground_y)
				self.world:emit("magic", x, self.ground_y - 20, {count = 10, color = {0.55, 0.85, 0.45, 1}})
			end
			Audio.play("powerup", {volume = 0.35, pitch = 0.6})
		else
			self:begin_attack("teleport", 0.45)
			local side = (px > self.x) and 1 or -1
			self.target_x = support.clamp(px + side * 420, self.arena.left + 130, self.arena.right - 130)
			self.target_y = self.float_base - 30
			self.world:emit("magic", self.x, self.y, {count = 14})
			Audio.play("dash", {volume = 0.5, pitch = 1.2})
			self.world:add_zone({kind = "poison", x = px, y = self.ground_y, w = 64, h = 170, delay = 0.7, duration = 0.6})
		end
	end,
	draw = function(self)
		local cx, cy = self.x, self.y + self.bob * 0.4
		local base = body_color(self, self.def.color)
		-- broom
		love.graphics.setColor(0.5, 0.36, 0.22, 1)
		love.graphics.setLineWidth(6)
		love.graphics.line(cx - 70, cy + 40, cx + 66, cy + 16)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.72, 0.4, 1)
		love.graphics.polygon("fill", cx - 96, cy + 34, cx - 66, cy + 32, cx - 74, cy + 64, cx - 100, cy + 54)
		-- robe
		love.graphics.setColor(base[1] * 0.6, base[2] * 0.62, base[3] * 0.7, 1)
		love.graphics.polygon("fill", cx - 14, cy - 30, cx + 14, cy - 30, cx + 46, cy + 44, cx - 44, cy + 44)
		-- arms
		love.graphics.setColor(base[1] * 0.95, base[2] * 0.95, base[3] * 0.9, 1)
		local reach = self.state == "attack" and -18 or 0
		love.graphics.setLineWidth(8)
		love.graphics.line(cx - 12, cy - 6, cx - 44, cy + 12 + reach)
		love.graphics.line(cx + 12, cy - 6, cx + 44, cy + 4 - reach)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.6, 1, 0.5, 0.9)
		love.graphics.circle("fill", cx - 46, cy + 13 + reach, 8)
		love.graphics.circle("fill", cx + 46, cy + 5 - reach, 8)
		-- head
		love.graphics.setColor(0.62, 0.86, 0.52, 1)
		love.graphics.circle("fill", cx, cy - 34, 22)
		-- hat
		love.graphics.setColor(0.22, 0.18, 0.3, 1)
		love.graphics.polygon("fill", cx - 38, cy - 48, cx + 38, cy - 48, cx + 6, cy - 96, cx - 4, cy - 50)
		love.graphics.setColor(0.45, 0.3, 0.6, 1)
		love.graphics.rectangle("fill", cx - 30, cy - 56, 60, 9, 4, 4)
		love.graphics.setColor(0.2, 0.1, 0.2, 1)
		love.graphics.circle("fill", cx - 8, cy - 36, 3.4)
		love.graphics.circle("fill", cx + 8, cy - 36, 3.4)
		love.graphics.setColor(0.85, 1, 0.5, 0.9)
		love.graphics.circle("fill", cx - 8, cy - 36, 1.5)
		love.graphics.circle("fill", cx + 8, cy - 36, 1.5)
		draw_weak_point(self, cx, cy - 66, 22)
	end,
}

-- 4. Rime Behemoth -----------------------------------------------------------
Bosses.defs.titan = {
	name = "Rime Behemoth", title = "Heart of the Glacier",
	w = 160, h = 160, raise = 80, color = {0.72, 0.86, 0.98},
	init = function(self)
		self.charge_dir = 1
		self.charge_t = 0
		self.breath_t = 0
	end,
	update_position = function(self, dt)
		if self.charge_t > 0 then
			self.charge_t = self.charge_t - dt
			self.x = self.x + self.charge_dir * 390 * dt
			if self.x < self.arena.left + 100 or self.x > self.arena.right - 100 then
				self.x = support.clamp(self.x, self.arena.left + 100, self.arena.right - 100)
				self.charge_t = 0
				Effects.shake(10, 0.35)
				self.world:emit("icicle", self.x, self.ground_y - 20, {count = 16})
				self.world:spawn_projectile("shockwave", self.x - 60, self.ground_y - 29, {vx = -330, ground = true, ground_y = self.ground_y})
				self.world:spawn_projectile("shockwave", self.x + 60, self.ground_y - 29, {vx = 330, ground = true, ground_y = self.ground_y})
			end
		else
			local px = player_center(self)
			if math.abs(px - self.x) > 170 then
				self.x = support.approach(self.x, px, 40 * dt)
			end
		end
		self.x = support.clamp(self.x, self.arena.left + 100, self.arena.right - 100)
	end,
	weak_rect = function(self)
		return {x = self.x - 46, y = self.y - self.h / 2 - 14, w = 92, h = 46}
	end,
	choose_attack = function(self)
		self.attack_index = self.attack_index + 1
		local roll = (self.attack_index + self.phase) % 4
		local px = player_center(self)
		if roll == 0 then
			self:begin_attack("icicles", 0.6)
			local count = 4 + self.phase * 2
			for i = 1, count do
				local x = (i <= 2) and px + rnd(-120, 120) or rnd(self.arena.left + 50, self.arena.right - 50)
				self.world:spawn_projectile("icicle", x, self.arena.top + 30, {
					vx = rnd(-20, 20), vy = rnd(180, 280), gravity = 780, delay = i * 0.07,
				})
			end
			Audio.play("ice", {volume = 0.55, pitch = 0.8})
		elseif roll == 1 then
			self:begin_attack("breath", 0.85)
			self.breath_t = 0
			Audio.play("ice", {volume = 0.6, pitch = 0.6, duration = 0.6})
		elseif roll == 2 then
			self:begin_attack("slam", 0.55)
			Effects.shake(11, 0.4)
			Audio.play("boss_hit", {volume = 0.55, pitch = 0.5})
			self.world:spawn_projectile("shockwave", self.x - 50, self.ground_y - 29, {vx = -380, ground = true, ground_y = self.ground_y})
			self.world:spawn_projectile("shockwave", self.x + 50, self.ground_y - 29, {vx = 380, ground = true, ground_y = self.ground_y})
			if self.phase >= 3 then
				for i = 0, 2 do
					local tx = support.clamp(px + (i - 1) * 150, self.arena.left + 40, self.arena.right - 40)
					self.world:add_zone({kind = "freeze", x = tx, y = self.ground_y, w = 50, h = 150, delay = 0.7 + i * 0.1, duration = 0.5})
				end
			end
		else
			self:begin_attack("charge", 0.9)
			self.charge_dir = px >= self.x and 1 or -1
			self.charge_t = 0.85
			Audio.play("warning", {volume = 0.5, pitch = 0.35})
		end
	end,
	tick_attack = function(self, dt)
		if self.attack_name == "breath" then
			self.breath_t = self.breath_t + dt
			if self.breath_t >= 0.16 then
				self.breath_t = 0
				local px, py = player_center(self)
				local dir = px >= self.x and 1 or -1
				self.dir = dir
				local start_x = self.x + dir * 70
				local start_y = self.y - 14
				local dx = px - start_x
				local dy = py - start_y
				local angle = math.atan2(dy, dx) + rnd(-0.12, 0.12)
				self.world:spawn_projectile("icicle", start_x, start_y, {
					vx = math.cos(angle) * 420, vy = math.sin(angle) * 420, gravity = 120, life = 1.4,
				})
			end
		end
	end,
	draw = function(self)
		local cx, cy = self.x, self.y
		local base = body_color(self, self.def.color)
		local top = cy - self.h / 2
		local bottom = cy + self.h / 2
		-- legs
		love.graphics.setColor(base[1] * 0.8, base[2] * 0.86, base[3] * 0.95, 1)
		love.graphics.rectangle("fill", cx - 58, bottom - 46, 42, 46, 12, 12)
		love.graphics.rectangle("fill", cx + 16, bottom - 46, 42, 46, 12, 12)
		-- body
		love.graphics.setColor(base)
		love.graphics.ellipse("fill", cx, cy + 12, 78, 68)
		love.graphics.setColor(0.95, 0.98, 1, 0.75)
		love.graphics.ellipse("fill", cx - 24, cy - 6, 30, 24)
		-- shoulders / arms
		love.graphics.setColor(base[1] * 0.88, base[2] * 0.92, base[3] * 1.0, 1)
		local swing = self.charge_t > 0 and 22 or math.sin(self.t * 2.2) * 8
		love.graphics.ellipse("fill", cx - 82, cy + 22 + swing, 28, 46)
		love.graphics.ellipse("fill", cx + 82, cy + 22 - swing, 28, 46)
		-- head
		love.graphics.setColor(base[1] * 0.96, base[2] * 0.98, base[3] * 1.0, 1)
		love.graphics.circle("fill", cx, cy - 52, 42)
		-- horns
		love.graphics.setColor(0.62, 0.86, 1.0, 1)
		love.graphics.polygon("fill", cx - 40, cy - 74, cx - 72, cy - 112, cx - 26, cy - 88)
		love.graphics.polygon("fill", cx + 40, cy - 74, cx + 72, cy - 112, cx + 26, cy - 88)
		-- ice crystals on back
		love.graphics.setColor(0.78, 0.94, 1.0, 0.9)
		for i = -1, 1 do
			love.graphics.polygon("fill", cx + i * 30 - 10, cy - 8, cx + i * 30, cy - 54, cx + i * 30 + 10, cy - 8)
		end
		-- face
		local look = support.sign(player_center(self) - cx) * 5
		love.graphics.setColor(0.12, 0.22, 0.36, 1)
		love.graphics.circle("fill", cx - 16, cy - 52, 7)
		love.graphics.circle("fill", cx + 16, cy - 52, 7)
		love.graphics.setColor(0.45, 0.9, 1, 1)
		love.graphics.circle("fill", cx - 16 + look, cy - 52, 3.4)
		love.graphics.circle("fill", cx + 16 + look, cy - 52, 3.4)
		love.graphics.setColor(0.15, 0.28, 0.42, 1)
		love.graphics.polygon("fill", cx - 12, cy - 30, cx + 12, cy - 30, cx, cy - 20)
		draw_weak_point(self, cx, top - 34, 26)
	end,
}

-- 5. Cinder Wyrm -------------------------------------------------------------
Bosses.defs.dragon = {
	name = "Cinder Wyrm", title = "Terror of the Crater",
	w = 150, h = 96, raise = 250, color = {0.92, 0.42, 0.2},
	init = function(self)
		self.float_base = self.y
		self.swoop_t = 0
		self.swoop_dir = 1
		self.segment_t = 0
	end,
	update_position = function(self, dt)
		if self.swoop_t > 0 then
			self.swoop_t = self.swoop_t - dt
			self.x = self.x + self.swoop_dir * 430 * dt
			self.y = support.approach(self.y, self.ground_y - 120, 200 * dt)
			if self.x < self.arena.left + 90 or self.x > self.arena.right - 90 then
				self.x = support.clamp(self.x, self.arena.left + 90, self.arena.right - 90)
				self.swoop_t = 0
			end
		else
			local px = player_center(self)
			local target_x = support.clamp(px * 0.5 + self.spawn_x * 0.5, self.arena.left + 170, self.arena.right - 170)
			self.x = support.approach(self.x, target_x, 90 * dt)
			local rest = self.state == "rest"
			local target_y = rest and (self.ground_y - 105) or (self.float_base + math.sin(self.t * 2.2) * 22)
			self.y = support.approach(self.y, target_y, 160 * dt)
		end
		if math.random() < 0.3 then
			self.world:emit("trail", self.x - self.dir * 60, self.y + 12, {size = 9, life = 0.3, color = {1, 0.5, 0.15, 0.5}})
		end
	end,
	rest_update = function(self, dt)
		if math.random() < 0.5 then
			self.world:emit("smoke", self.x + rnd(-30, 30), self.y - 30, {vy = -40})
		end
	end,
	weak_rect = function(self)
		return {x = self.x - 44, y = self.y - self.h / 2 - 20, w = 88, h = 44}
	end,
	choose_attack = function(self)
		self.attack_index = self.attack_index + 1
		local roll = (self.attack_index + self.phase) % 4
		local px = player_center(self)
		self.swoop_t = 0
		if roll == 0 then
			self:begin_attack("fireballs", 0.65)
			local count = 1 + self.phase
			for i = 1, count do
				local vx, vy = lob_velocity(self, self.x, self.y + 20, 280, 200)
				local base = math.atan2(vy, vx)
				for k = -1, 1 do
					local angle = base + k * 0.16
					self.world:spawn_projectile("fireball", self.x + self.dir * 30, self.y + 20, {
						vx = math.cos(angle) * 280, vy = math.sin(angle) * 280, gravity = 200, delay = (i - 1) * 0.2,
					})
				end
			end
			Audio.play("fireball", {volume = 0.6, pitch = 0.8})
		elseif roll == 1 then
			self:begin_attack("columns", 0.6)
			local count = 2 + self.phase
			for i = 0, count - 1 do
				local tx = support.clamp(px + (i - (count - 1) / 2) * 140, self.arena.left + 40, self.arena.right - 40)
				self.world:add_zone({kind = "flame", x = tx, y = self.ground_y, w = 56, h = 190, delay = 0.7 + i * 0.1, duration = 0.55})
			end
			Audio.play("warning", {volume = 0.45, pitch = 0.55})
		elseif roll == 2 then
			self:begin_attack("swoop", 0.9)
			self.swoop_dir = px >= self.x and 1 or -1
			self.dir = self.swoop_dir
			self.swoop_t = 0.85
			Audio.play("warning", {volume = 0.5, pitch = 0.45})
		else
			self:begin_attack("meteors", 0.7)
			local count = 4 + self.phase * 2
			for i = 1, count do
				local x = rnd(self.arena.left + 50, self.arena.right - 50)
				self.world:spawn_projectile("ember", x, self.arena.top + 30, {
					vx = rnd(-40, 40), vy = rnd(200, 320), gravity = 260, delay = i * 0.08,
				})
			end
			Audio.play("fireball", {volume = 0.5, pitch = 1.3})
		end
	end,
	draw = function(self)
		local cx, cy = self.x, self.y
		local base = body_color(self, self.def.color)
		local dir = self.dir or 1
		-- tail segments
		love.graphics.setLineWidth(22)
		for i = 1, 4 do
			local sx = cx - dir * (i * 30)
			local sy = cy + 14 + math.sin(self.t * 4 - i * 0.9) * 14
			love.graphics.setColor(base[1] * (1 - i * 0.1), base[2] * (1 - i * 0.1), base[3] * 0.9, 1)
			love.graphics.circle("fill", sx, sy, 20 - i * 2)
		end
		love.graphics.setLineWidth(1)
		-- wing
		local flap = math.sin(self.t * 7) * 26
		love.graphics.setColor(0.75, 0.2, 0.12, 0.92)
		love.graphics.polygon("fill", cx - dir * 10, cy - 20, cx - dir * 20, cy - 96 - flap, cx + dir * 46, cy - 70 - flap * 0.5, cx + dir * 30, cy - 12)
		love.graphics.setColor(1, 0.6, 0.25, 0.75)
		love.graphics.polygon("fill", cx - dir * 10, cy - 22, cx - dir * 18, cy - 78 - flap, cx + dir * 30, cy - 60 - flap * 0.5, cx + dir * 16, cy - 16)
		-- body
		love.graphics.setColor(base)
		love.graphics.ellipse("fill", cx, cy, 60, 42)
		love.graphics.setColor(1, 0.78, 0.42, 0.85)
		love.graphics.ellipse("fill", cx, cy + 12, 42, 22)
		-- head
		local hx, hy = cx + dir * 64, cy - 22
		love.graphics.setColor(base[1] * 1.05, base[2] * 1.05, base[3], 1)
		love.graphics.ellipse("fill", hx, hy, 38, 30)
		love.graphics.polygon("fill", hx + dir * 30, hy - 4, hx + dir * 62, hy + 4, hx + dir * 30, hy + 16)
		-- horns
		love.graphics.setColor(0.95, 0.9, 0.78, 1)
		love.graphics.polygon("fill", hx - dir * 10, hy - 26, hx - dir * 40, hy - 60, hx + dir * 8, hy - 30)
		love.graphics.setColor(1, 0.9, 0.4, 1)
		love.graphics.circle("fill", hx + dir * 12, hy - 8, 7)
		love.graphics.setColor(0.2, 0.05, 0.03, 1)
		love.graphics.circle("fill", hx + dir * 13, hy - 8, 3.6)
		love.graphics.setColor(1, 0.65, 0.25, 0.95)
		love.graphics.circle("fill", hx + dir * 44, hy + 6, 5 + math.sin(self.t * 14) * 2)
		draw_weak_point(self, hx - dir * 4, hy - 44, 24)
	end,
}

-- 6. Tempest Admiral ---------------------------------------------------------
Bosses.defs.admiral = {
	name = "Tempest Admiral", title = "Lord of the Last Storm",
	w = 120, h = 140, raise = 220, color = {0.52, 0.46, 0.86},
	init = function(self)
		self.float_base = self.y
		self.wind = 0
		self.wind_t = 0
	end,
	update_position = function(self, dt)
		local px = player_center(self)
		local target_x = support.clamp(px * 0.5 + self.spawn_x * 0.5, self.arena.left + 150, self.arena.right - 150)
		self.x = support.approach(self.x, target_x, 85 * dt)
		local rest = self.state == "rest"
		local target_y = rest and (self.ground_y - 120) or (self.float_base + math.sin(self.t * 2.4) * 20)
		self.y = support.approach(self.y, target_y, 190 * dt)
		if self.wind_t > 0 then
			self.wind_t = self.wind_t - dt
			self.world.wind = self.wind
		else
			self.world.wind = 0
		end
		if math.random() < 0.3 then
			self.world:emit("trail", self.x + rnd(-40, 40), self.y + rnd(-30, 30), {size = 6, life = 0.3, color = {0.7, 0.65, 1, 0.5}})
		end
	end,
	weak_rect = function(self)
		return {x = self.x - 38, y = self.y - self.h / 2 - 18, w = 76, h = 44}
	end,
	choose_attack = function(self)
		self.attack_index = self.attack_index + 1
		local roll = (self.attack_index + self.phase) % 4
		local px = player_center(self)
		if roll == 0 then
			self:begin_attack("lightning", 0.65)
			local count = 2 + self.phase
			for i = 1, count do
				local tx = (i == 1) and px or support.clamp(px + rnd(-260, 260), self.arena.left + 40, self.arena.right - 40)
				self.world:spawn_projectile("lightning", tx, self.arena.top + 230, {
					ground = false, hit_player = true, solid = false, delay = 0.72 + (i - 1) * 0.22, active_time = 0.24, life = 2.2,
				})
			end
			Audio.play("warning", {volume = 0.4, pitch = 1.2})
		elseif roll == 1 then
			self:begin_attack("orbs", 0.6)
			local count = 2 + self.phase
			for i = 1, count do
				local angle = rnd(0.2, math.pi - 0.2)
				self.world:spawn_projectile("orb", self.x, self.y, {
					vx = math.cos(angle) * 120, vy = math.sin(angle) * 100, homing = 1.6 + self.phase * 0.3,
					delay = (i - 1) * 0.22, color = {0.62, 0.55, 1},
				})
			end
			Audio.play("magic", {volume = 0.4, pitch = 0.9})
		elseif roll == 2 then
			self:begin_attack("wind", 0.9)
			local dir = px >= self.x and -1 or 1
			self.wind = dir * 150
			self.wind_t = 1.2
			Audio.play("dash", {volume = 0.5, pitch = 0.7})
			self.world:add_zone({kind = "flame", x = support.clamp(px, self.arena.left + 40, self.arena.right - 40), y = self.ground_y, w = 54, h = 170, delay = 0.7, duration = 0.5})
		else
			self:begin_attack("barrage", 0.7)
			local ring = 6 + self.phase * 2
			for i = 1, ring do
				local angle = i / ring * math.pi * 2
				self.world:spawn_projectile("ember", self.x, self.y, {
					vx = math.cos(angle) * 190, vy = math.sin(angle) * 150, gravity = 60, delay = 0.05 * i,
				})
			end
			Audio.play("thunder", {volume = 0.4, pitch = 1.4})
		end
	end,
	draw = function(self)
		local cx, cy = self.x, self.y
		local base = body_color(self, self.def.color)
		-- storm cloud cape
		love.graphics.setColor(0.3, 0.28, 0.5, 0.9)
		for i = -2, 2 do
			love.graphics.circle("fill", cx + i * 26, cy + 34 + math.sin(self.t * 3 + i) * 6, 26)
		end
		-- coat
		love.graphics.setColor(base[1] * 0.55, base[2] * 0.5, base[3] * 0.8, 1)
		love.graphics.polygon("fill", cx - 30, cy - 20, cx + 30, cy - 20, cx + 56, cy + 52, cx - 56, cy + 52)
		love.graphics.setColor(0.96, 0.82, 0.4, 0.9)
		love.graphics.rectangle("fill", cx - 6, cy - 18, 12, 62, 3, 3)
		love.graphics.circle("fill", cx - 16, cy + 10, 4)
		love.graphics.circle("fill", cx + 16, cy + 10, 4)
		-- arms with lightning
		love.graphics.setColor(base[1], base[2], base[3], 1)
		love.graphics.setLineWidth(9)
		love.graphics.line(cx - 26, cy - 8, cx - 58, cy + 6 + math.sin(self.t * 4) * 6)
		love.graphics.line(cx + 26, cy - 8, cx + 58, cy + 6 - math.sin(self.t * 4) * 6)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.8, 0.85, 1, 0.7 + 0.3 * math.sin(self.t * 12))
		love.graphics.circle("fill", cx - 60, cy + 6, 9)
		love.graphics.circle("fill", cx + 60, cy + 6, 9)
		-- head
		love.graphics.setColor(0.72, 0.76, 0.95, 1)
		love.graphics.circle("fill", cx, cy - 42, 25)
		-- admiral hat
		love.graphics.setColor(0.16, 0.14, 0.3, 1)
		love.graphics.rectangle("fill", cx - 36, cy - 62, 72, 10, 4, 4)
		love.graphics.rectangle("fill", cx - 26, cy - 86, 52, 26, 6, 6)
		love.graphics.setColor(0.96, 0.82, 0.4, 1)
		love.graphics.circle("fill", cx, cy - 72, 6)
		love.graphics.setColor(0.15, 0.12, 0.25, 1)
		love.graphics.circle("fill", cx - 9, cy - 40, 3.6)
		love.graphics.circle("fill", cx + 9, cy - 40, 3.6)
		love.graphics.setColor(0.7, 0.9, 1, 0.95)
		love.graphics.circle("fill", cx - 9, cy - 40, 1.6)
		love.graphics.circle("fill", cx + 9, cy - 40, 1.6)
		-- ghost beard
		love.graphics.setColor(0.85, 0.88, 1, 0.7)
		love.graphics.polygon("fill", cx - 14, cy - 24, cx + 14, cy - 24, cx, cy - 4)
		draw_weak_point(self, cx, cy - 96, 24)
	end,
}

return Bosses
