-- A short countdown in milliseconds.

local Timer = {}
Timer.__index = Timer

function Timer.new(duration)
	return setmetatable({duration = duration, active = false, start_time = 0}, Timer)
end

function Timer:activate()
	self.active = true
	self.start_time = love.timer.getTime() * 1000
end

function Timer:deactivate()
	self.active = false
	self.start_time = 0
end

function Timer:update()
	if self.active and love.timer.getTime() * 1000 - self.start_time >= self.duration then
		self:deactivate()
	end
end

return Timer
