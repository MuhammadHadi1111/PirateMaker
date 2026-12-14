-- A list of sprites that updates and draws together.

local Group = {}
Group.__index = Group

function Group.new()
	return setmetatable({items = {}}, Group)
end

function Group:add(sprite)
	table.insert(self.items, sprite)
	sprite.groups = sprite.groups or {}
	table.insert(sprite.groups, self)
end

function Group:remove(sprite)
	for i = #self.items, 1, -1 do
		if self.items[i] == sprite then
			table.remove(self.items, i)
		end
	end
	if sprite.groups then
		for i = #sprite.groups, 1, -1 do
			if sprite.groups[i] == self then
				table.remove(sprite.groups, i)
			end
		end
	end
end

function Group:update(dt)
	for i = #self.items, 1, -1 do
		local sprite = self.items[i]
		if sprite.alive then
			sprite:update(dt)
		end
	end
end

function Group:draw()
	for _, sprite in ipairs(self.items) do
		if sprite.alive then
			sprite:draw()
		end
	end
end

return Group
