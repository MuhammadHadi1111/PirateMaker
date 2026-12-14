-- The item menu in the bottom right corner of the editor.

local settings = require("settings")
local support = require("support")

local Menu = {}
Menu.__index = Menu

local Button = {}
Button.__index = Button

function Button.new(rect, items, items_alt)
	local self = setmetatable({}, Button)
	self.rect = rect
	self.items = {main = items, alt = items_alt}
	self.index = 1
	self.main_active = true
	return self
end

function Button:get_item_list()
	return self.main_active and self.items.main or self.items.alt
end

function Button:get_id()
	return self:get_item_list()[self.index].id
end

function Button:switch()
	local list = self:get_item_list()
	self.index = self.index + 1
	if self.index > #list then
		self.index = 1
	end
end

function Button:draw()
	support.set_color(settings.BUTTON_BG_COLOR)
	love.graphics.rectangle("fill", self.rect.x, self.rect.y, self.rect.w, self.rect.h)

	local image = self:get_item_list()[self.index].image
	local w, h = image:getDimensions()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(image, self.rect.x + (self.rect.w - w) / 2, self.rect.y + (self.rect.h - h) / 2)
end

function Menu.new()
	local self = setmetatable({}, Menu)

	self.menu_surfs = {}
	for id, data in ipairs(settings.EDITOR_DATA) do
		if data.menu then
			self.menu_surfs[data.menu] = self.menu_surfs[data.menu] or {}
			table.insert(self.menu_surfs[data.menu], {id = id, image = support.load_image(data.menu_surf)})
		end
	end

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
		Button.new(self.tile_button_rect, self.menu_surfs["terrain"]),
		Button.new(self.coin_button_rect, self.menu_surfs["coin"]),
		Button.new(self.enemy_button_rect, self.menu_surfs["enemy"]),
		Button.new(self.palm_button_rect, self.menu_surfs["palm fg"], self.menu_surfs["palm bg"]),
	}
	return self
end

-- Returns the item id under the mouse, or nil.
function Menu:click(x, y, button)
	for _, sprite in ipairs(self.buttons) do
		if support.contains(sprite.rect, x, y) then
			if button == 3 and sprite.items.alt then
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
	local menu = settings.EDITOR_DATA[index].menu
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
		love.graphics.setLineWidth(5)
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
