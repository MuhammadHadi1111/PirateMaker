# Level Loom

A Mario Maker inspired game and level editor. You draw a level in the editor, press Enter, and play it.
Made by Christian Koch / Clear Code. This copy is named Level Loom.

## Folder layout

- `code/` - all the code. It holds step folders for learning, one finished single-file game, and this guide.
  See [code/README.md](code/README.md).
- `audio/` - the sound files. See [audio/README.md](audio/README.md).
- `graphics/` - the images. See [graphics/README.md](graphics/README.md).

The order to build the whole project, folder by folder and file by file, is in [CODING_ORDER.md](CODING_ORDER.md).
If you want to type the code yourself, start with [TYPING_GUIDE.md](TYPING_GUIDE.md). It gives the method and the traps to avoid.

## The step folders

`code/` has 29 step folders. Each folder name starts with its number, from `01_project_setup` to `29_final`, so the order is in the name.
Each one is a small, complete program. A step only adds what it needs, so a beginner can read it.
`01_project_setup` is the bare start: it holds only `main.py`, `editor.py` and `settings.py`, and it loads no images.
Every step folder has a `README.md` with the files of that step and how to run it.

## How to run

You need Python 3.10 or newer and pygame.
Python 3.9 does not work: the level code uses `match`, and 3.9 stops with a syntax error on that word.

Install pygame with the pinned version in `requirements.txt`:

```
pip install -r requirements.txt
```

Play the finished game from a step folder:

```
cd code/29_final
python main.py
```

Or play the single-file version:

```
cd code
python levelloom.py
```

To run an early step, use its own folder, for example `cd code/04_item_menu` then `python main.py`.

To check that every step still starts, run `python code/check_steps.py`. It opens each step with no window and no sound, stops after 120 frames, and prints how many steps passed.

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

In `final` and in `levelloom.py`:

- `P` - pause and resume. A dark overlay with text shows while paused.
- `F3` - show or hide the frame rate.
- `F11` - switch between windowed and fullscreen.

## How long the project takes to code

The finished game is about 1,100 lines of code in 8 files. The 29 steps add up to about 1,235 lines to type.

- Read the code and run the steps: about 5 to 10 hours.
- Write it yourself with the step files next to you: about 20 to 30 hours.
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
