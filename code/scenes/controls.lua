-- Controls: keyboard rebinding and gamepad layout.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Controls = {}
Controls.__index = Controls

local ACTIONS = {
	{action = "left", label = "Move Left", desc = "Walk or swim to the left."},
	{action = "right", label = "Move Right", desc = "Walk or swim to the right."},
	{action = "up", label = "Aim Up", desc = "Menu navigation up and aim up."},
	{action = "down", label = "Aim Down", desc = "Menu navigation down."},
	{action = "jump", label = "Jump / Swim", desc = "Jump, swim upward, and confirm in gameplay."},
	{action = "run", label = "Run", desc = "Hold to run faster."},
}

function Controls.new(app)
	local self = setmetatable({}, Controls)
	self.app = app
	self.time = 0
	self.capturing = nil
	self.message = nil
	local function rebuild()
		local items = {
			{kind = "header", label = "KEYBOARD"},
		}
		for _, def in ipairs(ACTIONS) do
			table.insert(items, {
				kind = "action",
				label = def.label,
				desc = def.desc .. " Press Enter, then press the new key.",
				value_text = function() return Input.binding_label(def.action) end,
				action = function()
					self.capturing = def.action
					self.message = "Press a key for " .. def.label .. "..."
					Audio.play("select")
				end,
			})
		end
		table.insert(items, {kind = "header", label = "OTHER KEYS"})
		table.insert(items, {kind = "info", label = "Pause / Back", value_text = function() return "Esc / P" end})
		table.insert(items, {kind = "info", label = "Fullscreen", value_text = function() return "F11" end})
		table.insert(items, {kind = "info", label = "Frame rate", value_text = function() return "F3" end})
		table.insert(items, {kind = "header", label = "GAMEPAD"})
		table.insert(items, {kind = "info", label = "Move", value_text = function() return "Stick / D-Pad" end})
		table.insert(items, {kind = "info", label = "Jump / Confirm", value_text = function() return "A" end})
		table.insert(items, {kind = "info", label = "Run", value_text = function() return "X / RB" end})
		table.insert(items, {kind = "info", label = "Back / Pause", value_text = function() return "B / Start" end})
		table.insert(items, {kind = "action", label = "Reset Bindings", desc = "Put every key back to its default.", action = function()
			Input.reset_bindings()
			Save.save()
			Audio.play("back")
			UI.toast("Key bindings reset.", {kind = "good"})
		end})
		table.insert(items, {kind = "action", label = "Back", desc = "Return to Options.", action = function()
			app:go("options")
		end})
		self.menu = UI.new_menu({
			x = 110, y = 106, width = 700, item_height = 42, max_rows = 12, title = "Controls",
			items = items,
			on_back = function()
				Audio.play("back")
				app:go("options")
			end,
		})
	end
	self.rebuild = function()
		local index = self.menu and self.menu.index or 1
		rebuild()
		self.menu.index = math.min(index, #self.menu.items)
	end
	rebuild()
	Audio.play_music("title")
	return self
end

function Controls:update(dt)
	self.time = self.time + dt
	if self.capturing then
		return
	end
	local back_to = self.menu.on_back
	self.menu.on_back = nil
	self.menu:update(dt)
	self.menu.on_back = back_to
	if Input.pressed("back") and not self.capturing then
		Audio.play("back")
		self.app:go("options")
	end
end

function Controls:keypressed(key)
	if self.capturing then
		if key ~= "escape" then
			Input.rebind(self.capturing, key)
			Save.save()
			Audio.play("unlock")
			self.message = "Bound " .. key:upper() .. "."
		else
			self.message = "Cancelled."
		end
		self.capturing = nil
		self:rebuild()
		self.menu.on_back = function()
			Audio.play("back")
			self.app:go("options")
		end
	end
end

function Controls:draw()
	Common.backdrop(self.app, "cove", 0.66)
	Common.header("Controls", "Play with the keyboard or a game controller. Every action also works on a gamepad.")
	self.menu:draw()

	local x, y = 850, 112
	UI.panel(x, y, 380, 320, {gradient = true})
	UI.print("Gamepad", x + 20, y + 16, 19, UI.colors.gold)
	UI.divider(x + 18, y + 48, 344)
	local lines = {
		"Left stick or D-pad  -  move",
		"A  -  jump",
		"X or right bumper  -  run",
		"B  -  back in menus",
		"Start  -  pause",
		"",
		"Any connected controller works.",
		"Menus accept the D-pad, the left stick,",
		"the A button as confirm and B as back.",
	}
	for i, line in ipairs(lines) do
		UI.print(line, x + 20, y + 60 + (i - 1) * 26, 15, i <= 5 and UI.colors.cream or UI.colors.muted)
	end

	if self.capturing then
		love.graphics.setColor(0, 0, 0, 0.6)
		love.graphics.rectangle("fill", 0, 0, W, H)
		UI.panel(W / 2 - 260, H / 2 - 70, 520, 140, {border = UI.colors.gold, border_width = 3, gradient = true})
		UI.print("Press a key...", W / 2, H / 2 - 36, 28, UI.colors.gold, "center")
		UI.print("Esc cancels the change.", W / 2, H / 2 + 14, 15, UI.colors.muted, "center")
	end
	if self.message then
		UI.print(self.message, W / 2, H - 74, 16, UI.colors.teal, "center")
	end
	love.graphics.setColor(1, 1, 1, 1)

	Common.footer({
		{action = "up", text = "Choose"},
		{action = "confirm", text = "Rebind"},
		{action = "back", text = "Back"},
	})
end

return Controls
