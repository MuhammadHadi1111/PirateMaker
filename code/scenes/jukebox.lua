-- Music Room and Sound Test: listen to every music track and preview every
-- sound effect. Opened from the Options screen.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Jukebox = {}
Jukebox.__index = Jukebox

-- Every music track of the game, in the order of the story.
Jukebox.TRACKS = {
	{id = "title", name = "PirateMaker Title", desc = "The main menu theme. Bright, bouncy and welcoming."},
	{id = "map", name = "Sailing the Map", desc = "Plays on the world map while you pick the next stop."},
	{id = "tutorial", name = "Lesson Time", desc = "Short and cheerful music for the tutorial lessons."},
	{id = "classic", name = "Palm Cove (Classic)", desc = "World 1 and sunny shores. The original adventure tune."},
	{id = "world2", name = "Coral Caves", desc = "Soft bells and a deeper colour for the caves below the reef."},
	{id = "world3", name = "Foggy Marsh", desc = "Slow and misty, with a minor key for the bog."},
	{id = "world4", name = "Frostbite Cliffs", desc = "Fast and bright, with a cold edge for the ice climb."},
	{id = "world5", name = "Ember Volcano", desc = "Saw leads and heavy drums for rivers of fire."},
	{id = "world6", name = "Tempest Citadel", desc = "A storm march for the last towers above the clouds."},
	{id = "boss", name = "Boss Fight", desc = "Fast and tense. Plays for every boss in the game."},
	{id = "victory", name = "Level Clear", desc = "A short fanfare when you touch the goal flag."},
	{id = "editor", name = "Level Editor (Explorer)", desc = "Calm background music for building levels."},
}

-- Every sound effect, with a readable name.
Jukebox.SFX = {
	{id = "jump", name = "Jump"},
	{id = "jump2", name = "Double Jump"},
	{id = "coin", name = "Coin"},
	{id = "coin_silver", name = "Silver Coin"},
	{id = "coin_diamond", name = "Diamond"},
	{id = "gem", name = "Gem"},
	{id = "star", name = "Star Coin"},
	{id = "hurt", name = "Hurt"},
	{id = "die", name = "Lost a Life"},
	{id = "stomp", name = "Stomp"},
	{id = "kick_break", name = "Kick Break"},
	{id = "break_block", name = "Block Breaks"},
	{id = "bump", name = "Block Bump"},
	{id = "enemy_die", name = "Enemy Defeated"},
	{id = "powerup", name = "Power-up"},
	{id = "powerdown", name = "Power-down"},
	{id = "shield", name = "Shield On"},
	{id = "shield_break", name = "Shield Breaks"},
	{id = "heal", name = "Heal"},
	{id = "oneup", name = "Extra Life"},
	{id = "checkpoint", name = "Checkpoint"},
	{id = "goal", name = "Goal Flag"},
	{id = "spring", name = "Springboard"},
	{id = "switch", name = "Gate Switch"},
	{id = "dash", name = "Dash"},
	{id = "explosion", name = "Explosion"},
	{id = "fireball", name = "Fireball"},
	{id = "ice", name = "Ice"},
	{id = "throw", name = "Throw"},
	{id = "splash", name = "Splash"},
	{id = "shoot", name = "Shot"},
	{id = "ink", name = "Ink Blob"},
	{id = "warning", name = "Warning"},
	{id = "thunder", name = "Thunder"},
	{id = "magic", name = "Magic"},
	{id = "boss_hit", name = "Boss Hit"},
	{id = "boss_phase", name = "Boss Phase"},
	{id = "boss_die", name = "Boss Defeated"},
	{id = "select", name = "Menu Select"},
	{id = "move", name = "Menu Move"},
	{id = "back", name = "Menu Back"},
	{id = "pause", name = "Pause"},
	{id = "error", name = "Error"},
	{id = "unlock", name = "Unlock"},
}

