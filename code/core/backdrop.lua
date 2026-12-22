-- Painted backdrops for every world: sky gradients, suns, stars, parallax
-- silhouettes (islands, caves, marsh trees, ice peaks, volcanoes, towers)
-- and the shimmering sea line.

local Backdrop = {}

local WIDTH = 1280
local HEIGHT = 720

local function set(color, alpha)
	love.graphics.setColor(color[1], color[2], color[3], alpha or color[4] or 1)
end

local function mix(a, b, t)
	return {
		a[1] + (b[1] - a[1]) * t,
		a[2] + (b[2] - a[2]) * t,
		a[3] + (b[3] - a[3]) * t,
	}
end

local function draw_gradient(top, bottom, bands)
	bands = bands or 28
	local band_h = HEIGHT / bands
	for i = 0, bands - 1 do
		local t = i / (bands - 1)
		local color = mix(top, bottom, t)
		love.graphics.setColor(color[1], color[2], color[3], 1)
		love.graphics.rectangle("fill", 0, i * band_h, WIDTH, band_h + 1)
	end
end

local function draw_sun(theme, time, x, y)
	local glow = theme.glow
	local pulse = 1 + math.sin(time * 0.8) * 0.04
	for i = 4, 1, -1 do
		local r = (46 + i * 22) * pulse
		love.graphics.setColor(glow[1], glow[2], glow[3], 0.07 + (4 - i) * 0.035)
		love.graphics.circle("fill", x, y, r)
	end
	love.graphics.setColor(math.min(1, glow[1] + 0.15), math.min(1, glow[2] + 0.15), math.min(1, glow[3] + 0.15), 0.95)
	love.graphics.circle("fill", x, y, 44 * pulse)
	love.graphics.setColor(1, 1, 1, 0.25)
	love.graphics.circle("fill", x - 10, y - 10, 20)
end

local function draw_stars(theme, offset)
	love.graphics.setColor(1, 1, 1, 0.85)
	for i = 1, 46 do
		local x = (i * 197.3 - offset * 0.05) % WIDTH
		if x < 0 then x = x + WIDTH end
		local y = (i * 91.7) % 330
		local twinkle = 0.4 + 0.6 * math.abs(math.sin(i * 1.7 + offset * 0.002))
		love.graphics.setColor(1, 1, 1, 0.5 + twinkle * 0.45)
		local size = (i % 5 == 0) and 2.2 or 1.4
		love.graphics.circle("fill", x, y, size)
	end
end

local function draw_islands(theme, offset, horizon)
	local far = {theme.sea[1] * 0.72, theme.sea[2] * 0.75, theme.sea[3] * 0.8}
	local near = {theme.sea[1] * 0.55, theme.sea[2] * 0.6, theme.sea[3] * 0.68}
	local shift = offset * 0.16
	for i = -1, 5 do
		local bx = i * 420 - (shift % 420)
		love.graphics.setColor(far[1], far[2], far[3], 0.75)
		love.graphics.ellipse("fill", bx + 150, horizon + 4, 190, 58)
		love.graphics.ellipse("fill", bx + 300, horizon + 8, 120, 38)
		love.graphics.setColor(near[1], near[2], near[3], 0.85)
		love.graphics.ellipse("fill", bx + 60, horizon + 14, 130, 40)
	end
	-- palm silhouettes on the far islands
	love.graphics.setColor(near[1], near[2], near[3], 0.9)
	for i = 0, 5 do
		local px = i * 420 + 130 - (shift % 420)
		love.graphics.setLineWidth(4)
		love.graphics.line(px, horizon - 20, px + 8, horizon - 82)
		for _, angle in ipairs({-0.9, -0.4, 0.1, 0.6}) do
			love.graphics.line(px + 8, horizon - 82, px + 8 + math.cos(angle) * 36, horizon - 82 + math.sin(angle) * 24 + 6)
		end
	end
	love.graphics.setLineWidth(1)
end

