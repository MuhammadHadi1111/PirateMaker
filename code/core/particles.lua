-- A light particle system for dust, sparks, explosions, splashes and magic.
-- Particles live in world space; the world applies its own camera transform.

local Particles = {}
Particles.__index = Particles

local function rnd(low, high)
	if type(low) == "table" then
		return low[1] + love.math.random() * (low[2] - low[1]), low[3] + love.math.random() * (low[4] - low[3]), low[5] + love.math.random() * (low[6] - low[5]), low[7] or 1
	end
	return love.math.random() * (high or 1)
end

local function range(low, high)
	return low + love.math.random() * (high - low)
end

local function build_star(size)
	local points = {}
	for i = 0, 9 do
		local angle = -math.pi / 2 + i * math.pi / 5
		local radius = i % 2 == 0 and size or size * 0.45
		points[#points + 1] = math.cos(angle) * radius
		points[#points + 1] = math.sin(angle) * radius
	end
	return points
end

function Particles.new()
	return setmetatable({list = {}, max_particles = 900}, Particles)
end

function Particles:add(particle)
	if #self.list >= self.max_particles then
		table.remove(self.list, 1)
	end
	table.insert(self.list, particle)
end

function Particles:clear()
	self.list = {}
end

local function base(x, y, opts)
	opts = opts or {}
	local size = opts.size or 4
	local color = opts.color or {1, 1, 1, 1}
	return {
		x = x + (opts.ox or 0),
		y = y + (opts.oy or 0),
		vx = opts.vx or 0,
		vy = opts.vy or 0,
		ax = opts.ax or 0,
		ay = opts.ay or 0,
		gravity = opts.gravity or 0,
		drag = opts.drag or 0,
		life = opts.life or 0.5,
		max_life = opts.life or 0.5,
		size = size,
		size_end = opts.size_end or size,
		color = color,
		shape = opts.shape or "circle",
		rot = opts.rot or 0,
		vrot = opts.vrot or 0,
		blend = opts.blend or "normal",
		fade = opts.fade ~= false,
	}
end

function Particles:emit(kind, x, y, opts)
	opts = opts or {}
	if kind == "dust" then
		for i = 1, (opts.count or 3) do
			local p = base(x + range(-8, 8), y + range(-4, 4), {
				vx = range(-40, 40) + (opts.vx or 0),
				vy = range(-60, -15),
				gravity = 40,
				drag = 1.5,
				life = range(0.25, 0.5),
				size = range(3, 6),
				size_end = 0.5,
				color = opts.color or {0.92, 0.88, 0.78, 0.7},
			})
			self:add(p)
		end
	elseif kind == "sparkle" then
		for i = 1, (opts.count or 6) do
			local angle = range(0, math.pi * 2)
			local speed = range(30, 160)
			local p = base(x, y, {
				vx = math.cos(angle) * speed,
				vy = math.sin(angle) * speed,
				drag = 3,
				life = range(0.3, 0.65),
				size = range(3, 7),
				size_end = 0,
				color = opts.color or {1, 0.86, 0.3, 1},
				shape = "star",
				blend = "add",
				vrot = range(-6, 6),
			})
			self:add(p)
		end
	elseif kind == "coin" then
		self:emit("sparkle", x, y, {count = 8, color = opts.color or {1, 0.84, 0.25, 1}})
		for i = 1, 4 do
			self:add(base(x, y, {
				vx = range(-70, 70), vy = range(-150, -40), gravity = 260,
				life = 0.45, size = 8, size_end = 2, vrot = range(-8, 8),
				color = opts.color or {1, 0.84, 0.25, 1}, shape = "square",
			}))
		end
	elseif kind == "stomp" then
		for i = 1, 10 do
			local angle = i / 10 * math.pi * 2
			self:add(base(x, y, {
				vx = math.cos(angle) * range(90, 220), vy = math.sin(angle) * range(60, 140),
				drag = 4, life = 0.3, size = 5, size_end = 0,
				color = {1, 0.96, 0.85, 0.9}, shape = "circle",
			}))
		end
	elseif kind == "hurt" then
		for i = 1, 12 do
			local angle = range(0, math.pi * 2)
			self:add(base(x, y, {
				vx = math.cos(angle) * range(80, 260), vy = math.sin(angle) * range(80, 260) - 60,
				gravity = 320, drag = 1, life = range(0.3, 0.6),
				size = range(3, 7), size_end = 0, color = {1, 0.3, 0.28, 1}, shape = "square", vrot = range(-10, 10),
			}))
		end
	elseif kind == "explosion" then
		for i = 1, (opts.count or 26) do
			local angle = range(0, math.pi * 2)
			local speed = range(60, 340)
			local color = i % 3 == 0 and {1, 0.95, 0.4, 1} or (i % 3 == 1 and {1, 0.55, 0.15, 1} or {0.95, 0.25, 0.12, 1})
			self:add(base(x, y, {
				vx = math.cos(angle) * speed, vy = math.sin(angle) * speed - 40,
				gravity = 180, drag = 2.2, life = range(0.35, 0.8),
				size = range(5, 13), size_end = 1, color = color, shape = "circle", blend = "add",
			}))
		end
		for i = 1, 6 do
			self:add(base(x + range(-16, 16), y + range(-16, 16), {
				vx = range(-30, 30), vy = range(-70, -20), drag = 1,
				life = range(0.5, 0.9), size = range(10, 20), size_end = 30,
				color = {0.3, 0.3, 0.34, 0.5}, shape = "circle",
			}))
		end
	elseif kind == "splash" then
		for i = 1, (opts.count or 10) do
			self:add(base(x + range(-12, 12), y, {
				vx = range(-130, 130), vy = range(-260, -80), gravity = 620,
				life = range(0.35, 0.65), size = range(3, 6), size_end = 1,
				color = opts.color or {0.55, 0.82, 1, 0.9}, shape = "circle",
			}))
		end
	elseif kind == "leaf" then
		for i = 1, (opts.count or 5) do
			self:add(base(x + range(-20, 20), y + range(-10, 10), {
				vx = range(-80, -20) + (opts.vx or 0), vy = range(-40, 20),
				gravity = 30, drag = 0.6, life = range(1.0, 1.8),
				size = range(4, 8), size_end = 4, vrot = range(-4, 4), rot = range(0, 6),
				color = opts.color or {0.5, 0.8, 0.4, 0.9}, shape = "square",
			}))
		end
	elseif kind == "fire" then
		for i = 1, (opts.count or 6) do
			self:add(base(x + range(-8, 8), y + range(-6, 6), {
				vx = range(-40, 40) + (opts.vx or 0), vy = range(-180, -60) + (opts.vy or 0),
				drag = 1.2, life = range(0.3, 0.6), size = range(6, 12), size_end = 1,
				color = i % 2 == 0 and {1, 0.7, 0.2, 0.9} or {1, 0.35, 0.1, 0.9},
				shape = "circle", blend = "add",
			}))
		end
	elseif kind == "smoke" then
		self:add(base(x + range(-6, 6), y + range(-6, 6), {
			vx = range(-20, 20) + (opts.vx or 0), vy = range(-60, -20),
			drag = 0.8, life = range(0.5, 1.0), size = range(8, 14), size_end = 26,
			color = {0.6, 0.6, 0.64, 0.45}, shape = "circle",
		}))
	elseif kind == "magic" then
		for i = 1, (opts.count or 10) do
			local angle = range(0, math.pi * 2)
			local speed = range(40, 180)
			self:add(base(x, y, {
				vx = math.cos(angle) * speed, vy = math.sin(angle) * speed,
				drag = 3, life = range(0.35, 0.7), size = range(4, 8), size_end = 0,
				color = opts.color or {0.7, 0.5, 1, 1}, shape = "star", blend = "add", vrot = range(-5, 5),
			}))
		end
	elseif kind == "heal" then
		for i = 1, 8 do
			self:add(base(x + range(-16, 16), y + range(-10, 10), {
				vx = range(-20, 20), vy = range(-110, -50), drag = 1,
				life = range(0.5, 0.9), size = range(4, 7), size_end = 2,
				color = {0.45, 0.95, 0.55, 0.95}, shape = "diamond", blend = "add",
			}))
		end
	elseif kind == "confetti" then
		local palette = {
			{1, 0.35, 0.35}, {1, 0.8, 0.25}, {0.35, 0.9, 0.5},
			{0.35, 0.65, 1}, {0.85, 0.45, 1}, {1, 1, 1},
		}
		for i = 1, (opts.count or 30) do
			local color = palette[love.math.random(#palette)]
			self:add(base(x + range(-30, 30), y + range(-20, 20), {
				vx = range(-220, 220), vy = range(-420, -120), gravity = 420,
				drag = 1.4, life = range(0.9, 1.8), size = range(4, 8), size_end = 3,
				color = {color[1], color[2], color[3], 1}, shape = "square",
				rot = range(0, 6), vrot = range(-12, 12),
			}))
		end
	elseif kind == "ring" then
		self:add(base(x, y, {
			life = opts.life or 0.35, size = opts.size or 8, size_end = opts.size_end or 90,
			color = opts.color or {1, 0.95, 0.8, 0.8}, shape = "ring",
		}))
	elseif kind == "bubble" then
		self:add(base(x + range(-8, 8), y, {
			vx = range(-16, 16), vy = range(-80, -30), drag = 0.5,
			life = range(0.7, 1.4), size = range(3, 7), size_end = range(4, 8),
			color = opts.color or {0.6, 0.9, 1, 0.6}, shape = "ring",
		}))
	elseif kind == "drip" then
		self:add(base(x, y, {
			vx = 0, vy = range(-20, 20), gravity = 500, life = 1.2, size = 3, size_end = 2,
			color = opts.color or {0.7, 0.9, 1, 0.7}, shape = "circle",
		}))
	elseif kind == "poof" then
		for i = 1, 8 do
			local angle = i / 8 * math.pi * 2
			self:add(base(x, y, {
				vx = math.cos(angle) * range(30, 90), vy = math.sin(angle) * range(30, 90),
				drag = 4, life = 0.4, size = range(6, 12), size_end = 0,
				color = opts.color or {0.9, 0.9, 0.95, 0.8}, shape = "circle",
			}))
		end
	elseif kind == "trail" then
		self:add(base(x, y, {
			vx = opts.vx or 0, vy = opts.vy or 0, drag = 2,
			life = opts.life or 0.25, size = opts.size or 6, size_end = 0,
			color = opts.color or {1, 1, 1, 0.7}, shape = opts.shape or "circle", blend = opts.blend or "add",
		}))
	elseif kind == "icicle" then
		for i = 1, (opts.count or 6) do
			self:add(base(x + range(-10, 10), y, {
				vx = range(-60, 60), vy = range(40, 160), gravity = 300,
				life = range(0.3, 0.6), size = range(3, 6), size_end = 1, vrot = range(-8, 8),
				color = {0.75, 0.92, 1, 0.95}, shape = "diamond", blend = "add",
			}))
		end
	elseif kind == "spark" then
		for i = 1, (opts.count or 5) do
			self:add(base(x, y, {
				vx = range(-120, 120) + (opts.vx or 0), vy = range(-140, 40) + (opts.vy or 0),
				gravity = 200, drag = 1.2, life = range(0.2, 0.45), size = range(2, 4), size_end = 0,
				color = opts.color or {1, 0.9, 0.55, 1}, shape = "spark", blend = "add",
			}))
		end
	end
end

function Particles:update(dt)
	for i = #self.list, 1, -1 do
		local p = self.list[i]
		p.life = p.life - dt
		if p.life <= 0 then
			table.remove(self.list, i)
		else
			p.vy = p.vy + p.gravity * dt
			if p.drag > 0 then
				local factor = math.max(0, 1 - p.drag * dt)
				p.vx = p.vx * factor
				p.vy = p.vy * factor
			end
			p.x = p.x + p.vx * dt + p.ax * dt
			p.y = p.y + p.vy * dt + p.ay * dt
			p.rot = p.rot + p.vrot * dt
		end
	end
end

function Particles:draw()
	local lg = love.graphics
	local last_blend = "alpha"
	for _, p in ipairs(self.list) do
		local t = p.life / p.max_life
		local size = p.size_end + (p.size - p.size_end) * t
		local alpha = p.fade and (p.color[4] or 1) * math.min(1, t * 2.2) or (p.color[4] or 1)
		local blend = p.blend == "add" and "add" or "alpha"
		if blend ~= last_blend then
			lg.setBlendMode(blend)
			last_blend = blend
		end
		lg.setColor(p.color[1], p.color[2], p.color[3], alpha)
		local shape = p.shape
		if shape == "circle" then
			lg.circle("fill", p.x, p.y, size)
		elseif shape == "square" then
			lg.push()
			lg.translate(p.x, p.y)
			lg.rotate(p.rot)
			lg.rectangle("fill", -size, -size, size * 2, size * 2)
			lg.pop()
		elseif shape == "spark" then
			local speed = math.sqrt(p.vx * p.vx + p.vy * p.vy)
			if speed > 1 then
				local nx, ny = p.vx / speed, p.vy / speed
				lg.setLineWidth(math.max(1, size))
				lg.line(p.x, p.y, p.x - nx * size * 5, p.y - ny * size * 5)
			end
		elseif shape == "diamond" then
			lg.push()
			lg.translate(p.x, p.y)
			lg.rotate(p.rot)
			lg.polygon("fill", 0, -size * 1.4, size, 0, 0, size * 1.4, -size, 0)
			lg.pop()
		elseif shape == "star" then
			lg.push()
			lg.translate(p.x, p.y)
			lg.rotate(p.rot)
			local points = build_star(size)
			lg.polygon("fill", points)
			lg.pop()
		elseif shape == "ring" then
			lg.setLineWidth(math.max(1, 2 + size * 0.12))
			lg.circle("line", p.x, p.y, math.max(1, size * 0.5))
		end
	end
	if last_blend ~= "alpha" then
		lg.setBlendMode("alpha")
	end
	lg.setColor(1, 1, 1, 1)
end

function Particles:count()
	return #self.list
end

return Particles
