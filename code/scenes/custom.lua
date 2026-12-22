-- Custom levels: browse, play, edit, share and import player-made levels.

local settings = require("settings")
local support = require("support")
local UI = require("core.ui")
local Input = require("core.input")
local Audio = require("core.audio")
local Save = require("core.save")
local LevelCode = require("core.levelcode")
local Worlds = require("core.worlds")
local Common = require("scenes.common")

local W, H = settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT

local Custom = {}
Custom.__index = Custom

function Custom.new(app)
	local self = setmetatable({}, Custom)
	self.app = app
	self.time = 0
	self.mode = "list"
	self.names = {}
	self.code_text = ""
	self.message = nil
	self.pending_delete = nil
	self:rebuild()
	Audio.play_music("title")
	return self
end

function Custom:rebuild()
	self.names = Save.list_custom_levels()
	local items = {}
	for _, name in ipairs(self.names) do
		table.insert(items, {
			label = name,
			desc = "Play, edit, share or delete this level.",
			value_text = function()
				local payload = Save.load_custom_level(name)
				local world = payload and Worlds.get(payload.world_id or 1) or Worlds.list[1]
				return world.name
			end,
			action = function()
				self:open_actions(name)
			end,
		})
	end
	if #self.names == 0 then
		table.insert(items, {kind = "info", label = "No custom levels yet", value_text = function() return "Create one!" end, desc = "Open the editor from here or from the title screen to build your first level."})
	end
	table.insert(items, {kind = "header", label = "ACTIONS"})
	table.insert(items, {
		label = "New Level in Editor",
		desc = "Open the level editor with a fresh blank canvas.",
		action = function()
			Audio.play("select")
			app:go("editor")
		end,
	})
	table.insert(items, {
		label = "Import Share Code",
		desc = "Paste a PirateMaker level code to add that level to your list.",
		action = function()
			self.mode = "import"
			self.code_text = ""
			self.message = nil
			Audio.play("select")
		end,
	})
	table.insert(items, {
		label = "Back to Title",
		desc = "Return to the title screen.",
			action = function()
			app:go("title")
		end,
	})
	self.menu = UI.new_menu({
		x = 90, y = 106, width = 640, item_height = 46, max_rows = 9, title = "Custom Levels",
		items = items,
		on_back = function()
			Audio.play("back")
			app:go("title")
		end,
	})
end