local COLUMN_ROWS = 11

function Jukebox.new(app)
	local self = setmetatable({}, Jukebox)
	self.app = app
	self.time = 0
	self.column = 1
	self.track_index = 1
	self.sfx_index = 1
	self.track_scroll = 0
	self.sfx_scroll = 0
	self.track_rects = {}
	self.sfx_rects = {}
	self.last_sfx = nil
	self.last_sfx_t = 0
	Audio.play_music("editor")
	return self
end

function Jukebox:play_track()
	local track = Jukebox.TRACKS[self.track_index]
	if not track then
		return
	end
	Audio.play_music(track.id, {restart = true})
	Audio.play("select")
end

function Jukebox:play_sfx()
	local sfx = Jukebox.SFX[self.sfx_index]
	if not sfx then
		return
	end
	Audio.play(sfx.id, {volume = 1})
	self.last_sfx = sfx.name
	self.last_sfx_t = 1.4
end

function Jukebox:scroll_to(scroll, index)
	if index > scroll + COLUMN_ROWS then
		return index - COLUMN_ROWS
	elseif index <= scroll then
		return index - 1
	end
	return scroll
end

function Jukebox:update(dt)
	self.time = self.time + dt
	if self.last_sfx_t > 0 then
		self.last_sfx_t = self.last_sfx_t - dt
	end
	if Input.pressed("left") then
		if self.column ~= 1 then
			self.column = 1
			Audio.play("move")
		end
	elseif Input.pressed("right") then
		if self.column ~= 2 then
			self.column = 2
			Audio.play("move")
		end
	elseif Input.pressed("up") then
		if self.column == 1 then
			if self.track_index > 1 then
				self.track_index = self.track_index - 1
				self.track_scroll = self:scroll_to(self.track_scroll, self.track_index)
				Audio.play("move")
			end
		else
			if self.sfx_index > 1 then
				self.sfx_index = self.sfx_index - 1
				self.sfx_scroll = self:scroll_to(self.sfx_scroll, self.sfx_index)
				Audio.play("move")
			end
		end
	elseif Input.pressed("down") then
		if self.column == 1 then
			if self.track_index < #Jukebox.TRACKS then
				self.track_index = self.track_index + 1
				self.track_scroll = self:scroll_to(self.track_scroll, self.track_index)
				Audio.play("move")
			end
		else
			if self.sfx_index < #Jukebox.SFX then
				self.sfx_index = self.sfx_index + 1
				self.sfx_scroll = self:scroll_to(self.sfx_scroll, self.sfx_index)
				Audio.play("move")
			end
		end
	elseif Input.pressed("confirm") then
		if self.column == 1 then
			self:play_track()
		else
			self:play_sfx()
		end
	elseif Input.pressed("back") then
		Audio.play("back")
		Audio.play_music("title")
		self.app:go("options")
	end
end

