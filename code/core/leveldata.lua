-- Level data: the ASCII map legend, the parser and the loader for all worlds.

local settings = require("settings")
local support = require("support")

local LevelData = {}

local TILE = settings.TILE_SIZE
LevelData.TILE = TILE

-- Legend for handcrafted ASCII maps. One character is one 64x64 tile cell.
LevelData.LEGEND = {
	[" "] = {},
	["."] = {},
	["#"] = {block = "ground"},
	["X"] = {block = "steel"},
	["B"] = {block = "brick"},
	["?"] = {block = "itemblock"},
	["C"] = {block = "crate"},
	["I"] = {block = "ice"},
	["g"] = {block = "gate"},
	["e"] = {block = "switch"},
	["="] = {platform = "oneway"},
	["-"] = {platform = "moveh"},
	["|"] = {platform = "movev"},
	["~"] = {platform = "crumble"},
	["S"] = {platform = "spring"},
	["^"] = {hazard = "spikes"},
	["w"] = {liquid = "water"},
	["l"] = {liquid = "lava"},
	["F"] = {goal = true},
	["p"] = {spawn = true},
	["k"] = {checkpoint = true},
	["o"] = {pickup = "gold"},
	["c"] = {pickup = "silver"},
	["d"] = {pickup = "diamond"},
	["*"] = {pickup = "star"},
	["h"] = {pickup = "heart"},
	["+"] = {pickup = "powerup"},
	["m"] = {pickup = "magnet"},
	["b"] = {pickup = "boots"},
	["f"] = {pickup = "feather"},
	["u"] = {pickup = "shield"},
	["1"] = {pickup = "life"},
	["T"] = {enemy = "tooth"},
	["R"] = {enemy = "crab"},
	["Q"] = {enemy = "squid"},
	["Z"] = {enemy = "slime"},
	["G"] = {enemy = "gull"},
	["J"] = {enemy = "jelly"},
	["Y"] = {enemy = "bat"},
	["O"] = {enemy = "octopus"},
	["K"] = {enemy = "cannon"},
	["N"] = {enemy = "skeleton"},
	["M"] = {enemy = "mummy"},
	["a"] = {enemy = "keg"},
	["%"] = {entity = "saw"},
	["!"] = {entity = "geyser"},
	["P"] = {decor = "palm_fg"},
	["q"] = {decor = "palm_bg"},
	["9"] = {boss_spawn = true},
}

local function new_cell()
	return {}
end

local function get_cell(cells, row, col)
	local line = cells[row]
	if not line then
		return nil
	end
	return line[col]
end

-- Build a layout from an ASCII map definition.
function LevelData.parse(def)
	local lines = {}
	for line in (def.map or ""):gmatch("[^\n]+") do
		line = line:gsub("\r$", "")
		table.insert(lines, line)
	end
	local rows = #lines
	local cols = 0
	for _, line in ipairs(lines) do
		if #line > cols then
			cols = #line
		end
	end
	local layout = {
		cols = cols,
		rows = rows,
		cells = {},
		checkpoints = {},
		decor = {},
		spawn = {x = TILE * 2, y = TILE * 4},
		goal = nil,
		boss_spawn = nil,
		star_count = 0,
		meta = def,
	}
	for row = 1, rows do
		local line = lines[row]
		local row_cells = {}
		layout.cells[row] = row_cells
		for col = 1, cols do
			local char = line:sub(col, col)
			local info = LevelData.LEGEND[char]
			if info and next(info) then
				local cell = new_cell()
				for key, value in pairs(info) do
					cell[key] = value
				end
				row_cells[col] = cell
				local cx = (col - 1) * TILE + TILE / 2
				local bottom = row * TILE
				if cell.spawn then
					layout.spawn = {x = cx, y = bottom}
				elseif cell.goal then
					layout.goal = {x = cx, y = bottom}
				elseif cell.checkpoint then
					table.insert(layout.checkpoints, {x = cx, y = bottom})
				elseif cell.boss_spawn then
					layout.boss_spawn = {x = cx, y = bottom}
				elseif cell.pickup == "star" then
					layout.star_count = layout.star_count + 1
				elseif cell.decor then
					table.insert(layout.decor, {
						kind = cell.decor,
						x = (col - 1) * TILE,
						y = (row - 1) * TILE,
						folder = "small_fg",
					})
					row_cells[col] = nil
				end
			end
		end
	end
	layout.width = cols * TILE
	layout.height = rows * TILE
	return layout
