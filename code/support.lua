-- Small helpers: load image folders, colors, rectangles and points.

local support = {}

local named_colors = {
	black = {0, 0, 0},
	white = {1, 1, 1},
	gray = {0.5, 0.5, 0.5},
	green = {0, 1, 0},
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

-- Set the draw color from "#rrggbb", a color name, or {r, g, b}.
function support.set_color(color, alpha)
	local r, g, b
	if type(color) == "table" then
		r, g, b = color[1], color[2], color[3]
	elseif named_colors[color] then
		r, g, b = named_colors[color][1], named_colors[color][2], named_colors[color][3]
	else
		local hex_r, hex_g, hex_b = color:match("^#(%x%x)(%x%x)(%x%x)$")
		r, g, b = tonumber(hex_r, 16) / 255, tonumber(hex_g, 16) / 255, tonumber(hex_b, 16) / 255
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

function support.key(col, row)
	return col .. "," .. row
end

function support.key_to_cell(key)
	local col, row = key:match("^(-?%d+),(-?%d+)$")
	return tonumber(col), tonumber(row)
end

return support
