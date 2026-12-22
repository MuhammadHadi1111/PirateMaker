-- World map: pick one of the six worlds and one of its six levels.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Worlds = require("core.worlds")
local LevelData = require("core.leveldata")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local WorldMap = {}
WorldMap.__index = WorldMap

function WorldMap.new(app)
	local self = setmetatable({}, WorldMap)
	self.app = app
	self.time = 0
	local profile = Save.get_profile()
	self.world_index = Worlds.highest_unlocked_world(profile)
	self.level_index = 1
	-- Start on the first unfinished level of the chosen world.
	local levels = LevelData.for_world(Worlds.list[self.world_index].id)
	for i, def in ipairs(levels) do
		local record = profile and profile.levels[def.id]
		if not record or not record.completed then
			self.level_index = i
			break
		end
	end
	if self.world_index >= #Worlds.list then
		for i = 1, 6 do
			local def = levels[i]
			local record = profile and profile.levels[def.id]
			if not record or not record.completed then
				self.level_index = i
				break
			end
		end
	end
	Audio.play_music("map")
	return self
end

function WorldMap:world()
	return Worlds.list[self.world_index]
end

function WorldMap:levels()
	return LevelData.for_world(self:world().id)
end

function WorldMap:selected_def()
	return self:levels()[self.level_index]
end

function WorldMap:can_play()
	local profile = Save.get_profile()
	local def = self:selected_def()
	return def ~= nil and Worlds.is_level_unlocked(profile, def.id)
end

function WorldMap:play()
	local def = self:selected_def()
	if not def then
		return
	end
	if not self:can_play() then
		Audio.play("error")
		UI.toast("Clear the level before it to open this one.", {kind = "warn", duration = 2.2})
		return
	end
	Audio.play("select")
	self.app:go("play", {level_id = def.id, mode = "story"})
end

function WorldMap:node_position(i)
	local area = {x = 70, y = 120, w = 760, h = H - 180}
	local world = Worlds.list[i]
	return area.x + world.map_x * area.w, area.y + world.map_y * area.h
end

