-- The level editor: the grid, the pan, the menu and the drawn tiles.

local settings = require("settings")
local support = require("support")
local Group = require("group")
local Menu = require("menu")
local Timer = require("timer")

local TILE = settings.TILE_SIZE
local WIDTH = settings.WINDOW_WIDTH
local HEIGHT = settings.WINDOW_HEIGHT

local function style_of(tile_id)
	return settings.EDITOR_DATA[tile_id].style
end

-- One grid cell of the editor.
local CanvasTile = {}
CanvasTile.__index = CanvasTile

function CanvasTile.new(tile_id, offset)
	local self = setmetatable({}, CanvasTile)
	self.has_terrain = false
	self.terrain_neighbors = {}
	self.has_water = false
	self.water_on_top = false
	self.coin = nil
	self.enemy = nil
	self.objects = {}
	self.is_empty = false
	self:add_id(tile_id, offset)
	return self
end

function CanvasTile:add_id(tile_id, offset)
	local style = style_of(tile_id)
	if style == "terrain" then
		self.has_terrain = true
	elseif style == "water" then
		self.has_water = true
	elseif style == "coin" then
		self.coin = tile_id
	elseif style == "enemy" then
		self.enemy = tile_id
	else
		if not self:has_object(tile_id, offset) then
			table.insert(self.objects, {id = tile_id, offset = offset or {x = 0, y = 0}})
		end
	end
end

function CanvasTile:has_object(tile_id, offset)
	offset = offset or {x = 0, y = 0}
	for _, obj in ipairs(self.objects) do
		if obj.id == tile_id and obj.offset.x == offset.x and obj.offset.y == offset.y then
			return true
		end
	end
	return false
end

function CanvasTile:remove_id(tile_id)
	local style = style_of(tile_id)
	if style == "terrain" then
		self.has_terrain = false
	elseif style == "water" then
		self.has_water = false
	elseif style == "coin" then
		self.coin = nil
	elseif style == "enemy" then
		self.enemy = nil
	end
	self:check_content()
end

function CanvasTile:check_content()
	if not self.has_terrain and not self.has_water and not self.coin and not self.enemy then
		self.is_empty = true
	end
end

function CanvasTile:get_water()
	return self.water_on_top and "bottom" or "top"
end

function CanvasTile:get_terrain()
	return table.concat(self.terrain_neighbors)
end

-- An object you can place and drag in the editor.
local CanvasObject = {}
CanvasObject.__index = CanvasObject

function CanvasObject.new(pos, frames, tile_id, origin, groups)
	local self = setmetatable({}, CanvasObject)
	self.tile_id = tile_id
	self.frames = frames
	self.frame_index = 0
	self.image = self.frames[1]
	local w, h = self.image:getDimensions()
	self.rect = support.rect(pos[1] - w / 2, pos[2] - h / 2, w, h)
	self.distance_to_origin = {x = self.rect.x - origin.x, y = self.rect.y - origin.y}
	self.selected = false
	self.mouse_offset = {x = 0, y = 0}
	self.groups = {}
	for _, group in ipairs(groups) do
		group:add(self)
	end
	return self
end

function CanvasObject:start_drag(x, y)
	self.selected = true
	self.mouse_offset = {x = x - self.rect.x, y = y - self.rect.y}
end

function CanvasObject:pan_pos(origin)
	self.rect.x = origin.x + self.distance_to_origin.x
	self.rect.y = origin.y + self.distance_to_origin.y
end

function CanvasObject:drag_end(origin)
	self.selected = false
	self.distance_to_origin = {x = self.rect.x - origin.x, y = self.rect.y - origin.y}
end

function CanvasObject:animate(dt)
	self.frame_index = self.frame_index + settings.ANIMATION_SPEED * dt
	if self.frame_index >= #self.frames then
		self.frame_index = 0
	end
	self.image = self.frames[math.floor(self.frame_index) + 1]
	local w, h = self.image:getDimensions()
	local bottom = self.rect.y + self.rect.h
	self.rect.w, self.rect.h = w, h
	self.rect.y = bottom - h
end

function CanvasObject:update(dt)
	self:animate(dt)
	if self.selected then
		local x, y = love.mouse.getPosition()
		self.rect.x = x - self.mouse_offset.x
		self.rect.y = y - self.mouse_offset.y
	end