local function draw_cave(theme, offset, horizon, time)
	local dark = {theme.sky_top[1] * 0.6, theme.sky_top[2] * 0.7, theme.sky_top[3] * 0.8}
	local mid = {theme.sky_bottom[1] * 0.55, theme.sky_bottom[2] * 0.65, theme.sky_bottom[3] * 0.75}
	local shift = offset * 0.22
	for i = -1, 8 do
		local bx = i * 220 - (shift % 220)
		local h = 80 + ((i * 53) % 150 + 150) % 150
		love.graphics.setColor(dark[1], dark[2], dark[3], 0.85)
		love.graphics.polygon("fill", bx, 0, bx + 70, 0, bx + 35, h)
		love.graphics.polygon("fill", bx + 110, 0, bx + 160, 0, bx + 135, h * 0.7)
	end
	for i = -1, 7 do
		local bx = i * 260 - ((shift * 0.7) % 260)
		local h = 70 + ((i * 37) % 110 + 110) % 110
		love.graphics.setColor(mid[1], mid[2], mid[3], 0.8)
		love.graphics.polygon("fill", bx, horizon + 80, bx + 90, horizon + 80, bx + 45, horizon + 80 - h)
	end
	-- glowing crystals
	for i = 1, 12 do
		local cx = (i * 149 - shift * 1.6) % (WIDTH + 160) - 80
		local cy = 120 + (i * 71) % 300
		local pulse = 0.35 + 0.25 * math.sin(time * 1.4 + i)
		local glow = theme.glow
		love.graphics.setColor(glow[1], glow[2], glow[3], pulse * 0.35)
		love.graphics.circle("fill", cx, cy, 26)
		love.graphics.setColor(glow[1], glow[2], glow[3], pulse + 0.25)
		love.graphics.polygon("fill", cx, cy - 16, cx + 8, cy, cx, cy + 14, cx - 8, cy)
	end
end

local function draw_marsh(theme, offset, horizon, time)
	local far = {theme.sea[1] * 0.7, theme.sea[2] * 0.78, theme.sea[3] * 0.72}
	local near = {theme.sea[1] * 0.48, theme.sea[2] * 0.58, theme.sea[3] * 0.5}
	local shift = offset * 0.18
	for layer = 1, 2 do
		local color = layer == 1 and far or near
		local speed = layer == 1 and 1 or 1.5
		local spacing = layer == 1 and 230 or 310
		local s = offset * 0.16 * speed
		for i = -1, 7 do
			local bx = i * spacing - (s % spacing)
			local ground = horizon + (layer == 1 and 2 or 22)
			love.graphics.setColor(color[1], color[2], color[3], layer == 1 and 0.8 or 0.95)
			love.graphics.rectangle("fill", bx - 26, ground - 26, 52, 26, 14, 14)
			-- crooked trunk
			love.graphics.setLineWidth(layer == 1 and 7 or 11)
			local lean = math.sin(i * 2.3) * 16
			love.graphics.line(bx, ground - 20, bx + lean * 0.4, ground - 96, bx + lean, ground - 168)
			love.graphics.setLineWidth(layer == 1 and 4 or 6)
			love.graphics.line(bx + lean * 0.4, ground - 96, bx + lean - 44, ground - 128)
			love.graphics.line(bx + lean * 0.5, ground - 112, bx + lean + 42, ground - 146)
			-- hanging moss
			love.graphics.setColor(color[1] * 1.15, color[2] * 1.2, color[3] * 1.05, 0.6)
			love.graphics.rectangle("fill", bx + lean - 56, ground - 132, 36, 34, 10, 10)
			love.graphics.rectangle("fill", bx + lean + 16, ground - 150, 40, 40, 12, 12)
			love.graphics.rectangle("fill", bx + lean - 12, ground - 176, 34, 34, 10, 10)
		end
	end
	love.graphics.setLineWidth(1)
	-- fireflies
	for i = 1, 16 do
		local fx = (i * 173 + math.sin(time * 0.7 + i) * 60 - offset * 0.3) % WIDTH
		local fy = 200 + (i * 97) % 340 + math.cos(time * 0.9 + i * 2) * 24
		local glow = theme.glow
		love.graphics.setColor(glow[1], glow[2], glow[3], 0.25 + 0.25 * math.sin(time * 2 + i))
		love.graphics.circle("fill", fx, fy, 8)
		love.graphics.setColor(glow[1], glow[2], glow[3], 0.9)
		love.graphics.circle("fill", fx, fy, 2.5)
	end
end

