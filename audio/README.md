# PirateMaker - the audio folder

This folder holds the 5 recorded sound files from the original game. `code/core/audio.lua` loads these files and also synthesizes every other music track and sound effect in Lua when the game starts.
The paths start at the project folder, the folder with `main.lua`.

## Music

- `Explorer.ogg` - the editor background music. It loops while you build a level and stops when you press Enter. Volume 0.4.
- `SuperHero.ogg` - the background music of the played level. It loops while you play. Volume 0.4.

`Explorer.ogg` is the `editor` track and `SuperHero.ogg` is the `classic` track (World 1). Both are registered in `code/core/audio.lua` and played through `Audio.play_music(name)`.

## Sound effects

- `coin.wav` - plays once when the player touches a coin. Volume 0.3.
- `hit.wav` - plays once when the player touches a spike, a tooth, a shell or a pearl. Volume 0.3.
- `jump.wav` - plays once when the player jumps from the floor. Volume 0.2.

The three effects are loaded by `Audio.load()` in `code/core/audio.lua` as the `coin`, `hit` and `jump` sounds and played with `Audio.play(name)`. The rest of the effects are generated as SoundData buffers in the same file. Open Options -> Music Room & Sound Test in the game to hear every track and effect.

## Where the sounds come from

The two music pieces are from OpenGameArt and are free to use:
- explorer theme - https://opengameart.org/content/8-bit-explorer-theme
- adventure theme / SuperHero - https://opengameart.org/content/adventure-theme