end

function CanvasObject:draw()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(self.image, self.rect.x, self.rect.y)
end

local Editor = {}
Editor.__index = Editor

function Editor.new(land_tiles, switch)
	local self = setmetatable({}, Editor)
	self.canvas_data = {}
	self.switch = switch
	self.land_tiles = land_tiles
	self:imports()

	self.cloud_surfs = support.import_folder("graphics/clouds")
	self.current_clouds = {}
	self.cloud_timer = 0
	self:startup_clouds()

	self.origin = {x = 0, y = 0}
	self.pan_active = false
	self.pan_offset = {x = 0, y = 0}

	self.selection_index = settings.ITEM.terrain
	self.last_selected_cell = nil

	self.menu = Menu.new()

	self.canvas_objects = Group.new()
	self.foreground = Group.new()
	self.background = Group.new()
	self.object_drag_active = false
	self.object_timer = Timer.new(400)

	CanvasObject.new({200, HEIGHT / 2}, self.animations[settings.ITEM.player].frames, settings.ITEM.player, self.origin, {self.canvas_objects, self.foreground})

	self.sky_handle = CanvasObject.new({WIDTH / 2, HEIGHT / 2}, {self.sky_handle_surf}, settings.ITEM.sky, self.origin, {self.canvas_objects, self.background})

	self.editor_music = love.audio.newSource("audio/Explorer.ogg", "stream")
	self.editor_music:setLooping(true)
	self.editor_music:setVolume(0.4)
	self.editor_music:play()

	return self
end

