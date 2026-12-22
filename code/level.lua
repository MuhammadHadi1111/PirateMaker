-- The playable level runtime. It builds the world from a layout (story map or
-- editor grid), runs the player, enemies, bosses, blocks, pickups, hazards,
-- projectiles and effects, and reports completion or game over.

local settings = require("settings")
local support = require("support")
local Group = require("group")
local sprites = require("sprites")
local Assets = require("core.assets")
local Audio = require("core.audio")
local Effects = require("core.effects")
local Particles = require("core.particles")
local Camera = require("core.camera")
local Backdrop = require("core.backdrop")
local Save = require("core.save")
local Worlds = require("core.worlds")
local Guide = require("core.guide")
local LevelData = require("core.leveldata")
local Player = require("gameplay.player")
local Enemies = require("gameplay.enemies")
local Pickups = require("gameplay.pickups")
local Projectiles = require("gameplay.projectiles")
local Blocks = require("gameplay.blocks")
local Hazards = require("gameplay.hazards")
local Bosses = require("gameplay.bosses")
local UI = require("core.ui")

local TILE = settings.TILE_SIZE
local Z = settings.LEVEL_LAYERS

local Level = {}
Level.__index = Level

local function key(col, row)
	return col .. "," .. row
end

function Level.new(opts)
	opts = opts or {}
	local self = setmetatable({}, Level)
	self.opts = opts
	self.callbacks = opts.callbacks or {}
	self.mode = opts.mode or "story"
	self.def = opts.levelDef or (opts.levelId and LevelData.get(opts.levelId))
	self.levelId = opts.levelId or (self.def and self.def.id)

	local layout = opts.layout
	if not layout then
		if opts.grid then
			layout = LevelData.from_grid(opts.grid, opts.meta or {})
		elseif self.def then
			layout = LevelData.build(self.def)
		end
	end
	if not layout then
		error("Level.new: no layout or level definition given")
	end
	self.layout = layout

	local world_id = opts.world_id or (self.def and self.def.world_id) or 1
	self.worldDef = Worlds.get(world_id) or Worlds.list[1]
	self.theme = opts.theme or self.worldDef.theme
	if opts.theme_key and Worlds.by_key[opts.theme_key] then
		self.worldDef = Worlds.by_key[opts.theme_key]
		self.theme = self.worldDef.theme
	end
	self.worldId = self.worldDef.id
	Guide.mark(Guide.world_mark(self.worldId))

	self.cols, self.rows = layout.cols, layout.rows
	self.width, self.height = layout.cols * TILE, layout.rows * TILE
	self.pit_y = self.height + TILE * 2

	-- Collision grids
	self.solid = {}
	self.block_kind = {}
	self.liquid = {}
	self.block_map = {}
	self.terrain_tiles = {}
	self.spike_cells = {}
	self.lava_cells = {}
	self.water_top_cells = {}
	self.water_deep_cells = {}

	-- Game state
	self.time = 0
	self.state = "playing"
	self.level_time = 0
	self.score = 0
	self.coins = 0
	self.silver = 0
	self.diamonds = 0
	self.star_coins = 0
	self.stars_total = layout.star_count or 0
	self.deaths = 0
	self.damage_taken = 0
	self.enemies_defeated = 0
	self.stomps = 0
	self.gates_open = false
	self.wind = 0
	self.powerup_cycle = 0
	self.combo = 0
	self.arena_active = false
	self.boss_defeated = false
	self.lives = opts.lives or settings.STORY_LIVES or 3
	self.par = self.def and self.def.par or nil
	self.level_music = (self.def and self.def.music) or self.worldDef.music or "classic"

	-- Entity lists
	self.blocks = {}
	self.platforms = {}
	self.enemies = {}
	self.pickups = {}
	self.hazards = {}
	self.projectiles = {}
	self.zones = {}
	self.checkpoints = {}
	self.floating = {}
	self.boss = nil
	self.goal = nil
	self.particles = Particles.new()
	self.bg_sprites = Group.new()
	self.deco_sprites = Group.new()
	self.water_sprites = Group.new()
	self.clouds = Group.new()
	self.cloud_timer = 0
	self.cloud_surfs = Assets.get("clouds")
	self.land_images = Assets.get("land")

	self:build_cells()
	self:build_terrain()
	self:build_decor()
	self:build_entities()

	-- Player
	local spawn = layout.spawn or {x = TILE * 2, y = TILE * 4}
	self.spawn_point = {x = spawn.x, y = spawn.y}
	self.respawn_point = {x = spawn.x, y = spawn.y}
	local profile = Save.get_profile()
	local skin_id = opts.skin or (profile and profile.skin) or "classic"
	self.player = Player.new(self, spawn.x, spawn.y, skin_id)

	-- Camera
	self.camera = Camera.new({
		w = settings.WINDOW_WIDTH,
		h = settings.WINDOW_HEIGHT,
		bounds = {
			left = -TILE * 2,
			top = -TILE * 3,
			right = self.width + TILE * 2,
			bottom = math.max(self.height + TILE * 2, 720),
		},
	})
	self.camera:follow({x = spawn.x, y = spawn.y - 90, facing = 0, instant = true}, 0)

	self:startup_clouds()
	Effects.set_weather(self.theme.weather)
	Audio.play_music(self.level_music, {restart = true})
	Audio.set_intensity(0.3)
	return self
end

-- Build helpers --------------------------------------------------------------

function Level:build_cells()
	local cells = self.layout.cells
	for row = 1, self.rows do
		self.solid[row] = {}
		self.block_kind[row] = {}
		self.liquid[row] = {}
		local line = cells[row]
		if line then
			for col = 1, self.cols do
				local cell = line[col]
				if cell then
					local bx, by = (col - 1) * TILE, (row - 1) * TILE
					if cell.block then
						local kind = cell.block
						if kind == "ground" or kind == "steel" or kind == "ice" then
							self.solid[row][col] = true
							self.block_kind[row][col] = kind
						elseif kind == "switch" then
							self.block_kind[row][col] = "switch"
							table.insert(self.blocks, Blocks.new(self, "switch", col, row))
						else
							self.solid[row][col] = true
							self.block_kind[row][col] = kind
							local block = Blocks.new(self, kind, col, row)
							self.block_map[key(col, row)] = block
							table.insert(self.blocks, block)
						end
					end
					if cell.platform then
						local platform = Blocks.new(self, cell.platform, col, row)
						table.insert(self.blocks, platform)
						table.insert(self.platforms, platform)
					end
					if cell.liquid then
						self.liquid[row][col] = cell.liquid
						if cell.liquid == "water" then
							local above = row > 1 and cells[row - 1] and cells[row - 1][col]
							if above and above.liquid == "water" then
								table.insert(self.water_deep_cells, {x = bx, y = by})
							else
								table.insert(self.water_top_cells, {x = bx, y = by})
							end
						elseif cell.liquid == "lava" then
							local above = row > 1 and cells[row - 1] and cells[row - 1][col]
							table.insert(self.lava_cells, {x = bx, y = by, top = not (above and above.liquid == "lava")})
						end
					end
					if cell.hazard == "spikes" then
						table.insert(self.spike_cells, {x = bx, y = by, col = col, row = row})
					end
				end
			end
		end
	end
