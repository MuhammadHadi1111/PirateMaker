-- A small JSON encoder and decoder written in plain Lua.
-- It handles the data shapes the save files use: tables, strings, numbers,
-- booleans and nil. Arrays and objects are told apart by their key shape.

local json = {}

local escape_map = {
	["\\"] = "\\\\",
	["\""] = "\\\"",
	["\b"] = "\\b",
	["\f"] = "\\f",
	["\n"] = "\\n",
	["\r"] = "\\r",
	["\t"] = "\\t",
}

local function escape_char(char)
	if escape_map[char] then
		return escape_map[char]
	elseif char:byte() < 32 then
		return string.format("\\u%04x", char:byte())
	end
	return char
end

local function encode_string(text)
	return "\"" .. text:gsub("[\\\"%c]", escape_char) .. "\""
end

local function is_array(value)
	local count = 0
	local highest = 0
	for key in pairs(value) do
		if type(key) ~= "number" or key < 1 or key ~= math.floor(key) then
			return false
		end
		count = count + 1
		if key > highest then
			highest = key
		end
	end
	return count > 0 and count == highest
end

local function encode_number(value)
	if value ~= value or value == math.huge or value == -math.huge then
		return "0"
	end
	if value == math.floor(value) and math.abs(value) < 1e15 then
		return string.format("%d", value)
	end
	return string.format("%.14g", value)
end

local function encode_value(value, stack)
	local kind = type(value)
	if kind == "nil" then
		return "null"
	elseif kind == "boolean" then
		return value and "true" or "false"
	elseif kind == "number" then
		return encode_number(value)
	elseif kind == "string" then
		return encode_string(value)
	elseif kind == "table" then
		if stack[value] then
			error("json: cannot encode a table that contains itself")
		end
		stack[value] = true
		local parts = {}
		if is_array(value) then
			for i = 1, #value do
				parts[i] = encode_value(value[i], stack)
			end
			stack[value] = nil
			return "[" .. table.concat(parts, ",") .. "]"
		end
		local keys = {}
		for key in pairs(value) do
			if type(key) == "string" or type(key) == "number" then
				table.insert(keys, tostring(key))
			end
		end
		table.sort(keys)
		for _, key in ipairs(keys) do
			local item = value[key]
			if item == nil and type(key) ~= "string" then
				item = value[tonumber(key)]
			end
			if item ~= nil then
				table.insert(parts, encode_string(key) .. ":" .. encode_value(item, stack))
			end
		end
		stack[value] = nil
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return "null"
end

function json.encode(value, pretty)
	if not pretty then
		return encode_value(value, {})
	end
	local compact = encode_value(value, {})
	-- Pretty printing walks the compact string and re-indents it. Strings stay intact.
	local out = {}
	local depth = 0
	local in_string = false
	local escaped = false
	local indent = "  "
	for i = 1, #compact do
		local char = compact:sub(i, i)
		if in_string then
			table.insert(out, char)
			if escaped then
				escaped = false
			elseif char == "\\" then
				escaped = true
			elseif char == "\"" then
				in_string = false
			end
		elseif char == "\"" then
			in_string = true
			table.insert(out, char)
		elseif char == "{" or char == "[" then
			depth = depth + 1
			table.insert(out, char)
			local next_char = compact:sub(i + 1, i + 1)
			if next_char ~= "}" and next_char ~= "]" then
				table.insert(out, "\n" .. string.rep(indent, depth))
			end
		elseif char == "}" or char == "]" then
			depth = depth - 1
			local prev_char = compact:sub(i - 1, i - 1)
			if prev_char ~= "{" and prev_char ~= "[" then
				table.insert(out, "\n" .. string.rep(indent, depth))
			end
			table.insert(out, char)
		elseif char == "," then
			table.insert(out, ",\n" .. string.rep(indent, depth))
		elseif char == ":" then
			table.insert(out, ": ")
		else
			table.insert(out, char)
		end
	end
	return table.concat(out)
end

