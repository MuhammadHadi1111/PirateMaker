-- Costumes for the pirate. A costume recolors the original player sprites
-- by brightness bands, so every animation keeps its shading and outline.

local Save = require("core.save")
local UI = require("core.ui")
local Audio = require("core.audio")
local Assets = require("core.assets")

local Skins = {}

local function completed_levels(profile)
	local count = 0
	for _, record in pairs(profile.levels or {}) do
		if record.completed then
			count = count + 1
		end
	end
	return count
end

local function total_stars(profile)
	local total = 0
	for _, record in pairs(profile.levels or {}) do
		total = total + (record.stars or 0)
	end
	return total
end

local function world_done(profile, world_id)
	local record = profile.levels[world_id .. "-B"]
	return record ~= nil and record.completed == true
end

local function bosses_done(profile)
	local count = 0
	for i = 1, 6 do
		if world_done(profile, i) then
			count = count + 1
		end
	end
	return count
end

local function first_missing_world(profile)
	for i = 1, 6 do
		if not world_done(profile, i) then
			return i
		end
	end
	return 6
end

Skins.list = {
	{
		id = "classic",
		name = "Classic Pirate",
		desc = "The original buccaneer look.",
		requirement = "Unlocked from the start",
		unlock = function() return true end,
	},
	{
		id = "crimson",
		name = "Crimson Corsair",
		desc = "Red coat and a taste for adventure.",
		requirement = "Defeat the Kraken in Palm Cove",
		unlock = function(profile) return world_done(profile, 1) end,
		ramp = {{0.28, 0.03, 0.06}, {0.68, 0.10, 0.14}, {0.92, 0.30, 0.25}, {1.0, 0.78, 0.68}},
	},
	{
		id = "emerald",
		name = "Emerald Rover",
		desc = "Jungle green from hat to boot.",
		requirement = "Find 10 star coins",
		unlock = function(profile) return total_stars(profile) >= 10 end,
		ramp = {{0.04, 0.20, 0.10}, {0.10, 0.48, 0.24}, {0.32, 0.80, 0.44}, {0.78, 1.0, 0.82}},
	},
	{
		id = "midnight",
		name = "Midnight Mariner",
		desc = "A deep blue coat for night raids.",
		requirement = "Defeat the Coral Colossus",
		unlock = function(profile) return world_done(profile, 2) end,
		ramp = {{0.03, 0.05, 0.16}, {0.10, 0.16, 0.44}, {0.28, 0.40, 0.82}, {0.72, 0.82, 1.0}},
	},
	{
		id = "royal",
		name = "Royal Navigator",
		desc = "Purple velvet with golden trim.",
		requirement = "Defeat the Mire Hag",
		unlock = function(profile) return world_done(profile, 3) end,
		ramp = {{0.16, 0.05, 0.28}, {0.40, 0.16, 0.62}, {0.72, 0.44, 0.95}, {0.98, 0.86, 0.55}},
	},
	{
		id = "golden",
		name = "Golden Legend",
		desc = "Shining like a chest of doubloons.",
		requirement = "Collect 1000 coins in total",
		unlock = function(profile)
			return (profile.stats.coins or 0) + (profile.stats.silver or 0) + (profile.stats.diamonds or 0) >= 1000
		end,
		ramp = {{0.35, 0.22, 0.04}, {0.72, 0.50, 0.12}, {0.98, 0.80, 0.32}, {1.0, 0.97, 0.78}},
	},
	{
		id = "frost",
		name = "Frost Wanderer",
		desc = "Pale ice blue with a snowy glow.",
		requirement = "Defeat the Rime Behemoth",
		unlock = function(profile) return world_done(profile, 4) end,
		ramp = {{0.08, 0.20, 0.34}, {0.28, 0.54, 0.76}, {0.68, 0.88, 1.0}, {0.95, 0.99, 1.0}},
	},
	{
		id = "ember",
		name = "Ember Raider",
		desc = "Forged in volcanic fire.",
		requirement = "Defeat the Cinder Wyrm",
		unlock = function(profile) return world_done(profile, 5) end,
		ramp = {{0.24, 0.03, 0.02}, {0.64, 0.16, 0.05}, {0.98, 0.48, 0.14}, {1.0, 0.88, 0.55}},
	},
	{
		id = "storm",
		name = "Storm Captain",
		desc = "Violet lightning runs in the seams.",
		requirement = "Defeat the Tempest Admiral",
		unlock = function(profile) return world_done(profile, 6) end,
		ramp = {{0.07, 0.06, 0.22}, {0.26, 0.22, 0.58}, {0.58, 0.52, 0.98}, {0.95, 0.92, 0.62}},
	},
	{
		id = "ghost",
		name = "Ghost Pirate",
		desc = "A pale spirit of the seven seas.",
		requirement = "Defeat all 6 bosses",
		unlock = function(profile) return bosses_done(profile) >= 6 end,
		ramp = {{0.22, 0.30, 0.38}, {0.48, 0.62, 0.70}, {0.78, 0.90, 0.95}, {1.0, 1.0, 1.0}},
	},
	{
		id = "festival",
		name = "Festival Buccaneer",
		desc = "Pink, teal and sunshine all at once.",
		requirement = "Find 30 star coins",
		unlock = function(profile) return total_stars(profile) >= 30 end,
		ramp = {{0.30, 0.05, 0.42}, {0.90, 0.22, 0.62}, {0.22, 0.85, 0.90}, {1.0, 0.94, 0.45}},
	},
	{
		id = "pirateking",
		name = "Pirate King",
		desc = "The crown of the whole archipelago.",
		requirement = "Complete all 36 story levels",
		unlock = function(profile) return completed_levels(profile) >= 36 end,
		ramp = {{0.10, 0.06, 0.04}, {0.45, 0.20, 0.08}, {0.92, 0.62, 0.20}, {1.0, 0.95, 0.72}},
	},
	{
		id = "sailor",
		name = "Deckhand",
		desc = "Striped blue and white for new hands on deck.",
		requirement = "Complete 5 story levels",
		unlock = function(profile) return completed_levels(profile) >= 5 end,
		ramp = {{0.05, 0.12, 0.26}, {0.20, 0.36, 0.62}, {0.72, 0.84, 0.96}, {1.0, 1.0, 1.0}},
	},
	{
		id = "coral",
		name = "Coral Diver",
		desc = "Warm reef pink with sea-glass accents.",
		requirement = "Collect 10 diamonds",
		unlock = function(profile) return (profile.stats.diamonds or 0) >= 10 end,
		ramp = {{0.28, 0.06, 0.14}, {0.72, 0.24, 0.36}, {0.98, 0.58, 0.56}, {1.0, 0.90, 0.82}},
	},
	{
		id = "swashbuckler",
		name = "Swashbuckler",
		desc = "Steel grey and forest green with a sharp edge.",
		requirement = "Defeat 50 enemies",
		unlock = function(profile) return (profile.stats.enemies or 0) >= 50 end,
		ramp = {{0.06, 0.12, 0.10}, {0.18, 0.34, 0.26}, {0.52, 0.68, 0.56}, {0.92, 0.95, 0.86}},
	},
	{
		id = "tide",
		name = "Tide Monarch",
		desc = "Deep teal and sea gold for a rising star.",
		requirement = "Find 20 star coins",
		unlock = function(profile) return total_stars(profile) >= 20 end,
		ramp = {{0.02, 0.14, 0.16}, {0.06, 0.42, 0.44}, {0.30, 0.78, 0.72}, {1.0, 0.90, 0.58}},
	},
	{
		id = "skin_extra_0",
		name = "Extra Look 1",
		desc = "A fresh coat of paint.",
		requirement = "Reach 1 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 1 end,
	},
	{
		id = "skin_extra_1",
		name = "Extra Look 2",
		desc = "A fresh coat of paint.",
		requirement = "Reach 4 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 4 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_2",
		name = "Extra Look 3",
		desc = "A fresh coat of paint.",
		requirement = "Reach 7 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 7 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_3",
		name = "Extra Look 4",
		desc = "A fresh coat of paint.",
		requirement = "Reach 10 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 10 end,
	},
	{
		id = "skin_extra_4",
		name = "Extra Look 5",
		desc = "A fresh coat of paint.",
		requirement = "Reach 13 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 13 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_5",
		name = "Extra Look 6",
		desc = "A fresh coat of paint.",
		requirement = "Reach 16 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 16 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_6",
		name = "Extra Look 7",
		desc = "A fresh coat of paint.",
		requirement = "Reach 19 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 19 end,
	},
	{
		id = "skin_extra_7",
		name = "Extra Look 8",
		desc = "A fresh coat of paint.",
		requirement = "Reach 22 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 22 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_8",
		name = "Extra Look 9",
		desc = "A fresh coat of paint.",
		requirement = "Reach 25 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 25 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_9",
		name = "Extra Look 10",
		desc = "A fresh coat of paint.",
		requirement = "Reach 28 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 28 end,
	},
	{
		id = "skin_extra_10",
		name = "Extra Look 11",
		desc = "A fresh coat of paint.",
		requirement = "Reach 31 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 31 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_11",
		name = "Extra Look 12",
		desc = "A fresh coat of paint.",
		requirement = "Reach 34 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 34 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_12",
		name = "Extra Look 13",
		desc = "A fresh coat of paint.",
		requirement = "Reach 37 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 37 end,
	},
	{
		id = "skin_extra_13",
		name = "Extra Look 14",
		desc = "A fresh coat of paint.",
		requirement = "Reach 40 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 40 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_14",
		name = "Extra Look 15",
		desc = "A fresh coat of paint.",
		requirement = "Reach 43 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 43 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_15",
		name = "Extra Look 16",
		desc = "A fresh coat of paint.",
		requirement = "Reach 46 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 46 end,
	},
	{
		id = "skin_extra_16",
		name = "Extra Look 17",
		desc = "A fresh coat of paint.",
		requirement = "Reach 49 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 49 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_17",
		name = "Extra Look 18",
		desc = "A fresh coat of paint.",
		requirement = "Reach 52 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 52 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_18",
		name = "Extra Look 19",
		desc = "A fresh coat of paint.",
		requirement = "Reach 55 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 55 end,
	},
	{
		id = "skin_extra_19",
		name = "Extra Look 20",
		desc = "A fresh coat of paint.",
		requirement = "Reach 58 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 58 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_20",
		name = "Extra Look 21",
		desc = "A fresh coat of paint.",
		requirement = "Reach 61 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 61 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_21",
		name = "Extra Look 22",
		desc = "A fresh coat of paint.",
		requirement = "Reach 64 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 64 end,
	},
	{
		id = "skin_extra_22",
		name = "Extra Look 23",
		desc = "A fresh coat of paint.",
		requirement = "Reach 67 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 67 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_23",
		name = "Extra Look 24",
		desc = "A fresh coat of paint.",
		requirement = "Reach 70 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 70 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_24",
		name = "Extra Look 25",
		desc = "A fresh coat of paint.",
		requirement = "Reach 73 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 73 end,
	},
	{
		id = "skin_extra_25",
		name = "Extra Look 26",
		desc = "A fresh coat of paint.",
		requirement = "Reach 76 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 76 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_26",
		name = "Extra Look 27",
		desc = "A fresh coat of paint.",
		requirement = "Reach 79 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 79 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_27",
		name = "Extra Look 28",
		desc = "A fresh coat of paint.",
		requirement = "Reach 82 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 82 end,
	},
	{
		id = "skin_extra_28",
		name = "Extra Look 29",
		desc = "A fresh coat of paint.",
		requirement = "Reach 85 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 85 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
	{
		id = "skin_extra_29",
		name = "Extra Look 30",
		desc = "A fresh coat of paint.",
		requirement = "Reach 88 star coins",
		unlock = function(profile) return (profile.stats.stars or 0) >= 88 end,
		ramp = {{0.2,0.1,0.1},{0.5,0.3,0.2},{0.8,0.6,0.4},{1.0,0.9,0.8}},
	},
}

Skins.by_id = {}
for _, skin in ipairs(Skins.list) do
	Skins.by_id[skin.id] = skin
end

Skins.frame_cache = {}

local function sorted_png_names(path)
	local names = {}
	for _, name in ipairs(love.filesystem.getDirectoryItems(path)) do
		if name:sub(-4) == ".png" then
			table.insert(names, name)
		end
	end
	table.sort(names, function(a, b)
		local na = tonumber(a:match("(%d+)")) or 0
		local nb = tonumber(b:match("(%d+)")) or 0
		return na < nb
	end)
	return names
end

local function sample_ramp(ramp, t)
	if t <= 0.3 then
		local k = t / 0.3
		return {
			ramp[1][1] + (ramp[2][1] - ramp[1][1]) * k,
			ramp[1][2] + (ramp[2][2] - ramp[1][2]) * k,
			ramp[1][3] + (ramp[2][3] - ramp[1][3]) * k,
		}
	elseif t <= 0.6 then
		local k = (t - 0.3) / 0.3
		return {
			ramp[2][1] + (ramp[3][1] - ramp[2][1]) * k,
			ramp[2][2] + (ramp[3][2] - ramp[2][2]) * k,
			ramp[2][3] + (ramp[3][3] - ramp[2][3]) * k,
		}
	else
		local k = math.min(1, (t - 0.6) / 0.35)
		return {
			ramp[3][1] + (ramp[4][1] - ramp[3][1]) * k,
			ramp[3][2] + (ramp[4][2] - ramp[3][2]) * k,
			ramp[3][3] + (ramp[4][3] - ramp[3][3]) * k,
		}
	end
end

local function recolor(data, ramp)
	local w, h = data:getDimensions()
	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local r, g, b, a = data:getPixel(x, y)
			if a > 0.02 then
				local luma = 0.299 * r + 0.587 * g + 0.114 * b
				local c = sample_ramp(ramp, luma)
				data:setPixel(x, y, c[1], c[2], c[3], a)
			end
		end
	end
	return data
end

-- Returns the animation table for a skin, in the same shape as assets.player.
function Skins.frames(skin_id)
	local skin = Skins.by_id[skin_id] or Skins.by_id.classic
	if Skins.frame_cache[skin.id] then
		return Skins.frame_cache[skin.id]
	end
	if not skin.ramp then
		local frames = Assets.player_frames()
		Skins.frame_cache[skin.id] = frames
		return frames
	end
	local frames = {}
	local base = "graphics/player/"
	for _, folder in ipairs(love.filesystem.getDirectoryItems("graphics/player")) do
		if love.filesystem.getInfo(base .. folder, "directory") then
			frames[folder] = {}
			for _, file in ipairs(sorted_png_names(base .. folder)) do
				local data = love.image.newImageData(base .. folder .. "/" .. file)
				recolor(data, skin.ramp)
				table.insert(frames[folder], love.graphics.newImage(data))
			end
		end
	end
	Skins.frame_cache[skin.id] = frames
	return frames
end

function Skins.is_unlocked(profile, skin_id)
	local skin = Skins.by_id[skin_id]
	if not skin then
		return false
	end
	if not profile then
		return skin_id == "classic"
	end
	if profile.skins and profile.skins[skin_id] then
		return true
	end
	local ok, result = pcall(skin.unlock, profile)
	return ok and result == true
end

function Skins.unlocked_ids(profile)
	local list = {}
	for _, skin in ipairs(Skins.list) do
		if Skins.is_unlocked(profile, skin.id) then
			table.insert(list, skin.id)
		end
	end
	return list
end

-- Unlock costumes whose conditions are now met and tell the player about them.
function Skins.refresh(profile)
	profile = profile or Save.get_profile()
	if not profile then
		return
	end
	profile.skins = profile.skins or {classic = true}
	profile.skins.classic = true
	for _, skin in ipairs(Skins.list) do
		if not profile.skins[skin.id] then
			local ok, result = pcall(skin.unlock, profile)
			if ok and result then
				if Save.unlock_skin(skin.id) then
					UI.toast("Costume unlocked: " .. skin.name, {sub = skin.requirement, kind = "unlock"})
					Audio.play("unlock")
				end
			end
		end
	end
end

function Skins.unlocked_count(profile)
	local count = 0
	for _, skin in ipairs(Skins.list) do
		if Skins.is_unlocked(profile, skin.id) then
			count = count + 1
		end
	end
	return count
end

function Skins.get(skin_id)
	return Skins.by_id[skin_id] or Skins.by_id.classic
end

return Skins
