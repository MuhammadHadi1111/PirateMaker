-- The level editor. Build levels with 53 pieces, undo and redo, save and load
-- custom levels, playtest them, and share them with level codes.
--
-- Mouse: left places, right removes, middle drags the view.
-- Wheel: pan sideways, hold Ctrl for up and down. WASD also pans.
-- Keys: Left / Right cycle the palette, 1-4 pick a tool, Enter playtests,
-- Esc opens the editor menu, Ctrl+Z / Ctrl+Y undo and redo, Ctrl+S saves.

local settings = require("settings")
local support = require("support")
local Group = require("group")
local sprites = require("sprites")
local Menu = require("menu")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Worlds = require("core.worlds")
local LevelData = require("core.leveldata")
local LevelCode = require("core.levelcode")
local Backdrop = require("core.backdrop")
local Common = require("scenes.common")

local TILE = settings.TILE_SIZE
local WIDTH = settings.WINDOW_WIDTH
local HEIGHT = settings.WINDOW_HEIGHT
local ITEM = settings.ITEM

local LAYER_NAMES = {"terrain", "water", "lava", "blocks", "platforms", "coins", "pickups", "enemies", "hazards", "bg palms", "fg objects"}

local TOOLS = {
	{id = "brush", label = "Brush", hint = "Left mouse paints the chosen piece. Drag to paint a line."},
	{id = "fill", label = "Rect Fill", hint = "Drag a box with the left mouse to fill a rectangle."},
	{id = "picker", label = "Picker", hint = "Click a placed piece to select it in the palette."},
	{id = "eraser", label = "Eraser", hint = "Left mouse clears every layer on a cell."},
}

local Editor = {}
Editor.__index = Editor

-- Setup ----------------------------------------------------------------------

local function new_layers()
	return {
		terrain = {}, water = {}, lava = {}, blocks = {}, platforms = {},
		coins = {}, pickups = {}, enemies = {}, hazards = {},
		["bg palms"] = {}, ["fg objects"] = {},
	}
end