end

function Level:build_terrain()
	local order = settings.NEIGHBOR_ORDER
	local dirs = settings.NEIGHBOR_DIRECTIONS
	local land = self.land_images
	for row = 1, self.rows do
		for col = 1, self.cols do
			if self.block_kind[row][col] == "ground" then
				local letters = ""
				for _, name in ipairs(order) do
					local d = dirs[name]
					local r, c = row + d[2], col + d[1]
					local kind = self.block_kind[r] and self.block_kind[r][c]
					if kind == "ground" then
						letters = letters .. name
					end
				end
				local image = land[letters] or land.X
				table.insert(self.terrain_tiles, {
					x = (col - 1) * TILE,
					y = (row - 1) * TILE,
					col = col,
					row = row,
					image = image,
				})
			end
		end
	end
end

function Level:build_decor()
	local palms = Assets.get("palms")
	for _, dec in ipairs(self.layout.decor or {}) do
		local frames = palms[dec.folder] or palms.small_fg
		if frames then
			local group = dec.kind == "palm_bg" and self.bg_sprites or self.deco_sprites
			local z = dec.kind == "palm_bg" and Z.bg or Z.main
			local sprite = sprites.Animated.new(frames, {dec.x, dec.y}, {group}, z)
			sprite.tint = self.theme.tint
			if dec.kind == "palm_bg" then
				sprite.alpha = 0.85
			end
		end
	end
	-- Water sprites from the original art pack.
	local assets = Assets.load()
	for _, cell in ipairs(self.water_top_cells) do
		local sprite = sprites.Animated.new(assets.water_top, {cell.x, cell.y}, {self.water_sprites}, Z.water)
		sprite.tint = {1, 1, 1}
	end
	for _, cell in ipairs(self.water_deep_cells) do
		local sprite = sprites.Generic.new({cell.x, cell.y}, assets.water_bottom, {self.water_sprites}, Z.water)
		sprite.tint = {0.9, 0.95, 1}
	end
end

function Level:build_entities()
	local cells = self.layout.cells
	for row = 1, self.rows do
		local line = cells[row]
		if line then
			for col = 1, self.cols do
				local cell = line[col]
				if cell then
					local cx = (col - 0.5) * TILE
					local bottom = row * TILE
					local cy = (row - 0.5) * TILE
					if cell.enemy then
						table.insert(self.enemies, Enemies.new(self, cell.enemy, cx, bottom))
					end
					if cell.entity then
						table.insert(self.hazards, Hazards.new(self, cell.entity, col, row))
					end
					if cell.pickup then
						table.insert(self.pickups, Pickups.new(self, cell.pickup, cx, cy))
					end
					if cell.checkpoint then
						table.insert(self.checkpoints, {x = cx, y = bottom, active = false, t = 0})
					end
				end
			end
		end
	end
	if self.layout.goal then
		self.goal = {
			x = self.layout.goal.x,
			y = self.layout.goal.y,
			t = 0,
			active = not (self.def and self.def.boss),
		}
	end
	if self.def and self.def.boss then
		local bx, by
		if self.layout.boss_spawn then
			bx, by = self.layout.boss_spawn.x, self.layout.boss_spawn.y
		elseif self.layout.goal then
			bx, by = self.layout.goal.x - 6 * TILE, self.layout.goal.y
		end
		if bx then
			self.boss = Bosses.new(self, self.def.boss, bx, by)
			if self.boss then
				self.goal_offset = self.goal
			end
		end
	end
	-- Extra spawns defined by custom level definitions.
	for _, extra in ipairs(self.def and self.def.extra_enemies or {}) do
		table.insert(self.enemies, Enemies.new(self, extra.kind, extra.x * TILE, extra.y * TILE))
	end
end

-- Grid queries ---------------------------------------------------------------

function Level:cell_solid(col, row)
	if not col or not row then
		return false
	end
	local line = self.solid[row]
	return line ~= nil and line[col] == true
end

function Level:cell_block_kind(col, row)
	local line = self.block_kind[row]
	return line and line[col] or nil
end

function Level:set_cell_solid(col, row, solid)
	if self.solid[row] then
		self.solid[row][col] = solid == true
	end
end

function Level:solid_at(px, py)
	local col = math.floor(px / TILE) + 1
	local row = math.floor(py / TILE) + 1
	return self:cell_solid(col, row)
end

function Level:rect_solid(x, y, w, h)
	local col_a = math.floor(x / TILE) + 1
	local col_b = math.floor((x + w - 0.01) / TILE) + 1
	local row_a = math.floor(y / TILE) + 1
	local row_b = math.floor((y + h - 0.01) / TILE) + 1
	for row = row_a, row_b do
		for col = col_a, col_b do
			if self:cell_solid(col, row) then
				return true
			end
		end
	end
	return false
end

function Level:liquid_at_point(px, py)
	local col = math.floor(px / TILE) + 1
	local row = math.floor(py / TILE) + 1
	local line = self.liquid[row]
	return line and line[col] or nil
end

function Level:bump_block(col, row, player)
	local block = self.block_map[key(col, row)]
	if block and block.alive then
		block:bump(player)
	end
end

function Level:stomp_cell(col, row, player)
	local block = self.block_map[key(col, row)]
	if block and block.alive then
		if block:stomp_cell(player) then
			Save.add_stat("stomps", 0)
			Effects.shake(4, 0.15)
		end
	end
end

-- Spawning helpers -----------------------------------------------------------

function Level:emit(kind, x, y, opts)
	if kind == "burst" then
		local color = opts and opts.color or {1, 0.9, 0.6}
		self.particles:emit("sparkle", x, y, {count = opts and opts.count or 10, color = {color[1], color[2], color[3], 1}})
		return
	end
	self.particles:emit(kind, x, y, opts)
