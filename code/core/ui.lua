-- Shared user interface pieces: colors, text helpers, panels, bars, toasts
-- and a keyboard / gamepad / mouse driven menu list.

local Input = require("core.input")
local Audio = require("core.audio")

local UI = {}

UI.colors = {
	bg = {0.075, 0.10, 0.16},
	panel = {0.105, 0.135, 0.215, 0.94},
	panel_light = {0.16, 0.20, 0.30, 0.95},
	panel_dark = {0.055, 0.07, 0.115, 0.95},
	border = {0.30, 0.37, 0.52, 0.9},
	gold = {0.96, 0.78, 0.36},
	gold_dark = {0.72, 0.52, 0.2},
	cream = {0.97, 0.94, 0.86},
	muted = {0.62, 0.67, 0.76},
	teal = {0.36, 0.80, 0.82},
	red = {0.92, 0.36, 0.33},
	green = {0.48, 0.85, 0.52},
	blue = {0.42, 0.62, 1.0},
	purple = {0.72, 0.50, 0.95},
	orange = {1.0, 0.62, 0.25},
	shadow = {0, 0, 0, 0.45},
	dark = {0.02, 0.03, 0.055, 0.92},
	white = {1, 1, 1},
}

UI.WIDTH = 1280
UI.HEIGHT = 720
UI._fonts = {}
UI.toasts = {}

function UI.init()
	UI._fonts = {}
	UI.toasts = {}
end

function UI.font(size)
	local font = UI._fonts[size]
	if not font then
		font = love.graphics.newFont(size)
		UI._fonts[size] = font
	end
	return font
end

function UI.set_color(color, alpha)
	love.graphics.setColor(color[1], color[2], color[3], alpha or color[4] or 1)
end

function UI.mix(a, b, t)
	return {
		a[1] + (b[1] - a[1]) * t,
		a[2] + (b[2] - a[2]) * t,
		a[3] + (b[3] - a[3]) * t,
		(a[4] or 1) + ((b[4] or 1) - (a[4] or 1)) * t,
	}
end

-- Draw text. align can be "left", "center" or "right". limit wraps the text.
function UI.print(text, x, y, size, color, align, limit)
	local font = type(size) == "number" and UI.font(size) or size
	love.graphics.setFont(font)
	UI.set_color(color or UI.colors.cream)
	text = tostring(text)
	if limit then
		love.graphics.printf(text, x, y, limit, align or "left")
	elseif align == "center" then
		love.graphics.print(text, x - font:getWidth(text) / 2, y)
	elseif align == "right" then
		love.graphics.print(text, x - font:getWidth(text), y)
	else
		love.graphics.print(text, x, y)
	end
	return font:getHeight()
end

function UI.print_shadow(text, x, y, size, color, align, limit, shadow_alpha)
	local off = math.max(2, math.floor((type(size) == "number" and size or 20) / 12))
	UI.print(text, x + off, y + off, size, {0, 0, 0, shadow_alpha or 0.55}, align, limit)
	return UI.print(text, x, y, size, color or UI.colors.cream, align, limit)
end

function UI.panel(x, y, w, h, opts)
	opts = opts or {}
	local radius = opts.radius or 12
	local fill = opts.color or UI.colors.panel
	local border = opts.border or UI.colors.border
	if opts.shadow ~= false then
		love.graphics.setColor(0, 0, 0, 0.35)
		love.graphics.rectangle("fill", x + 4, y + 6, w, h, radius, radius)
	end
	UI.set_color(fill)
	love.graphics.rectangle("fill", x, y, w, h, radius, radius)
	if opts.gradient then
		love.graphics.setColor(1, 1, 1, 0.05)
		love.graphics.rectangle("fill", x + 2, y + 2, w - 4, h * 0.45, radius, radius)
	end
	if border then
		love.graphics.setLineWidth(opts.border_width or 2)
		UI.set_color(border, opts.border_alpha or 0.9)
		love.graphics.rectangle("line", x, y, w, h, radius, radius)
		love.graphics.setLineWidth(1)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function UI.divider(x, y, w, color)
	UI.set_color(color or UI.colors.border, 0.5)
	love.graphics.rectangle("fill", x, y, w, 2)
	love.graphics.setColor(1, 1, 1, 1)
