-- Small helpers: load image folders, colors, rectangles, points and numbers.

local support = {}

local named_colors = {
	black = {0, 0, 0},
	white = {1, 1, 1},
	gray = {0.5, 0.5, 0.5},
	grey = {0.5, 0.5, 0.5},
	green = {0, 1, 0},
	red = {1, 0, 0},
	blue = {0, 0, 1},
	yellow = {1, 1, 0},
	orange = {1, 0.5, 0},
	purple = {0.5, 0, 0.5},
	cyan = {0, 1, 1},
	clear = {0, 0, 0, 0},
}

local function frame_number(name)
	return tonumber(name:match("(%d+)")) or 0
end

-- Every image in one folder, in frame order.
function support.import_folder(path)
	local names = {}
	for _, name in ipairs(love.filesystem.getDirectoryItems(path)) do
		if name:sub(-4) == ".png" then
			table.insert(names, name)
		end
	end
	table.sort(names, function(a, b) return frame_number(a) < frame_number(b) end)

	local images = {}
	for i, name in ipairs(names) do
		images[i] = love.graphics.newImage(path .. "/" .. name)
	end
	return images
end

-- Every image in one folder, keyed by file name without ".png".
function support.import_folder_dict(path)
	local images = {}
	for _, name in ipairs(love.filesystem.getDirectoryItems(path)) do
		if name:sub(-4) == ".png" then
			images[name:sub(1, -5)] = love.graphics.newImage(path .. "/" .. name)
		end
	end
	return images
end

-- The names of the sub folders in one folder.
function support.folder_names(path)
	local names = {}
	for _, name in ipairs(love.filesystem.getDirectoryItems(path)) do
		if love.filesystem.getInfo(path .. "/" .. name, "directory") then
			table.insert(names, name)
		end
	end
	return names
end

function support.load_image(path)
	return love.graphics.newImage(path)
end

-- Parse a "#rrggbb" color into r, g, b in the 0..1 range.
function support.hex_to_rgb(color)
	local hex_r, hex_g, hex_b = color:match("^#(%x%x)(%x%x)(%x%x)$")
	if not hex_r then
		return 1, 1, 1
	end
	return tonumber(hex_r, 16) / 255, tonumber(hex_g, 16) / 255, tonumber(hex_b, 16) / 255
end

-- Set the draw color from "#rrggbb", a color name, or {r, g, b}.
function support.set_color(color, alpha)
	local r, g, b
	if type(color) == "table" then
		r, g, b = color[1], color[2], color[3]
	elseif named_colors[color] then
		r, g, b = named_colors[color][1], named_colors[color][2], named_colors[color][3]
	else
		r, g, b = support.hex_to_rgb(color)
	end
	love.graphics.setColor(r, g, b, alpha or 1)
end

function support.rect(x, y, w, h)
	return {x = x, y = y, w = w, h = h}
end

function support.contains(rect, x, y)
	return x >= rect.x and x < rect.x + rect.w and y >= rect.y and y < rect.y + rect.h
end

function support.overlap(a, b)
	return a.x < b.x + b.w and a.x + a.w > b.x and a.y < b.y + b.h and a.y + a.h > b.y
end

function support.center(rect)
	return rect.x + rect.w / 2, rect.y + rect.h / 2
end

-- Move a rect so its center is at cx, cy.
function support.set_center(rect, cx, cy)
	rect.x = cx - rect.w / 2
	rect.y = cy - rect.h / 2
end

-- A bigger or smaller copy of a rect, the same center.
function support.inflate(rect, dw, dh)
	return support.rect(rect.x - dw / 2, rect.y - dh / 2, rect.w + dw, rect.h + dh)
end

function support.point_in_rect(x, y, rect)
	return x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h
end

function support.key(col, row)
	return col .. "," .. row
end

function support.key_to_cell(key)
	local col, row = key:match("^(-?%d+),(-?%d+)$")
	return tonumber(col), tonumber(row)
end

function support.clamp(value, low, high)
	if value < low then
		return low
	elseif value > high then
		return high
	end
	return value
end

function support.lerp(a, b, t)
	return a + (b - a) * t
end

function support.sign(value)
	if value > 0 then
		return 1
	elseif value < 0 then
		return -1
	end
	return 0
end

-- Move value toward target by at most step.
function support.approach(value, target, step)
	if value < target then
		return math.min(value + step, target)
	elseif value > target then
		return math.max(value - step, target)
	end
	return value
end

function support.round(value)
	if value >= 0 then
		return math.floor(value + 0.5)
	end
	return math.ceil(value - 0.5)
end

function support.distance(x1, y1, x2, y2)
	local dx, dy = x2 - x1, y2 - y1
	return math.sqrt(dx * dx + dy * dy)
end

function support.distance_sq(x1, y1, x2, y2)
	local dx, dy = x2 - x1, y2 - y1
	return dx * dx + dy * dy
end

function support.angle(x1, y1, x2, y2)
	return math.atan2(y2 - y1, x2 - x1)
end

-- Remove an item from a list by value or identity.
function support.remove_item(list, item)
	for i = #list, 1, -1 do
		if list[i] == item then
			table.remove(list, i)
			return true
		end
	end
	return false
end

function support.filter(list, keep)
	local result = {}
	for _, value in ipairs(list) do
		if keep(value) then
			table.insert(result, value)
		end
	end
	return result
end

function support.map(list, transform)
	local result = {}
	for i, value in ipairs(list) do
		result[i] = transform(value, i)
	end
	return result
end

function support.deep_copy(value, seen)
	if type(value) ~= "table" then
		return value
	end
	seen = seen or {}
	if seen[value] then
		return seen[value]
	end
	local copy = {}
	seen[value] = copy
	for k, v in pairs(value) do
		copy[support.deep_copy(k, seen)] = support.deep_copy(v, seen)
	end
	return copy
end

function support.shallow_copy(value)
	local copy = {}
	for k, v in pairs(value) do
		copy[k] = v
	end
	return copy
end

-- Format seconds as M:SS or M:SS.d.
function support.format_time(seconds, show_tenths)
	seconds = math.max(0, seconds or 0)
	local minutes = math.floor(seconds / 60)
	local rest = seconds - minutes * 60
	if show_tenths then
		return string.format("%d:%04.1f", minutes, rest)
	end
	return string.format("%d:%02d", minutes, math.floor(rest))
end

function support.shuffle(list, rng)
	rng = rng or love.math
	for i = #list, 2, -1 do
		local j = rng.random(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

function support.pad_number(value, digits)
	local text = tostring(math.floor(value))
	while #text < digits do
		text = "0" .. text
	end
	return text
end

-- A soft color helper: mix two {r, g, b} tables.
function support.mix_color(a, b, t)
	return {
		support.lerp(a[1], b[1], t),
		support.lerp(a[2], b[2], t),
		support.lerp(a[3], b[3], t),
		support.lerp(a[4] or 1, b[4] or 1, t),
	}
end

-- Scale a color's brightness.
function support.shade(color, factor)
	return {
		support.clamp(color[1] * factor, 0, 1),
		support.clamp(color[2] * factor, 0, 1),
		support.clamp(color[3] * factor, 0, 1),
		color[4] or 1,
	}
end

function support.with_alpha(color, alpha)
	return {color[1], color[2], color[3], alpha}
end

return support