local function sanitize_name(name)
	name = tostring(name or ""):gsub("[^%w _%-]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then
		name = "My Level"
	end
	if #name > 24 then
		name = name:sub(1, 24)
	end
	return name
end

function Editor.new(app, opts)
	opts = opts or {}
	local self = setmetatable({}, Editor)
	self.app = app
	self.time = 0

	self.animations = {}
	self.preview_surfs = {}
	self.lookup = {}
	self:imports()

	self.origin = {x = 160, y = 60}
	self.pan_active = false
	self.pan_last = {x = 0, y = 0}
	self.selection_index = ITEM.terrain
	self.tool_index = 1
	self.last_painted = nil
	self.stroke_active = false
	self.drag = nil
	self.fill_start = nil
	self.fill_end = nil
	self.show_grid = true
	self.cursor = {col = 0, row = 0}
	self.message = nil
	self.message_t = 0

	self.modal = nil
	self.modal_menu = nil
	self.text_buffer = ""
	self.export_code = nil
	self.pending_new = false

	self.clouds = Group.new()
	self.cloud_images = require("core.assets").get("clouds")
	for i = 1, 8 do
		local image = self.cloud_images[love.math.random(#self.cloud_images)]
		local cloud = sprites.Cloud.new({love.math.random(-100, WIDTH), love.math.random(0, 260)}, image, {self.clouds}, -420)
		cloud.tint = {1, 1, 1, 0.75}
	end
	self.cloud_timer = 0

	self.layers = new_layers()
	self.undo_stack = {}
	self.redo_stack = {}
	self.load_name = nil
	self.name = "My Level"
	self.theme_id = 1
	self:reset_level("My Level", 1, nil)
	if opts.grid then
		self:apply_snapshot(opts.grid_snapshot or {layers = opts.grid, name = (opts.meta and opts.meta.name) or "My Level", theme_id = (opts.meta and opts.meta.world_id) or 1, load_name = opts.load_name}, false)
	elseif opts.load_name then
		self:load_named(opts.load_name, true)
	end
	self.menu = Menu.new()
	self:update_toolbar_rects()
	Audio.play_music("editor")
	self:set_message("Editor ready. Enter playtests, Esc opens the menu.")
	return self
end

function Editor:imports()
	self.land_tiles = support.import_folder_dict("graphics/terrain/land")
	self.water_bottom = support.load_image("graphics/terrain/water/water_bottom.png")
	self.water_frames = support.import_folder("graphics/terrain/water/animation")
	self.pearl = support.load_image("graphics/enemies/pearl/pearl.png")
	self.sky_handle_surf = nil
	do
		local ok, image = pcall(support.load_image, "graphics/cursors/handle.png")
		if ok then
			self.sky_handle_surf = image
		end
	end
	self.player_frames = {}
	for _, folder in ipairs({"idle_right", "idle_left"}) do
		local ok, list = pcall(support.import_folder, "graphics/player/" .. folder)
		if ok then
			self.player_frames[folder] = list
		end
	end

	for id, data in ipairs(settings.EDITOR_DATA) do
		if data.graphics then
			local ok, frames = pcall(support.import_folder, data.graphics)
			if ok and #frames > 0 then
				self.animations[id] = {frame_index = 0, frames = frames, length = #frames}
			end
		end
		if data.preview then
			local ok, image = pcall(support.load_image, data.preview)
			if ok then
				self.preview_surfs[id] = image
			end
		end
		-- reverse lookup from grid layer values back to the palette id
		if data.style == "terrain" then
			self.lookup.terrain = id
		elseif data.style == "water" then
			self.lookup.water = id
		elseif data.style == "lava" then
			self.lookup.lava = id
		elseif data.style == "player" then
			self.lookup.player = id
		elseif data.style == "sky" then
			self.lookup.sky = id
		elseif data.style == "block" then
			self.lookup["block:" .. data.block] = id
		elseif data.style == "platform" then
			self.lookup["platform:" .. data.platform] = id
		elseif data.style == "hazard" then
			self.lookup["hazard:" .. data.hazard] = id
		elseif data.style == "enemy" then
			if data.enemy then
				self.lookup["enemy:" .. data.enemy] = id
			end
			if data.glyph then
				self.lookup["enemy_glyph:" .. data.glyph] = id
			end
		elseif data.style == "pickup" then
			self.lookup["pickup:" .. data.pickup] = id
		elseif data.style == "coin" then
			if data.pickup then
				self.lookup["pickup:" .. data.pickup] = id
			elseif data.glyph and data.glyph == "*" then
				self.lookup["pickup:star"] = id
			elseif data.menu_surf then
				local kind = data.graphics and data.graphics:match("items/([a-z]+)") or nil
				if kind then
					self.lookup["coin:" .. kind] = id
				end
			end
		elseif data.style == "palm_fg" or data.style == "palm_bg" then
			local folder = data.graphics and data.graphics:match("palm/([%w_]+)") or nil
			if folder then
				self.lookup[data.style .. ":" .. folder] = id
			end
		end
	end
	-- original enemy ids
	self.lookup["enemy_id:8"] = ITEM.spikes
	self.lookup["enemy_id:9"] = ITEM.tooth
	self.lookup["enemy_id:10"] = ITEM.shell_left
	self.lookup["enemy_id:11"] = ITEM.shell_right
	self.lookup["pickup_id:5"] = ITEM.gold
	self.lookup["pickup_id:6"] = ITEM.silver
	self.lookup["pickup_id:7"] = ITEM.diamond
end

function Editor:update_toolbar_rects()
	self.buttons = {}
	local x = WIDTH - 12
	local defs = {
		{label = "Playtest (Enter)", action = "playtest", w = 160},
		{label = "Save (Ctrl+S)", action = "save", w = 144},
		{label = "Menu (Esc)", action = "menu", w = 126},
	}
	for _, def in ipairs(defs) do
		x = x - def.w
		table.insert(self.buttons, 1, {x = x, y = 5, w = def.w - 6, h = 30, label = def.label, action = def.action})
	end
end

-- Level state ----------------------------------------------------------------

function Editor:reset_level(name, theme_id, load_name)
	self.layers = new_layers()
	self.name = sanitize_name(name)
	self.theme_id = math.max(1, math.min(#Worlds.list, theme_id or 1))
	self.load_name = load_name
	self.undo_stack = {}
	self.redo_stack = {}
	self.drag = nil
	self.fill_start = nil
	self.fill_end = nil
	self.stroke_active = false
	-- the pirate always sits at the start; the sky handle marks the horizon
	local px, py = 3 * TILE - 18, 9 * TILE - 64
	self.layers["fg objects"][support.key(px, py)] = ITEM.player
	self.layers["fg objects"][support.key(640, 200)] = ITEM.sky
end

function Editor:ensure_layers(grid)
	local layers = new_layers()
	for _, name in ipairs(LAYER_NAMES) do
		if type(grid[name]) == "table" then
			for k, v in pairs(grid[name]) do
				layers[name][k] = v
			end
		end
	end
	-- one player marker only
	local player_key = nil
	local sky_key = nil
	local spurious = {}
	for k, v in pairs(layers["fg objects"]) do
		local id = tonumber(v)
		if id == ITEM.player then
			if player_key then
				table.insert(spurious, k)
			else
				player_key = k
			end
		elseif id == ITEM.sky then
			if sky_key then
				table.insert(spurious, k)
			else
				sky_key = k
			end
		end
	end
	for _, k in ipairs(spurious) do
		layers["fg objects"][k] = nil
	end
	if not player_key then
		layers["fg objects"][support.key(3 * TILE - 18, 9 * TILE - 64)] = ITEM.player
	end
	if not sky_key then
		layers["fg objects"][support.key(640, 200)] = ITEM.sky
	end
	return layers
end

function Editor:apply_snapshot(snap, push)
	if push then
		self:push_undo()
	end
	self.layers = self:ensure_layers(snap.layers or {})
	self.name = sanitize_name(snap.name or self.name)
	self.theme_id = math.max(1, math.min(#Worlds.list, snap.theme_id or self.theme_id or 1))
	if snap.load_name ~= nil then
		self.load_name = snap.load_name
	end
	self.drag = nil
	self.fill_start = nil
	self.fill_end = nil
	self.stroke_active = false
	self.last_painted = nil
end

function Editor:snapshot()
	return {
		layers = support.deep_copy(self.layers),
		name = self.name,
		theme_id = self.theme_id,
		load_name = self.load_name,
	}
end

function Editor:push_undo()
	table.insert(self.undo_stack, self:snapshot())
	if #self.undo_stack > 40 then
		table.remove(self.undo_stack, 1)
	end
	self.redo_stack = {}
end

function Editor:undo()
	if #self.undo_stack == 0 then
		self:set_message("Nothing to undo.")
		Audio.play("error")
		return
	end
	table.insert(self.redo_stack, self:snapshot())
	local snap = table.remove(self.undo_stack)
	self:apply_snapshot(snap, false)
	Audio.play("back")
end

function Editor:redo()
	if #self.redo_stack == 0 then
		self:set_message("Nothing to redo.")
		Audio.play("error")
		return
	end
	table.insert(self.undo_stack, self:snapshot())
	local snap = table.remove(self.redo_stack)
	self:apply_snapshot(snap, false)
	Audio.play("select")
end

function Editor:load_named(name, silent)
	local data = Save.load_custom_level(name)
	if not data or type(data.grid) ~= "table" then
		self:set_message("Could not load '" .. tostring(name) .. "'.")
		Audio.play("error")
		return false
	end
	self:apply_snapshot({
		layers = data.grid,
		name = data.name or name,
		theme_id = data.world_id or 1,
		load_name = name,
	}, false)
	self.undo_stack = {}
	self.redo_stack = {}
	if not silent then
		self:set_message("Loaded '" .. self.name .. "'.")
		Audio.play("unlock")
	end
	return true
end

function Editor:export_grid()
	local grid = {}
	for _, name in ipairs(LAYER_NAMES) do
		grid[name] = {}
		for k, v in pairs(self.layers[name]) do
			grid[name][k] = v
		end
	end
	return grid
end

function Editor:save_level()
	self.name = sanitize_name(self.name)
	local payload = {
		name = self.name,
		world_id = self.theme_id,
		grid = self:export_grid(),
		version = 1,
		saved = os.time(),
	}
	local ok, err = Save.save_custom_level(self.name, payload)
	if ok then
		self.load_name = self.name
		self:set_message("Saved '" .. self.name .. "' (" .. #Save.list_custom_levels() .. " custom levels).")
		UI.toast("Level saved: " .. self.name, {kind = "good", duration = 2})
		Audio.play("unlock")
	else
		self:set_message("Save failed: " .. tostring(err))
		Audio.play("error")
	end
end

function Editor:playtest()
	Audio.play("select")
	self.app:go("play", {
		mode = "playtest",
		grid = self:export_grid(),
		meta = {name = self.name, world_id = self.theme_id},
		return_name = self.load_name,
	}, "fade")
end

function Editor:set_message(text)
	self.message = text
	self.message_t = 5
end

-- Cell helpers ---------------------------------------------------------------

function Editor:world_mouse()
	local mx, my = love.mouse.getPosition()
	return mx - self.origin.x, my - self.origin.y
end

function Editor:cell_from_world(wx, wy)
	return math.floor(wx / TILE), math.floor(wy / TILE)
end

function Editor:cell_at_screen(mx, my)
	return self:cell_from_world(mx - self.origin.x, my - self.origin.y)
end

function Editor:over_ui(x, y)
	if support.contains(self.menu.rect, x, y) then
		return true
	end
	for _, button in ipairs(self.buttons) do
		if x >= button.x and x <= button.x + button.w and y >= button.y and y <= button.y + button.h then
			return true
		end
	end
	return y <= 44
end

-- Painting -------------------------------------------------------------------

function Editor:paint_cell(col, row, id)
	local data = settings.EDITOR_DATA[id]
	if not data then
		return
	end
	local key = support.key(col, row)
	local center = support.key(col * TILE + TILE / 2, row * TILE + TILE / 2)
	local layers = self.layers
	local style = data.style
	if style == "terrain" then
		layers.terrain[key] = true
		layers.blocks[key] = nil
		layers.platforms[key] = nil
	elseif style == "water" then
		layers.water[key] = true
		layers.lava[key] = nil
	elseif style == "lava" then
		layers.lava[key] = true
		layers.water[key] = nil
	elseif style == "block" then
		layers.blocks[key] = data.block
		layers.terrain[key] = nil
		layers.platforms[key] = nil
		layers.water[key] = nil
		layers.lava[key] = nil
	elseif style == "platform" then
		layers.platforms[key] = data.platform
		layers.blocks[key] = nil
		layers.terrain[key] = nil
	elseif style == "coin" then
		layers.coins[center] = id
	elseif style == "pickup" then
		layers.pickups[key] = id
	elseif style == "enemy" then
		layers.enemies[key] = id
	elseif style == "hazard" then
		layers.hazards[key] = id
	end
end

function Editor:erase_cell(col, row, everything)
	local key = support.key(col, row)
	local center = support.key(col * TILE + TILE / 2, row * TILE + TILE / 2)
	local layers = self.layers
	local data = settings.EDITOR_DATA[self.selection_index]
	local style = data and data.style or "terrain"
	if everything then
		layers.terrain[key] = nil
		layers.water[key] = nil
		layers.lava[key] = nil
		layers.blocks[key] = nil
		layers.platforms[key] = nil
		layers.coins[center] = nil
		layers.pickups[key] = nil
		layers.enemies[key] = nil
		layers.hazards[key] = nil
	elseif style == "terrain" then
		layers.terrain[key] = nil
	elseif style == "water" then
		layers.water[key] = nil
	elseif style == "lava" then
		layers.lava[key] = nil
	elseif style == "block" then
		layers.blocks[key] = nil
	elseif style == "platform" then
		layers.platforms[key] = nil
	elseif style == "coin" then
		layers.coins[center] = nil
	elseif style == "pickup" then
		layers.pickups[key] = nil
	elseif style == "enemy" then
		layers.enemies[key] = nil
	elseif style == "hazard" then
		layers.hazards[key] = nil
	elseif style == "player" or style == "sky" then
		return
	else
		layers.terrain[key] = nil
		layers.blocks[key] = nil
		layers.platforms[key] = nil
	end
end

function Editor:object_rect(key, id, layer)
	local px, py = support.key_to_cell(key)
	if not px then
		return nil
	end
	local data = settings.EDITOR_DATA[id]
	if not data then
		return nil
	end
	if data.style == "player" then
		return {x = px, y = py, w = 100, h = 64, px = px, py = py}
	elseif data.style == "sky" then
		local w, h = 64, 64
		if self.sky_handle_surf then
			w, h = self.sky_handle_surf:getDimensions()
		end
		return {x = px, y = py, w = w, h = h, px = px, py = py}
	elseif self.animations[id] then
		local image = self.animations[id].frames[1]
		local w, h = image:getDimensions()
		return {x = px, y = py, w = w, h = h, px = px, py = py}
	end
	return nil
end

function Editor:object_under(wx, wy)
	for _, layer_name in ipairs({"fg objects", "bg palms"}) do
		for key, value in pairs(self.layers[layer_name]) do
			local id = tonumber(value)
			local rect = self:object_rect(key, id, layer_name)
			if rect and wx >= rect.x and wx <= rect.x + rect.w and wy >= rect.y and wy <= rect.y + rect.h then
				return layer_name, key, id, rect
			end
		end
	end
	return nil
end

function Editor:move_object(layer_name, old_key, new_key, id)
	if old_key == new_key then
		return old_key
	end
	self.layers[layer_name][old_key] = nil
	self.layers[layer_name][new_key] = id
	return new_key
end

-- Actions from keys and buttons ----------------------------------------------

function Editor:open_menu()
	self.modal = "menu"
	Audio.play("select")
	local function close()
		self.modal = nil
	end
	self.modal_menu = UI.new_menu({
		x = WIDTH / 2 - 260, y = 86, width = 520, item_height = 42, max_rows = 11,
		title = "Editor Menu",
		items = {
			{label = "Resume Editing", desc = "Close this menu and go back to the canvas.", action = close},
			{label = "Playtest Level", desc = "Jump into the level as the pirate and test it.", value_text = function() return "Enter" end, action = function() self:playtest() end},
			{label = "Save Level", desc = "Save to '" .. self.name .. "'. Use Rename to save under a new name.", value_text = function() return "Ctrl+S" end, action = function()
				self.modal = nil
				self:save_level()
			end},
			{label = "Rename Level", desc = "Type a new name. Saving writes the level under that name.", action = function()
				self.modal = "name"
				self.text_buffer = self.name
				Audio.play("select")
			end},
			{label = "Load Level", desc = "Open one of your saved custom levels.", action = function()
				self:open_load_menu()
			end},
			{label = "New Level", desc = "Start again with an empty canvas.", action = function()
				self:open_confirm_new()
			end},
			{kind = "selector", label = "Theme", desc = "Pick the world backdrop, music and weather for this level.",
				values = {1, 2, 3, 4, 5, 6},
				get = function() return self.theme_id end,
				set = function(value) self.theme_id = value end,
				value_text = function() return Worlds.get(self.theme_id).name end},
			{label = "Copy Share Code", desc = "Copy this level as a PM1 code to the clipboard.", action = function()
				self:open_export()
			end},
			{label = "Import Share Code", desc = "Paste a PM1 code and load that level into the editor.", action = function()
				self.modal = "import"
				self.text_buffer = ""
				Audio.play("select")
			end},
			{label = "Toggle Grid", value_text = function() return self.show_grid and "On" or "Off" end, desc = "Show or hide the tile grid lines.", action = function()
				self.show_grid = not self.show_grid
				Audio.play("select")
			end},
			{label = "Undo", desc = "Step back one change.", value_text = function() return tostring(#self.undo_stack) end, action = function()
				self.modal = nil
				self:undo()
			end},
			{label = "Redo", desc = "Repeat the change you undid.", value_text = function() return tostring(#self.redo_stack) end, action = function()
				self.modal = nil
				self:redo()
			end},
			{label = "Back to Title", desc = "Leave the editor. Unsaved changes are lost.", action = function()
				Audio.play("back")
				self.app:go("title", nil, "slide")
			end},
		},
		on_back = close,
	})
end

function Editor:open_load_menu()
	self.modal = "load"
	local names = Save.list_custom_levels()
	local items = {}
	for _, name in ipairs(names) do
		table.insert(items, {
			label = name,
			desc = "Load '" .. name .. "' into the editor.",
			value_text = function()
				local payload = Save.load_custom_level(name)
				local world = payload and Worlds.get(payload.world_id or 1)
				return world and world.name or "?"
			end,
			action = function()
				self.modal = nil
				self:load_named(name)
			end,
		})
	end
	if #names == 0 then
		table.insert(items, {kind = "info", label = "No saved levels yet", value_text = function() return "" end, desc = "Save a level first, then load it from here."})
	end
	table.insert(items, {label = "Back", desc = "Return to the editor menu.", action = function()
		self:open_menu()
	end})
	self.modal_menu = UI.new_menu({
		x = WIDTH / 2 - 250, y = 120, width = 500, item_height = 44, max_rows = 9, title = "Load Level",
		items = items,
		on_back = function() self:open_menu() end,
	})
end

function Editor:open_confirm_new()
	self.modal = "confirm_new"
	self.modal_menu = UI.new_menu({
		x = WIDTH / 2 - 250, y = 220, width = 500, item_height = 48, max_rows = 3, title = "Start a New Level?",
		show_desc = false,
		items = {
			{label = "Keep My Level", desc = "", action = function() self:open_menu() end},
			{label = "Erase and Start New", desc = "", action = function()
				self.modal = nil
				self:reset_level("My Level", self.theme_id, nil)
				self:set_message("New empty level ready.")
				UI.toast("New level started.", {kind = "info", duration = 1.8})
				Audio.play("back")
			end},
		},
		on_back = function() self:open_menu() end,
	})
end

function Editor:open_export()
	local snapshot = {name = self.name, world_id = self.theme_id, grid = self:export_grid()}
	local code = LevelCode.copy(snapshot)
	self.export_code = code
	self.modal = "export"
	Audio.play("unlock")
	UI.toast("Share code copied to clipboard!", {kind = "good", duration = 2.2})
end

function Editor:commit_name()
	local new_name = sanitize_name(self.text_buffer)
	self.text_buffer = new_name
	self.name = new_name
	self.modal = nil
	self:save_level()
end

function Editor:commit_import(text)
	text = text or self.text_buffer
	local data, err = LevelCode.decode(text)
	if not data or type(data.grid) ~= "table" then
		self:set_message("Import failed: " .. tostring(err or "no level data"))
		Audio.play("error")
		return
	end
	self:apply_snapshot({
		layers = data.grid,
		name = data.name or "Imported Level",
		theme_id = data.world_id or 1,
		load_name = nil,
	}, true)
	self.modal = nil
	self:set_message("Imported '" .. self.name .. "'. Save it to keep a copy.")
	UI.toast("Level imported into the editor!", {kind = "good"})
	Audio.play("unlock")
end

-- Input ----------------------------------------------------------------------

function Editor:keypressed(key)
	if self.modal == "name" then
		if key == "backspace" then
			self.text_buffer = self.text_buffer:sub(1, -2)
		end
		return
	elseif self.modal == "import" then
		if key == "backspace" then
			self.text_buffer = self.text_buffer:sub(1, -2)
		end
		return
	elseif self.modal == "export" then
		if key == "escape" or key == "return" or key == "space" then
			self.modal = nil
			Audio.play("back")
		elseif key == "c" and (love.keyboard.isDown("lctrl", "rctrl")) then
			LevelCode.copy({name = self.name, world_id = self.theme_id, grid = self:export_grid()})
			self:set_message("Share code copied again.")
		end
		return
	elseif self.modal == "menu" or self.modal == "load" or self.modal == "confirm_new" then
		return
	end

	if key == "return" or key == "kpenter" then
		self:playtest()
	elseif key == "escape" or key == "tab" then
		self:open_menu()
	elseif key == "left" then
		self.selection_index = (self.selection_index - 2) % #settings.EDITOR_DATA + 1
		Audio.play("move", {volume = 0.5})
	elseif key == "right" then
		self.selection_index = self.selection_index % #settings.EDITOR_DATA + 1
		Audio.play("move", {volume = 0.5})
	elseif key == "g" then
		self.show_grid = not self.show_grid
	elseif key == "1" then
		self.tool_index = 1
	elseif key == "2" then
		self.tool_index = 2
	elseif key == "3" then
		self.tool_index = 3
	elseif key == "4" then
		self.tool_index = 4
	elseif key == "z" and (love.keyboard.isDown("lctrl", "rctrl")) then
		self:undo()
	elseif key == "y" and (love.keyboard.isDown("lctrl", "rctrl")) then
		self:redo()
	elseif key == "s" and (love.keyboard.isDown("lctrl", "rctrl")) then
		self:save_level()
	elseif key == "delete" then
		self:push_undo()
		if self.tool_index == 4 then
			self.layers = new_layers()
			self.layers["fg objects"][support.key(3 * TILE - 18, 9 * TILE - 64)] = ITEM.player
			self.layers["fg objects"][support.key(640, 200)] = ITEM.sky
			self:set_message("Canvas cleared. Ctrl+Z brings it back.")
		end
	end
end

function Editor:textinput(text)
	if self.modal == "name" then
		if #self.text_buffer < 24 then
			self.text_buffer = self.text_buffer .. text
		end
	elseif self.modal == "import" then
		if #self.text_buffer < 12000 then
			self.text_buffer = self.text_buffer .. text
		end
	end
end

function Editor:wheelmoved(dy)
	if self.modal then
		return
	end
	local step = dy * 50
	if love.keyboard.isDown("lctrl", "rctrl") then
		self.origin.y = self.origin.y - step
	else
		self.origin.x = self.origin.x - step
	end
end

function Editor:mousepressed(x, y, button)
	if self.modal then
		return
	end
	-- top bar buttons
	for _, btn in ipairs(self.buttons) do
		if x >= btn.x and x <= btn.x + btn.w and y >= btn.y and y <= btn.y + btn.h then
			if btn.action == "playtest" then
				self:playtest()
			elseif btn.action == "save" then
				self:save_level()
			elseif btn.action == "menu" then
				self:open_menu()
			end
			return
		end
	end
	-- palette
	if support.contains(self.menu.rect, x, y) then
		if button == 1 or button == 2 or button == 3 then
			local new_index = self.menu:click(x, y, button)
			if button == 3 and new_index then
				self.selection_index = new_index
				Audio.play("move", {volume = 0.5})
			elseif button == 2 and new_index then
				-- right click on the palette cycles that category
				self.selection_index = new_index
				Audio.play("move", {volume = 0.5})
			elseif button == 1 and new_index then
				self.selection_index = new_index
				Audio.play("select", {volume = 0.4})
			end
		end
		return
	end
	local wx, wy = self:world_mouse()
	local col, row = self:cell_from_world(wx, wy)
	local data = settings.EDITOR_DATA[self.selection_index]

	if button == 3 then
		self.pan_active = true
		self.pan_last = {x = x, y = y}
		return
	end

	if button == 2 then
		local layer_name, key, id = self:object_under(wx, wy)
		if layer_name and id ~= ITEM.player and id ~= ITEM.sky then
			self:push_undo()
			self.layers[layer_name][key] = nil
			Audio.play("back", {volume = 0.5})
			return
		end
		self:push_undo()
		self:erase_cell(col, row, self.tool_index == 4 or data.style == "terrain" or data.style == "water" or data.style == "lava" or data.style == "block" or data.style == "platform" or data.style == "enemy" or data.style == "pickup" or data.style == "coin" or data.style == "hazard")
		return
	end

	if button ~= 1 then
		return
	end
	local tool = TOOLS[self.tool_index].id
	if tool == "picker" then
		self:pick_at(wx, wy, col, row)
		return
	end
	if tool == "eraser" then
		self:push_undo()
		self:erase_cell(col, row, true)
		self.stroke_active = true
		self.last_painted = support.key(col, row)
		return
	end
	if tool == "fill" then
		self.fill_start = {col = col, row = row}
		self.fill_end = {col = col, row = row}
		return
	end
	-- brush
	if data.type == "object" then
		local layer_name, key, id, rect = self:object_under(wx, wy)
		if layer_name then
			self:push_undo()
			self.drag = {layer = layer_name, key = key, id = id, dx = rect.px - wx, dy = rect.py - wy}
			return
		end
		if data.style == "palm_fg" or data.style == "palm_bg" then
			local anim = self.animations[self.selection_index]
			if anim then
				local w, h = anim.frames[1]:getDimensions()
				self:push_undo()
				local px, py = math.floor(wx - w / 2), math.floor(wy - h / 2)
				local layer_name = data.style == "palm_bg" and "bg palms" or "fg objects"
				local key = support.key(px, py)
				self.layers[layer_name][key] = self.selection_index
				self.drag = {layer = layer_name, key = key, id = self.selection_index, dx = px - wx, dy = py - wy}
			end
		end
		return
	end

	-- tile brush
	self:push_undo()
	self.stroke_active = true
	self:paint_cell(col, row, self.selection_index)
	self.last_painted = support.key(col, row)
end

function Editor:mousereleased(x, y, button)
	if self.drag then
		self.drag = nil
	end
	if button == 3 then
		self.pan_active = false
	end
	if button == 1 then
		if self.fill_start and self.fill_end then
			self:apply_fill()
		end
		self.stroke_active = false
		self.last_painted = nil
	end
end

function Editor:pick_at(wx, wy, col, row)
	local layer_name, key, id = self:object_under(wx, wy)
	if layer_name and id then
		if id == ITEM.player or id == ITEM.sky then
			self.selection_index = id
		else
			self.selection_index = id
		end
		Audio.play("select", {volume = 0.5})
		return
	end
	local ckey = support.key(col, row)
	local center = support.key(col * TILE + TILE / 2, row * TILE + TILE / 2)
	local layers = self.layers
	local picked
	if layers.hazards[ckey] then
		local hid = tonumber(layers.hazards[ckey])
		picked = self.lookup["hazard_id:" .. tostring(hid)] or self.lookup["hazard:" .. tostring(settings.ITEM_HAZARD[hid])]
	end
	if not picked and layers.pickups[ckey] then
		local pid = tonumber(layers.pickups[ckey])
		picked = self.lookup["pickup_id:" .. tostring(pid)] or self.lookup["pickup:" .. tostring(settings.ITEM_PICKUP[pid])]
	end
	if not picked and layers.coins[center] then
		local cid = tonumber(layers.coins[center])
		local kind = settings.ITEM_PICKUP[cid]
		if kind == "gold" or kind == "silver" or kind == "diamond" then
			picked = self.lookup["coin:" .. kind]
		elseif kind then
			picked = self.lookup["pickup:" .. kind]
		else
			picked = cid
		end
	end
	if not picked and layers.enemies[ckey] then
		local eid = tonumber(layers.enemies[ckey])
		local edata = settings.EDITOR_DATA[eid]
		picked = self.lookup["enemy_id:" .. tostring(eid)] or (edata and edata.enemy and self.lookup["enemy:" .. edata.enemy])
	end
	if not picked and layers.blocks[ckey] then
		picked = self.lookup["block:" .. tostring(layers.blocks[ckey])]
	end
	if not picked and layers.platforms[ckey] then
		picked = self.lookup["platform:" .. tostring(layers.platforms[ckey])]
	end
	if not picked and layers.lava[ckey] then
		picked = self.lookup.lava
	end
	if not picked and layers.water[ckey] then
		picked = self.lookup.water
	end
	if not picked and layers.terrain[ckey] then
		picked = self.lookup.terrain
	end
	if picked then
		self.selection_index = picked
		Audio.play("select", {volume = 0.5})
	else
		Audio.play("error", {volume = 0.4})
	end
end

function Editor:apply_fill()
	local start, finish = self.fill_start, self.fill_end
	self.fill_start, self.fill_end = nil, nil
	if not start or not finish then
		return
	end
	local c1, c2 = math.min(start.col, finish.col), math.max(start.col, finish.col)
	local r1, r2 = math.min(start.row, finish.row), math.max(start.row, finish.row)
	if (c2 - c1 + 1) * (r2 - r1 + 1) > 2400 then
		self:set_message("That box is too large to fill at once.")
		Audio.play("error")
		return
	end
	local data = settings.EDITOR_DATA[self.selection_index]
	if data.type == "object" then
		return
	end
	self:push_undo()
	for row = r1, r2 do
		for col = c1, c2 do
			self:paint_cell(col, row, self.selection_index)
		end
	end
	Audio.play("bump", {volume = 0.5})
end

-- Update ---------------------------------------------------------------------

function Editor:update(dt)
	self.time = self.time + dt
	self.clouds:update(dt)
	self.cloud_timer = self.cloud_timer + dt
	if self.cloud_timer > 3 then
		self.cloud_timer = 0
		local image = self.cloud_images[love.math.random(#self.cloud_images)]
		local cloud = sprites.Cloud.new({self.origin.x + WIDTH + 120, self.origin.y + love.math.random(-40, 260)}, image, {self.clouds}, self.origin.x - 480)
		cloud.tint = {1, 1, 1, 0.75}
	end
	for _, anim in pairs(self.animations) do
		anim.frame_index = anim.frame_index + settings.ANIMATION_SPEED * dt
		if anim.frame_index >= anim.length then
			anim.frame_index = anim.frame_index % anim.length
		end
	end
	if self.message_t > 0 then
		self.message_t = self.message_t - dt
		if self.message_t <= 0 then
			self.message = nil
		end
	end

	-- modal input
	if self.modal == "menu" or self.modal == "load" or self.modal == "confirm_new" then
		self.modal_menu:update(dt)
		return
	elseif self.modal == "name" then
		if Input.raw_pressed("return") or Input.raw_pressed("kpenter") then
			self:commit_name()
		elseif Input.raw_pressed("escape") then
			self.modal = nil
			Audio.play("back")
		end
		return
	elseif self.modal == "import" then
		if Input.raw_pressed("return") or Input.raw_pressed("kpenter") then
			self:commit_import()
		elseif Input.raw_pressed("escape") then
			self.modal = nil
			Audio.play("back")
		elseif Input.raw_pressed("v") and (Input.raw_down("lctrl") or Input.raw_down("rctrl")) then
			local data, err = LevelCode.paste()
			if data and type(data.grid) == "table" then
				self:commit_import(LevelCode.encode(data))
			else
				self:set_message("Clipboard: " .. tostring(err or "not a level code"))
			end
		end
		return
	elseif self.modal == "export" then
		return
	end

	-- panning: WASD keys and middle mouse drag
	local speed = 560 * dt
	local moved = false
	if love.keyboard.isDown("a") then
		self.origin.x = self.origin.x + speed
		moved = true
	end
	if love.keyboard.isDown("d") then
		self.origin.x = self.origin.x - speed
		moved = true
	end
	if love.keyboard.isDown("w") then
		self.origin.y = self.origin.y + speed
		moved = true
	end
	if love.keyboard.isDown("s") then
		self.origin.y = self.origin.y - speed
		moved = true
	end
	local mx, my = love.mouse.getPosition()
	if self.pan_active then
		if love.mouse.isDown(3) then
			self.origin.x = self.origin.x + (mx - self.pan_last.x)
			self.origin.y = self.origin.y + (my - self.pan_last.y)
			self.pan_last = {x = mx, y = my}
		else
			self.pan_active = false
		end
	end
	if moved then
		-- nothing else to do; the grid follows the origin
		self.pan_active = self.pan_active and self.pan_active or false
	end

	local wx, wy = self:world_mouse()
	local col, row = self:cell_from_world(wx, wy)
	self.cursor.col, self.cursor.row = col, row

	-- dragging objects
	if self.drag then
		if not love.mouse.isDown(1) then
			self.drag = nil
		else
			local px, py = math.floor(wx + self.drag.dx), math.floor(wy + self.drag.dy)
			local new_key = support.key(px, py)
			if new_key ~= self.drag.key then
				self.drag.key = self:move_object(self.drag.layer, self.drag.key, new_key, self.drag.id)
			end
		end
		return
	end

	-- fill rectangle preview
	if self.fill_start then
		self.fill_end = {col = col, row = row}
		if not love.mouse.isDown(1) then
			self:apply_fill()
		end
		return
	end

	-- brush / eraser drag painting
	if self.stroke_active or love.mouse.isDown(1) then
		if self:over_ui(mx, my) then
			return
		end
		local key = support.key(col, row)
		if love.mouse.isDown(1) and key ~= self.last_painted then
			local tool = TOOLS[self.tool_index].id
			if tool == "brush" then
				local data = settings.EDITOR_DATA[self.selection_index]
				if data.type ~= "object" then
					if not self.stroke_active then
						self:push_undo()
						self.stroke_active = true
					end
					self:paint_cell(col, row, self.selection_index)
				end
			elseif tool == "eraser" then
				if not self.stroke_active then
					self:push_undo()
					self.stroke_active = true
				end
				self:erase_cell(col, row, true)
			end
			self.last_painted = key
		end
	end
end

-- Drawing --------------------------------------------------------------------

function Editor:draw_item(id, x, y, alpha, for_list)
	-- Draw one editor item in a 64x64 cell at x, y.
	local data = settings.EDITOR_DATA[id]
	if not data then
		return
	end
	alpha = alpha or 1
	local anim = self.animations[id]
	if anim and anim.frames and #anim.frames > 0 then
		local frame = anim.frames[math.floor(anim.frame_index) % anim.length + 1]
		local w, h = frame:getDimensions()
		love.graphics.setColor(1, 1, 1, alpha)
		if data.style == "enemy" or data.style == "coin" then
			love.graphics.draw(frame, x + TILE / 2 - w / 2, y + TILE - h, 0, 1, 1)
		else
			love.graphics.draw(frame, x + TILE / 2 - w / 2, y + TILE / 2 - h / 2, 0, 1, 1)
		end
		return
	end
	local preview = self.preview_surfs[id]
	if preview then
		local w, h = preview:getDimensions()
		love.graphics.setColor(1, 1, 1, alpha)
		local scale = math.min(1, TILE / math.max(w, h))
		love.graphics.draw(preview, x + TILE / 2 - w * scale / 2, y + TILE / 2 - h * scale / 2, 0, scale, scale)
		return
	end
	-- colored glyph badge for items without art
	local color = data.color or {0.6, 0.65, 0.75}
	love.graphics.setColor(color[1] * 0.32 + 0.04, color[2] * 0.32 + 0.04, color[3] * 0.32 + 0.04, 0.92 * alpha)
	love.graphics.rectangle("fill", x + 10, y + 10, 44, 44, 9, 9)
	love.graphics.setColor(color[1], color[2], color[3], alpha)
	love.graphics.setLineWidth(2)
	love.graphics.rectangle("line", x + 10, y + 10, 44, 44, 9, 9)
	love.graphics.setLineWidth(1)
	UI.print(data.glyph or "?", x + 32, y + 16, 26, {color[1], color[2], color[3], alpha}, "center")
	if data.label and not for_list then
		UI.print(data.label, x + 32, y + 56, 11, {0.95, 0.95, 1, alpha * 0.85}, "center")
	end
end

function Editor:is_terrain(col, row)
	return self.layers.terrain[support.key(col, row)] ~= nil
end

function Editor:draw_cells()
	local layers = self.layers
	local c0 = math.floor(-self.origin.x / TILE) - 1
	local c1 = c0 + math.ceil(WIDTH / TILE) + 2
	local r0 = math.floor(-self.origin.y / TILE) - 1
	local r1 = r0 + math.ceil(HEIGHT / TILE) + 2
	local time = self.time

	for row = r0, r1 do
		for col = c0, c1 do
			local key = support.key(col, row)
			local x, y = self.origin.x + col * TILE, self.origin.y + row * TILE
			local center = support.key(col * TILE + TILE / 2, row * TILE + TILE / 2)
			-- water
			if layers.water[key] then
				if layers.water[support.key(col, row - 1)] then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(self.water_bottom, x, y)
				elseif self.water_frames[1] then
					local idx = math.floor(time * settings.ANIMATION_SPEED) % #self.water_frames + 1
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(self.water_frames[idx], x, y)
				end
			end
			-- lava
			if layers.lava[key] then
				local flicker = 0.5 + 0.5 * math.sin(time * 4 + x * 0.03)
				love.graphics.setColor(1.0, 0.45 + flicker * 0.15, 0.1, 1)
				love.graphics.rectangle("fill", x, y, TILE, TILE)
				love.graphics.setColor(1.0, 0.82, 0.3, 0.8)
				love.graphics.rectangle("fill", x + 2, y + 4, TILE - 4, 8, 4, 4)
			end
			-- terrain autotile
			if layers.terrain[key] then
				local letters = ""
				for _, name in ipairs(settings.NEIGHBOR_ORDER) do
					local d = settings.NEIGHBOR_DIRECTIONS[name]
					if self:is_terrain(col + d[1], row + d[2]) then
						letters = letters .. name
					end
				end
				local image = self.land_tiles[letters] or self.land_tiles.X
				if image then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(image, x, y)
				end
			end
			-- blocks
			local block = layers.blocks[key]
			if block then
				self:draw_block(block, x, y)
			end
			local platform = layers.platforms[key]
			if platform then
				self:draw_platform(platform, x, y)
			end
			-- coins (center keyed)
			local coin = layers.coins[center]
			if coin then
				self:draw_item(tonumber(coin) or ITEM.gold, x, y, 1)
			end
			local pickup = layers.pickups[key]
			if pickup then
				self:draw_item(tonumber(pickup) or 0, x, y, 1)
			end
			local enemy = layers.enemies[key]
			if enemy then
				self:draw_item(tonumber(enemy) or 0, x, y, 1)
			end
			local hazard = layers.hazards[key]
			if hazard then
				self:draw_item(tonumber(hazard) or 0, x, y, 1)
			end
		end
	end
end

function Editor:draw_block(kind, x, y)
	if kind == "brick" then
		love.graphics.setColor(0.72, 0.38, 0.24, 1)
		love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 6, 6)
		love.graphics.setColor(0.55, 0.27, 0.16, 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(x + 2, y + 22, x + 62, y + 22)
		love.graphics.line(x + 2, y + 43, x + 62, y + 43)
		love.graphics.line(x + 32, y + 2, x + 32, y + 22)
		love.graphics.line(x + 16, y + 22, x + 16, y + 43)
		love.graphics.line(x + 46, y + 22, x + 46, y + 43)
		love.graphics.line(x + 32, y + 43, x + 32, y + 62)
		love.graphics.setLineWidth(1)
	elseif kind == "steel" then
		love.graphics.setColor(0.52, 0.56, 0.66, 1)
		love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 5, 5)
		love.graphics.setColor(0.72, 0.76, 0.86, 1)
		love.graphics.rectangle("fill", x + 6, y + 6, 52, 8, 3, 3)
		love.graphics.setColor(0.36, 0.38, 0.46, 1)
		love.graphics.circle("fill", x + 14, y + 16, 4)
		love.graphics.circle("fill", x + 50, y + 16, 4)
		love.graphics.circle("fill", x + 14, y + 50, 4)
		love.graphics.circle("fill", x + 50, y + 50, 4)
	elseif kind == "ice" then
		love.graphics.setColor(0.6, 0.85, 1.0, 0.95)
		love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 8, 8)
		love.graphics.setColor(0.85, 0.96, 1.0, 0.9)
		love.graphics.rectangle("fill", x + 6, y + 6, 52, 10, 4, 4)
		love.graphics.setColor(1, 1, 1, 0.45)
		love.graphics.polygon("fill", x + 10, y + 22, x + 22, y + 14, x + 16, y + 34)
	elseif kind == "crate" then
		love.graphics.setColor(0.68, 0.5, 0.28, 1)
		love.graphics.rectangle("fill", x + 3, y + 3, 58, 58, 5, 5)
		love.graphics.setColor(0.46, 0.32, 0.16, 1)
		love.graphics.setLineWidth(3)
		love.graphics.rectangle("line", x + 8, y + 8, 48, 48, 3, 3)
		love.graphics.line(x + 8, y + 8, x + 56, y + 56)
		love.graphics.line(x + 56, y + 8, x + 8, y + 56)
		love.graphics.setLineWidth(1)
	elseif kind == "itemblock" then
		love.graphics.setColor(0.95, 0.76, 0.22, 1)
		love.graphics.rectangle("fill", x + 3, y + 3, 58, 58, 7, 7)
		love.graphics.setColor(0.99, 0.9, 0.55, 1)
		love.graphics.rectangle("fill", x + 6, y + 6, 52, 10, 4, 4)
		UI.print("?", x + 32, y + 14, 34, {0.42, 0.28, 0.05, 1}, "center")
	elseif kind == "gate" then
		love.graphics.setColor(0.62, 0.44, 0.85, 1)
		love.graphics.rectangle("fill", x + 4, y, 56, TILE, 0, 0)
		love.graphics.setColor(0.35, 0.22, 0.55, 1)
		for i = 0, 3 do
			love.graphics.rectangle("fill", x + 8 + i * 14, y + 4, 6, 56)
		end
		love.graphics.setColor(0.9, 0.8, 1, 0.9)
		love.graphics.rectangle("fill", x + 2, y + 26, 60, 8, 3, 3)
	elseif kind == "switch" then
		love.graphics.setColor(0.3, 0.32, 0.4, 1)
		love.graphics.rectangle("fill", x + 10, y + 44, 44, 14, 4, 4)
		love.graphics.setColor(0.95, 0.45, 0.4, 1)
		love.graphics.circle("fill", x + 32, y + 40, 14)
		love.graphics.setColor(1, 0.8, 0.75, 0.9)
		love.graphics.circle("fill", x + 27, y + 35, 5)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Editor:draw_platform(kind, x, y)
	if kind == "oneway" then
		love.graphics.setColor(0.72, 0.56, 0.34, 1)
		love.graphics.rectangle("fill", x, y, TILE, 18, 5, 5)
		love.graphics.setColor(0.92, 0.8, 0.56, 1)
		love.graphics.rectangle("fill", x + 2, y + 2, TILE - 4, 6, 3, 3)
	elseif kind == "moveh" or kind == "movev" then
		love.graphics.setColor(0.32, 0.56, 0.74, 1)
		love.graphics.rectangle("fill", x - 16, y, TILE * 2, 18, 5, 5)
		love.graphics.setColor(0.72, 0.9, 1, 1)
		love.graphics.rectangle("fill", x - 12, y + 3, TILE * 2 - 8, 5, 2, 2)
		UI.print(kind == "moveh" and "< >" or "^ v", x + 32, y + 1, 13, {0.04, 0.1, 0.16, 1}, "center")
	elseif kind == "crumble" then
		love.graphics.setColor(0.74, 0.62, 0.42, 1)
		love.graphics.rectangle("fill", x, y, TILE, 18, 4, 4)
		love.graphics.setColor(0.4, 0.3, 0.18, 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(x + 14, y + 2, x + 20, y + 10, x + 30, y + 8, x + 36, y + 16)
		love.graphics.line(x + 44, y + 2, x + 50, y + 12)
		love.graphics.setLineWidth(1)
	elseif kind == "spring" then
		love.graphics.setColor(0.55, 0.58, 0.66, 1)
		love.graphics.rectangle("fill", x + 16, y + 6, 32, 16, 3, 3)
		love.graphics.setColor(0.9, 0.45, 0.42, 1)
		love.graphics.rectangle("fill", x + 6, y, 52, 10, 5, 5)
		love.graphics.setColor(1, 0.85, 0.8, 0.9)
		love.graphics.rectangle("fill", x + 10, y + 2, 44, 3, 2, 2)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Editor:draw_objects()
	-- background palms first, then foreground objects
	for _, layer_name in ipairs({"bg palms", "fg objects"}) do
		for key, value in pairs(self.layers[layer_name]) do
			local px, py = support.key_to_cell(key)
			local id = tonumber(value)
			if px and id then
				local x, y = self.origin.x + px, self.origin.y + py
				if x > -260 and x < WIDTH + 260 and y > -260 and y < HEIGHT + 260 then
					local data = settings.EDITOR_DATA[id]
					if data then
						if data.style == "player" then
							local list = self.player_frames.idle_left or self.player_frames.idle_right
							if list and #list > 0 then
								local frame = list[math.floor(self.time * 4) % #list + 1]
								love.graphics.setColor(1, 1, 1, 0.35)
								love.graphics.circle("fill", x + 50, y + 64, 30)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(frame, x + 50, y + 64, 0, 1, 1, 50, 64)
							end
						elseif data.style == "sky" then
							if self.sky_handle_surf then
								local w, h = self.sky_handle_surf:getDimensions()
								-- horizon preview line across the view
								love.graphics.setColor(1, 1, 1, 0.35)
								love.graphics.setLineWidth(2)
								love.graphics.line(0, y + h / 2, WIDTH, y + h / 2)
								love.graphics.setLineWidth(1)
								love.graphics.setColor(1, 1, 1, 0.95)
								love.graphics.draw(self.sky_handle_surf, x, y)
							else
								love.graphics.setColor(1, 1, 1, 0.5)
								love.graphics.rectangle("fill", x, y, 64, 64, 8, 8)
							end
						elseif self.animations[id] then
							local anim = self.animations[id]
							local frame = anim.frames[math.floor(anim.frame_index) % anim.length + 1]
							love.graphics.setColor(1, 1, 1, layer_name == "bg palms" and 0.8 or 1)
							love.graphics.draw(frame, x, y)
						end
					end
				end
			end
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Editor:draw_grid()
	if not self.show_grid then
		return
	end
	local offset_x = self.origin.x % TILE
	local offset_y = self.origin.y % TILE
	love.graphics.setColor(1, 1, 1, 0.10)
	for col = 0, math.ceil(WIDTH / TILE) do
		local x = offset_x + col * TILE
		love.graphics.line(x, 44, x, HEIGHT)
	end
	for row = 0, math.ceil(HEIGHT / TILE) do
		local y = offset_y + row * TILE
		love.graphics.line(0, y, WIDTH, y)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Editor:draw_cursor()
	if self:over_ui(Input.mouse.x, Input.mouse.y) then
		return
	end
	local col, row = self.cursor.col, self.cursor.row
	local x, y = self.origin.x + col * TILE, self.origin.y + row * TILE
	local data = settings.EDITOR_DATA[self.selection_index]
	-- fill rectangle preview
	if self.fill_start and self.fill_end then
		local c1, c2 = math.min(self.fill_start.col, self.fill_end.col), math.max(self.fill_start.col, self.fill_end.col)
		local r1, r2 = math.min(self.fill_start.row, self.fill_end.row), math.max(self.fill_start.row, self.fill_end.row)
		local rx, ry = self.origin.x + c1 * TILE, self.origin.y + r1 * TILE
		local rw, rh = (c2 - c1 + 1) * TILE, (r2 - r1 + 1) * TILE
		love.graphics.setColor(0.96, 0.78, 0.36, 0.16)
		love.graphics.rectangle("fill", rx, ry, rw, rh)
		love.graphics.setColor(0.96, 0.78, 0.36, 0.9)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", rx, ry, rw, rh)
		love.graphics.setLineWidth(1)
	end
	if data.type == "object" then
		if data.style == "palm_fg" or data.style == "palm_bg" then
			local anim = self.animations[self.selection_index]
			if anim then
				local frame = anim.frames[1]
				local w, h = frame:getDimensions()
				love.graphics.setColor(1, 1, 1, 0.6)
				love.graphics.draw(frame, Input.mouse.x - w / 2, Input.mouse.y - h / 2)
			end
		end
		return
	end
	-- cell highlight
	local tool = TOOLS[self.tool_index].id
	if tool == "eraser" then
		love.graphics.setColor(0.92, 0.36, 0.33, 0.25)
		love.graphics.rectangle("fill", x, y, TILE, TILE)
		love.graphics.setColor(0.92, 0.36, 0.33, 0.9)
	else
		love.graphics.setColor(0.96, 0.88, 0.5, 0.14)
		love.graphics.rectangle("fill", x, y, TILE, TILE)
		love.graphics.setColor(0.96, 0.88, 0.5, 0.85)
	end
	love.graphics.setLineWidth(2)
	love.graphics.rectangle("line", x, y, TILE, TILE)
	love.graphics.setLineWidth(1)
	if tool == "brush" then
		self:draw_item(self.selection_index, x, y, 0.55)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Editor:draw_toolbar()
	love.graphics.setColor(0.04, 0.055, 0.10, 0.92)
	love.graphics.rectangle("fill", 0, 0, WIDTH, 42)
	love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 0.7)
	love.graphics.rectangle("fill", 0, 41, WIDTH, 2)
	local theme = Worlds.get(self.theme_id)
	local data = settings.EDITOR_DATA[self.selection_index]
	local item_label = data.label or data.style
	if data.block then
		item_label = data.label
	elseif data.platform then
		item_label = data.label
	elseif data.style == "terrain" then
		item_label = "Ground"
	elseif data.style == "water" then
		item_label = "Water"
	elseif data.style == "coin" and not data.label then
		item_label = data.graphics and data.graphics:match("items/([a-z]+)") or "Coin"
		item_label = item_label:sub(1, 1):upper() .. item_label:sub(2)
	end
	local tool = TOOLS[self.tool_index]
	local status = string.format("%s   |   Theme: %s   |   Tool: %s (%d)   |   Piece: %s   |   Undo %d / Redo %d",
		self.name, theme.name, tool.label, self.tool_index, item_label, #self.undo_stack, #self.redo_stack)
	UI.print(Common.fit_text(status, 14, WIDTH - 460), 12, 13, 14, UI.colors.cream)
	for _, btn in ipairs(self.buttons) do
		UI.panel(btn.x, btn.y, btn.w, btn.h, {color = UI.colors.panel_light, radius = 7, shadow = false, border = UI.colors.border})
		UI.print(btn.label, btn.x + btn.w / 2, btn.y + 6, 13, UI.colors.cream, "center")
	end
	-- message strip under the toolbar
	if self.message then
		local alpha = math.min(1, self.message_t / 0.5)
		love.graphics.setColor(0.04, 0.055, 0.10, 0.8 * alpha)
		love.graphics.rectangle("fill", 10, 48, math.min(WIDTH - 210, UI.font(14):getWidth(self.message) + 24), 26, 6, 6)
		UI.print(self.message, 22, 53, 14, {1, 0.9, 0.6, alpha})
	end
end

function Editor:draw_modal()
	if not self.modal then
		return
	end
	love.graphics.setColor(0.02, 0.03, 0.06, 0.66)
	love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
	love.graphics.setColor(1, 1, 1, 1)
	if self.modal == "menu" or self.modal == "load" or self.modal == "confirm_new" then
		self.modal_menu:draw()
		Common.footer({
			{action = "up", text = "Choose"},
			{action = "confirm", text = "Select"},
			{action = "back", text = "Back"},
		})
	elseif self.modal == "name" then
		local pw, ph = 560, 210
		local px, py = (WIDTH - pw) / 2, (HEIGHT - ph) / 2
		UI.panel(px, py, pw, ph, {border = UI.colors.gold, border_width = 3, gradient = true})
		UI.print("Level Name", px + pw / 2, py + 22, 24, UI.colors.gold, "center")
		love.graphics.setColor(0.04, 0.06, 0.1, 1)
		love.graphics.rectangle("fill", px + 44, py + 72, pw - 88, 54, 8, 8)
		love.graphics.setColor(UI.colors.gold[1], UI.colors.gold[2], UI.colors.gold[3], 0.9)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", px + 44, py + 72, pw - 88, 54, 8, 8)
		love.graphics.setLineWidth(1)
		local caret = (math.floor(self.time * 2) % 2 == 0) and "_" or " "
		UI.print(self.text_buffer .. caret, px + pw / 2, py + 86, 24, UI.colors.cream, "center")
		UI.print("Enter saves the level under this name. Esc cancels.", px + pw / 2, py + 148, 15, UI.colors.muted, "center")
	elseif self.modal == "import" then
		local pw, ph = WIDTH - 280, 400
		local px, py = 140, 140
		UI.panel(px, py, pw, ph, {border = UI.colors.gold, border_width = 3, gradient = true})
		UI.print("Import Share Code", px + 24, py + 18, 24, UI.colors.gold)
		UI.print("Paste with Ctrl+V or type a PM1:... code, then press Enter.", px + 24, py + 52, 15, UI.colors.muted)
		love.graphics.setColor(0.04, 0.06, 0.1, 1)
		love.graphics.rectangle("fill", px + 24, py + 86, pw - 48, 240, 8, 8)
		local shown = self.text_buffer
		if #shown > 700 then
			shown = "..." .. shown:sub(-700)
		end
		local caret = (math.floor(self.time * 2) % 2 == 0) and "_" or ""
		UI.print(shown .. caret, px + 34, py + 96, 14, UI.colors.cream, "left", pw - 68)
		UI.print("Characters: " .. #self.text_buffer, px + 24, py + 340, 14, UI.colors.muted)
		if self.message then
			UI.print(self.message, px + 24, py + 362, 15, UI.colors.red)
		end
	elseif self.modal == "export" then
		local pw, ph = WIDTH - 240, 420
		local px, py = 120, 130
		UI.panel(px, py, pw, ph, {border = UI.colors.gold, border_width = 3, gradient = true})
		UI.print("Share Code", px + 24, py + 18, 24, UI.colors.gold)
		UI.print("The code is already on your clipboard. Press C with Ctrl to copy it again.", px + 24, py + 52, 15, UI.colors.muted)
		love.graphics.setColor(0.04, 0.06, 0.1, 1)
		love.graphics.rectangle("fill", px + 24, py + 86, pw - 48, 260, 8, 8)
		UI.print(self.export_code or "", px + 34, py + 96, 14, UI.colors.cream, "left", pw - 68)
		UI.print("Length: " .. #(self.export_code or "") .. " characters", px + 24, py + 358, 14, UI.colors.muted)
		UI.print("Enter or Esc closes this window.", px + 24, py + 380, 15, UI.colors.teal)
	end
end

function Editor:draw()
	-- themed backdrop for the chosen world
	local theme = Worlds.get(self.theme_id).theme
	Backdrop.draw_sky(theme, self.origin.x * 0.4, self.origin.y * 0.2, self.time)
	Backdrop.draw_fog(theme, self.origin.x * 0.4, self.time)
	local ox, oy = self.origin.x, self.origin.y
	self.origin.x, self.origin.y = 0, 0
	self.clouds:draw()
	self.origin.x, self.origin.y = ox, oy
	-- soft dark veil so placed tiles stand out
	love.graphics.setColor(0.03, 0.04, 0.08, 0.25)
	love.graphics.rectangle("fill", 0, 42, WIDTH, HEIGHT - 42)
	love.graphics.setColor(1, 1, 1, 1)
	self:draw_cells()
	self:draw_objects()
	self:draw_grid()
	self:draw_cursor()

	-- cursor line for the palette item name
	local data = settings.EDITOR_DATA[self.selection_index]
	local label = data.label or data.style
	local tip = string.format("%d / %d  %s  -  %s", self.selection_index, #settings.EDITOR_DATA, label, TOOLS[self.tool_index].hint)
	UI.panel(10, HEIGHT - 34, math.min(WIDTH - 210, UI.font(14):getWidth(tip) + 28), 28, {color = {0.05, 0.07, 0.12, 0.86}, radius = 7, shadow = false})
	UI.print(tip, 22, HEIGHT - 29, 14, UI.colors.muted)

	self.menu:draw(self.selection_index)
	self:draw_toolbar()
	-- faint control strip on the left bottom above palette line
	UI.print("LMB place  ·  RMB erase  ·  MMB pan  ·  Wheel pan  ·  WASD pan  ·  ←/→ palette  ·  1-4 tool  ·  Ctrl+Z undo  ·  Enter play", 14, HEIGHT - 56, 12, {0.9, 0.92, 0.97, 0.5})
	self:draw_modal()
	if self.modal == nil then
		love.graphics.setColor(1, 1, 1, 1)
	end
end

return Editor