function Jukebox:draw_tracks()
	local px, py, pw, ph = 64, 104, 630, 520
	UI.panel(px, py, pw, ph, {gradient = true})
	UI.print("Music", px + 20, py + 12, 20, UI.colors.gold)
	UI.print(string.format("%d tracks", #Jukebox.TRACKS), px + pw - 20, py + 18, 13, UI.colors.muted, "right")
	UI.divider(px + 16, py + 42, pw - 32)
	self.track_rects = {}
	local playing = Audio.get_music_name()
	local roster_h = 72
	local row_h = (ph - 56 - roster_h) / COLUMN_ROWS
	for row = 1, COLUMN_ROWS do
		local index = self.track_scroll + row
		local track = Jukebox.TRACKS[index]
		if not track then
			break
		end
		local y = py + 52 + (row - 1) * row_h
		local selected = self.column == 1 and index == self.track_index
		local is_playing = playing == track.id
		table.insert(self.track_rects, {x = px + 10, y = y, w = pw - 20, h = row_h - 4, index = index})
		if selected then
			UI.panel(px + 10, y, pw - 20, row_h - 4, {color = UI.colors.panel_light, border = UI.colors.gold, border_width = 2, radius = 8})
		end
		UI.print(tostring(index), px + 26, y + 8, 14, UI.colors.muted)
		UI.print(track.name, px + 54, y + 7, 17, selected and UI.colors.gold or UI.colors.cream)
		if is_playing then
			local blink = 0.65 + 0.35 * math.sin(self.time * 5)
			UI.print("NOW PLAYING", px + pw - 26, y + 9, 12, {0.55, 1, 0.7, blink}, "right")
		end
	end
	-- description of the selected track
	local track = Jukebox.TRACKS[self.track_index]
	if track then
		local dy = py + ph - roster_h + 4
		UI.divider(px + 16, dy, pw - 32)
		UI.print(track.name, px + 22, dy + 8, 16, UI.colors.teal)
		UI.print(track.desc or "", px + 22, dy + 32, 14, UI.colors.muted, "left", pw - 44)
	end
end

function Jukebox:draw_sfx()
	local px, py, pw, ph = 710, 104, 506, 520
	UI.panel(px, py, pw, ph, {gradient = true})
	UI.print("Sound Effects", px + 20, py + 12, 20, UI.colors.gold)
	UI.print(string.format("%d sounds", #Jukebox.SFX), px + pw - 20, py + 18, 13, UI.colors.muted, "right")
	UI.divider(px + 16, py + 42, pw - 32)
	self.sfx_rects = {}
	local row_h = 42
	for row = 1, COLUMN_ROWS do
		local index = self.sfx_scroll + row
		local sfx = Jukebox.SFX[index]
		if not sfx then
			break
		end
		local y = py + 52 + (row - 1) * row_h
		local selected = self.column == 2 and index == self.sfx_index
		table.insert(self.sfx_rects, {x = px + 10, y = y, w = pw - 20, h = row_h - 4, index = index})
		if selected then
			UI.panel(px + 10, y, pw - 20, row_h - 4, {color = UI.colors.panel_light, border = UI.colors.gold, border_width = 2, radius = 8})
		end
		UI.print(tostring(index), px + 26, y + 10, 13, UI.colors.muted)
		UI.print(sfx.name, px + 56, y + 8, 17, selected and UI.colors.gold or UI.colors.cream)
		UI.print(sfx.id, px + pw - 26, y + 11, 12, UI.colors.muted, "right")
	end
	if self.sfx_scroll > 0 then
		UI.print("^", px + pw / 2, py + 46, 12, UI.colors.gold, "center")
	end
	if self.sfx_scroll + COLUMN_ROWS < #Jukebox.SFX then
		UI.print("v", px + pw / 2, py + ph - 22, 12, UI.colors.gold, "center")
	end
	if self.last_sfx and self.last_sfx_t > 0 then
		UI.print("Played: " .. self.last_sfx, px + pw - 22, py + ph - 26, 14, UI.colors.teal, "right")
	end
end

function Jukebox:draw()
	Common.backdrop(self.app, "cave", 0.72)
	Common.header("Music Room", "Listen to every track and try every sound effect. Pick a row and press Confirm.")
	self:draw_tracks()
	self:draw_sfx()
	Common.footer({
		{action = "left", text = "Music"},
		{action = "right", text = "Sounds"},
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Play"},
		{action = "back", text = "Back"},
	})
end

function Jukebox:mousepressed(x, y, button)
	if button ~= 1 then
		return
	end
	for _, rect in ipairs(self.track_rects) do
		if x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h then
			self.column = 1
			self.track_index = rect.index
			self:play_track()
			return
		end
	end
	for _, rect in ipairs(self.sfx_rects) do
		if x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h then
			self.column = 2
			self.sfx_index = rect.index
			self:play_sfx()
			return
		end
	end
end

return Jukebox