function Custom:open_actions(name)
	self.mode = "actions"
	self.action_name = name
	self.pending_delete = nil
	local payload = Save.load_custom_level(name)
	local world_name = payload and Worlds.get(payload.world_id or 1) and Worlds.get(payload.world_id or 1).name or "Palm Cove"
	self.action_menu = UI.new_menu({
		x = W / 2 - 240, y = 220, width = 480, item_height = 46, max_rows = 7,
		title = Common.fit_text(name, 22, 420),
		items = {
			{label = "Play", desc = "Test your level from the start. Theme: " .. world_name .. ".", action = function()
				self.app:go("play", {custom_name = name, mode = "custom"})
			end},
			{label = "Edit", desc = "Open this level in the editor.", action = function()
				self.app:go("editor", {load_name = name})
			end},
			{label = "Copy Share Code", desc = "Copy a share code to the clipboard. Friends can paste it into their game.", action = function()
				local data = Save.load_custom_level(name)
				if data and data.grid then
					local code = LevelCode.copy({name = name, world_id = data.world_id or 1, grid = data.grid})
					self.message = "Code copied (" .. #code .. " characters)."
					UI.toast("Share code copied to clipboard!", {kind = "good"})
					Audio.play("unlock")
				else
					Audio.play("error")
				end
			end},
			{label = "Show Code Length", desc = "A quick check that the level can be encoded.", value_text = function()
				local data = Save.load_custom_level(self.action_name)
				if data and data.grid then
					return tostring(#LevelCode.encode({name = self.action_name, world_id = data.world_id or 1, grid = data.grid})) .. " chars"
				end
				return "-"
			end, action = function()
				Audio.play("select")
			end},
			{label = "Delete", desc = "Remove this level from your save folder. Press twice.", action = function()
				if self.pending_delete == self.action_name then
					Save.delete_custom_level(self.action_name)
					Audio.play("back")
					UI.toast("Level deleted: " .. self.action_name, {kind = "warn"})
					self.mode = "list"
					self:rebuild()
				else
					self.pending_delete = self.action_name
					Audio.play("warning")
				end
			end},
			{label = "Back", desc = "Return to the custom level list.", action = function()
				self.mode = "list"
			end},
		},
		on_back = function()
			self.mode = "list"
			Audio.play("back")
		end,
	})
end

function Custom:import_text(text)
	text = text or self.code_text
	if not text or #text == 0 then
		self.message = "Paste a code first."
		Audio.play("error")
		return
	end
	local data, err = LevelCode.decode(text)
	if not data or type(data.grid) ~= "table" then
		self.message = "Import failed: " .. tostring(err or "no level data")
		Audio.play("error")
		return
	end
	local base = tostring(data.name or "Imported Level"):gsub("[^%w _%-]", ""):sub(1, 24)
	if base == "" then
		base = "Imported Level"
	end
	local name = base
	local counter = 2
	while love.filesystem.getInfo(Save.custom_level_path(name)) do
		name = base .. " " .. counter
		counter = counter + 1
	end
	local payload = {
		name = name,
		world_id = math.max(1, math.min(#Worlds.list, tonumber(data.world_id) or 1)),
		grid = data.grid,
		version = 1,
		saved = os.time(),
	}
	local ok, werr = Save.save_custom_level(name, payload)
	if ok then
		Audio.play("unlock")
		UI.toast("Imported level: " .. name, {kind = "good"})
		self.mode = "list"
		self.code_text = ""
		self.message = nil
		self:rebuild()
	else
		self.message = "Could not save: " .. tostring(werr)
		Audio.play("error")
	end
end

function Custom:update(dt)
	self.time = self.time + dt
	if self.mode == "list" then
		self.menu:update(dt)
	elseif self.mode == "actions" then
		self.action_menu:update(dt)
	elseif self.mode == "import" then
		if Input.raw_pressed("return") or Input.raw_pressed("kpenter") then
			self:import_text()
		elseif Input.raw_pressed("escape") then
			self.mode = "list"
			Audio.play("back")
		elseif Input.raw_pressed("v") and (Input.raw_down("lctrl") or Input.raw_down("rctrl")) then
			local data, err = LevelCode.paste()
			if data and type(data.grid) == "table" then
				self:import_text(LevelCode.encode(data))
			else
				self.message = "Clipboard: " .. tostring(err or "not a level code")
			end
		end
	end
end

function Custom:textinput(text)
	if self.mode == "import" and #self.code_text < 12000 then
		self.code_text = self.code_text .. text
	end
end

function Custom:keypressed(key)
	if self.mode == "import" and key == "backspace" then
		self.code_text = self.code_text:sub(1, -2)
	end
end

function Custom:draw()
	Common.backdrop(self.app, "cave", 0.64)
	Common.header("Custom Levels", "Build levels in the editor, then play, share and import them here.")
	if self.mode == "list" then
		self.menu:draw()
		-- right info panel
		local x, y = 760, 112
		UI.panel(x, y, W - 760 - 48, 330, {gradient = true})
		UI.print("Sharing Levels", x + 20, y + 16, 19, UI.colors.gold)
		UI.divider(x + 18, y + 48, W - 760 - 84)
		local lines = {
			"1. Build a level in the editor.",
			"2. Save it with a name and a theme.",
			"3. Open it here and pick Copy Share Code.",
			"4. Send the PM1:... code to a friend.",
			"5. They pick Import Share Code and paste it.",
			"",
			"Saved levels: " .. #self.names,
			"Storage: " .. Save.custom_level_path("<name>"),
		}
		for i, line in ipairs(lines) do
			UI.print(line, x + 20, y + 64 + (i - 1) * 26, 15, i <= 5 and UI.colors.cream or UI.colors.muted, "left", W - 760 - 88)
		end
		if self.message then
			UI.print(self.message, 94, H - 72, 16, UI.colors.teal)
		end
		Common.footer({
			{action = "up", text = "Choose"},
			{action = "confirm", text = "Select"},
			{action = "back", text = "Title"},
		})
	elseif self.mode == "actions" then
		self.menu:draw()
		love.graphics.setColor(0, 0, 0, 0.45)
		love.graphics.rectangle("fill", 0, 80, W, H - 120)
		love.graphics.setColor(1, 1, 1, 1)
		self.action_menu:draw()
		if self.pending_delete then
			UI.print("Press Delete again to remove this level.", W / 2, 250 + self.action_menu:total_height() + 14, 15, UI.colors.red, "center")
		end
		if self.message then
			UI.print(self.message, W / 2, 36, 16, UI.colors.teal, "center")
		end
		Common.footer({
			{action = "up", text = "Choose"},
			{action = "confirm", text = "Select"},
			{action = "back", text = "Back"},
		})
	elseif self.mode == "import" then
		local px, py, pw, ph = 140, 150, W - 280, 400
		UI.panel(px, py, pw, ph, {border = UI.colors.gold, border_width = 3, gradient = true})
		UI.print("Import Share Code", px + 24, py + 18, 24, UI.colors.gold)
		UI.print("Paste with Ctrl+V or type a PM1:... code, then press Enter.", px + 24, py + 52, 15, UI.colors.muted)
		love.graphics.setColor(0.04, 0.06, 0.1, 1)
		love.graphics.rectangle("fill", px + 24, py + 88, pw - 48, 250, 8, 8)
		-- show the tail of the code so typing stays readable
		local shown = self.code_text
		if #shown > 700 then
			shown = "..." .. shown:sub(-700)
		end
		local caret = (math.floor(self.time * 2) % 2 == 0) and "_" or ""
		UI.print(shown .. caret, px + 34, py + 98, 14, UI.colors.cream, "left", pw - 68)
		UI.print("Characters: " .. #self.code_text, px + 24, py + 350, 14, UI.colors.muted)
		if self.message then
			UI.print(self.message, px + 24, py + 368, 15, UI.colors.red)
		end
		Common.footer({
			{key = "Enter", text = "Import"},
			{key = "Ctrl+V", text = "Paste code"},
			{action = "back", text = "Cancel"},
		})
	end
end

return Custom