function WorldMap:update(dt)
	self.time = self.time + dt
	local profile = Save.get_profile()
	if Input.pressed("up") then
		self.world_index = (self.world_index - 2) % #Worlds.list + 1
		self.level_index = math.min(self.level_index, #LevelData.for_world(Worlds.list[self.world_index].id))
		Audio.play("move")
	elseif Input.pressed("down") then
		self.world_index = self.world_index % #Worlds.list + 1
		self.level_index = math.min(self.level_index, #LevelData.for_world(Worlds.list[self.world_index].id))
		Audio.play("move")
	elseif Input.pressed("left") then
		self.level_index = (self.level_index - 2) % 6 + 1
		Audio.play("move")
	elseif Input.pressed("right") then
		self.level_index = self.level_index % 6 + 1
		Audio.play("move")
	elseif Input.pressed("confirm") or Input.raw_pressed("return") then
		self:play()
	elseif Input.pressed("back") then
		Audio.play("back")
		self.app:go("title")
	end
	if Input.raw_pressed("l") then
		self.app:go("levelselect")
	end
end

function WorldMap:draw_map()
	local area = {x = 44, y = 104, w = 812, h = H - 150}
	UI.panel(area.x, area.y, area.w, area.h, {color = {0.05, 0.11, 0.2, 0.9}, border = UI.colors.border, gradient = true})
	-- stylised sea chart: waves and a dotted route
	for row = 0, 7 do
		for col = 0, 12 do
			local wx = area.x + 40 + col * 60 + (row % 2) * 30
			local wy = area.y + 48 + row * 66
			local bob = math.sin(self.time * 1.2 + col * 0.7 + row) * 4
			love.graphics.setColor(0.45, 0.68, 0.9, 0.12)
			love.graphics.rectangle("fill", wx, wy + bob, 34, 4, 2, 2)
		end
	end
	-- dotted route between worlds
	local profile = Save.get_profile()
	for i = 1, #Worlds.list - 1 do
		local x1, y1 = self:node_position(i)
		local x2, y2 = self:node_position(i + 1)
		local unlocked = Worlds.is_world_unlocked(profile, i + 1)
		for step = 1, 14 do
			if step % 2 == 0 then
				local t = step / 15
				local px, py = support.lerp(x1, x2, t), support.lerp(y1, y2, t) + math.sin(t * math.pi) * -26
				love.graphics.setColor(unlocked and 0.98 or 0.5, unlocked and 0.84 or 0.55, unlocked and 0.45 or 0.62, unlocked and 0.8 or 0.35)
				love.graphics.circle("fill", px, py, 4)
			end
		end
	end
	for i, world in ipairs(Worlds.list) do
		local x, y = self:node_position(i)
		local unlocked = Worlds.is_world_unlocked(profile, i)
		local selected = i == self.world_index
		local progress = Worlds.world_progress(profile, i)
		local accent = world.accent
		if selected then
			local pulse = 0.5 + 0.5 * math.sin(self.time * 4)
			love.graphics.setColor(accent[1], accent[2], accent[3], 0.25 + pulse * 0.15)
			love.graphics.circle("fill", x, y, 62 + pulse * 6)
		end
		love.graphics.setColor(0.04, 0.06, 0.11, 0.95)
		love.graphics.circle("fill", x, y, 46)
		love.graphics.setColor(unlocked and accent[1] or 0.4, unlocked and accent[2] or 0.42, unlocked and accent[3] or 0.5, 1)
		love.graphics.setLineWidth(selected and 5 or 3)
		love.graphics.circle("line", x, y, 46)
		love.graphics.setLineWidth(1)
		if unlocked then
			UI.print(tostring(i), x, y - 26, 34, UI.colors.cream, "center")
			-- progress ring
			local frac = progress.total > 0 and progress.completed / progress.total or 0
			love.graphics.setColor(accent[1], accent[2], accent[3], 0.9)
			love.graphics.setLineWidth(5)
			love.graphics.arc("line", "open", x, y, 54, -math.pi / 2, -math.pi / 2 + math.pi * 2 * frac)
			love.graphics.setLineWidth(1)
		else
			UI.print("LOCK", x, y - 9, 15, {0.55, 0.6, 0.7, 1}, "center")
		end
		UI.print(world.name, x, y + 52, 15, unlocked and UI.colors.cream or UI.colors.muted, "center")
		UI.print(progress.completed .. "/" .. progress.total .. "  ★" .. progress.stars, x, y + 72, 13, UI.colors.muted, "center")
	end
end

function WorldMap:draw_panel()
	local profile = Save.get_profile()
	local world = self:world()
	local panel = {x = 880, y = 104, w = W - 880 - 36, h = H - 150}
	UI.panel(panel.x, panel.y, panel.w, panel.h, {gradient = true, border = {world.accent[1], world.accent[2], world.accent[3], 0.8}})
	local x, y = panel.x + 24, panel.y + 20
	UI.print("WORLD " .. world.id, x, y, 14, world.accent)
	UI.print(world.name, x, y + 18, 30, UI.colors.cream)
	UI.print(world.subtitle, x, y + 58, 15, UI.colors.teal)
	UI.print(world.blurb, x, y + 88, 15, UI.colors.muted, "left", panel.w - 48)
	UI.print("Boss: " .. world.boss_name, x, y + 162, 15, UI.colors.orange)
	local unlocked_world = Worlds.is_world_unlocked(profile, world.id)
	if not unlocked_world then
		UI.print("Defeat the previous world's boss to open this world.", x, y + 190, 15, UI.colors.red, "left", panel.w - 48)
	end
	local progress = Worlds.world_progress(profile, world.id)
	UI.print("Progress", x, y + 220, 14, UI.colors.muted)
	UI.bar(x + 86, y + 226, panel.w - 130, 12, progress.percent, world.accent)
	local levels = self:levels()
	local grid_y = y + 262
	for i, def in ipairs(levels) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local cw, ch = (panel.w - 56) / 2, 78
		local cx = panel.x + 22 + col * (cw + 12)
		local cy = grid_y + row * (ch + 10)
		local unlocked = Worlds.is_level_unlocked(profile, def.id)
		local selected = i == self.level_index
		local record = profile and profile.levels[def.id]
		UI.panel(cx, cy, cw, ch, {
			color = selected and {0.20, 0.26, 0.38, 0.96} or UI.colors.panel_dark,
			border = selected and UI.colors.gold or UI.colors.border,
			border_width = selected and 3 or 1,
			radius = 8,
			shadow = false,
		})
		local label = def.id .. "  " .. def.name
		UI.print(Common.fit_text(label, 15, cw - 20), cx + 10, cy + 8, 15, unlocked and UI.colors.cream or UI.colors.muted)
		if def.boss then
			UI.print("BOSS", cx + cw - 10, cy + 8, 12, UI.colors.red, "right")
		end
		if record and record.completed then
			Common.rating(cx + 20, cy + 42, record.stars or 0, 3, 9)
			UI.print(support.format_time(record.best_time or 0), cx + cw - 10, cy + 34, 13, UI.colors.muted, "right")
		elseif unlocked then
			UI.print("Not cleared", cx + 10, cy + 36, 13, UI.colors.muted)
		else
			UI.print("Locked", cx + 10, cy + 36, 13, UI.colors.muted)
		end
	end
	-- total stars for the world and for the voyage
	UI.print("World stars: " .. progress.stars .. " / " .. progress.max_stars, x, panel.y + panel.h - 50, 15, UI.colors.gold)
	UI.print("Voyage stars: " .. Save.total_stars(profile or {levels = {}}), panel.x + panel.w - 24, panel.y + panel.h - 50, 15, UI.colors.gold, "right")
	-- level strip indicator dots
	for i = 1, #levels do
		local cx = panel.x + panel.w / 2 + (i - (#levels + 1) / 2) * 18
		local cy = panel.y + panel.h - 82
		love.graphics.setColor(i == self.level_index and 0.96 or 0.4, i == self.level_index and 0.78 or 0.44, i == self.level_index and 0.36 or 0.55, 1)
		love.graphics.circle("fill", cx, cy, i == self.level_index and 6 or 4)
	end
end

function WorldMap:draw()
	Common.backdrop(self.app, self:world().theme.key, 0.5)
	Common.header("World Map", "Up / Down picks a world, Left / Right picks a level, Enter sets sail.")
	self:draw_map()
	self:draw_panel()
	local def = self:selected_def()
	local hint_text = "Enter: play " .. (def and (def.id .. " " .. def.name) or "")
	UI.print(hint_text, 44, H - 66, 16, self:can_play() and UI.colors.gold or UI.colors.muted)
	Common.footer({
		{action = "up", text = "World"},
		{action = "left", text = "Level"},
		{action = "confirm", text = "Play"},
		{key = "L", text = "All levels"},
		{action = "back", text = "Title"},
	})
end

function WorldMap:mousepressed(x, y, button)
	if button ~= 1 then
		return
	end
	for i, _ in ipairs(Worlds.list) do
		local nx, ny = self:node_position(i)
		if support.distance(x, y, nx, ny) < 48 then
			if self.world_index == i then
				self:play()
			else
				self.world_index = i
				self.level_index = math.min(self.level_index, #self:levels())
				Audio.play("move")
			end
			return
		end
	end
	local world = self:world()
	local panel = {x = 880, y = 104, w = W - 880 - 36}
	local levels = self:levels()
	local grid_y = panel.y + 20 + 262
	for i, _ in ipairs(levels) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local cw, ch = (panel.w - 56) / 2, 78
		local cx = 880 + 22 + col * (cw + 12)
		local cy = grid_y + row * (ch + 10)
		if x >= cx and x <= cx + cw and y >= cy and y <= cy + ch then
			if self.level_index == i then
				self:play()
			else
				self.level_index = i
				Audio.play("move")
			end
			return
		end
	end
end

return WorldMap