end

function UI.bar(x, y, w, h, fraction, color, background)
	fraction = math.max(0, math.min(1, fraction or 0))
	love.graphics.setColor(0, 0, 0, 0.45)
	love.graphics.rectangle("fill", x - 2, y - 2, w + 4, h + 4, 5, 5)
	UI.set_color(background or UI.colors.panel_dark)
	love.graphics.rectangle("fill", x, y, w, h, 3, 3)
	UI.set_color(color or UI.colors.gold)
	love.graphics.rectangle("fill", x, y, w * fraction, h, 3, 3)
	love.graphics.setColor(1, 1, 1, 0.18)
	love.graphics.rectangle("fill", x + 2, y + 2, math.max(0, w * fraction - 4), math.floor(h / 3), 2, 2)
	love.graphics.setColor(1, 1, 1, 1)
end

local star_cache = {}
function UI.star_points(radius)
	local key = math.floor(radius * 10)
	if star_cache[key] then
		return star_cache[key]
	end
	local points = {}
	for i = 0, 9 do
		local angle = -math.pi / 2 + i * math.pi / 5
		local r = i % 2 == 0 and radius or radius * 0.45
		points[#points + 1] = math.cos(angle) * r
		points[#points + 1] = math.sin(angle) * r
	end
	star_cache[key] = points
	return points
end

function UI.star(x, y, radius, color, filled)
	love.graphics.push()
	love.graphics.translate(x, y)
	if filled == false then
		UI.set_color({0, 0, 0, 0.35})
		love.graphics.polygon("fill", UI.star_points(radius))
		love.graphics.setLineWidth(2)
		UI.set_color(color or UI.colors.gold, 0.6)
		love.graphics.polygon("line", UI.star_points(radius))
	else
		UI.set_color(color or UI.colors.gold)
		love.graphics.polygon("fill", UI.star_points(radius))
		love.graphics.setColor(1, 1, 1, 0.35)
		love.graphics.polygon("fill", UI.star_points(radius * 0.5))
	end
	love.graphics.pop()
	love.graphics.setColor(1, 1, 1, 1)
end

function UI.heart(x, y, size, color, filled)
	color = color or UI.colors.red
	local r = size * 0.5
	if filled == false then
		love.graphics.setColor(0, 0, 0, 0.35)
		love.graphics.circle("fill", x - r * 0.45, y - r * 0.15, r * 0.55)
		love.graphics.circle("fill", x + r * 0.45, y - r * 0.15, r * 0.55)
		love.graphics.polygon("fill", x - r * 0.95, y + r * 0.1, x + r * 0.95, y + r * 0.1, x, y + r * 1.1)
		love.graphics.setLineWidth(2)
		UI.set_color(color, 0.45)
		love.graphics.circle("line", x - r * 0.45, y - r * 0.15, r * 0.55)
		love.graphics.circle("line", x + r * 0.45, y - r * 0.15, r * 0.55)
		love.graphics.line(x - r * 0.95, y + r * 0.1, x, y + r * 1.1, x + r * 0.95, y + r * 0.1)
	else
		UI.set_color(color)
		love.graphics.circle("fill", x - r * 0.45, y - r * 0.15, r * 0.55)
		love.graphics.circle("fill", x + r * 0.45, y - r * 0.15, r * 0.55)
		love.graphics.polygon("fill", x - r * 0.95, y + r * 0.1, x + r * 0.95, y + r * 0.1, x, y + r * 1.1)
		love.graphics.setColor(1, 1, 1, 0.3)
		love.graphics.circle("fill", x - r * 0.5, y - r * 0.3, r * 0.2)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function UI.diamond(x, y, size, color)
	UI.set_color(color or UI.colors.teal)
	love.graphics.polygon("fill", x, y - size, x + size * 0.75, y, x, y + size, x - size * 0.75, y)
	love.graphics.setColor(1, 1, 1, 0.4)
	love.graphics.polygon("fill", x, y - size, x + size * 0.35, y - size * 0.1, x, y + size * 0.2, x - size * 0.35, y - size * 0.1)
	love.graphics.setColor(1, 1, 1, 1)
end

function UI.coin(x, y, radius, color)
	UI.set_color(color or UI.colors.gold)
	love.graphics.circle("fill", x, y, radius)
	UI.set_color(UI.colors.gold_dark)
	love.graphics.setLineWidth(2)
	love.graphics.circle("line", x, y, radius * 0.72)
	love.graphics.line(x, y - radius * 0.45, x, y + radius * 0.45)
	love.graphics.setLineWidth(1)
	love.graphics.setColor(1, 1, 1, 1)
end

function UI.key_cap(label, x, y, size)
	size = size or 14
	local font = UI.font(size)
	local w = font:getWidth(label) + 16
	local h = font:getHeight() + 8
	love.graphics.setColor(0.06, 0.08, 0.13, 0.9)
	love.graphics.rectangle("fill", x, y, w, h, 5, 5)
	UI.set_color(UI.colors.gold, 0.8)
	love.graphics.setLineWidth(1.5)
	love.graphics.rectangle("line", x, y, w, h, 5, 5)
	love.graphics.setLineWidth(1)
	UI.print(label, x + w / 2, y + 4, size, UI.colors.gold, "center")
	return w, h
end

-- Draw a row of key hints. Each hint is {action="jump", text="Jump"} or
-- {key="Esc", text="Back"}. Alignment may be "left" or "right" from edge x.
function UI.hints(hints, x, y, align)
	local total = 0
	local items = {}
	local size = 13
	local font = UI.font(size)
	for _, hint in ipairs(hints) do
		local key = hint.key or Input.binding_label(hint.action)
		local kw = font:getWidth(key) + 16
		local tw = font:getWidth(hint.text)
		local w = kw + 6 + tw
		table.insert(items, {key = key, text = hint.text, kw = kw, w = w})
		total = total + w + 18
	end
	total = total - 18
	local start_x = x
	if align == "right" then
		start_x = x - total
	elseif align == "center" then
		start_x = x - total / 2
	end
	local cursor = start_x
	for _, item in ipairs(items) do
		UI.key_cap(item.key, cursor, y, size)
		UI.print(item.text, cursor + item.kw + 6, y + 4, size, UI.colors.muted)
		cursor = cursor + item.w + 18
	end
	return total
end

-- Toasts ---------------------------------------------------------------------

function UI.toast(text, opts)
	opts = opts or {}
	table.insert(UI.toasts, {
		text = text,
		sub = opts.sub,
		kind = opts.kind or "info",
		icon = opts.icon,
		time = 0,
		duration = opts.duration or 3.2,
	})
end

function UI.update_toasts(dt)
	for i = #UI.toasts, 1, -1 do
		local toast = UI.toasts[i]
		toast.time = toast.time + dt
		if toast.time >= toast.duration then
			table.remove(UI.toasts, i)
		end
	end
end

function UI.draw_toasts()
	local base_y = 96
	for i, toast in ipairs(UI.toasts) do
		local appear = math.min(1, toast.time / 0.25)
		local disappear = math.min(1, (toast.duration - toast.time) / 0.3)
		local alpha = math.min(appear, disappear)
		local w = 420
		local h = toast.sub and 70 or 52
		local x = 1280 - w - 24 + (1 - appear) * (w + 30)
		local y = base_y + (i - 1) * (h + 10) - (1 - disappear) * 20
		love.graphics.setColor(0, 0, 0, 0.35 * alpha)
		love.graphics.rectangle("fill", x + 3, y + 4, w, h, 10, 10)
		love.graphics.setColor(0.07, 0.09, 0.15, 0.95 * alpha)
		love.graphics.rectangle("fill", x, y, w, h, 10, 10)
		local accent = UI.colors.gold
		if toast.kind == "achievement" then
			accent = UI.colors.gold
		elseif toast.kind == "unlock" then
			accent = UI.colors.teal
		elseif toast.kind == "warn" then
			accent = UI.colors.red
		elseif toast.kind == "good" then
			accent = UI.colors.green
		end
		love.graphics.setColor(accent[1], accent[2], accent[3], alpha)
		love.graphics.rectangle("fill", x, y, 6, h, 10, 10)
		---@diagnostic disable-next-line: undefined-field
		love.graphics.rectangle("fill", x + 3, y, 3, h)
		love.graphics.setLineWidth(1.5)
		love.graphics.setColor(accent[1], accent[2], accent[3], 0.7 * alpha)
		love.graphics.rectangle("line", x, y, w, h, 10, 10)
		love.graphics.setLineWidth(1)
		if toast.kind == "achievement" then
			UI.star(x + 34, y + h / 2, 14, {accent[1], accent[2], accent[3], alpha})
		else
			UI.diamond(x + 34, y + h / 2, 11, {accent[1], accent[2], accent[3], alpha})
		end
		UI.print(toast.text, x + 60, y + (toast.sub and 10 or 15), 17, {UI.colors.cream[1], UI.colors.cream[2], UI.colors.cream[3], alpha})
		if toast.sub then
			UI.print(toast.sub, x + 60, y + 34, 14, {UI.colors.muted[1], UI.colors.muted[2], UI.colors.muted[3], alpha}, "left", w - 76)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- Menu list ------------------------------------------------------------------

local Menu = {}
Menu.__index = Menu

local function normalize_item(item)
	local copy = {}
	for k, v in pairs(item) do
		copy[k] = v
	end
	copy.kind = copy.kind or "action"
	copy.enabled = copy.enabled ~= false
	return copy
end

function UI.new_menu(opts)
	local self = setmetatable({}, Menu)
	self.opts = opts or {}
	self.x = opts.x or 100
	self.y = opts.y or 100
	self.width = opts.width or 420
	self.item_height = opts.item_height or 46
	self.max_rows = opts.max_rows or 9
	self.show_desc = opts.show_desc ~= false
	self.show_panel = opts.show_panel ~= false
	self.on_back = opts.on_back
	self.on_move = opts.on_move
	self.title = opts.title
	self.index = 1
	self.scroll = 0
	self.time = 0
	self.focus = opts.focus ~= false
	self.items = {}
	for _, item in ipairs(opts.items or {}) do
		table.insert(self.items, normalize_item(item))
	end
	self.desc_height = opts.desc_height or 62
	-- Find the first selectable item.
	for i, item in ipairs(self.items) do
		if item.kind ~= "header" then
			self.index = i
			break
		end
	end
	if opts.index then
		self.index = opts.index
	end
	self.hover_index = nil
	self.visible_rows = math.min(#self.items, self.max_rows)
	return self
end

function Menu:list_height()
	return math.min(#self.items, self.max_rows) * self.item_height
end

function Menu:total_height()
	local height = self:list_height()
	if self.title then
		height = height + 40
	end
	if self.show_desc then
		height = height + self.desc_height + 4
	end
	return height + 16
end

function Menu:get_item()
	return self.items[self.index]
end

function Menu:row_rect(row)
	local top = self.y + 8 + (self.title and 38 or 0)
	return {
		x = self.x + 8,
		y = top + (row - 1 - self.scroll) * self.item_height,
		w = self.width - 16,
		h = self.item_height - 4,
	}
end

function Menu:ensure_visible()
	if self.index > self.scroll + self.max_rows then
		self.scroll = self.index - self.max_rows
	elseif self.index < self.scroll + 1 then
		self.scroll = self.index - 1
	end
	if self.scroll < 0 then
		self.scroll = 0
	end
	local max_scroll = math.max(0, #self.items - self.max_rows)
	if self.scroll > max_scroll then
		self.scroll = max_scroll
	end
end

function Menu:move(direction)
	if #self.items == 0 then
		return
	end
	local index = self.index
	for _ = 1, #self.items do
		index = index + direction
		if index < 1 then
			index = #self.items
		elseif index > #self.items then
			index = 1
		end
		if self.items[index].kind ~= "header" and self.items[index].enabled then
			break
		end
	end
	if index ~= self.index then
		self.index = index
		self:ensure_visible()
		Audio.play("move")
		if self.on_move then
			self.on_move(self.items[index], self)
		end
	end
end

function Menu:adjust(direction, item)
	item = item or self:get_item()
	if not item or item.kind == "header" then
		return
	end
	if item.enabled == false then
		Audio.play("error")
		return
	end
	if item.kind == "slider" then
		local step = item.step or 0.05
		local value = (item.get() or 0) + direction * step
		value = math.max(item.min or 0, math.min(item.max or 1, value))
		value = math.floor(value / step + 0.5) * step
		value = math.max(item.min or 0, math.min(item.max or 1, value))
		item.set(value)
		Audio.play("move")
		if item.on_change then
			item.on_change(value)
		end
	elseif item.kind == "selector" then
		local values = item.values or {}
		if #values == 0 then
			return
		end
		local current = item.get and item.get() or 1
		local index = 1
		for i, value in ipairs(values) do
			if value == current then
				index = i
				break
			end
		end
		index = (index - 1 + direction) % #values + 1
		item.set(values[index])
		Audio.play("move")
		if item.on_change then
			item.on_change(values[index])
		end
	elseif item.on_left or item.on_right then
		if direction < 0 and item.on_left then
			item.on_left(item)
			Audio.play("move")
		elseif direction > 0 and item.on_right then
			item.on_right(item)
			Audio.play("move")
		end
	end
end

function Menu:confirm(item)
	item = item or self:get_item()
	if not item or item.kind == "header" then
		return
	end
	if item.enabled == false then
		Audio.play("error")
		return
	end
	if item.kind == "action" or item.kind == "button" then
		Audio.play("select")
		if item.action then
			item.action(item, self)
		end
	elseif item.kind == "toggle" then
		item.set(not item.get())
		Audio.play("select")
		if item.on_change then
			item.on_change(item.get())
		end
	elseif item.kind == "slider" then
		if item.on_confirm then
			item.on_confirm(item)
		end
	elseif item.kind == "selector" then
		self:adjust(1, item)
	end
end

function Menu:update(dt)
	self.time = self.time + dt
	if #self.items == 0 then
		return
	end
	self:ensure_visible()
	if self.focus then
		if Input.pressed("up") then
			self:move(-1)
		elseif Input.pressed("down") then
			self:move(1)
		elseif Input.pressed("left") then
			self:adjust(-1)
		elseif Input.pressed("right") then
			self:adjust(1)
		elseif Input.pressed("confirm") then
			self:confirm()
		elseif Input.pressed("back") then
			if self.on_back then
				Audio.play("back")
				self.on_back(self)
			end
		end
	end

	-- Mouse
	local mx, my = Input.mouse.x, Input.mouse.y
	local hovered = nil
	for row = self.scroll + 1, math.min(#self.items, self.scroll + self.max_rows) do
		local rect = self:row_rect(row)
		if mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h then
			hovered = row
			break
		end
	end
	if hovered ~= self.hover_index then
		self.hover_index = hovered
		if hovered and self.items[hovered].enabled and self.items[hovered].kind ~= "header" and Input.mouse.moved then
			if hovered ~= self.index then
				self.index = hovered
				Audio.play("move")
				if self.on_move then
					self.on_move(self.items[hovered], self)
				end
			end
		end
	end
	if self.hover_index and Input.mouse_click(1) and self.focus then
		local item = self.items[self.hover_index]
		local rect = self:row_rect(self.hover_index)
		if item.enabled and item.kind ~= "header" then
			self.index = self.hover_index
			if (item.kind == "slider" or item.kind == "selector") and mx < rect.x + 34 then
				self:adjust(-1, item)
			elseif (item.kind == "slider" or item.kind == "selector") and mx > rect.x + rect.w - 34 then
				self:adjust(1, item)
			elseif item.kind == "slider" then
				local frac = (mx - (rect.x + 150)) / math.max(1, rect.w - 220)
				local value = (item.min or 0) + math.max(0, math.min(1, frac)) * ((item.max or 1) - (item.min or 0))
				local step = item.step or 0.05
				value = math.floor(value / step + 0.5) * step
				item.set(math.max(item.min or 0, math.min(item.max or 1, value)))
				Audio.play("move")
				if item.on_change then
					item.on_change(value)
				end
			else
				self:confirm(item)
			end
		else
			Audio.play("error")
		end
	end
	if Input.mouse.wheel ~= 0 and Input.mouse_in({x = self.x, y = self.y, w = self.width, h = self:list_height() + 50}) then
		self.scroll = math.max(0, math.min(math.max(0, #self.items - self.max_rows), self.scroll - Input.mouse.wheel))
	end
end

function Menu:draw()
	local total = self:total_height()
	if self.show_panel then
		UI.panel(self.x, self.y, self.width, total, {gradient = true})
	end
	local top = self.y + 8
	if self.title then
		UI.print(self.title, self.x + 18, top + 2, 22, UI.colors.gold)
		UI.divider(self.x + 16, top + 32, self.width - 32)
		top = top + 38
	end
	local first = self.scroll + 1
	local last = math.min(#self.items, self.scroll + self.max_rows)
	for row = first, last do
		local item = self.items[row]
		local rect = self:row_rect(row)
		local selected = row == self.index
		if item.kind == "header" then
			UI.print(item.label, rect.x + 10, rect.y + 8, 14, UI.colors.muted)
			UI.divider(rect.x + 10 + UI.font(14):getWidth(item.label) + 12, rect.y + rect.h / 2 + 2, rect.w - 90, UI.colors.border)
		else
			if selected then
				local glow = 0.85 + 0.15 * math.sin(self.time * 5)
				love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 0.16 * glow)
				love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h, 8, 8)
				UI.set_color(UI.colors.gold)
				love.graphics.rectangle("fill", rect.x, rect.y + 4, 5, rect.h - 8, 3, 3)
				UI.set_color(UI.colors.gold, 0.6)
				love.graphics.setLineWidth(1.5)
				love.graphics.rectangle("line", rect.x, rect.y, rect.w, rect.h, 8, 8)
				love.graphics.setLineWidth(1)
			elseif self.hover_index == row then
				love.graphics.setColor(1, 1, 1, 0.05)
				love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h, 8, 8)
			end
			local text_color = item.enabled == false and UI.colors.muted or (selected and UI.colors.cream or {0.86, 0.87, 0.9})
			local label_x = rect.x + 20
			if selected then
				UI.print(">", rect.x + 8 + math.sin(self.time * 6) * 2, rect.y + (rect.h - UI.font(18):getHeight()) / 2, 18, UI.colors.gold)
				label_x = rect.x + 22
			end
			UI.print(item.label, label_x, rect.y + (rect.h - UI.font(18):getHeight()) / 2, 18, text_color)
			local right = rect.x + rect.w - 14
			if item.kind == "toggle" then
				local on = item.get()
				local pill_w, pill_h = 54, 24
				local px, py = right - pill_w, rect.y + (rect.h - pill_h) / 2
				UI.set_color(on and UI.colors.green or {0.25, 0.28, 0.36}, 0.9)
				love.graphics.rectangle("fill", px, py, pill_w, pill_h, 12, 12)
				love.graphics.setColor(1, 1, 1, 0.95)
				love.graphics.circle("fill", on and (px + pill_w - 12) or (px + 12), py + pill_h / 2, 9)
				UI.print(on and (item.on_text or "ON") or (item.off_text or "OFF"), px - 10, rect.y + (rect.h - UI.font(14):getHeight()) / 2, 14, UI.colors.muted, "right")
			elseif item.kind == "slider" then
				local value = item.get() or 0
				local min, max = item.min or 0, item.max or 1
				local frac = (value - min) / math.max(0.0001, max - min)
				local bar_x, bar_w = rect.x + 160, rect.w - 250
				UI.bar(bar_x, rect.y + rect.h / 2 - 5, bar_w, 10, frac, selected and UI.colors.gold or UI.colors.teal)
				local text = item.format and item.format(value) or (math.floor(value * 100 + 0.5) .. "%")
				UI.print(text, right, rect.y + (rect.h - UI.font(16):getHeight()) / 2, 16, text_color, "right")
				if selected then
					UI.print("<", bar_x - 18, rect.y + (rect.h - UI.font(16):getHeight()) / 2, 16, UI.colors.gold)
					UI.print(">", bar_x + bar_w + 8, rect.y + (rect.h - UI.font(16):getHeight()) / 2, 16, UI.colors.gold)
				end
			elseif item.kind == "selector" then
				local text = item.value_text and item.value_text() or ""
				UI.print(text, right - 18, rect.y + (rect.h - UI.font(17):getHeight()) / 2, 17, selected and UI.colors.gold or UI.colors.teal, "right")
				UI.print("<", right - 4 - UI.font(17):getWidth(text) - 26, rect.y + (rect.h - UI.font(17):getHeight()) / 2, 17, selected and UI.colors.gold or UI.colors.muted)
				UI.print(">", right, rect.y + (rect.h - UI.font(17):getHeight()) / 2, 17, selected and UI.colors.gold or UI.colors.muted, "right")
			elseif item.kind == "action" or item.kind == "button" then
				if item.value_text then
					UI.print(item.value_text(), right - 22, rect.y + (rect.h - UI.font(16):getHeight()) / 2, 16, UI.colors.teal, "right")
				end
				if selected then
					UI.print(">", right, rect.y + (rect.h - UI.font(18):getHeight()) / 2, 18, UI.colors.gold, "right")
				end
			elseif item.kind == "info" then
				if item.value_text then
					UI.print(item.value_text(), right, rect.y + (rect.h - UI.font(16):getHeight()) / 2, 16, UI.colors.teal, "right")
				end
			end
		end
	end
	-- Scroll markers
	if #self.items > self.max_rows then
		local track_y = top + 4
		local track_h = self:list_height() - 8
		local thumb_h = math.max(24, track_h * self.max_rows / #self.items)
		local thumb_y = track_y + (track_h - thumb_h) * (self.scroll / math.max(1, #self.items - self.max_rows))
		love.graphics.setColor(1, 1, 1, 0.12)
		love.graphics.rectangle("fill", self.x + self.width - 12, track_y, 4, track_h, 2, 2)
		UI.set_color(UI.colors.gold, 0.8)
		love.graphics.rectangle("fill", self.x + self.width - 12, thumb_y, 4, thumb_h, 2, 2)
	end
	-- Description
	if self.show_desc then
		local item = self:get_item()
		local desc_y = top + self:list_height() + 6
		local desc = item and item.desc or ""
		if item and item.dynamic_desc then
			desc = item.dynamic_desc()
		end
		love.graphics.setColor(0, 0, 0, 0.25)
		love.graphics.rectangle("fill", self.x + 12, desc_y, self.width - 24, self.desc_height - 6, 8, 8)
		if desc ~= "" then
			UI.print(desc, self.x + 22, desc_y + 8, 14, UI.colors.muted, "left", self.width - 44)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

UI.Menu = Menu

return UI
