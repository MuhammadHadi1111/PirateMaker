-- The level you play. It builds every sprite from the editor grid.

local settings = require("settings")
local support = require("support")
local Group = require("group")
local sprites = require("sprites")

local ITEM = settings.ITEM
local Z = settings.LEVEL_LAYERS

-- A group that draws with the camera on the player.
local CameraGroup = setmetatable({}, {__index = Group})
CameraGroup.__index = CameraGroup

function CameraGroup.new()
	local self = setmetatable(Group.new(), CameraGroup)
	self.offset = {x = 0, y = 0}
	return self
end

function CameraGroup:draw_horizon()
	local horizon_pos = self.horizon_y - self.offset.y

	if horizon_pos < settings.WINDOW_HEIGHT then
		support.set_color(settings.SEA_COLOR)
		love.graphics.rectangle("fill", 0, horizon_pos, settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT - horizon_pos)

		support.set_color(settings.HORIZON_TOP_COLOR)
		love.graphics.rectangle("fill", 0, horizon_pos - 10, settings.WINDOW_WIDTH, 10)
		love.graphics.rectangle("fill", 0, horizon_pos - 16, settings.WINDOW_WIDTH, 4)
		love.graphics.rectangle("fill", 0, horizon_pos - 20, settings.WINDOW_WIDTH, 2)

		support.set_color(settings.HORIZON_COLOR)
		love.graphics.rectangle("fill", 0, horizon_pos - 1, settings.WINDOW_WIDTH, 3)
	end

	if horizon_pos < 0 then
		support.set_color(settings.SEA_COLOR)
		love.graphics.rectangle("fill", 0, 0, settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT)
	end
end

function CameraGroup:custom_draw(player)
	local px, py = support.center(player.rect)
	self.offset.x = px - settings.WINDOW_WIDTH / 2
	self.offset.y = py - settings.WINDOW_HEIGHT / 2

	love.graphics.push()
	love.graphics.translate(-self.offset.x, -self.offset.y)
	for _, sprite in ipairs(self.items) do
		if sprite.alive and sprite.z == Z.clouds then
			sprite:draw()
		end
	end
	love.graphics.pop()

	self:draw_horizon()

	love.graphics.push()
	love.graphics.translate(-self.offset.x, -self.offset.y)
	for _, layer in ipairs(settings.LEVEL_ORDER) do
		for _, sprite in ipairs(self.items) do
			if sprite.alive and sprite.z == settings.LEVEL_LAYERS[layer] then
				sprite:draw()
			end
		end
	end
	love.graphics.pop()
end

local Level = {}
Level.__index = Level

function Level.new(grid, switch, assets, sounds)
	local self = setmetatable({}, Level)
	self.switch = switch

	self.all_sprites = CameraGroup.new()
	self.coin_sprites = Group.new()
	self.damage_sprites = Group.new()
	self.collision_sprites = Group.new()
	self.shell_sprites = Group.new()

	self.horizon_y = settings.WINDOW_HEIGHT / 2
	self.all_sprites.horizon_y = self.horizon_y
	self:build_level(grid, assets, sounds.jump)

	-- A level with no player still shows and still returns to the editor.
	if not self.player then
		self.player = sprites.Player.new({0, 0}, assets.player, {self.all_sprites}, self.collision_sprites, sounds.jump)
	end

	-- The right edge is after the last ground tile. A level with no ground
	-- still gets one screen of room.
	local right = nil
	for pos in pairs(grid.terrain or {}) do
		local x = support.key_to_cell(pos)
		if x and (not right or x > right) then
			right = x
		end
	end
	if not right then
		right = settings.WINDOW_WIDTH
	end
	self.level_limits = {left = -settings.WINDOW_WIDTH, right = right + 500}

	self.particle_surfs = assets.particle
	self.cloud_surfs = assets.clouds
	self.cloud_timer = 0
	self:startup_clouds()

	self.bg_music = sounds.music
	self.bg_music:setVolume(0.4)
	self.bg_music:play()

	self.coin_sound = sounds.coin
	self.coin_sound:setVolume(0.3)

	self.hit_sound = sounds.hit
	self.hit_sound:setVolume(0.3)

	return self
end

