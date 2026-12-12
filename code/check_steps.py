"""Run every step folder for a few frames, with no window and no sound.

    cd code
    python check_steps.py        # 120 frames per step
    python check_steps.py 60     # 60 frames per step

A step passes when its main loop reaches the last frame without an error.
This shows that every step still starts and draws. It does not play the game.
"""

import os
import subprocess
import sys

DEFAULT_FRAMES = 120
HERE = os.path.dirname(os.path.abspath(__file__))
# Hide the window and the sound device, so the check also runs on a bare machine.
HEADLESS = {
	'SDL_VIDEODRIVER': 'dummy',
	'SDL_AUDIODRIVER': 'dummy',
	'PYGAME_HIDE_SUPPORT_PROMPT': '1',
}


def stub_mixer(pygame):
	"""Copy the mixer calls the game makes, for a machine with no sound device."""
	import types

	class Sound:
		def __init__(self, *args, **kwargs):
			pass

		def get_length(self):
			return 1.0

		def play(self, *args, **kwargs):
			pass

		def stop(self):
			pass

		def set_volume(self, value):
			pass

	music = types.SimpleNamespace(
		load=lambda *args, **kwargs: None,
		play=lambda *args, **kwargs: None,
		stop=lambda *args, **kwargs: None,
		set_volume=lambda value: None,
	)
	pygame.mixer = types.SimpleNamespace(
		Sound=Sound,
		music=music,
		init=lambda: None,
		get_init=lambda: None,
		set_num_channels=lambda count: None,
	)


def run_step(folder, frames):
	"""Start one step and stop it after `frames` frames. Runs in a child process."""
	os.environ.update(HEADLESS)
	os.chdir(folder)
	sys.path.insert(0, folder)

	import pygame
	# The dummy video driver has no cursor to set.
	pygame.mouse.set_cursor = lambda *args, **kwargs: None
	try:
		pygame.mixer.init()
	except (pygame.error, NotImplementedError):
		# No sound device on this machine, or pygame was built without the mixer.
		stub_mixer(pygame)

	drawn = 0

	def draw(*args, **kwargs):
		nonlocal drawn
		drawn += 1
		if drawn >= frames:
			raise SystemExit

	pygame.display.update = draw

	main = __import__('main')
	try:
		main.Main().run()
	except SystemExit:
		pass

	if drawn < frames:
		raise SystemExit('stopped after %d of %d frames' % (drawn, frames))


def main(argv):
	if argv[:1] == ['--step']:
		run_step(os.path.abspath(argv[1]), int(argv[2]))
		return 0

	frames = int(argv[0]) if argv else DEFAULT_FRAMES
	steps = sorted(name for name in os.listdir(HERE) if os.path.isfile(os.path.join(HERE, name, 'main.py')))
	if not steps:
		print('No step folder found next to this file.')
		return 1

	failed = []
	for number, name in enumerate(steps, 1):
		result = subprocess.run(
			[sys.executable, os.path.abspath(__file__), '--step', os.path.join(HERE, name), str(frames)],
			capture_output=True,
			text=True,
			env=dict(os.environ, **HEADLESS),
		)
		if result.returncode == 0:
			print('%2d/%d  %-22s ok' % (number, len(steps), name))
		else:
			failed.append(name)
			print('%2d/%d  %-22s FAILED' % (number, len(steps), name))
			print((result.stderr or result.stdout).strip()[-400:])

	print('\n%d of %d steps passed' % (len(steps) - len(failed), len(steps)))
	return 1 if failed else 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