local function draw_peaks(theme, offset, horizon)
	local far = {0.62, 0.78, 0.92}
	local mid = {0.45, 0.64, 0.84}
	local shift = offset * 0.14
	for layer = 1, 2 do
		local color = layer == 1 and far or mid
		local spacing = layer == 1 and 360 or 280
		local base = horizon + (layer == 1 and 10 or 40)
		local height = layer == 1 and 260 or 190
		local s = shift * (layer == 1 and 1 or 1.6)
		for i = -1, 6 do
			local bx = i * spacing - (s % spacing)
			love.graphics.setColor(color[1], color[2], color[3], layer == 1 and 0.75 or 0.9)
			love.graphics.polygon("fill", bx, base, bx + spacing * 0.5, base - height, bx + spacing, base)
			-- snow cap
			love.graphics.setColor(0.96, 0.99, 1.0, 0.9)
			local peak_x, peak_y = bx + spacing * 0.5, base - height
			love.graphics.polygon("fill",
				peak_x, peak_y,
				peak_x + height * 0.16, peak_y + height * 0.24,
				peak_x + height * 0.07, peak_y + height * 0.2,
				peak_x, peak_y + height * 0.3,
				peak_x - height * 0.08, peak_y + height * 0.22,
				peak_x - height * 0.16, peak_y + height * 0.26)
		end
	end
end

local function draw_volcano(theme, offset, horizon, time)
	local far = {0.22, 0.07, 0.08}
	local near = {0.12, 0.04, 0.05}
	for layer = 1, 2 do
		local color = layer == 1 and far or near
		local spacing = layer == 1 and 520 or 420
		local s = offset * (layer == 1 and 0.12 or 0.2)
		for i = -1, 5 do
			local bx = i * spacing - (s % spacing)
			local base = horizon + 30
			local width = layer == 1 and 300 or 360
			local height = layer == 1 and 240 or 200
			love.graphics.setColor(color[1], color[2], color[3], 0.95)
			love.graphics.polygon("fill", bx, base, bx + width * 0.38, base - height, bx + width * 0.62, base - height, bx + width, base)
			-- crater glow
			local glow = theme.glow
			local pulse = 0.6 + 0.3 * math.sin(time * 1.5 + i)
			love.graphics.setColor(glow[1], glow[2], glow[3], 0.5 * pulse)
			love.graphics.ellipse("fill", bx + width * 0.5, base - height, 64, 22)
			love.graphics.setColor(1.0, 0.72, 0.3, 0.85)
			love.graphics.ellipse("fill", bx + width * 0.5, base - height, 38, 10)
			-- lava streaks
			love.graphics.setColor(glow[1], 0.35, 0.08, 0.65)
			love.graphics.setLineWidth(5)
			love.graphics.line(bx + width * 0.5, base - height + 4, bx + width * 0.42, base - height * 0.55, bx + width * 0.5, base - height * 0.18)
			love.graphics.line(bx + width * 0.54, base - height + 4, bx + width * 0.62, base - height * 0.5, bx + width * 0.58, base - height * 0.25)
			love.graphics.setLineWidth(1)
		end
	end
end

local function draw_towers(theme, offset, horizon, time)
	local far = {0.14, 0.12, 0.34}
	local near = {0.09, 0.08, 0.24}
	for layer = 1, 2 do
		local color = layer == 1 and far or near
		local spacing = layer == 1 and 260 or 220
		local s = offset * (layer == 1 and 0.14 or 0.22)
		for i = -1, 8 do
			local bx = i * spacing - (s % spacing)
			local w = layer == 1 and 64 or 78
			local h = (layer == 1 and 170 or 130) + ((i * 41) % 80)
			local base = horizon + 40
			love.graphics.setColor(color[1], color[2], color[3], 0.95)
			love.graphics.rectangle("fill", bx, base - h, w, h)
			-- roof
			love.graphics.polygon("fill", bx - 10, base - h, bx + w / 2, base - h - 56, bx + w + 10, base - h)
			-- battlements
			for k = 0, 2 do
				love.graphics.rectangle("fill", bx + k * (w / 3), base - h - 10, w / 5, 12)
			end
			-- windows
			local lit = ((i + layer) % 3 == 0)
			for row = 0, 2 do
				local wy = base - h + 26 + row * 38
				if wy < base - 10 then
					love.graphics.setColor(1.0, 0.85, 0.45, lit and (0.6 + 0.3 * math.sin(time * 2 + i + row)) or 0.16)
					love.graphics.rectangle("fill", bx + w / 2 - 6, wy, 12, 18, 6, 6)
					love.graphics.setColor(color[1], color[2], color[3], 0.95)
				end
			end
		end
	end
end