end

function Level:shake(amount, duration)
	Effects.shake(amount, duration)
end

function Level:add_score(amount, x, y)
	amount = math.floor(amount or 0)
	if amount <= 0 then
		return
	end
	self.score = self.score + amount
	if x and y then
		table.insert(self.floating, {
			text = "+" .. amount,
			x = x,
			y = y - 10,
			vy = -70,
			life = 0.9,
			max_life = 0.9,
			color = {1, 0.9, 0.45, 1},
		})
	end
	Save.add_stat("total_score", 0)
end

function Level:add_floating(text, x, y, color)
	table.insert(self.floating, {
		text = text, x = x, y = y, vy = -55, life = 1.3, max_life = 1.3,
		color = color or {1, 1, 1, 1},
	})
end

function Level:spawn_projectile(kind, x, y, opts)
	opts = opts or {}
	if kind == "lightning" then
		opts.ground_y = opts.ground_y or (self.boss and self.boss.ground_y) or (self.player.y + self.player.h)
	end
	local projectile = Projectiles.new(self, kind, x, y, opts)
	table.insert(self.projectiles, projectile)
	return projectile
end

function Level:spawn_enemy(kind, feet_x, feet_y)
	local enemy = Enemies.new(self, kind, feet_x, feet_y)
	table.insert(self.enemies, enemy)
	return enemy
end

function Level:add_zone(zone)
	zone.t = 0
	zone.hit = false
	table.insert(self.zones, zone)
	return zone
end

function Level:add_pickup(pickup)
	table.insert(self.pickups, pickup)
end

function Level:spawn_reward(col, row, kind)
	local cx = (col - 0.5) * TILE
	local cy = (row - 0.5) * TILE - 6
	local pickup = Pickups.new(self, kind, cx, cy, {flying = true, vy = -520})
	table.insert(self.pickups, pickup)
	return pickup
end

function Level:block_reward(col, row, block)
	if block and block.item then
		self:spawn_reward(col, row, block.item)
		Audio.play("powerup", {volume = 0.5})
		return
	end
	-- Every third item block gives a power-up, the others give coins.
	if self.powerup_cycle >= 2 then
		self.powerup_cycle = 0
		self:spawn_reward(col, row, "powerup")
		Audio.play("powerup", {volume = 0.5})
	else
		self:spawn_reward(col, row, "gold")
		Audio.play("bump", {volume = 0.5})
	end
end

function Level:toggle_gates()
	self.gates_open = not self.gates_open
	Audio.play("switch", {volume = 0.6})
	Effects.shake(4, 0.2)
end

function Level:clear_enemy_projectiles()
	for _, p in ipairs(self.projectiles) do
		if p.owner == "enemy" and not p.dead then
			p:kill(true)
		end
	end
	self.zones = {}
	-- clear summoned minions during a boss transition
	if self.boss and (self.boss.dying or self.boss.state == "transition") then
		for _, enemy in ipairs(self.enemies) do
			if enemy.alive and enemy.kind == "slime" then
				enemy:kill("hit")
			end
		end
	end
end

function Level:explode(x, y, radius, source)
	-- Chain other kegs, damage enemies and break nearby blocks.
	for _, enemy in ipairs(self.enemies) do
		if enemy.alive and enemy ~= source then
			local cx, cy = enemy.x + enemy.w / 2, enemy.y + enemy.h / 2
			if support.distance(cx, cy, x, y) < radius + enemy.w * 0.4 then
				if enemy.kind == "keg" and not enemy.lit then
					enemy:light()
				elseif not enemy.def.invincible then
					enemy:kill("explosion")
				end
			end
		end
	end
	for _, block in ipairs(self.blocks) do
		if block.alive and (block.kind == "brick" or block.kind == "crate") then
			local cx, cy = block.x + TILE / 2, block.y + TILE / 2
			if support.distance(cx, cy, x, y) < radius + 20 then
				block:break_block(false)
			end
		end
	end
	local player = self.player
	if player and not player.dead then
		local px, py = player:get_center()
		if support.distance(px, py, x, y) < radius * 0.72 then
			player:damage(1, x)
		end
	end
end

function Level:damage_area(x, y, w, h, amount)
	local player = self.player
	if player and not player.dead and support.overlap(player.rect, {x = x, y = y, w = w, h = h}) then
		player:damage(amount or 1, x + w / 2)
	end
end

-- Events from gameplay modules ----------------------------------------------

function Level:on_player_jump() end

function Level:on_player_land(player)
	Effects.shake(1.5, 0.06)
end

function Level:on_player_hurt(amount)
	self.damage_taken = self.damage_taken + (amount or 1)
	Save.add_stat("damage", amount or 1)
end

function Level:on_player_died(silent)
	self.deaths = self.deaths + 1
	self.lives = self.lives - 1
	Save.add_stat("deaths", 1)
	Effects.shake(10, 0.4)
end

function Level:on_powerup(kind)
	Save.add_stat("powerups", 1)
end

function Level:on_pickup(pickup)
	if pickup.kind == "gold" then
		self.coins = self.coins + 1
	elseif pickup.kind == "silver" then
		self.silver = self.silver + 1
	elseif pickup.kind == "diamond" then
		self.diamonds = self.diamonds + 1
	elseif pickup.kind == "star" then
		self.star_coins = self.star_coins + 1
		self:add_floating("STAR COIN " .. self.star_coins .. "/" .. self.stars_total, pickup.x, pickup.y - 26, {1, 0.86, 0.3, 1})
	end
end

function Level:on_star_coin(x, y)
	self:add_floating("STAR COIN " .. self.star_coins .. "/" .. self.stars_total, x, y - 26, {1, 0.86, 0.3, 1})
end

function Level:on_enemy_defeated(enemy, cause)
	self.enemies_defeated = self.enemies_defeated + 1
	Save.add_stat("enemies", 1)
	if cause == "stomp" then
		self.stomps = self.stomps + 1
		Save.add_stat("stomps", 1)
	end
	local bonus = 1 + math.min(5, self.player.stomp_combo) * 0.2
	self:add_score((enemy.def.score or 100) * bonus, enemy.x + enemy.w / 2, enemy.y)
end

function Level:on_boss_phase(boss)
	Save.add_stat("total_score", 0)
	self:add_score(1000, boss.x, boss.y - boss.h / 2)
	self:add_floating("PHASE " .. boss.phase, boss.x, boss.y - boss.h / 2 - 30, {1, 0.7, 0.5, 1})
