-- Shareable level codes. A level snapshot is turned into JSON, then into
-- base64 text with a short checksum, so it can be copied to the clipboard
-- and pasted into another copy of the game.

local json = require("core.json")

local LevelCode = {}

LevelCode.PREFIX = "PM1"
local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function to_base64(text)
	local out = {}
	local length = #text
	local i = 1
	while i <= length do
		local a = text:byte(i) or 0
		local b = text:byte(i + 1)
		local c = text:byte(i + 2)
		local n = a * 65536 + (b or 0) * 256 + (c or 0)
		local c1 = math.floor(n / 262144) % 64
		local c2 = math.floor(n / 4096) % 64
		local c3 = math.floor(n / 64) % 64
		local c4 = n % 64
		out[#out + 1] = alphabet:sub(c1 + 1, c1 + 1)
		out[#out + 1] = alphabet:sub(c2 + 1, c2 + 1)
		out[#out + 1] = b and alphabet:sub(c3 + 1, c3 + 1) or "="
		out[#out + 1] = c and alphabet:sub(c4 + 1, c4 + 1) or "="
		i = i + 3
	end
	return table.concat(out)
end

local function from_base64(text)
	local lookup = {}
	for i = 1, #alphabet do
		lookup[alphabet:sub(i, i)] = i - 1
	end
	text = text:gsub("[^%w%+/=]", "")
	local out = {}
	local i = 1
	while i <= #text do
		local c1 = lookup[text:sub(i, i)]
		local c2 = lookup[text:sub(i + 1, i + 1)]
		if not c1 or not c2 then
			break
		end
		local c3_char = text:sub(i + 2, i + 2)
		local c4_char = text:sub(i + 3, i + 3)
		local c3 = lookup[c3_char]
		local c4 = lookup[c4_char]
		local n = c1 * 262144 + c2 * 4096 + (c3 or 0) * 64 + (c4 or 0)
		out[#out + 1] = string.char(math.floor(n / 65536) % 256)
		if c3 then
			out[#out + 1] = string.char(math.floor(n / 256) % 256)
		end
		if c4 then
			out[#out + 1] = string.char(n % 256)
		end
		i = i + 4
	end
	return table.concat(out)
end

local function checksum(text)
	local hash = 7
	for i = 1, #text do
		hash = (hash * 31 + text:byte(i)) % 65521
	end
	return string.format("%04x", hash)
end

function LevelCode.encode(snapshot)
	local payload = json.encode(snapshot)
	local body = to_base64(payload)
	local full = body .. "." .. checksum(payload)
	return LevelCode.PREFIX .. ":" .. full
end

function LevelCode.decode(code)
	if type(code) ~= "string" then
		return nil, "No code given"
	end
	code = code:gsub("%s+", "")
	local prefix, rest = code:match("^([%w]+):(.+)$")
	if prefix ~= LevelCode.PREFIX then
		return nil, "This is not a PirateMaker level code"
	end
	local body, sum = rest:match("^([%w%+/=]+)%.(%x%x%x%x)$")
	if not body then
		return nil, "The level code is damaged"
	end
	local payload = from_base64(body)
	if checksum(payload) ~= sum then
		return nil, "The level code failed its checksum"
	end
	local data = json.decode(payload)
	if type(data) ~= "table" then
		return nil, "The level code holds no level data"
	end
	return data
end

function LevelCode.copy(snapshot)
	local code = LevelCode.encode(snapshot)
	if love.system and love.system.setClipboardText then
		love.system.setClipboardText(code)
	end
	return code
end

function LevelCode.paste()
	if love.system and love.system.getClipboardText then
		local text = love.system.getClipboardText()
		if text and #text > 0 then
			return LevelCode.decode(text)
		end
	end
	return nil, "The clipboard is empty"
end

return LevelCode