function Editor:imports()
	self.water_bottom = support.load_image("graphics/terrain/water/water_bottom.png")
	self.sky_handle_surf = support.load_image("graphics/cursors/handle.png")

	self.animations = {}
	for id, data in ipairs(settings.EDITOR_DATA) do
		if data.graphics then
			local frames = support.import_folder(data.graphics)
			self.animations[id] = {frame_index = 0, frames = frames, length = #frames}
		end
	end

	self.preview_surfs = {}
	for id, data in ipairs(settings.EDITOR_DATA) do
		if data.preview then
			self.preview_surfs[id] = support.load_image(data.preview)
		end
	end
end

-- The cell under the mouse, or under an object.
function Editor:get_current_cell(obj)
	local distance_x, distance_y
	if obj then
		distance_x = obj.distance_to_origin.x - self.origin.x
		distance_y = obj.distance_to_origin.y - self.origin.y
	else
		local mx, my = love.mouse.getPosition()
		distance_x = mx - self.origin.x
		distance_y = my - self.origin.y
	end

	local col, row
	if distance_x > 0 then
		col = math.floor(distance_x / TILE)
	else
		col = math.floor(distance_x / TILE) - 1
	end
	if distance_y > 0 then
		row = math.floor(distance_y / TILE)
	else
		row = math.floor(distance_y / TILE) - 1
	end
	return col, row
end

function Editor:check_neighbors(col, row)
	local cluster_size = 3
	for dcol = 0, cluster_size - 1 do
		for drow = 0, cluster_size - 1 do
			local cell_col = col + dcol - math.floor(cluster_size / 2)
			local cell_row = row + drow - math.floor(cluster_size / 2)
			local tile = self.canvas_data[support.key(cell_col, cell_row)]
			if tile then
				tile.terrain_neighbors = {}
				tile.water_on_top = false
				for _, name in ipairs(settings.NEIGHBOR_ORDER) do
					local side = settings.NEIGHBOR_DIRECTIONS[name]
					local neighbor = self.canvas_data[support.key(cell_col + side[1], cell_row + side[2])]
					if neighbor then
						if neighbor.has_water and tile.has_water and name == "A" then
							tile.water_on_top = true
						end
						if neighbor.has_terrain then
							table.insert(tile.terrain_neighbors, name)
						end
					end
				end
			end
		end
	end
end

function Editor:animation_update(dt)
	for _, value in pairs(self.animations) do
		value.frame_index = value.frame_index + settings.ANIMATION_SPEED * dt
		if value.frame_index >= value.length then
			value.frame_index = 0
		end
	end
end

function Editor:mouse_on_object()
	local x, y = love.mouse.getPosition()
	for _, sprite in ipairs(self.canvas_objects.items) do
		if support.contains(sprite.rect, x, y) then
			return sprite
		end
	end
end

function Editor:create_grid()
	for _, tile in pairs(self.canvas_data) do
		tile.objects = {}
	end

	for _, obj in ipairs(self.canvas_objects.items) do
		local col, row = self:get_current_cell(obj)
		local offset = {
			x = obj.distance_to_origin.x - col * TILE,
			y = obj.distance_to_origin.y - row * TILE,
		}
		local key = support.key(col, row)
		if self.canvas_data[key] then
			self.canvas_data[key]:add_id(obj.tile_id, offset)
		else
			self.canvas_data[key] = CanvasTile.new(obj.tile_id, offset)
		end
	end

	local layers = {
		water = {},
		["bg palms"] = {},
		terrain = {},
		enemies = {},
		coins = {},
		["fg objects"] = {},
	}

	local left, top = math.huge, math.huge
	for pos in pairs(self.canvas_data) do
		local col, row = support.key_to_cell(pos)
		left = math.min(left, col)
		top = math.min(top, row)
	end

	local palm_bg = {}
	for id, data in ipairs(settings.EDITOR_DATA) do
		if data.style == "palm_bg" then
			palm_bg[id] = true
		end
	end

	for pos, tile in pairs(self.canvas_data) do
		local col, row = support.key_to_cell(pos)
		local x = (col - left) * TILE
		local y = (row - top) * TILE
		local key = support.key(x, y)

		if tile.has_water then
			layers.water[key] = tile:get_water()
		end
		if tile.has_terrain then
			local terrain = tile:get_terrain()
			layers.terrain[key] = self.land_tiles[terrain] and terrain or "X"
		end
		if tile.coin then
			layers.coins[support.key(x + TILE / 2, y + TILE / 2)] = tile.coin
		end
		if tile.enemy then
			layers.enemies[key] = tile.enemy
		end
		if #tile.objects > 0 then
			for _, obj in ipairs(tile.objects) do
				local obj_key = support.key(math.floor(x + obj.offset.x), math.floor(y + obj.offset.y))
				if palm_bg[obj.id] then
					layers["bg palms"][obj_key] = obj.id
				else
					layers["fg objects"][obj_key] = obj.id
				end
			end
		end
	end

	return layers
end

function Editor:keypressed(key)
	if key == "return" then
		self.switch(self:create_grid())
		self.editor_music:stop()
	elseif key == "right" then
		self.selection_index = self.selection_index + 1
	elseif key == "left" then
		self.selection_index = self.selection_index - 1
	end
	self.selection_index = math.max(settings.ITEM.terrain, math.min(self.selection_index, #settings.EDITOR_DATA))
end

function Editor:wheelmoved(dy)
	local step = dy * 50
	if love.keyboard.isDown("lctrl", "rctrl") then
		self.origin.y = self.origin.y - step
	else
		self.origin.x = self.origin.x - step
	end
	for _, sprite in ipairs(self.canvas_objects.items) do
		sprite:pan_pos(self.origin)
	end
end

function Editor:mousepressed(x, y, button)
	local menu_clicked = support.contains(self.menu.rect, x, y)

	if menu_clicked and (button == 1 or button == 2 or button == 3) then
		local new_index = self.menu:click(x, y, button)
		if new_index then
			self.selection_index = new_index
		end
	end

	if button == 1 and not menu_clicked then
		for _, sprite in ipairs(self.canvas_objects.items) do
			if support.contains(sprite.rect, x, y) then
				sprite:start_drag(x, y)
				self.object_drag_active = true
			end
		end
	end
end

function Editor:mousereleased(button)
	if button == 1 and self.object_drag_active then
		for _, sprite in ipairs(self.canvas_objects.items) do
			if sprite.selected then
				sprite:drag_end(self.origin)
			end
		end
		self.object_drag_active = false
	end
end

function Editor:pan_input()
	local mx, my = love.mouse.getPosition()

	if love.mouse.isDown(3) then
		if not self.pan_active then
			self.pan_active = true
			self.pan_offset = {x = mx - self.origin.x, y = my - self.origin.y}
		end
		self.origin = {x = mx - self.pan_offset.x, y = my - self.pan_offset.y}
		for _, sprite in ipairs(self.canvas_objects.items) do
			sprite:pan_pos(self.origin)
		end
	else
		self.pan_active = false
	end
end

function Editor:canvas_add()
	local mx, my = love.mouse.getPosition()
	if not love.mouse.isDown(1) then
		return
	end
	if support.contains(self.menu.rect, mx, my) or self.object_drag_active then
		return
	end

	local col, row = self:get_current_cell()
	local data = settings.EDITOR_DATA[self.selection_index]

	if data.type == "tile" then
		if self.last_selected_cell ~= support.key(col, row) then
			local key = support.key(col, row)
			if self.canvas_data[key] then
				self.canvas_data[key]:add_id(self.selection_index)
			else
				self.canvas_data[key] = CanvasTile.new(self.selection_index)
			end
			self:check_neighbors(col, row)
			self.last_selected_cell = key
		end
	else
		if not self.object_timer.active then
			local groups
			if data.style == "palm_bg" then
				groups = {self.canvas_objects, self.background}
			else
				groups = {self.canvas_objects, self.foreground}
			end
			CanvasObject.new({mx, my}, self.animations[self.selection_index].frames, self.selection_index, self.origin, groups)
			self.object_timer:activate()
		end
	end
end

function Editor:canvas_remove()
	local mx, my = love.mouse.getPosition()
	if not love.mouse.isDown(2) then
		return
	end
	if support.contains(self.menu.rect, mx, my) then
		return
	end

	local selected_object = self:mouse_on_object()
	if selected_object then
		local style = style_of(selected_object.tile_id)
		if style ~= "player" and style ~= "sky" then
			-- remove it from its groups
			for i = #selected_object.groups, 1, -1 do
				selected_object.groups[i]:remove(selected_object)
			end
			selected_object.groups = {}
		end
	end

	local col, row = self:get_current_cell()
	local key = support.key(col, row)
	if self.canvas_data[key] then
		self.canvas_data[key]:remove_id(self.selection_index)
		if self.canvas_data[key].is_empty then
			self.canvas_data[key] = nil
		end
		self:check_neighbors(col, row)
	end
end

function Editor:draw_tile_lines()
	local cols = math.floor(WIDTH / TILE)
	local rows = math.floor(HEIGHT / TILE)
	local offset_x = self.origin.x - math.floor(self.origin.x / TILE) * TILE
	local offset_y = self.origin.y - math.floor(self.origin.y / TILE) * TILE

	support.set_color(settings.LINE_COLOR, 30 / 255)
	love.graphics.setLineWidth(1)
	for col = 0, cols do
		local x = offset_x + col * TILE
		love.graphics.line(x, 0, x, HEIGHT)
	end
	for row = 0, rows do
		local y = offset_y + row * TILE
		love.graphics.line(0, y, WIDTH, y)
	end
end

function Editor:draw_level()
	self.background:draw()

	for pos, tile in pairs(self.canvas_data) do
		local col, row = support.key_to_cell(pos)
		local x = self.origin.x + col * TILE
		local y = self.origin.y + row * TILE

		if tile.has_water then
			love.graphics.setColor(1, 1, 1, 1)
			if tile.water_on_top then
				love.graphics.draw(self.water_bottom, x, y)
			else
				local animation = self.animations[settings.ITEM.water]
				love.graphics.draw(animation.frames[math.floor(animation.frame_index) + 1], x, y)
			end
		end

		if tile.has_terrain then
			local terrain = tile:get_terrain()
			local style = self.land_tiles[terrain] and terrain or "X"
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(self.land_tiles[style], x, y)
		end

		if tile.coin then
			local animation = self.animations[tile.coin]
			local image = animation.frames[math.floor(animation.frame_index) + 1]
			local w, h = image:getDimensions()
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(image, x + TILE / 2 - w / 2, y + TILE / 2 - h / 2)
		end

		if tile.enemy then
			local animation = self.animations[tile.enemy]
			local image = animation.frames[math.floor(animation.frame_index) + 1]
			local w, h = image:getDimensions()
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(image, x + TILE / 2 - w / 2, y + TILE - h)
		end
	end

	self.foreground:draw()
end

function Editor:preview()
	local mx, my = love.mouse.getPosition()
	if support.contains(self.menu.rect, mx, my) then
		return
	end

	local selected_object = self:mouse_on_object()
	if selected_object then
		local rect = support.inflate(selected_object.rect, 10, 10)
		local size = 15
		love.graphics.setLineWidth(3)
		love.graphics.setColor(0, 0, 0, 1)
		love.graphics.line(rect.x, rect.y + size, rect.x, rect.y, rect.x + size, rect.y)
		love.graphics.line(rect.x + rect.w - size, rect.y, rect.x + rect.w, rect.y, rect.x + rect.w, rect.y + size)
		love.graphics.line(rect.x + rect.w - size, rect.y + rect.h, rect.x + rect.w, rect.y + rect.h, rect.x + rect.w, rect.y + rect.h - size)
		love.graphics.line(rect.x, rect.y + rect.h - size, rect.x, rect.y + rect.h, rect.x + size, rect.y + rect.h)
		love.graphics.setLineWidth(1)
	elseif self.preview_surfs[self.selection_index] then
		local image = self.preview_surfs[self.selection_index]
		local w, h = image:getDimensions()
		local x, y
		if settings.EDITOR_DATA[self.selection_index].type == "tile" then
			local col, row = self:get_current_cell()
			x = self.origin.x + col * TILE
			y = self.origin.y + row * TILE
		else
			x = mx - w / 2
			y = my - h / 2
		end
		love.graphics.setColor(1, 1, 1, 200 / 255)
		love.graphics.draw(image, x, y)
	end
end

function Editor:display_sky()
	support.set_color(settings.SKY_COLOR)
	love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)

	local y = self.sky_handle.rect.y + self.sky_handle.rect.h / 2

	if y > 0 then
		support.set_color(settings.HORIZON_TOP_COLOR)
		love.graphics.rectangle("fill", 0, y - 10, WIDTH, 10)
		love.graphics.rectangle("fill", 0, y - 16, WIDTH, 4)
		love.graphics.rectangle("fill", 0, y - 20, WIDTH, 2)
		self:display_clouds(y)
	end

	if y > 0 and y < HEIGHT then
		support.set_color(settings.SEA_COLOR)
		love.graphics.rectangle("fill", 0, y, WIDTH, HEIGHT)
		support.set_color(settings.HORIZON_COLOR)
		love.graphics.rectangle("fill", 0, y - 1, WIDTH, 3)
	end

	if y < 0 then
		support.set_color(settings.SEA_COLOR)
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
	end
end

function Editor:display_clouds(horizon_y)
	for _, cloud in ipairs(self.current_clouds) do
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(cloud.image, cloud.x, horizon_y - cloud.y, 0, cloud.scale, cloud.scale)
	end
end

function Editor:startup_clouds()
	for i = 1, 20 do
		local image = self.cloud_surfs[love.math.random(#self.cloud_surfs)]
		local scale = love.math.random(0, 4) < 2 and 2 or 1
		local x = love.math.random(0, WIDTH)
		local y = love.math.random(0, HEIGHT)
		local speed = love.math.random(20, 50)
		table.insert(self.current_clouds, {image = image, x = x, y = y, speed = speed, scale = scale})
	end
end

function Editor:update_clouds(dt)
	self.cloud_timer = self.cloud_timer + dt

	for _, cloud in ipairs(self.current_clouds) do
		cloud.x = cloud.x - cloud.speed * dt
	end

	local kept = {}
	for _, cloud in ipairs(self.current_clouds) do
		if cloud.x > -400 then
			table.insert(kept, cloud)
		end
	end
	self.current_clouds = kept

	if self.cloud_timer >= 2 then
		self.cloud_timer = self.cloud_timer - 2
		local image = self.cloud_surfs[love.math.random(#self.cloud_surfs)]
		local scale = love.math.random(0, 4) < 2 and 2 or 1
		local x = WIDTH + love.math.random(50, 100)
		local y = love.math.random(0, HEIGHT)
		local speed = love.math.random(20, 50)
		table.insert(self.current_clouds, {image = image, x = x, y = y, speed = speed, scale = scale})
	end
end

function Editor:update(dt)
	self:pan_input()
	self:canvas_add()
	self:canvas_remove()

	self:animation_update(dt)
	self.canvas_objects:update(dt)
	self.object_timer:update()
	self:update_clouds(dt)
end

function Editor:draw()
	self:display_sky()
	self:draw_level()
	self:draw_tile_lines()
	self:preview()
	self.menu:draw(self.selection_index)
end

return Editor