end

function Level:on_boss_start_death(boss) end

function Level:on_boss_defeated(boss)
	self.boss_defeated = true
	self.arena_active = false
	self.camera:clear_arena()
	self.goal = self.goal or self.goal_offset
	if self.goal then
		self.goal.active = true
	end
	self:add_score(5000, boss.x, boss.y - 40)
	self:add_floating("BOSS DEFEATED!", boss.x, boss.y - 90, {1, 0.9, 0.5, 1})
	Save.add_stat("bosses", 1)
	Effects.slowmo(0.4, 0.9)
	Effects.flash({1, 0.95, 0.8}, 0.45, 0.45)
	self.particles:emit("confetti", boss.x, boss.y, {count = 50})
	self:emit("ring", boss.x, boss.y, {size = 30, size_end = 340, color = {1, 0.9, 0.6, 0.9}})
	Audio.stop_music(0.6)
	Audio.play_music(self.level_music, {restart = true})
	Audio.set_intensity(0.25)
	Audio.play("goal", {volume = 0.8})
	if self.callbacks.on_boss_defeated then
		self.callbacks.on_boss_defeated(boss, self)
	end
end

function Level:start_boss_fight()
	local boss = self.boss
	if not boss or boss.started then
		return
	end
	boss:start()
	self.arena_active = true
	self.arena = boss.arena
	self.camera:set_arena({
		left = boss.arena.left,
		right = boss.arena.right,
		top = boss.arena.top,
		bottom = boss.arena.bottom + TILE * 2,
	})
	self.respawn_point = {x = boss.arena.left + TILE, y = boss.ground_y}
	Audio.play_music("boss", {restart = false})
	Audio.set_intensity(1)
	self:add_floating(boss.name:upper(), boss.x, boss.y - boss.h / 2 - 40, {1, 0.6, 0.5, 1})
	if boss.kind then
		Guide.mark(Guide.boss_mark(boss.kind))
	end
	if self.callbacks.on_boss_start then
		self.callbacks.on_boss_start(boss, self)
	end
end

-- Field Guide sightings: mark every enemy, trap, pickup, block, liquid and
-- boss that is close enough to the camera to be seen.
function Level:mark_guide_for_visible()
	local cam = self.camera
	local marked = false
	for _, enemy in ipairs(self.enemies) do
		if enemy.alive and enemy.kind and cam:visible(enemy.x - 30, enemy.y - 30, enemy.w + 60, enemy.h + 60) then
			if Guide.mark(enemy.kind) then
				marked = true
			end
		end
	end
	for _, hazard in ipairs(self.hazards) do
		if hazard.kind then
			local hx = hazard.kind == "geyser" and (hazard.base_x - 40) or (hazard.x - 90)
			local hy = hazard.kind == "geyser" and (hazard.base_y - hazard.h) or (hazard.y - 90)
			local hw = hazard.kind == "geyser" and 80 or 180
			local hh = hazard.kind == "geyser" and hazard.h or 180
			if cam:visible(hx, hy, hw, hh) and Guide.mark(hazard.kind) then
				marked = true
			end
		end
	end
	for _, pickup in ipairs(self.pickups) do
		if pickup.alive and not pickup.collected and pickup.kind and cam:visible(pickup.x - 30, pickup.y - 30, 60, 60) then
			if Guide.mark(pickup.kind) then
				marked = true
			end
		end
	end
	for _, block in ipairs(self.blocks) do
		if block.alive and cam:visible(block.x, block.y, block.w, block.h) then
			if Guide.mark(block.kind) then
				marked = true
			end
		end
	end
	for _, cell in ipairs(self.spike_cells) do
		if cam:visible(cell.x, cell.y, TILE, TILE) and Guide.mark("spikes") then
			marked = true
		end
	end
	for _, cell in ipairs(self.water_top_cells) do
		if cam:visible(cell.x, cell.y, TILE, TILE) and Guide.mark("water") then
			marked = true
		end
	end
	for _, cell in ipairs(self.lava_cells) do
		if cam:visible(cell.x, cell.y, TILE, TILE) and Guide.mark("lava") then
			marked = true
		end
	end
	if self.checkpoints then
		for _, checkpoint in ipairs(self.checkpoints) do
			if cam:visible(checkpoint.x - 40, checkpoint.y - 140, 80, 140) and Guide.mark("checkpoint_flag") then
				marked = true
			end
		end
	end
	if self.goal and cam:visible(self.goal.x - 40, self.goal.y - 180, 80, 180) and Guide.mark("goal_flag") then
		marked = true
	end
	if marked then
		Save.dirty = true
	end
end

-- Update ---------------------------------------------------------------------

