-- Title screen: animated cove scene, the game logo and the main menu.

local settings = require("settings")
local support = require("support")
local Group = require("group")
local sprites = require("sprites")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Assets = require("core.assets")
local Backdrop = require("core.backdrop")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Title = {}
Title.__index = Title

function Title.new(app)
	local self = setmetatable({}, Title)
	self.app = app
	self.theme = Common.theme_for("cove")
	self.t = 0
	self.clouds = Group.new()
	self.cloud_images = Assets.get("clouds")
	self.palms = Assets.get("palms")
	self.player_frames = Assets.player_frames().idle_right or Assets.player_frames().idle_left
	self.cloud_timer = 0
	for i = 1, 7 do
		local image = self.cloud_images[love.math.random(#self.cloud_images)]
		local cloud = sprites.Cloud.new({love.math.random(-100, W), love.math.random(30, 280)}, image, {self.clouds}, -380)
		cloud.scale = love.math.random(0, 3) == 0 and 1.7 or 1
		cloud.tint = {1, 1, 1, 0.9}
	end
	self.bobbing_stars = {}
	for i = 1, 18 do
		table.insert(self.bobbing_stars, {
			x = love.math.random(20, W - 20), y = love.math.random(20, H * 0.45),
			size = love.math.random(1, 3), phase = love.math.random() * 6.28,
		})
	end

	local function go(name, params)
		return function()
			app:go(name, params)
		end
	end
	self.menu = UI.new_menu({
		x = W - 500, y = 118, width = 464, item_height = 44, max_rows = 10,
		items = {
			{label = "Continue Voyage", desc = "Jump back to the world map and keep sailing from where you stopped.", action = function() self:continue() end},
			{label = "Save Slots", desc = "Pick or create a save slot for your adventure.", action = go("saveslots")},
			{label = "Level Select", desc = "Replay any level you have unlocked and chase a better score.", action = go("levelselect")},
			{label = "Boss Rush", desc = "Fight every boss in a row. Opens after your first boss win.", action = function() self:open_bossrush() end},
			{label = "Field Guide", desc = "The Pirate Almanac: enemies, traps, pickups, bosses and worlds.", action = go("guide")},

			{label = "Lore", desc = "Stories, people, places and the deep archive.", action = go("lore")},
			{label = "Quests", desc = "Long tasks for patient pirates.", action = go("quests")},
			{label = "Challenges", desc = "Short goals that refresh each day.", action = go("challenges")},
			{label = "Custom Levels", desc = "Play, edit or share the levels you built in the editor.", action = go("custom")},
			{label = "Tutorials", desc = "Six short lessons on movement, combat, power-ups and tricks.", action = go("tutorial")},
			{label = "Level Editor", desc = "Build your own level with 53 pieces, then playtest it.", action = function() app:go("editor") end},
			{label = "Costumes", desc = "Change your pirate look. More costumes unlock as you play.", action = go("costumes")},
			{label = "Achievements", desc = "See every badge you have earned and what comes next.", action = go("achievements")},
			{label = "Statistics", desc = "Your full record of coins, stomps, bosses and play time.", action = go("stats")},
			{label = "Leaderboards", desc = "Local best runs for every level.", action = go("leaderboard")},
			{label = "Options & Controls", desc = "Sound, screen effects, key bindings and controller info.", action = go("options")},
			{label = "Credits", desc = "Who made PirateMaker and what it is built on.", action = go("credits")},
			{label = "Quit", desc = "Save and leave the game.", action = function() app:quit() end},
		},
	})
	-- Land the selector on Continue when a profile exists.
	Audio.play_music("title")
	return self
end

function Title:open_bossrush()
	if not Save.bossrush_unlocked() then
		Audio.play("error")
		UI.toast("Beat any story boss to unlock Boss Rush.", {kind = "warn", duration = 2.2})
		return
	end
	self.app:go("bossrush")
end

function Title:continue()
	local Worlds = require("core.worlds")
	local profile = Save.get_profile()
	local level_id = Worlds.first_unfinished_level(profile)
	self.app:go("play", {level_id = level_id, mode = "story"})
end

function Title:update(dt)
	self.t = self.t + dt
	self.menu:update(dt)
	self.clouds:update(dt)
	self.cloud_timer = self.cloud_timer + dt
	if self.cloud_timer > 2.4 then
		self.cloud_timer = 0
		local image = self.cloud_images[love.math.random(#self.cloud_images)]
		local cloud = sprites.Cloud.new({W + 120, love.math.random(20, 280)}, image, {self.clouds}, -380)
		cloud.scale = love.math.random(0, 3) == 0 and 1.7 or 1
		cloud.tint = {1, 1, 1, 0.9}
	end
end

function Title:draw_logo()
	local bob = math.sin(self.t * 1.6) * 5
	local x, y = 64, 74 + bob
	-- gold plate behind the logo
	UI.print("PIRATEMAKER", x + 6, y + 7, 74, {0.05, 0.03, 0.02, 0.7})
	UI.print("PIRATEMAKER", x + 4, y + 5, 74, UI.colors.gold_dark)
	UI.print("PIRATEMAKER", x, y, 74, UI.colors.gold)
	UI.print(settings.GAME_SUBTITLE, x + 6, y + 98, 22, {0.96, 0.93, 0.84, 0.95})
	-- small star on the logo
	local twinkle = 0.7 + 0.3 * math.sin(self.t * 3)
	UI.star(x + 8, y - 20, 14 * twinkle, UI.colors.gold)
end

function Title:draw_stage()
	-- a sand mound, palm trees and the hero on the beach
	local base_y = H - 118
	love.graphics.setColor(0.93, 0.82, 0.58, 1)
	love.graphics.ellipse("fill", 210, base_y + 48, 270, 96)
	love.graphics.setColor(0.98, 0.9, 0.7, 0.9)
	love.graphics.ellipse("fill", 190, base_y + 30, 210, 60)
	love.graphics.setColor(0.42, 0.62, 0.62, 0.55)
	love.graphics.rectangle("fill", 0, base_y + 88, W, 2)
	if self.palms then
		local frames = self.palms.small_fg
		if frames and #frames > 0 then
			local idx = math.floor(self.t * settings.ANIMATION_SPEED) % #frames + 1
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(frames[idx], 300, base_y - 14, 0, 1.35, 1.35)
			love.graphics.draw(frames[(idx + 1) % #frames + 1], 20, base_y + 6, 0, 1.1, 1.1)
		end
	end
	local frames = self.player_frames
	if frames and #frames > 0 then
		local idx = math.floor(self.t * 5) % #frames + 1
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(frames[idx], 170, base_y - 62 + math.sin(self.t * 2) * 3, 0, 1.7, 1.7, 50, 66)
	end
	-- a treasure chest made of simple shapes
	love.graphics.setColor(0.4, 0.25, 0.12, 1)
	love.graphics.rectangle("fill", 248, base_y + 10, 54, 34, 5, 5)
	love.graphics.setColor(0.96, 0.78, 0.36, 1)
	love.graphics.rectangle("fill", 248, base_y + 22, 54, 5)
	love.graphics.circle("fill", 275, base_y + 27, 5)
	love.graphics.setColor(1, 1, 1, 1)
end

function Title:draw()
	-- sky
	Backdrop.draw_sky(self.theme, self.t * 18, 0, self.t)
	Backdrop.draw_fog(self.theme, self.t * 18, self.t)
	self.clouds:draw()
	self:draw_stage()

	-- readability veil on the right side behind the menu
	love.graphics.setColor(0.03, 0.045, 0.085, 0.42)
	love.graphics.rectangle("fill", W - 526, 0, 526, H)
	love.graphics.setColor(1, 1, 1, 1)

	self:draw_logo()

	-- top strip: hint about the active slot
	local profile = Save.get_profile()
	if profile then
		local name = profile.name or "Captain"
		UI.panel(64, H - 78, 380, 44, {color = UI.colors.panel, radius = 10})
		UI.print("Captain: " .. name, 82, H - 66, 16, UI.colors.cream)
		local Skins = require("core.skins")
		local skin = Skins.get(profile.skin)
		UI.print(skin.name, 426, H - 66, 15, UI.colors.teal, "right")
	end

	self.menu:draw()
	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Select"},
	})
end

function Title:keypressed(key) end

return Title
