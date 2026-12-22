-- Shared pieces for every menu scene: backdrops, headers, footers, badges and
-- small drawing helpers so each screen stays short and readable.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Backdrop = require("core.backdrop")
local Worlds = require("core.worlds")
local Save = require("core.save")

local Common = {}

Common.W = settings.WINDOW_WIDTH
Common.H = settings.WINDOW_HEIGHT

function Common.theme_for(key)
	for _, world in ipairs(Worlds.list) do
		if world.theme.key == key or world.key == key then
			return world.theme
		end
	end
	return Worlds.list[1].theme
end

-- Draw the animated world backdrop and a soft dark veil for readable text.
function Common.backdrop(app, theme_key, veil)
	local theme = Common.theme_for(theme_key)
	Backdrop.draw_sky(theme, (app.time or 0) * 26, 0, app.time or 0)
	Backdrop.draw_fog(theme, (app.time or 0) * 26, app.time or 0)
	if veil ~= false then
		love.graphics.setColor(0.03, 0.04, 0.08, veil or 0.55)
		love.graphics.rectangle("fill", 0, 0, Common.W, Common.H)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Common.header(title, subtitle, accent)
	accent = accent or UI.colors.gold
	love.graphics.setColor(0.04, 0.055, 0.10, 0.86)
	love.graphics.rectangle("fill", 0, 0, Common.W, 88)
	love.graphics.setColor(accent[1], accent[2], accent[3], 0.9)
	love.graphics.rectangle("fill", 0, 86, Common.W, 3)
	UI.print(title, 36, 16, 30, UI.colors.cream)
	if subtitle then
		UI.print(subtitle, 38, 54, 15, UI.colors.muted, "left", Common.W - 120)
	end
	local profile = Save.get_profile()
	if profile then
		-- slot badge on the right of the header
		local name = profile.name or "Captain"
		UI.print("Slot " .. tostring(Save.active) .. " · " .. name, Common.W - 30, 22, 15, UI.colors.teal, "right")
		local done = 0
		for _, record in pairs(profile.levels or {}) do
			if record.completed then
				done = done + 1
			end
		end
		UI.print(done .. " / " .. #require("core.leveldata").level_order .. " levels", Common.W - 30, 46, 14, UI.colors.muted, "right")
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Common.footer(hints)
	love.graphics.setColor(0.04, 0.055, 0.10, 0.82)
	love.graphics.rectangle("fill", 0, Common.H - 40, Common.W, 40)
	if hints then
		UI.hints(hints, Common.W - 24, Common.H - 30, "right")
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- A small card with a title, a big value and a caption.
function Common.stat_card(x, y, w, h, label, value, color)
	UI.panel(x, y, w, h, {color = UI.colors.panel_light, radius = 10})
	UI.print(label, x + 14, y + 10, 13, UI.colors.muted)
	UI.print(value, x + 14, y + 30, 22, color or UI.colors.cream)
end

-- Three small rating stars.
function Common.rating(x, y, stars, max_stars, size)
	max_stars = max_stars or 3
	for i = 1, max_stars do
		UI.star(x + (i - 1) * (size * 2.3), y, size, i <= (stars or 0) and UI.colors.gold or UI.colors.muted, i <= (stars or 0))
	end
end

-- Draw a player frame centered at (cx, cy) scaled to height h.
function Common.draw_player_frame(frames, cx, feet_y, scale, facing_left)
	scale = scale or 1
	if not frames or not frames[1] then
		return
	end
	local image = frames[1]
	love.graphics.setColor(1, 1, 1, 1)
	if facing_left then
		love.graphics.draw(image, cx, feet_y - 66 * scale, 0, -scale, scale, 50, 66)
	else
		love.graphics.draw(image, cx, feet_y - 66 * scale, 0, scale, scale, 50, 66)
	end
end

function Common.panel_title(x, y, text, color)
	UI.print(text, x, y, 20, color or UI.colors.gold)
end

-- Truncate text to fit a width in the given font size.
function Common.fit_text(text, size, width)
	local font = UI.font(size)
	text = tostring(text or "")
	if font:getWidth(text) <= width then
		return text
	end
	while #text > 1 and font:getWidth(text .. "...") > width do
		text = text:sub(1, -2)
	end
	return text .. "..."
end

return Common
