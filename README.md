# PirateMaker

A Mario Maker style platform game with a full level editor, built in Lua for LÖVE 11.4 or newer.
Build a level, press Enter, play it. Or sail through a six world story with 36 handcrafted levels, six bosses, power-ups, unlockables and a Field Guide.

PirateMaker grows out of **Level Loom**, a small editor and one-level game by Christian Koch / Clear Code (public domain / CC0). All of that foundation still works: the original items keep their numbers, the original editor pieces keep their slots, the original artwork and music are reused, and the original `SuperHero.ogg` and `Explorer.ogg` tracks are still played.

## What is in the game

**Story mode**
- 6 worlds of 6 levels: Palm Cove, Coral Caves, Foggy Marsh, Frostbite Cliffs, Ember Volcano and Tempest Citadel. 36 handcrafted levels in total, 5 regular stages and one boss stage per world.
- 6 multi-phase bosses: The Kraken, Coral Colossus, The Mire Hag, Rime Behemoth, Cinder Wyrm and Tempest Admiral. Each has three phases, its own set of attacks and a weak point that opens after every attack.
- A world map with a route through all six worlds, a level select list with best records and time medals, and a Continue Voyage shortcut.

**Playing**
- Variable jump height, running, swimming, ice friction, one-way platforms, moving platforms, crumbling platforms, springboards and water.
- 12 block and platform types: brick, steel, ice, crate, item block, gate, switch, one-way, moving, lift, crumbling and springboard.
- 15 enemies with their own behaviour: Tooth, Pearl Shell (left and right), Charger Crab, Bog Slime, Sky Squid, Reef Gull, Spark Jelly, Cave Bat, Ink Octopus, Cannon Turret, Bone Thrower, Dune Mummy and Powder Keg.
- Traps: spikes, saw blades and timed fire geysers. Liquids: water and lava.
- Power-ups: Feather (double jump), Shield (blocks one hit), Speed Boots (+30% run speed) and Magnet (pulls coins from far away).
- Pickups: gold, silver and diamond coins, three hidden Star Coins per level, hearts, extra lives and the power-up badge.
- Hearts, lives, checkpoints, a timer with par time, score combos, time medals (Gold, Silver, Bronze) and local leaderboards for every level.
- Particles, weather, screen shake, flashes, hit-stop, slow motion and a dynamic music intensity layer.

**Modes**
- Story mode with save slots.
- Boss Rush: fight from any beaten boss to the final boss in one run while the clock and score keep running. Opens after the first story boss falls.
- 6 tutorial lessons: movement, stomping and item blocks, power-ups and checkpoints, platforms and springs, water, lava and traps, gates, crates and kegs.
- Custom levels from the editor, with playtest back into the editor.

**Editor**
- Full level editor with 53 pieces, built from the original Level Loom editor.
- 11 layers: terrain, water, lava, blocks, platforms, coins, pickups, enemies, hazards, background palms and foreground objects.
- 4 tools: Brush, Rect Fill, Picker and Eraser. Undo and Redo history.
- Save and load named levels, rename, new canvas, world theme choice, grid toggle and pan controls.
- Playtest with Enter and return with the level intact.
- Share codes: export a level as a PM1: text code and import one back. Damaged codes are rejected.
- A modal menu for Save, Rename, Load, New, Theme, Export, Import, Undo, Redo and Back to Title.

**Menus and collection**
- Title screen with animated cove backdrop, save slots (3 separate captains), world map, level select, Boss Rush, Field Guide, Custom Levels, Tutorials, Level Editor, Costumes, Achievements, Statistics, Leaderboards, Options & Controls, Music Room, Credits.
- Field Guide (the Pirate Almanac): 84 entries across 8 categories that unlock as you meet enemies, traps, pickups, blocks, places, bosses and worlds. Basics and handbook pages are always open.
- 37 achievements and 16 unlockable costumes for the pirate.
- Options: master, music and sound volumes; fullscreen; screen shake; screen flash; weather; FPS counter; hints; high contrast; key bindings; reset.
- Music Room and Sound Test inside Options: 12 music tracks and 44 sound effects to listen to.
- Full controller support with D-pad or stick, A to jump and confirm, X or right shoulder to run, Start to pause and B to go back.
- Everything is stored in one JSON save file in the LÖVE save folder (`piratemaker_save.json`).