function Level:update_clouds(dt)
	self.cloud_timer = self.cloud_timer - dt
	if self.cloud_timer <= 0 then
		self.cloud_timer = 1.8 + love.math.random() * 1.4
		local cam_x, cam_y = self.camera:get_offset()
		local image = self.cloud_surfs[love.math.random(#self.cloud_surfs)]
		local cloud = sprites.Cloud.new({cam_x + settings.WINDOW_WIDTH + 120, cam_y + love.math.random(-80, 260)}, image, {self.clouds}, -600)
		cloud.scale = love.math.random(0, 4) > 2 and 1.6 or 1
		cloud.tint = {1, 1, 1, 0.85}
	end
end

function Level:startup_clouds()
	local cam_x, cam_y = self.camera:get_offset()
	for i = 1, 10 do
		local image = self.cloud_surfs[love.math.random(#self.cloud_surfs)]
		local cloud = sprites.Cloud.new({
			cam_x + love.math.random(-200, settings.WINDOW_WIDTH + 200),
			cam_y + love.math.random(-120, 220),
		}, image, {self.clouds}, cam_x - 900)
		cloud.scale = love.math.random(0, 4) > 2 and 1.6 or 1
		cloud.tint = {1, 1, 1, 0.85}
	end
end

function Level:check_spikes()
	for _, cell in ipairs(self.spike_cells) do
		local rect = {x = cell.x + 8, y = cell.y + 40, w = 48, h = 24}
		if support.overlap(self.player.rect, rect) then
			if self.player:damage(1, cell.x + 32) then
				self:emit("spark", cell.x + 32, cell.y + 46, {count = 6})
				break
			end
		end
	end
end

function Level:check_enemies(dt)
	local player = self.player
	for _, enemy in ipairs(self.enemies) do
		if enemy.alive and not player.dead and support.overlap(player.rect, enemy:rect()) then
			local player_bottom = player.y + player.h
			local enemy_top = enemy.y
			local falling = player.vy > 40
			local from_above = (player_bottom - enemy_top) < enemy.h * 0.62
			if enemy.def.passive then
				if falling and from_above then
					enemy:stomp(player)
					player:bounce(420)
					Effects.shake(4, 0.15)
				end
			elseif enemy.def.stompable and falling and from_above and not enemy.def.invincible then
				enemy:stomp(player)
				player.stomp_combo = player.stomp_combo + 1
				player:bounce(430 + math.min(140, player.stomp_combo * 20))
				Save.set_stat_max("best_combo", player.stomp_combo)
				self:emit("stomp", enemy.x + enemy.w / 2, enemy_top + 8, {})
				Audio.play("stomp", {random_pitch = 0.1, pitch = 1 + math.min(0.4, player.stomp_combo * 0.06)})
				Effects.hitstop(0.045)
				Effects.shake(4, 0.16)
				-- a double bounce keeps you in the air for combos
				if player.stomp_combo > 1 then
					self:add_floating("x" .. player.stomp_combo, enemy.x + enemy.w / 2, enemy_top - 20, {1, 0.85, 0.4, 1})
				end
			else
				if player:damage(1, enemy.x + enemy.w / 2) then
					Effects.hitstop(0.03)
				end
			end
		end
	end
end

function Level:check_hazards()
	local player = self.player
	if player.dead then
		return
	end
	for _, hazard in ipairs(self.hazards) do
		if hazard:damages_player() and support.overlap(player.rect, hazard:rect()) then
			player:damage(1, hazard.x)
		end
	end
end

function Level:update_zones(dt)
	local player = self.player
	for i = #self.zones, 1, -1 do
		local zone = self.zones[i]
		zone.t = zone.t + dt
		local active = zone.t >= zone.delay and zone.t < zone.delay + zone.duration
		if active and not zone.hit and not player.dead then
			local rect = {x = zone.x - zone.w / 2, y = zone.y - zone.h, w = zone.w, h = zone.h}
			if support.overlap(player.rect, rect) then
				if player:damage(1, zone.x) then
					zone.hit = true
				end
			end
		end
		if zone.t > zone.delay + zone.duration + 0.15 then
			table.remove(self.zones, i)
		end
	end
end

function Level:update_boss(dt)
	local boss = self.boss
	if not boss then
		return
	end
	local player = self.player
	if not boss.started and not boss.defeated and not player.dead then
		if player.x + player.w / 2 > boss.arena.left + TILE * 2.5 then
			self:start_boss_fight()
		end
	end
	if not boss.started then
		return
	end
	boss:update(dt)
	if self.arena_active then
		local left = boss.arena.left + 18
		local right = boss.arena.right - 18 - player.w
		if player.x < left then
			player.x = left
			if player.vx < 0 then player.vx = 0 end
		elseif player.x > right then
			player.x = right
			if player.vx > 0 then player.vx = 0 end
		end
	end
	if boss.started and not boss.defeated and not boss.dying and not player.dead then
		local weak = boss:weak_rect()
		local stomped = false
		if weak and support.overlap(weak, player.rect) and player.vy > 30 and (player.y + player.h) - weak.y < 56 then
			stomped = boss:hit(player)
		end
		if not stomped and support.overlap(boss:body_rect(), player.rect) then
			player:damage(1, boss.x)
		end
	end
end

function Level:update_checkpoints()
	local player = self.player
	if player.dead then
		return
	end
	for _, checkpoint in ipairs(self.checkpoints) do
		checkpoint.t = checkpoint.t + (dt or 0)
		if not checkpoint.active then
			local rect = {x = checkpoint.x - 40, y = checkpoint.y - 130, w = 80, h = 130}
			if support.overlap(player.rect, rect) then
				checkpoint.active = true
				self.respawn_point = {x = checkpoint.x, y = checkpoint.y}
				Audio.play("checkpoint")
				self:emit("ring", checkpoint.x, checkpoint.y - 60, {size = 14, size_end = 110, color = {0.5, 0.95, 0.6, 0.9}})
				self:emit("sparkle", checkpoint.x, checkpoint.y - 80, {count = 12, color = {0.55, 1, 0.65, 1}})
				self:add_floating("CHECKPOINT", checkpoint.x, checkpoint.y - 140, {0.6, 1, 0.7, 1})
				player:heal(1)
				Save.add_stat("checkpoints", 1)
			end
		end
	end
end

function Level:complete()
	if self.state ~= "playing" then
		return
	end
	self.state = "complete"
	local player = self.player
	Audio.stop_music(0.5)
	Audio.play("goal", {volume = 0.9})
	Audio.play_music("victory", {intensity = false})
	Effects.flash({1, 0.95, 0.8}, 0.4, 0.4)
	Effects.shake(6, 0.3)
	if self.goal then
		self.particles:emit("confetti", self.goal.x, self.goal.y - 100, {count = 60})
		self.particles:emit("sparkle", self.goal.x, self.goal.y - 100, {count = 20})
	end
	Save.add_stat("perfect_runs", 0)
	if self.damage_taken == 0 then
		Save.add_stat("perfect_runs", 1)
	end
	if self.par and self.level_time <= self.par then
		Save.add_stat("speed_runs", 1)
	end
	if player.hp == 1 then
		Save.add_stat("close_calls", 1)
	end
	self:add_score(1000 + self.star_coins * 500, player.x, player.y - 30)
	local result = self:build_result()
	self.result = result
	if self.callbacks.on_complete then
		self.callbacks.on_complete(result, self)
	end
end

function Level:build_result()
	local time_bonus = 0
	if self.par then
		time_bonus = math.max(0, math.floor((self.par - self.level_time) * 25))
	end
	return {
		level_id = self.levelId,
		mode = self.mode,
		completed = true,
		time = self.level_time,
		score = self.score + time_bonus,
		time_bonus = time_bonus,
		coins = self.coins,
		silver = self.silver,
		diamonds = self.diamonds,
		star_coins = self.star_coins,
		stars_total = self.stars_total,
		deaths = self.deaths,
		damage_taken = self.damage_taken,
		enemies = self.enemies_defeated,
		lives = self.lives,
		perfect = self.damage_taken == 0,
	}
end

function Level:respawn_player()
	local player = self.player
	local point = self.respawn_point or self.spawn_point
	player:revive(point.x, point.y)
	self:clear_enemy_projectiles()
	if self.boss and self.boss.started and not self.boss.defeated then
		if self.boss.state == "attack" or self.boss.state == "transition" then
			self.boss.state = "idle"
			self.boss.timer = 1.4
			self.boss.vulnerable = false
			self.boss.attack_name = nil
			if self.boss.state == "transition" then
				self.boss.state = "idle"
			end
			if not self.boss.invulnerable and self.boss.phase > 1 then
				self.boss.invulnerable = false
			end
		end
	end
	self.camera:follow({x = player.x + player.w / 2, y = player.y, facing = 0, instant = true}, 0)
end

function Level:update(dt)
	self.time = self.time + dt
	self:update_clouds(dt)
	self.clouds:update(dt)
	self.bg_sprites:update(dt)
	self.deco_sprites:update(dt)
	self.water_sprites:update(dt)
	self.particles:update(dt)

	-- floating score texts
	for i = #self.floating, 1, -1 do
		local f = self.floating[i]
		f.life = f.life - dt
		f.y = f.y + f.vy * dt
		if f.life <= 0 then
			table.remove(self.floating, i)
		end
	end

	local player = self.player

	if self.state == "playing" then
		self.level_time = self.level_time + dt

		-- Blocks and platforms move first so the player can ride them.
		for _, block in ipairs(self.blocks) do
			if block.alive then
				block:update(dt)
			end
		end

		-- Wind from the final boss
		if self.wind ~= 0 and not player.dead then
			local nx = player.x + self.wind * dt
			if not self:rect_solid(nx, player.y + 6, player.w, player.h - 12) then
				player.x = nx
			end
		end

		player:update(dt)

		if self.state == "playing" then
			self:update_boss(dt)

			for _, enemy in ipairs(self.enemies) do
				if enemy.alive then
					enemy:update(dt)
				end
			end

			for _, hazard in ipairs(self.hazards) do
				hazard:update(dt)
			end

			for i = #self.projectiles, 1, -1 do
				local projectile = self.projectiles[i]
				projectile:update(dt)
				if projectile.dead then
					table.remove(self.projectiles, i)
				end
			end

			self:update_zones(dt)

			for i = #self.pickups, 1, -1 do
				local pickup = self.pickups[i]
				pickup:update(dt)
				if pickup.alive and not pickup.collected and not player.dead and pickup.delay <= 0 then
					if support.overlap(pickup:rect(), player.rect) then
						pickup:collect(player)
					end
				end
				if not pickup.alive then
					table.remove(self.pickups, i)
				end
			end

			-- Remove dead enemies now and then to keep the list small.
			for i = #self.enemies, 1, -1 do
				if not self.enemies[i].alive then
					table.remove(self.enemies, i)
				end
			end

			self:check_enemies(dt)
			self:check_hazards()
			self:check_spikes()
			self:update_checkpoints(dt)

			-- Field Guide sightings, four times a second
			self.guide_timer = (self.guide_timer or 0) - dt
			if self.guide_timer <= 0 then
				self.guide_timer = 0.25
				self:mark_guide_for_visible()
			end

			-- Goal flag
			if self.goal and self.goal.active and not player.dead then
				local rect = {x = self.goal.x - 26, y = self.goal.y - 160, w = 52, h = 160}
				if support.overlap(rect, player.rect) then
					self:complete()
				end
			end
		end

		-- Death and respawn
		if player.dead and player.dead_timer <= 0 and self.state == "playing" then
			if self.lives <= 0 then
				self.state = "gameover"
				Audio.stop_music(0.5)
				if self.callbacks.on_gameover then
					self.callbacks.on_gameover(self:build_result(), self)
				end
			else
				self:respawn_player()
			end
		end
	end

	if self.goal then
		self.goal.t = self.goal.t + dt
	end

	-- Camera follows the player
	local target = {
		x = player.x + player.w / 2,
		y = player.y + player.h / 2 - 50,
		facing = player.facing * 0.5,
	}
	self.camera:follow(target, dt)

	-- Dynamic music intensity
	if self.boss and self.boss.started and not self.boss.defeated then
		Audio.set_intensity(1)
	elseif self.state == "playing" then
		local near_enemy = false
		for _, enemy in ipairs(self.enemies) do
			if enemy.alive and math.abs(enemy.x - player.x) < 420 then
				near_enemy = true
				break
			end
		end
		if player.hp <= 1 then
			Audio.set_intensity(0.85)
		elseif self.par and self.level_time > self.par then
			Audio.set_intensity(0.9)
		elseif near_enemy then
			Audio.set_intensity(0.65)
		else
			Audio.set_intensity(0.3)
		end
	end
end

-- Drawing --------------------------------------------------------------------

function Level:draw_terrain(cam)
	local tint = self.theme.tint
	love.graphics.setColor(tint[1], tint[2], tint[3], 1)
	for _, tile in ipairs(self.terrain_tiles) do
		if cam:visible(tile.x, tile.y, TILE, TILE) then
			love.graphics.draw(tile.image, tile.x, tile.y)
		end
	end
	-- steel and ice cells
	local row_a = math.max(1, math.floor((cam.y - 360) / TILE) + 1)
	local row_b = math.min(self.rows, math.floor((cam.y + 360) / TILE) + 2)
	local col_a = math.max(1, math.floor((cam.x - 640) / TILE) + 1)
	local col_b = math.min(self.cols, math.floor((cam.x + 640) / TILE) + 2)
	for row = row_a, row_b do
		for col = col_a, col_b do
			local kind = self.block_kind[row] and self.block_kind[row][col]
			if kind == "steel" then
				local x, y = (col - 1) * TILE, (row - 1) * TILE
				love.graphics.setColor(0.52, 0.56, 0.66, 1)
				love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 5, 5)
				love.graphics.setColor(0.72, 0.76, 0.86, 1)
				love.graphics.rectangle("fill", x + 6, y + 6, 52, 8, 3, 3)
				love.graphics.setColor(0.36, 0.38, 0.46, 1)
				love.graphics.circle("fill", x + 14, y + 16, 4)
				love.graphics.circle("fill", x + 50, y + 16, 4)
				love.graphics.circle("fill", x + 14, y + 50, 4)
				love.graphics.circle("fill", x + 50, y + 50, 4)
				love.graphics.setColor(tint[1], tint[2], tint[3], 1)
			elseif kind == "ice" then
				local x, y = (col - 1) * TILE, (row - 1) * TILE
				love.graphics.setColor(0.6, 0.85, 1.0, 0.95)
				love.graphics.rectangle("fill", x + 2, y + 2, 60, 60, 8, 8)
				love.graphics.setColor(0.85, 0.96, 1.0, 0.9)
				love.graphics.rectangle("fill", x + 6, y + 6, 52, 10, 4, 4)
				love.graphics.setColor(1, 1, 1, 0.45)
				love.graphics.polygon("fill", x + 10, y + 22, x + 22, y + 14, x + 16, y + 34)
				love.graphics.setColor(0.4, 0.68, 0.9, 0.55)
				love.graphics.setLineWidth(2)
				love.graphics.line(x + 40, y + 20, x + 50, y + 36, x + 44, y + 54)
				love.graphics.setLineWidth(1)
				love.graphics.setColor(tint[1], tint[2], tint[3], 1)
			end
		end
	end
end

function Level:draw_liquids(cam)
	-- Deep water is drawn by the sprite group; lava is drawn here.
	for _, cell in ipairs(self.lava_cells) do
		if cam:visible(cell.x, cell.y, TILE, TILE) then
			local flicker = 0.5 + 0.5 * math.sin(self.time * 4 + cell.x * 0.03)
			if cell.top then
				love.graphics.setColor(1.0, 0.45 + flicker * 0.15, 0.1, 1)
				love.graphics.rectangle("fill", cell.x, cell.y + 18, TILE, TILE - 18)
				love.graphics.setColor(1.0, 0.82, 0.3, 0.9)
				local wave = math.sin(self.time * 3 + cell.x * 0.05) * 4
				love.graphics.rectangle("fill", cell.x, cell.y + 14 + wave, TILE, 8, 4, 4)
				if math.random() < 0.015 then
					self.particles:emit("fire", cell.x + love.math.random(0, 64), cell.y + 10, {count = 1, vy = -90})
				end
			else
				love.graphics.setColor(0.82, 0.24, 0.08, 1)
				love.graphics.rectangle("fill", cell.x, cell.y, TILE, TILE)
				love.graphics.setColor(1.0, 0.42, 0.12, 0.35 + flicker * 0.2)
				love.graphics.rectangle("fill", cell.x + 8, cell.y + 10, 48, 12, 6, 6)
			end
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Level:draw_spikes(cam)
	local image = Assets.get("spikes")
	for _, cell in ipairs(self.spike_cells) do
		if cam:visible(cell.x, cell.y, TILE, TILE) then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(image, cell.x, cell.y)
		end
	end
end

function Level:draw_checkpoints(cam)
	for _, cp in ipairs(self.checkpoints) do
		if cam:visible(cp.x - 40, cp.y - 140, 80, 140) then
			local color = cp.active and {0.4, 0.95, 0.55} or {0.75, 0.78, 0.86}
			love.graphics.setColor(0.32, 0.34, 0.42, 1)
			love.graphics.rectangle("fill", cp.x - 4, cp.y - 128, 8, 128, 3, 3)
			love.graphics.setColor(color)
			local wave = cp.active and math.sin(self.time * 5) * 5 or 0
			if cp.active then
				love.graphics.polygon("fill", cp.x + 4, cp.y - 126, cp.x + 46 + wave, cp.y - 110, cp.x + 4, cp.y - 92)
				love.graphics.setColor(0.4, 0.95, 0.55, 0.2 + 0.12 * math.sin(self.time * 4))
				love.graphics.circle("fill", cp.x, cp.y - 100, 46)
			else
				love.graphics.polygon("fill", cp.x + 4, cp.y - 126, cp.x + 36, cp.y - 112, cp.x + 4, cp.y - 98)
			end
			love.graphics.setColor(0.3, 0.32, 0.4, 1)
			love.graphics.rectangle("fill", cp.x - 14, cp.y - 8, 28, 8, 3, 3)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Level:draw_goal(cam)
	local goal = self.goal
	if not goal then
		return
	end
	if not goal.active then
		-- Show a locked shimmer before the boss falls.
		if self.boss and not self.boss.defeated and cam:visible(goal.x - 30, goal.y - 160, 60, 160) then
			love.graphics.setColor(0.6, 0.5, 0.8, 0.25 + 0.1 * math.sin(self.time * 3))
			love.graphics.rectangle("fill", goal.x - 5, goal.y - 150, 10, 150, 4, 4)
		end
		return
	end
	if not cam:visible(goal.x - 40, goal.y - 190, 80, 190) then
		return
	end
	love.graphics.setColor(0.36, 0.34, 0.42, 1)
	love.graphics.rectangle("fill", goal.x - 5, goal.y - 170, 10, 170, 4, 4)
	love.graphics.setColor(0.96, 0.8, 0.35, 1)
	love.graphics.circle("fill", goal.x, goal.y - 174, 10)
	-- waving pennant
	local wave = math.sin(self.time * 4) * 8
	love.graphics.setColor(0.95, 0.35, 0.32, 1)
	love.graphics.polygon("fill", goal.x + 5, goal.y - 166, goal.x + 62, goal.y - 148 + wave, goal.x + 5, goal.y - 130)
	love.graphics.setColor(0.98, 0.86, 0.4, 1)
	love.graphics.circle("fill", goal.x + 26, goal.y - 150 + wave * 0.5, 6)
	love.graphics.setColor(0.3, 0.32, 0.4, 1)
	love.graphics.rectangle("fill", goal.x - 16, goal.y - 10, 32, 10, 4, 4)
	love.graphics.setColor(1, 1, 1, 1)
end

function Level:draw_zones(cam)
	for _, zone in ipairs(self.zones) do
		if not cam:visible(zone.x - 100, zone.y - zone.h - 40, 200, zone.h + 80) then
			goto continue_zone
		end
		local t = zone.t
		if t < zone.delay then
			local k = t / zone.delay
			local pulse = 0.4 + 0.6 * math.abs(math.sin(t * 16))
			love.graphics.setColor(1, 0.45, 0.4, 0.35 * pulse)
			love.graphics.ellipse("fill", zone.x, zone.y - 4, zone.w * 0.55 * (0.6 + k * 0.5), 10)
			love.graphics.setColor(1, 0.55, 0.5, 0.9 * pulse)
			love.graphics.setLineWidth(3)
			love.graphics.ellipse("line", zone.x, zone.y - 4, zone.w * 0.55, 10)
			love.graphics.setLineWidth(1)
			love.graphics.setColor(1, 0.95, 0.8, 0.9)
			love.graphics.rectangle("fill", zone.x - 4, zone.y - zone.h * 0.5 - 20, 8, 30, 4, 4)
		else
			local k = math.min(1, (t - zone.delay) / 0.12)
			local fade = math.min(1, (zone.delay + zone.duration - t) / 0.15)
			local height = zone.h * k
			local x = zone.x
			local base = zone.y
			if zone.kind == "tentacle" then
				local sway = math.sin(t * 16) * 14
				love.graphics.setColor(0.72, 0.3, 0.6, 0.95 * fade)
				love.graphics.polygon("fill", x - zone.w / 2, base, x + zone.w / 2, base, x + zone.w * 0.28 + sway, base - height, x - zone.w * 0.28 + sway, base - height)
				love.graphics.setColor(0.95, 0.55, 0.8, 0.85 * fade)
				love.graphics.circle("fill", x + sway, base - height, zone.w * 0.3)
				for i = 0, 3 do
					love.graphics.circle("fill", x + sway + (i - 1.5) * 9, base - height + 14 + math.sin(t * 14 + i) * 4, 5)
				end
			elseif zone.kind == "coral" then
				love.graphics.setColor(0.95, 0.5, 0.55, 0.95 * fade)
				for i = -1, 1 do
					local sx = x + i * 16
					local hh = height * (1 - math.abs(i) * 0.25)
					love.graphics.polygon("fill", sx - 12, base, sx + 12, base, sx, base - hh)
				end
				love.graphics.setColor(1, 0.82, 0.7, 0.8 * fade)
				love.graphics.circle("fill", x, base - height, 10)
			elseif zone.kind == "poison" then
				love.graphics.setColor(0.45, 0.8, 0.3, 0.75 * fade)
				love.graphics.rectangle("fill", x - zone.w / 2, base - height, zone.w, height, 12, 12)
				love.graphics.setColor(0.75, 1, 0.5, 0.8 * fade)
				for i = 0, 4 do
					local by = base - 20 - ((t * 120 + i * 34) % math.max(40, height - 20))
					love.graphics.circle("fill", x + math.sin(i * 2 + t * 6) * 12, by, 5)
				end
			elseif zone.kind == "freeze" then
				love.graphics.setColor(0.65, 0.88, 1, 0.9 * fade)
				love.graphics.polygon("fill", x - zone.w / 2, base, x + zone.w / 2, base, x + zone.w * 0.2, base - height, x, base - height - 16, x - zone.w * 0.2, base - height)
				love.graphics.setColor(1, 1, 1, 0.7 * fade)
				love.graphics.polygon("fill", x - 6, base, x, base - height * 0.8, x + 6, base)
			else
				-- flame
				local wobble = math.sin(t * 20) * 8
				love.graphics.setBlendMode("add")
				love.graphics.setColor(1, 0.32, 0.08, 0.5 * fade)
				love.graphics.polygon("fill", x - zone.w / 2, base, x - zone.w * 0.2 + wobble, base - height, x + zone.w * 0.2 + wobble, base - height, x + zone.w / 2, base)
				love.graphics.setColor(1, 0.6, 0.18, 0.8 * fade)
				love.graphics.polygon("fill", x - zone.w * 0.32, base, x + wobble * 0.5, base - height * 0.9, x + zone.w * 0.32, base)
				love.graphics.setColor(1, 0.92, 0.6, 0.85 * fade)
				love.graphics.polygon("fill", x - zone.w * 0.14, base, x + wobble * 0.3, base - height * 0.68, x + zone.w * 0.14, base)
				love.graphics.setBlendMode("alpha")
				if math.random() < 0.4 then
					self.particles:emit("trail", x + love.math.random(-16, 16), base - love.math.random(10, height), {size = 8, life = 0.25, color = {1, 0.55, 0.15, 0.6}})
				end
			end
		end
		::continue_zone::
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Level:draw()
	local cam = self.camera
	local ox, oy = cam:get_offset()
	local shx, shy = Effects.get_shake()
	Backdrop.draw_sky(self.theme, cam.x, cam.y, self.time)
	Backdrop.draw_fog(self.theme, cam.x, self.time)

	love.graphics.push()
	love.graphics.translate(-ox + shx, -oy + shy)

	self.clouds:draw()
	self.water_sprites:draw()
	self.bg_sprites:draw()
	self:draw_terrain(cam)
	self:draw_liquids(cam)
	self:draw_spikes(cam)

	for _, block in ipairs(self.blocks) do
		if block.alive and cam:visible(block.x - 20, block.y - 20, block.w + 40, block.h + 40) then
			block:draw()
		end
	end

	self:draw_checkpoints(cam)
	self:draw_goal(cam)
	self:draw_zones(cam)

	for _, pickup in ipairs(self.pickups) do
		if pickup.alive and cam:visible(pickup.x - 40, pickup.y - 40, 80, 80) then
			pickup:draw()
		end
	end

	for _, hazard in ipairs(self.hazards) do
		if cam:visible(hazard.x - 80, hazard.y - 140, 160, 280) then
			hazard:draw()
		end
	end

	for _, enemy in ipairs(self.enemies) do
		if enemy.alive and cam:visible(enemy.x - 30, enemy.y - 40, enemy.w + 60, enemy.h + 80) then
			enemy:draw()
		end
	end

	if self.boss and not self.boss.defeated then
		self.boss:draw()
	end

	for _, projectile in ipairs(self.projectiles) do
		if not projectile.dead and cam:visible(projectile.x - 120, projectile.y - 460, 240, 920) then
			projectile:draw()
		end
	end

	self.player:draw()
	self.particles:draw()

	-- Floating texts
	if #self.floating > 0 then
		local font = UI.font(18)
		love.graphics.setFont(font)
		for _, f in ipairs(self.floating) do
			local alpha = math.min(1, f.life / (f.max_life * 0.4))
			love.graphics.setColor(0, 0, 0, alpha * 0.6)
			love.graphics.printf(f.text, f.x - 119, f.y + 2, 240, "center")
			love.graphics.setColor(f.color[1], f.color[2], f.color[3], alpha)
			love.graphics.printf(f.text, f.x - 120, f.y, 240, "center")
		end
	end

	self.deco_sprites:draw()
	love.graphics.pop()

	Backdrop.draw_front(self.theme, cam.x, cam.y, self.time)
	Effects.draw_weather()
	love.graphics.setColor(1, 1, 1, 1)
end

return Level
