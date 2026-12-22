-- The item palette in the bottom right corner of the editor.
-- Four category buttons cycle through every item in the editor table. Items
-- that have no picture get a colored badge with their glyph letter.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")

local Menu = {}
Menu.__index = Menu

local Button = {}
Button.__index = Button

function Button.new(rect, items, items_alt)
	local self = setmetatable({}, Button)
	self.rect = rect
	self.items = {main = items or {}, alt = items_alt or {}}
	self.index = 1
	self.main_active = true
	return self
end

function Button:get_item_list()
	return self.main_active and self.items.main or self.items.alt
end

function Button:get_entry()
	local list = self:get_item_list()
	if #list == 0 then
		return nil
	end
	self.index = math.max(1, math.min(self.index, #list))
	return list[self.index]
end

function Button:get_id()
	local entry = self:get_entry()
	return entry and entry.id or nil
end

function Button:switch()
	local list = self:get_item_list()
	if #list == 0 then
		return
	end
	self.index = self.index + 1
	if self.index > #list then
		self.index = 1
	end
end

function Button:draw()
	support.set_color(settings.BUTTON_BG_COLOR)
	love.graphics.rectangle("fill", self.rect.x, self.rect.y, self.rect.w, self.rect.h, 6, 6)
	love.graphics.setColor(1, 1, 1, 0.08)
	love.graphics.rectangle("fill", self.rect.x + 2, self.rect.y + 2, self.rect.w - 4, self.rect.h * 0.4, 5, 5)
	local entry = self:get_entry()
	if not entry then
		return
	end
	local cx = self.rect.x + self.rect.w / 2
	local cy = self.rect.y + self.rect.h / 2
	if entry.image then
		local w, h = entry.image:getDimensions()
		local scale = math.min(1, (self.rect.w - 16) / math.max(1, w), (self.rect.h - 16) / math.max(1, h))
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(entry.image, cx - w * scale / 2, cy - h * scale / 2, 0, scale, scale)
	else
		-- badge
		local color = entry.color or {0.5, 0.55, 0.65}
		local r = math.min(self.rect.w, self.rect.h) * 0.28
		love.graphics.setColor(color[1] * 0.35 + 0.05, color[2] * 0.35 + 0.05, color[3] * 0.35 + 0.05, 1)
		love.graphics.rectangle("fill", cx - r * 1.35, cy - r * 1.1 - 6, r * 2.7, r * 2.2, 10, 10)
		love.graphics.setColor(color[1], color[2], color[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", cx - r * 1.35, cy - r * 1.1 - 6, r * 2.7, r * 2.2, 10, 10)
		love.graphics.setLineWidth(1)
		UI.print(entry.glyph or "?", cx, cy - 28, math.floor(r * 1.6), color, "center")
		if entry.label then
			UI.print(entry.label, cx, cy + 20, 12, UI.colors.cream, "center")
		end
	end
	-- small page dots under the badge
	local list = self:get_item_list()
	if #list > 1 then
		local w = #list * 8
		local x = cx - w / 2 + 4
		for i = 1, #list do
			love.graphics.setColor(i == self.index and 0.96 or 0.4, i == self.index and 0.78 or 0.44, i == self.index and 0.36 or 0.55, 0.95)
			love.graphics.circle("fill", x + (i - 1) * 8, self.rect.y + self.rect.h - 9, 2.5)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Menu.new()
	local self = setmetatable({}, Menu)

	local groups = {}
	local function entry_for(id, data)
		local entry = {id = id, glyph = data.glyph or data.style:sub(1, 1):upper(), color = data.color, label = data.label}
		if data.menu_surf then
			local ok, image = pcall(support.load_image, data.menu_surf)
			if ok then
				entry.image = image
			end
		end
		return entry
	end
	for id, data in ipairs(settings.EDITOR_DATA) do
		if data.menu then
			local key = data.menu
			groups[key] = groups[key] or {}
			table.insert(groups[key], entry_for(id, data))
		end
	end
	self.menu_surfs = groups

	local size = 180
	local margin = 6
	self.rect = support.rect(settings.WINDOW_WIDTH - size - margin, settings.WINDOW_HEIGHT - size - margin, size, size)

	local half = size / 2
	local button_margin = 5
	local inner = half - button_margin
	self.tile_button_rect = support.rect(self.rect.x + button_margin / 2, self.rect.y + button_margin / 2, inner, inner)
	self.coin_button_rect = support.rect(self.rect.x + half + button_margin / 2, self.rect.y + button_margin / 2, inner, inner)
	self.enemy_button_rect = support.rect(self.rect.x + half + button_margin / 2, self.rect.y + half + button_margin / 2, inner, inner)
	self.palm_button_rect = support.rect(self.rect.x + button_margin / 2, self.rect.y + half + button_margin / 2, inner, inner)

	self.buttons = {
		Button.new(self.tile_button_rect, groups["terrain"] or {}),
		Button.new(self.coin_button_rect, groups["coin"] or {}),
		Button.new(self.enemy_button_rect, groups["enemy"] or {}),
		Button.new(self.palm_button_rect, groups["palm fg"] or {}, groups["palm bg"] or {}),
	}
	-- Keep the first button on the classic terrain tile.
	local first = self.buttons[1]
	for i, entry in ipairs(first.items.main) do
		if entry.id == settings.ITEM.terrain then
			first.index = i
			break
		end
	end
	return self
end

-- Returns the item id under the mouse, or nil.
function Menu:click(x, y, button)
	for _, sprite in ipairs(self.buttons) do
		if support.contains(sprite.rect, x, y) then
			if button == 3 and #sprite.items.alt > 0 then
				sprite.main_active = not sprite.main_active
			end
			if button == 2 then
				sprite:switch()
			end
			return sprite:get_id()
		end
	end
end

function Menu:highlight(index)
	local data = settings.EDITOR_DATA[index]
	if not data then
		return
	end
	local menu = data.menu
	local rect
	if menu == "terrain" then
		rect = self.tile_button_rect
	elseif menu == "coin" then
		rect = self.coin_button_rect
	elseif menu == "enemy" then
		rect = self.enemy_button_rect
	elseif menu == "palm fg" or menu == "palm bg" then
		rect = self.palm_button_rect
	end

	if rect then
		support.set_color(settings.BUTTON_LINE_COLOR)
		local big = support.inflate(rect, 4, 4)
		love.graphics.setLineWidth(4)
		love.graphics.rectangle("line", big.x, big.y, big.w, big.h, 4, 4)
		love.graphics.setLineWidth(1)
	end
end

function Menu:draw(index)
	for _, button in ipairs(self.buttons) do
		button:draw()
	end
	self:highlight(index)
end

return Menu