## Folder layout

- `code/` - all the Lua code. Start with [code/README.md](code/README.md).
- `graphics/` - the images. See [graphics/README.md](graphics/README.md).
- `audio/` - the music and sound effects. See [audio/README.md](audio/README.md).

Next to these folders are `main.lua`, `conf.lua`, this `README.md`, `LICENSE`, `CODING_ORDER.md` and `TYPING_GUIDE.md`.

## How to run

Get LÖVE 11.4 from https://love2d.org. Run this from the project folder:

```
love .
```

The window opens on the title screen. Two more flags exist:

```
love . --editor      (open the level editor first)
love . --worldmap    (open the world map first)
love . --selftest    (run the built-in checks and exit)
```

The built-in self test compiles every Lua file, parses and runs all 36 story levels, simulates all six boss fights, round-trips the editor through save files and share codes, completes every tutorial lesson, checks Field Guide and Boss Rush, opens every scene, and verifies saves, achievements and costumes. It exits with code 0 when all checks pass.

The game reads the `graphics/` and `audio/` folders at run time, so the images and sounds are not copied.
The order to read the code is in [CODING_ORDER.md](CODING_ORDER.md).

## Controls

Game (keyboard):
- Left and Right arrows or `A` and `D` - move. `Space` or `Z` - jump (hold for a higher jump, tap for a hop).
- `Shift` or `X` - run.
- `Esc` or `P` - pause. `Esc` in menus - go back. `Enter` or `Space` - confirm.
- `F3` - show or hide the frame rate. `F11` - switch windowed and fullscreen.

Game (controller):
- Left stick or D-pad - move. `A` - jump and confirm. `X` or right shoulder - run. `Start` - pause. `B` - back.

Editor:
- Keys `1` to `4` - Brush, Rect Fill, Picker, Eraser.
- Left mouse - place or paint. Right mouse - erase. Left mouse on an object - drag it.
- Middle mouse or the wheel or `WASD` - pan. `G` - toggle the grid.
- Left and Right arrows - move through the palette. Right click a palette button - cycle its variant. Middle click - palm foreground/background toggle.
- `Ctrl+Z` / `Ctrl+Y` - undo and redo. `Ctrl+S` - save. `Delete` with the Eraser - clear the canvas.
- `Enter` - playtest. `Esc` or `Tab` - editor menu.

## Play it in a browser on cupid.hackclub.com

The game also runs in the browser editor of [Cupid](https://cupid.hackclub.com), a Hack Club program for LÖVE games.
Cupid runs LÖVE 12, so the code does not set a LÖVE version. The same files run on LÖVE 11.4 on a computer.
Make a zip file of the project. Put `main.lua` and `conf.lua` at the top of the zip, with the folders below them:

```
zip -r piratemaker.zip main.lua conf.lua code graphics audio
```

Then do this in the Cupid editor:

1. Open https://cupid.hackclub.com/editor/ and sign in.
2. Click the project name in the top bar, then **Import** and **Open .love / .zip as new project...**.
3. Pick `piratemaker.zip` and click **Run** (or press `F5`).

Click inside the game screen before you press a key, so the game gets your input.
A browser starts no sound until you click the screen. Click once, and the music plays.

Two things are different in a browser:

- The mouse pointer is the normal browser arrow. A browser cannot always show the game pointer image.
- `F11` can be refused by the browser. Then the window stays as it is.

## License and credits

The code is public domain / CC0. You can copy, modify, distribute and perform the work, even for commercial purposes, all without asking permission.
Attribution would be appreciated but is not required.
More information: https://creativecommons.org/publicdomain/zero/1.0/

The foundation editor and game were made by Christian Koch / Clear Code as Level Loom.
The artwork is from Pixelfrog: https://pixelfrog-assets.itch.io/treasure-hunters (also CC0).

The 2 recorded pieces of background music are from OpenGameArt:
- explorer theme - https://opengameart.org/content/8-bit-explorer-theme
- adventure theme / SuperHero - https://opengameart.org/content/adventure-theme

All other music and every sound effect in the game are generated in Lua at load time by `code/core/audio.lua`.