function Level:build_level(grid, assets, jump_sound)
	for _, layer_name in ipairs(settings.LAYER_BUILD_ORDER) do
		local layer = grid[layer_name] or {}
		for pos, data in pairs(layer) do
			local x, y = support.key_to_cell(pos)
			if x then
				if layer_name == "terrain" then
					sprites.Generic.new({x, y}, assets.land[data], {self.all_sprites, self.collision_sprites})
				elseif layer_name == "water" then
					if data == "top" then
						sprites.Animated.new(assets.water_top, {x, y}, {self.all_sprites}, Z.water)
					else
						sprites.Generic.new({x, y}, assets.water_bottom, {self.all_sprites}, Z.water)
					end
				end

				if type(data) == "number" then
					if data == ITEM.player then
						self.player = sprites.Player.new({x, y}, assets.player, {self.all_sprites}, self.collision_sprites, jump_sound)
					elseif data == ITEM.sky then
						self.horizon_y = y
						self.all_sprites.horizon_y = y
					elseif data == ITEM.gold then
						sprites.Coin.new("gold", assets.gold, {x, y}, {self.all_sprites, self.coin_sprites})
					elseif data == ITEM.silver then
						sprites.Coin.new("silver", assets.silver, {x, y}, {self.all_sprites, self.coin_sprites})
					elseif data == ITEM.diamond then
						sprites.Coin.new("diamond", assets.diamond, {x, y}, {self.all_sprites, self.coin_sprites})
					elseif data == ITEM.spikes then
						sprites.Spikes.new(assets.spikes, {x, y}, {self.all_sprites, self.damage_sprites})
					elseif data == ITEM.tooth then
						sprites.Tooth.new(assets.tooth, {x, y}, {self.all_sprites, self.damage_sprites}, self.collision_sprites)
					elseif data == ITEM.shell_left then
						sprites.Shell.new("left", assets.shell, {x, y}, {self.all_sprites, self.collision_sprites, self.shell_sprites}, assets.pearl, self.damage_sprites)
					elseif data == ITEM.shell_right then
						sprites.Shell.new("right", assets.shell, {x, y}, {self.all_sprites, self.collision_sprites, self.shell_sprites}, assets.pearl, self.damage_sprites)
					elseif data == ITEM.small_fg then
						sprites.Animated.new(assets.palms.small_fg, {x, y}, {self.all_sprites})
						sprites.Block.new({x, y}, 76, 50, self.collision_sprites)
					elseif data == ITEM.large_fg then
						sprites.Animated.new(assets.palms.large_fg, {x, y}, {self.all_sprites})
						sprites.Block.new({x, y}, 76, 50, self.collision_sprites)
					elseif data == ITEM.left_fg then
						sprites.Animated.new(assets.palms.left_fg, {x, y}, {self.all_sprites})
						sprites.Block.new({x, y}, 76, 50, self.collision_sprites)
					elseif data == ITEM.right_fg then
						sprites.Animated.new(assets.palms.right_fg, {x, y}, {self.all_sprites})
						sprites.Block.new({x + 50, y}, 76, 50, self.collision_sprites)
					elseif data == ITEM.small_bg then
						sprites.Animated.new(assets.palms.small_bg, {x, y}, {self.all_sprites}, Z.bg)
					elseif data == ITEM.large_bg then
						sprites.Animated.new(assets.palms.large_bg, {x, y}, {self.all_sprites}, Z.bg)
					elseif data == ITEM.left_bg then
						sprites.Animated.new(assets.palms.left_bg, {x, y}, {self.all_sprites}, Z.bg)
					elseif data == ITEM.right_bg then
						sprites.Animated.new(assets.palms.right_bg, {x, y}, {self.all_sprites}, Z.bg)
					end
				end
			end
		end
	end

	for _, shell in ipairs(self.shell_sprites.items) do
		shell.player = self.player
	end
end

function Level:get_coins()
	for i = #self.coin_sprites.items, 1, -1 do
		local coin = self.coin_sprites.items[i]
		if coin.alive and support.overlap(coin.rect, self.player.rect) then
			self.coin_sound:play()
			sprites.Particle.new(self.particle_surfs, {support.center(coin.rect)}, {self.all_sprites})
			coin:kill()
		end
	end
end

function Level:get_damage()
	for _, sprite in ipairs(self.damage_sprites.items) do
		if sprite.alive and support.overlap(sprite.rect, self.player.rect) then
			self.hit_sound:play()
			self.player:damage()
		end
	end
end

function Level:keypressed(key)
	if key == "escape" then
		self.switch()
		self.bg_music:stop()
	end
end

function Level:create_clouds(dt)
	self.cloud_timer = self.cloud_timer + dt
	if self.cloud_timer < 2 then
		return
	end
	self.cloud_timer = self.cloud_timer - 2

	local image = self.cloud_surfs[love.math.random(#self.cloud_surfs)]
	local scale = love.math.random(0, 5) > 3 and 2 or 1
	local x = self.level_limits.right + love.math.random(100, 300)
	local y = self.horizon_y - love.math.random(-50, 600)
	local cloud = sprites.Cloud.new({x, y}, image, {self.all_sprites}, self.level_limits.left)
	cloud.scale = scale
end

function Level:startup_clouds()
	for i = 1, 40 do
		local image = self.cloud_surfs[love.math.random(#self.cloud_surfs)]
		local scale = love.math.random(0, 5) > 3 and 2 or 1
		local x = love.math.random(self.level_limits.left, self.level_limits.right)
		local y = self.horizon_y - love.math.random(-50, 600)
		local cloud = sprites.Cloud.new({x, y}, image, {self.all_sprites}, self.level_limits.left)
		cloud.scale = scale
	end
end

function Level:update(dt)
	self.all_sprites:update(dt)
	self:get_coins()
	self:get_damage()
	self:create_clouds(dt)
end

function Level:draw()
	support.set_color(settings.SKY_COLOR)
	love.graphics.rectangle("fill", 0, 0, settings.WINDOW_WIDTH, settings.WINDOW_HEIGHT)
	self.all_sprites:custom_draw(self.player)
end

return Level
