# Level Loom

A Mario Maker inspired game and level editor. You draw a level in the editor, press Enter, and play it.
Made by Christian Koch / Clear Code. This copy is named Level Loom.

The game is written in Lua for LÖVE 11.4 or newer. It also runs in a browser on cupid.hackclub.com.

## Folder layout

The project has three folders:

- `code/` - all the code, in 9 Lua files. See [code/README.md](code/README.md).
- `graphics/` - the images. See [graphics/README.md](graphics/README.md).
- `audio/` - the sound files. See [audio/README.md](audio/README.md).

Next to these three folders are four files: `main.lua` and `conf.lua` start the game, and `README.md` and `LICENSE` are this text and the license.

## How to run

Get LÖVE 11.4 from https://love2d.org. Then run this from the project folder:

```
love .
```

The window opens in the editor. The controls are below.

The project folder holds two small start files:

- `conf.lua` - the window size, the title and the name of the game.
- `main.lua` - it tells LÖVE that the game files are in `code/`, then it loads `code/game.lua`.

The game reads the `graphics/` and `audio/` folders, so the images and sounds are not copied.

The order to read or type the 9 code files is in [CODING_ORDER.md](CODING_ORDER.md).
If you want to type the code yourself, read [TYPING_GUIDE.md](TYPING_GUIDE.md). It gives the method and the traps to avoid.

## Play it in a browser on cupid.hackclub.com

The game also runs in the browser editor of [Cupid](https://cupid.hackclub.com), a Hack Club program for LÖVE games.
Cupid runs LÖVE 12, so the code does not set a LÖVE version. The same files run on LÖVE 11.4 on a computer.
Make a zip file of the project. Put `main.lua` and `conf.lua` at the top of the zip, with the three folders below them:

```
zip -r levelloom.zip main.lua conf.lua code graphics audio
```

Then do this in the Cupid editor:

1. Open https://cupid.hackclub.com/editor/ and sign in.
2. Click the project name in the top bar, then **Import** and **Open .love / .zip as new project...**.
3. Pick `levelloom.zip` and click **Run** (or press `F5`).

Click inside the game screen before you press a key, so the game gets your input.
A browser starts no sound until you click the screen. Click once, and the music plays.

Two things are different in a browser:

- The mouse pointer is the normal browser arrow. A browser cannot always show the game pointer image.
- `F11` can be refused by the browser. Then the window stays as it is.

The Cupid editor can also import a folder. Import the project folder itself, and the zip file is not needed.

## Controls

Editor:

- Left and right arrow keys - choose the next or previous item.
- Left mouse button - place the item.
- Right mouse button - remove the item.
- Middle mouse button - pan the view. Mouse wheel - scroll sideways. Ctrl + wheel - scroll up and down.
- Left mouse button on an object - drag it.
- `Enter` - play the level you drew.

Game:

- Left and right arrow keys - move. `Space` - jump.
- `Escape` - go back to the editor.
- `P` - pause and resume. A dark overlay with text shows while paused.
- `F3` - show or hide the frame rate.
- `F11` - switch between windowed and fullscreen.

## How long the project takes to code

The game is 9 Lua files. Read them in order, and the game makes sense.

- Read the code and run the game: about 3 to 6 hours.
- Type the code yourself with the finished files next to you: about 20 to 30 hours.
- Type every line as a beginner and fix your own errors: about 50 to 70 hours. That is 2 to 3 weeks at 4 hours a day.

The method for typing it by hand is in [TYPING_GUIDE.md](TYPING_GUIDE.md).

## License and credits

The code is public domain / CC0. You can copy, modify, distribute and perform the work, even for commercial purposes, all without asking permission.
Attribution would be appreciated but is not required.
More information: https://creativecommons.org/publicdomain/zero/1.0/

The artwork is from Pixelfrog: https://pixelfrog-assets.itch.io/treasure-hunters (also CC0).

The 2 pieces of background music are:
explorer theme - https://opengameart.org/content/8-bit-explorer-theme
adventure theme / SuperHero - https://opengameart.org/content/adventure-theme
