-- A smooth side-scrolling camera with look-ahead, bounds and boss arenas.

local Camera = {}
Camera.__index = Camera

function Camera.new(opts)
	opts = opts or {}
	local self = setmetatable({}, Camera)
	self.w = opts.w or 1280
	self.h = opts.h or 720
	self.x = 0
	self.y = 0
	self.target_x = 0
	self.target_y = 0
	self.bounds = opts.bounds or {left = -100000, top = -100000, right = 100000, bottom = 100000}
	self.arena = nil
	self.smoothing = opts.smoothing or 6
	self.lookahead = opts.lookahead or 70
	self.look_y = opts.look_y or 0
	self.shake_x = 0
	self.shake_y = 0
	return self
end

function Camera:set_bounds(left, top, right, bottom)
	self.bounds = {left = left, top = top, right = right, bottom = bottom}
end

function Camera:set_arena(arena)
	self.arena = arena
end

function Camera:clear_arena()
	self.arena = nil
end

function Camera:clamp()
	local left, top, right, bottom = self.bounds.left, self.bounds.top, self.bounds.right, self.bounds.bottom
	if self.arena then
		left = math.max(left, self.arena.left)
		right = math.min(right, self.arena.right)
		top = math.max(top, self.arena.top or self.bounds.top)
		bottom = math.min(bottom, self.arena.bottom or self.bounds.bottom)
	end
	local half_w, half_h = self.w / 2, self.h / 2
	if right - left <= self.w then
		self.x = (left + right) / 2
	else
		self.x = math.max(left + half_w, math.min(right - half_w, self.x))
	end
	if bottom - top <= self.h then
		self.y = (top + bottom) / 2
	else
		self.y = math.max(top + half_h, math.min(bottom - half_h, self.y))
	end
end

function Camera:snap(target)
	local tx = target.x + (target.facing or 0) * self.lookahead
	local ty = target.y + (target.offset_y or self.look_y)
	self.x, self.y = tx, ty
	self:clamp()
end

function Camera:follow(target, dt)
	local tx = target.x + (target.facing or 0) * self.lookahead
	local ty = target.y + (target.offset_y or self.look_y)
	local k = 1 - math.exp(-self.smoothing * dt)
	if target.instant then
		self.x, self.y = tx, ty
	else
		self.x = self.x + (tx - self.x) * k
		self.y = self.y + (ty - self.y) * (k * 0.8)
	end
	self:clamp()
end

function Camera:get_offset()
	return self.x - self.w / 2, self.y - self.h / 2
end

function Camera:screen_to_world(sx, sy)
	return sx + self.x - self.w / 2, sy + self.y - self.h / 2
end

function Camera:world_to_screen(wx, wy)
	return wx - (self.x - self.w / 2), wy - (self.y - self.h / 2)
end

function Camera:visible(x, y, w, h, margin)
	margin = margin or 96
	local ox, oy = self:get_offset()
	return x + w >= ox - margin and x <= ox + self.w + margin
		and y + h >= oy - margin and y <= oy + self.h + margin
end

return Camera