local function decode_error(text, position, message)
	local line = 1
	local column = 1
	for i = 1, math.min(position, #text) do
		if text:sub(i, i) == "\n" then
			line = line + 1
			column = 1
		else
			column = column + 1
		end
	end
	error(string.format("json: %s at line %d, column %d", message, line, column), 0)
end

local decode_value

local function skip_space(text, position)
	local _, last = text:find("^[ \n\r\t]*", position)
	return last + 1
end

local function decode_string(text, position)
	position = position + 1
	local parts = {}
	local start = position
	while true do
		local char = text:sub(position, position)
		if char == "" then
			decode_error(text, position, "unfinished string")
		elseif char == "\"" then
			table.insert(parts, text:sub(start, position - 1))
			return table.concat(parts), position + 1
		elseif char == "\\" then
			table.insert(parts, text:sub(start, position - 1))
			local code = text:sub(position + 1, position + 1)
			if code == "n" then
				table.insert(parts, "\n")
				position = position + 2
			elseif code == "t" then
				table.insert(parts, "\t")
				position = position + 2
			elseif code == "r" then
				table.insert(parts, "\r")
				position = position + 2
			elseif code == "b" then
				table.insert(parts, "\b")
				position = position + 2
			elseif code == "f" then
				table.insert(parts, "\f")
				position = position + 2
			elseif code == "/" or code == "\\" or code == "\"" then
				table.insert(parts, code)
				position = position + 2
			elseif code == "u" then
				local hex = text:sub(position + 2, position + 5)
				local number = tonumber(hex, 16)
				if not number then
					decode_error(text, position, "bad unicode escape")
				end
				position = position + 6
				if number >= 0xD800 and number <= 0xDBFF then
					local low_hex = text:match("^\\u(%x%x%x%x)", position)
					local low = low_hex and tonumber(low_hex, 16) or nil
					if low and low >= 0xDC00 and low <= 0xDFFF then
						number = 0x10000 + (number - 0xD800) * 0x400 + (low - 0xDC00)
						position = position + 6
					end
				end
				if number < 128 then
					table.insert(parts, string.char(number))
				elseif number < 2048 then
					table.insert(parts, string.char(192 + math.floor(number / 64), 128 + number % 64))
				elseif number < 65536 then
					table.insert(parts, string.char(224 + math.floor(number / 4096), 128 + math.floor(number / 64) % 64, 128 + number % 64))
				else
					table.insert(parts, string.char(
						240 + math.floor(number / 262144),
						128 + math.floor(number / 4096) % 64,
						128 + math.floor(number / 64) % 64,
						128 + number % 64))
				end
			else
				decode_error(text, position, "bad escape code")
			end
			start = position
		else
			position = position + 1
		end
	end
end

local function decode_number(text, position)
	local pattern = "^-?%d+%.?%d*[eE]?[+-]?%d*"
	local found = text:match(pattern, position)
	if not found or found == "" or found == "-" then
		decode_error(text, position, "bad number")
	end
	local value = tonumber(found)
	if not value then
		decode_error(text, position, "bad number")
	end
	return value, position + #found
end

local function decode_array(text, position)
	position = position + 1
	local result = {}
	position = skip_space(text, position)
	if text:sub(position, position) == "]" then
		return result, position + 1
	end
	while true do
		local value
		value, position = decode_value(text, position)
		table.insert(result, value)
		position = skip_space(text, position)
		local char = text:sub(position, position)
		if char == "]" then
			return result, position + 1
		elseif char == "," then
			position = skip_space(text, position + 1)
		else
			decode_error(text, position, "expected ',' or ']'")
		end
	end
end

local function decode_object(text, position)
	position = position + 1
	local result = {}
	position = skip_space(text, position)
	if text:sub(position, position) == "}" then
		return result, position + 1
	end
	while true do
		if text:sub(position, position) ~= "\"" then
			decode_error(text, position, "expected a string key")
		end
		local key
		key, position = decode_string(text, position)
		position = skip_space(text, position)
		if text:sub(position, position) ~= ":" then
			decode_error(text, position, "expected ':'")
		end
		position = skip_space(text, position + 1)
		local value
		value, position = decode_value(text, position)
		result[key] = value
		position = skip_space(text, position)
		local char = text:sub(position, position)
		if char == "}" then
			return result, position + 1
		elseif char == "," then
			position = skip_space(text, position + 1)
		else
			decode_error(text, position, "expected ',' or '}'")
		end
	end
end

decode_value = function(text, position)
	position = skip_space(text, position)
	local char = text:sub(position, position)
	if char == "\"" then
		return decode_string(text, position)
	elseif char == "{" then
		return decode_object(text, position)
	elseif char == "[" then
		return decode_array(text, position)
	elseif char == "-" or (char >= "0" and char <= "9") then
		return decode_number(text, position)
	elseif text:sub(position, position + 3) == "true" then
		return true, position + 4
	elseif text:sub(position, position + 4) == "false" then
		return false, position + 5
	elseif text:sub(position, position + 3) == "null" then
		return nil, position + 4
	elseif char == "" then
		decode_error(text, position, "unexpected end of input")
	end
	decode_error(text, position, "unexpected character '" .. char .. "'")
end

function json.decode(text)
	if type(text) ~= "string" then
		return nil, "json: input is not a string"
	end
	local ok, value, position = pcall(function()
		local first, last = decode_value(text, 1)
		last = skip_space(text, last)
		if last <= #text then
			decode_error(text, last, "extra text after the value")
		end
		return first, last
	end)
	if not ok then
		return nil, value
	end
	return value
end

return json
