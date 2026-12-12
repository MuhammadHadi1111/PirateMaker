# Level Loom - the audio folder

This folder holds the 5 sound files. The code loads them with `pygame.mixer.Sound('../../audio/<file>')` from a step folder, or `../audio/<file>` from `levelloom.py`.
The step folder `code/28_sound` adds the sounds to the game. The 27 step folders before it run without them.

## Music

- `Explorer.ogg` - the editor background music. It loops while you build a level and stops when you press Enter. Volume 0.4.
- `SuperHero.ogg` - the background music of the played level. It loops while you play. Volume 0.4.

`Explorer.ogg` is loaded in `Level editor` (`editor.py`). `SuperHero.ogg` is loaded in `main.py` and given to the level as `music`.

## Sound effects

- `coin.wav` - plays once when the player touches a coin. Volume 0.3.
- `hit.wav` - plays once when the player touches a spike, a tooth, a shell or a pearl. Volume 0.3.
- `jump.wav` - plays once when the player jumps from the floor. Volume 0.2.

The three effects are loaded in `main.py` into the `level_sounds` dict and passed to the level.
The level plays the coin and hit sounds; the player sprite plays the jump sound.

## Where the sounds come from

The two music pieces are from OpenGameArt and are free to use:
- explorer theme - https://opengameart.org/content/8-bit-explorer-theme
- adventure theme / SuperHero - https://opengameart.org/content/adventure-theme