end

local function from_grid_enemy(layout, col, row, id)
	local kind = settings.ITEM_ENEMY[id]
	if not kind then
		return
	end
	local cell = get_cell(layout.cells, row, col)
	if not cell then
		cell = new_cell()
		layout.cells[row][col] = cell
	end
	if kind == "spikes" then
		cell.hazard = "spikes"
	else
		cell.enemy = kind
	end
end

local function ensure_cell(layout, row, col)
	layout.cells[row] = layout.cells[row] or {}
	local cell = layout.cells[row][col]
	if not cell then
		cell = new_cell()
		layout.cells[row][col] = cell
	end
	return cell
end

-- Build a layout from the layered grid the editor creates.
function LevelData.from_grid(grid, meta)
	meta = meta or {}
	local layout = {
		cols = 0,
		rows = 0,
		cells = {},
		checkpoints = {},
		decor = {},
		spawn = nil,
		goal = nil,
		boss_spawn = nil,
		star_count = 0,
		meta = meta,
		from_editor = true,
	}
	local row_offset = 100
	local col_offset = 100
	local min_row, min_col = math.huge, math.huge
	local max_row, max_col = 1, 1
	local function place(col, row)
		local r = row + row_offset
		local c = col + col_offset
		if r < min_row then min_row = r end
		if c < min_col then min_col = c end
		if r > max_row then max_row = r end
		if c > max_col then max_col = c end
		return ensure_cell(layout, r, c)
	end

	for key in pairs(grid.terrain or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			place(col, row).block = "ground"
		end
	end
	for key, value in pairs(grid.blocks or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			place(col, row).block = value
		end
	end
	for key, value in pairs(grid.platforms or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			place(col, row).platform = value
		end
	end
	for key in pairs(grid.water or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			place(col, row).liquid = "water"
		end
	end
	for key in pairs(grid.lava or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			place(col, row).liquid = "lava"
		end
	end
	for key, id in pairs(grid.coins or {}) do
		local px, py = support.key_to_cell(key)
		if px then
			local cell = place(math.floor(px / TILE), math.floor(py / TILE))
			local kind = settings.ITEM_PICKUP[id]
			if kind then
				cell.pickup = kind
				if kind == "star" then
					layout.star_count = layout.star_count + 1
				end
			end
		end
	end
	for key, id in pairs(grid.pickups or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			local kind = settings.ITEM_PICKUP[id]
			if kind then
				place(col, row).pickup = kind
			end
		end
	end
	for key, id in pairs(grid.enemies or {}) do
		local col, row = support.key_to_cell(key)
		local kind = settings.ITEM_ENEMY[id]
		if col and kind then
			if kind == "spikes" then
				place(col, row).hazard = "spikes"
			else
				place(col, row).enemy = kind
			end
		end
	end
	for key, id in pairs(grid.hazards or {}) do
		local col, row = support.key_to_cell(key)
		if col then
			place(col, row).entity = settings.ITEM_HAZARD[id] or "saw"
		end
	end
	for key, id in pairs(grid["fg objects"] or {}) do
		local px, py = support.key_to_cell(key)
		if px then
			if id == settings.ITEM.player then
				if not layout.spawn then
					layout.spawn = {x = px + 50, y = py + 64}
				end
			elseif id == settings.ITEM.sky then
				layout.sky_y = py
			elseif settings.ITEM_PALM[id] then
				table.insert(layout.decor, {kind = "palm_fg", x = px, y = py, folder = settings.ITEM_PALM[id]})
			end
		end
	end
	for key, id in pairs(grid["bg palms"] or {}) do
		local px, py = support.key_to_cell(key)
		if px and settings.ITEM_PALM[id] then
			table.insert(layout.decor, {kind = "palm_bg", x = px, y = py, folder = settings.ITEM_PALM[id]})
		end
	end

	if min_row == math.huge then
		min_row, min_col = row_offset + 1, col_offset + 1
	end
	local cols = math.max(24, max_col - min_col + 4)
	local rows = math.max(14, max_row - min_row + 2)
	local cells = {}
	for row, line in pairs(layout.cells) do
		local target_row = row - min_row + 1
		if target_row >= 1 and target_row <= rows then
			cells[target_row] = {}
			for col, cell in pairs(line) do
				local target_col = col - min_col + 1
				if target_col >= 1 and target_col <= cols then
					cells[target_row][target_col] = cell
				end
			end
		end
	end
	local shift_x = (min_col - col_offset - 1) * TILE
	local shift_y = (min_row - row_offset - 1) * TILE
	layout.cells = cells
	layout.cols = cols
	layout.rows = rows
	layout.width = cols * TILE
	layout.height = rows * TILE
	if layout.spawn then
		layout.spawn.x = layout.spawn.x - shift_x
		layout.spawn.y = layout.spawn.y - shift_y
	else
		layout.spawn = {x = TILE * 2, y = TILE * 4}
	end
	if layout.goal then
		layout.goal.x = layout.goal.x - shift_x
		layout.goal.y = layout.goal.y - shift_y
	end
	for _, cp in ipairs(layout.checkpoints) do
		cp.x = cp.x - shift_x
		cp.y = cp.y - shift_y
	end
	for _, dec in ipairs(layout.decor) do
		dec.x = dec.x - shift_x
		dec.y = dec.y - shift_y
	end
	return layout
end

-- World loading --------------------------------------------------------------

LevelData.levels = {}
LevelData.level_order = {}
LevelData.world_levels = {}
LevelData.loaded = false

function LevelData.load_all()
	if LevelData.loaded then
		return
	end
	local Worlds = require("core.worlds")
	for _, world in ipairs(Worlds.list) do
		local ok, list = pcall(require, "levels.world" .. world.id)
		if ok and type(list) == "table" then
			LevelData.world_levels[world.id] = list
			for _, def in ipairs(list) do
				def.world_id = world.id
				LevelData.levels[def.id] = def
				table.insert(LevelData.level_order, def.id)
			end
		end
	end
	LevelData.loaded = true
end

function LevelData.get(level_id)
	LevelData.load_all()
	return LevelData.levels[level_id]
end

function LevelData.for_world(world_id)
	LevelData.load_all()
	return LevelData.world_levels[world_id] or {}
end

function LevelData.all()
	LevelData.load_all()
	local result = {}
	for _, id in ipairs(LevelData.level_order) do
		table.insert(result, LevelData.levels[id])
	end
	return result
end

function LevelData.next_id(level_id)
	LevelData.load_all()
	for i, id in ipairs(LevelData.level_order) do
		if id == level_id then
			return LevelData.level_order[i + 1]
		end
	end
	return nil
end

-- Build (and cache) the layout for a level definition.
function LevelData.build(def)
	if type(def) == "string" then
		def = LevelData.get(def)
	end
	if not def then
		return nil
	end
	if def._layout then
		return def._layout
	end
	local layout
	if def.grid then
		layout = LevelData.from_grid(def.grid, def)
	else
		layout = LevelData.parse(def)
	end
	layout.def = def
	layout.level_id = def.id
	def._layout = layout
	return layout
end

return LevelData
