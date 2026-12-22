-- Costumes screen: unlock and equip pirate looks.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Audio = require("core.audio")
local Save = require("core.save")
local Skins = require("core.skins")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Costumes = {}
Costumes.__index = Costumes

function Costumes.new(app)
	local self = setmetatable({}, Costumes)
	self.app = app
	self.time = 0
	self.preview_skin = Skins.get(Save.get_profile() and Save.get_profile().skin or "classic")
	Skins.refresh(Save.get_profile())
	local items = {}
	for _, skin in ipairs(Skins.list) do
		table.insert(items, {
			label = skin.name,
			desc = skin.desc .. "  " .. skin.requirement .. ".",
			skin = skin,
			enabled = true,
			value_text = function()
				local profile = Save.get_profile()
				if not Skins.is_unlocked(profile, skin.id) then
					return "Locked"
				end
				if profile and profile.skin == skin.id then
					return "Equipped"
				end
				return "Owned"
			end,
			action = function()
				local profile = Save.get_profile()
				if Skins.is_unlocked(profile, skin.id) then
					Save.set_skin(skin.id)
					Audio.play("unlock")
					UI.toast("Costume equipped: " .. skin.name, {kind = "good", duration = 2})
				else
					Audio.play("error")
					UI.toast("Costume locked", {sub = skin.requirement, kind = "warn", duration = 2.2})
				end
			end,
		})
	end
	self.menu = UI.new_menu({
		x = 700, y = 118, width = W - 700 - 48, item_height = 44, max_rows = 10, title = "Costumes",
		items = items,
		on_move = function(item)
			if item.skin then
				self.preview_skin = item.skin
			end
		end,
		on_back = function()
			Audio.play("back")
			app:go("title")
		end,
	})
	for i, item in ipairs(self.menu.items) do
		if item.skin and item.skin.id == self.preview_skin.id then
			self.menu.index = i
			self.menu:ensure_visible()
			break
		end
	end
	Audio.play_music("title")
	return self
end

function Costumes:update(dt)
	self.time = self.time + dt
	self.menu:update(dt)
end

function Costumes:draw()
	Common.backdrop(self.app, "cove", 0.56)
	Common.header("Costumes", "Every costume recolors the original pirate sprites. Unlock more as you play.")
	local profile = Save.get_profile()
	local skin = self.preview_skin
	local unlocked = Skins.is_unlocked(profile, skin.id)

	-- preview stage
	local px, py, pw, ph = 48, 112, 620, H - 112 - 64
	UI.panel(px, py, pw, ph, {gradient = true, border = {skin.ramp and skin.ramp[3][1] or 0.5, skin.ramp and skin.ramp[3][2] or 0.6, skin.ramp and skin.ramp[3][3] or 0.8, 0.8}})
	UI.print(skin.name, px + pw / 2, py + 24, 30, UI.colors.cream, "center")
	UI.print(skin.desc, px + pw / 2, py + 66, 16, UI.colors.muted, "center")

	-- pedestal
	local cx, feet = px + pw / 2, py + ph - 110
	love.graphics.setColor(0, 0, 0, 0.35)
	love.graphics.ellipse("fill", cx, feet + 6, 150, 26)
	love.graphics.setColor(0.2, 0.24, 0.34, 1)
	love.graphics.ellipse("fill", cx, feet, 140, 24)
	love.graphics.setColor(0.3, 0.36, 0.5, 1)
	love.graphics.ellipse("fill", cx, feet - 8, 130, 20)

	local frames = Skins.frames(skin.id)
	local list = frames.idle_right or frames.idle_left
	if list and #list > 0 then
		local frame = list[math.floor(self.time * 6) % #list + 1]
		local scale = 4.2
		local bob = math.sin(self.time * 2) * 6
		if unlocked then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(frame, cx, feet - 12 + bob, 0, scale, scale, 50, 72)
		else
			-- shadowy silhouette for a locked costume
			love.graphics.setColor(0.05, 0.07, 0.12, 0.85)
			love.graphics.draw(frame, cx, feet - 12 + bob, 0, scale, scale, 50, 72)
			love.graphics.setColor(1, 1, 1, 1)
			UI.print("LOCKED", cx, feet - 260 + bob, 30, {0.7, 0.74, 0.84, 0.9}, "center")
		end
	end
	-- requirement strip
	UI.panel(px + 30, py + ph - 92, pw - 60, 62, {color = unlocked and {0.10, 0.22, 0.16, 0.92} or {0.22, 0.12, 0.12, 0.92}, radius = 10, shadow = false})
	UI.print(unlocked and "Unlocked" or "How to unlock", px + 48, py + ph - 84, 13, unlocked and UI.colors.green or UI.colors.red)
	UI.print(skin.requirement, px + 48, py + ph - 62, 17, UI.colors.cream)
	UI.print(Skins.unlocked_count(profile) .. " / " .. #Skins.list .. " owned", px + pw - 48, py + ph - 62, 15, UI.colors.gold, "right")

	self.menu:draw()

	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Equip"},
		{action = "back", text = "Back"},
	})
end

return Costumes
