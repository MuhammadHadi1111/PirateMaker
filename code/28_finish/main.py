import pygame, sys
from pygame.math import Vector2 as vector
from settings import *
from support import *

from pygame.image import load

from editor import Editor
from level import Level

from os import walk

class Main:
	def __init__(self):
		pygame.init()
		self.display_surface = pygame.display.set_mode((WINDOW_WIDTH, WINDOW_HEIGHT))
		pygame.display.set_caption('Level Loom')
		self.clock = pygame.time.Clock()
		self.imports()

		self.editor_active = True
		self.transition = Transition(self.toggle)
		self.editor = Editor(self.land_tiles, self.switch)

		# extra controls
		self.paused = False
		self.show_fps = False
		self.fullscreen = False
		self.keys_prev = pygame.key.get_pressed()
		self.font = pygame.font.Font(None, 32)

		# cursor 
		surf = load('../../graphics/cursors/mouse.png').convert_alpha()
		cursor = pygame.cursors.Cursor((0,0), surf)
		pygame.mouse.set_cursor(cursor)

	def imports(self):
		# terrain
		self.land_tiles = import_folder_dict('../../graphics/terrain/land')
		self.water_bottom = load('../../graphics/terrain/water/water_bottom.png').convert_alpha()
		self.water_top_animation = import_folder('../../graphics/terrain/water/animation')

		# coins
		self.gold = import_folder('../../graphics/items/gold')
		self.silver = import_folder('../../graphics/items/silver')
		self.diamond = import_folder('../../graphics/items/diamond')
		self.particle = import_folder('../../graphics/items/particle')

		# palm trees
		self.palms = {folder: import_folder(f'../../graphics/terrain/palm/{folder}') for folder in list(walk('../../graphics/terrain/palm'))[0][1]}

		# enemies
		self.spikes = load('../../graphics/enemies/spikes/spikes.png').convert_alpha()
		self.tooth = {folder: import_folder(f'../../graphics/enemies/tooth/{folder}') for folder in list(walk('../../graphics/enemies/tooth'))[0][1]}
		self.shell = {folder: import_folder(f'../../graphics/enemies/shell_left/{folder}') for folder in list(walk('../../graphics/enemies/shell_left/'))[0][1]}
		self.pearl = load('../../graphics/enemies/pearl/pearl.png').convert_alpha()

		# player
		self.player_graphics = {folder: import_folder(f'../../graphics/player/{folder}') for folder in list(walk('../../graphics/player/'))[0][1]}

		# clouds
		self.clouds = import_folder('../../graphics/clouds')

		# sounds
		self.level_sounds = {
			'coin': pygame.mixer.Sound('../../audio/coin.wav'),
			'hit': pygame.mixer.Sound('../../audio/hit.wav'),
			'jump': pygame.mixer.Sound('../../audio/jump.wav'),
			'music': pygame.mixer.Sound('../../audio/SuperHero.ogg'),
		}

	def toggle(self):
		self.editor_active = not self.editor_active
		if self.editor_active:
			self.editor.editor_music.play()

	def switch(self, grid = None):
		self.transition.active = True
		if grid:
			self.level = Level(
				grid, 
				self.switch,{
					'land': self.land_tiles,
					'water bottom': self.water_bottom,
					'water top': self.water_top_animation,
					'gold': self.gold,
					'silver': self.silver,
					'diamond': self.diamond,
					'particle': self.particle,
					'palms': self.palms,
					'spikes': self.spikes,
					'tooth': self.tooth,
					'shell': self.shell,
					'player': self.player_graphics,
					'pearl': self.pearl,
					'clouds': self.clouds},
				self.level_sounds)

	def extra_keys(self):
		keys = pygame.key.get_pressed()
		if keys[pygame.K_p] and not self.keys_prev[pygame.K_p]:
			self.paused = not self.paused
		if keys[pygame.K_F3] and not self.keys_prev[pygame.K_F3]:
			self.show_fps = not self.show_fps
		if keys[pygame.K_F11] and not self.keys_prev[pygame.K_F11]:
			self.toggle_display_mode()
		self.keys_prev = keys

	def toggle_display_mode(self):
		self.fullscreen = not self.fullscreen
		flags = pygame.FULLSCREEN if self.fullscreen else 0
		self.display_surface = pygame.display.set_mode((WINDOW_WIDTH, WINDOW_HEIGHT), flags)

		# editor, menu and level keep their own screen reference
		self.transition.display_surface = self.display_surface
		self.editor.display_surface = self.display_surface
		self.editor.menu.display_surface = self.display_surface
		if not self.editor_active:
			self.level.display_surface = self.display_surface
			self.level.all_sprites.display_surface = self.display_surface

	def draw_pause(self):
		shade = pygame.Surface((WINDOW_WIDTH, WINDOW_HEIGHT), pygame.SRCALPHA)
		shade.fill((0, 0, 0, 130))
		self.display_surface.blit(shade, (0, 0))
		text = self.font.render('PAUSED - press P to continue', True, 'white')
		self.display_surface.blit(text, text.get_rect(center = (WINDOW_WIDTH / 2, WINDOW_HEIGHT / 2)))

	def draw_fps(self):
		if self.show_fps:
			text = self.font.render(f'FPS: {int(self.clock.get_fps())}', True, 'white')
			self.display_surface.blit(text, (10, 10))

	def run(self):
		while True:
			dt = self.clock.tick() / 1000
			self.extra_keys()

			if self.paused:
				# keep the window responsive while the game is frozen
				for event in pygame.event.get():
					if event.type == pygame.QUIT:
						pygame.quit()
						sys.exit()
				self.draw_pause()
			else:
				if self.editor_active:
					self.editor.run(dt)
				else:
					self.level.run(dt)
			self.transition.display(dt)
			self.draw_fps()
			pygame.display.update()


class Transition:
	def __init__(self, toggle):
		self.display_surface = pygame.display.get_surface()
		self.toggle = toggle
		self.active = False

		self.border_width = 0
		self.direction = 1
		self.center = (WINDOW_WIDTH /2, WINDOW_HEIGHT / 2)
		self.radius = vector(self.center).magnitude()
		self.threshold = self.radius + 100

	def display(self, dt):
		if self.active:
			self.border_width += 1000 * dt * self.direction
			if self.border_width >= self.threshold:
				self.direction = -1
				self.toggle()
			
			if self.border_width < 0:
				self.active = False
				self.border_width = 0
				self.direction = 1
			pygame.draw.circle(self.display_surface, 'black',self.center, self.radius, int(self.border_width))

if __name__ == '__main__':
	main = Main()
	main.run() 