-- Draw the whole sky and far background for a theme.
function Backdrop.draw_sky(theme, cam_x, cam_y, time)
	local horizon = HEIGHT * 0.62 - (cam_y or 0) * 0.06
	draw_gradient(theme.sky_top, theme.sky_bottom)
	if theme.bg == "cave" then
		draw_stars(theme, cam_x or 0)
	end
	if theme.bg == "citadel" or theme.bg == "volcano" then
		draw_stars(theme, (cam_x or 0) * 0.3)
	end
	local sun_x = WIDTH * 0.78 - (cam_x or 0) * 0.03
	local sun_y = 150 - (cam_y or 0) * 0.03
	draw_sun(theme, time, sun_x, sun_y)

	local offset = cam_x or 0
	local bg = theme.bg or "islands"
	if bg == "islands" then
		draw_islands(theme, offset, horizon)
	elseif bg == "cave" then
		draw_cave(theme, offset, horizon, time)
	elseif bg == "marsh" then
		draw_marsh(theme, offset, horizon, time)
	elseif bg == "peaks" then
		draw_peaks(theme, offset, horizon)
	elseif bg == "volcano" then
		draw_volcano(theme, offset, horizon, time)
	elseif bg == "towers" then
		draw_towers(theme, offset, horizon, time)
	end

	-- The sea or floor haze below the horizon.
	if bg ~= "marsh" and bg ~= "cave" then
		local sea_top = horizon + 36
		if sea_top < HEIGHT then
			local sea = theme.sea
			love.graphics.setColor(sea[1], sea[2], sea[3], 0.92)
			love.graphics.rectangle("fill", 0, sea_top, WIDTH, HEIGHT - sea_top + 4)
			love.graphics.setColor(theme.horizon[1], theme.horizon[2], theme.horizon[3], 0.85)
			love.graphics.rectangle("fill", 0, sea_top, WIDTH, 3)
			for i = 0, 5 do
				local wy = sea_top + 22 + i * 24
				local wave_offset = math.sin(time * 0.9 + i * 1.3) * 18 - (offset * (0.06 + i * 0.015)) % 140
				love.graphics.setColor(1, 1, 1, 0.07)
				for k = 0, 9 do
					local wx = k * 150 + wave_offset + (i % 2) * 70
					love.graphics.rectangle("fill", wx, wy, 62, 3, 2, 2)
				end
			end
		end
	end
	if bg == "marsh" or bg == "cave" or bg == "volcano" then
		-- low mist band
		love.graphics.setColor(theme.sea[1], theme.sea[2], theme.sea[3], 0.85)
		love.graphics.rectangle("fill", 0, horizon + 40, WIDTH, HEIGHT - horizon)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- A soft fog layer drawn after the sky but before the level.
function Backdrop.draw_fog(theme, cam_x, time)
	if not theme.fog or theme.fog <= 0 then
		return
	end
	local glow = theme.glow
	for i = 0, 2 do
		local x = ((time * (9 + i * 5) + i * 430) % (WIDTH + 700)) - 350 - (cam_x or 0) * 0.05
		love.graphics.setColor(glow[1], glow[2], glow[3], theme.fog * (0.7 + 0.3 * math.sin(time * 0.4 + i)))
		love.graphics.ellipse("fill", x, 470 + i * 60, 460, 64)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

-- Foreground haze above everything in the world layer.
function Backdrop.draw_front(theme, cam_x, cam_y, time)
	if theme.key == "volcano" then
		-- heat glow from below
		local glow = theme.glow
		for i = 0, 4 do
			local alpha = 0.05 + 0.03 * math.sin(time * 1.6 + i)
			love.graphics.setColor(glow[1], glow[2] * 0.5, glow[3] * 0.2, alpha)
			love.graphics.rectangle("fill", 0, HEIGHT - 60 - i * 40, WIDTH, 60 + i * 40)
		end
	elseif theme.key == "citadel" then
		-- occasional distant lightning flash
		local cycle = time % 9
		if cycle < 0.16 then
			local a = (1 - cycle / 0.16) * 0.22
			love.graphics.setColor(0.85, 0.85, 1, a)
			love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
		end
	elseif theme.key == "ice" then
		-- sparkle that glints across the snow
		for i = 1, 10 do
			local sx = (i * 151 + time * 14) % WIDTH
			local sy = (i * 67) % HEIGHT
			local a = math.max(0, math.sin(time * 1.5 + i)) * 0.25
			love.graphics.setColor(1, 1, 1, a)
			love.graphics.rectangle("fill", sx - 7, sy, 14, 2)
			love.graphics.rectangle("fill", sx - 1, sy - 6, 2, 14)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Backdrop
