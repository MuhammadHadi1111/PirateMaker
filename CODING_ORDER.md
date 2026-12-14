# Level Loom - the order to read and code the files

This file gives one order for the whole project.
Follow it from the first line to the last. A file only uses files that come before it, so you never read or write a name you have not made yet.

## Step 1 - the three main folders, in this order

| Order | Folder | What to do there |
| --- | --- | --- |
| 1 | `graphics/` | Look at the images first. You do not write them. See [graphics/README.md](graphics/README.md). |
| 2 | `code/` | Read or write all the code here. Use the order below. See [code/README.md](code/README.md). |
| 3 | `audio/` | Look at the sounds last. See [audio/README.md](audio/README.md). |

The images come first because the editor shows them from the start.
The sounds come last because they are the smallest part of the game.

## Step 2 - the files in the code folder, in this order

| Order | File | Why it comes here | What it uses |
| --- | --- | --- | --- |
| 1 | `settings.lua` | Holds the numbers, the colors and the image paths. | nothing |
| 2 | `support.lua` | Small helpers that load images. | `settings.lua` |
| 3 | `timer.lua` | A short countdown. | nothing |
| 4 | `group.lua` | A list of sprites that update and draw together. | nothing |
| 5 | `menu.lua` | The item menu of the editor. | `settings.lua` |
| 6 | `sprites.lua` | The game objects: coins, enemies, the player. | `settings.lua`, `timer.lua`, `support.lua` |
| 7 | `level.lua` | The played level and the camera. | `settings.lua`, `sprites.lua`, `group.lua` |
| 8 | `editor.lua` | The level editor. | `settings.lua`, `menu.lua`, `timer.lua`, `support.lua` |
| 9 | `game.lua` | Starts the program, switches the scene, holds the main loop. | every file above |

Write them in this order and you never call something you have not written yet.

## Step 3 - what to do inside a file

1. Read the top lines. They load the other files with `require`.
2. Read a function from its name to its `end`. Say out loud what it does.
3. Go to the next function. The order inside a file is: values, then functions, then `return` at the end.
4. Save and run with `love .` after each file. If the window still opens, the file has no error.

## Step 4 - the start files, last

| Order | File | What it does |
| --- | --- | --- |
| 1 | `conf.lua` | Sets the title, the window size and the game name. LÖVE reads it first. |
| 2 | `main.lua` | Tells LÖVE that the game files are in `code/`, then loads `code/game.lua`. |

Read these two after the code folder. They are short, and they explain why the folder is named `code`.

## Short version

```
graphics/  ->  look only
code/settings.lua  ->  support.lua  ->  timer.lua  ->  group.lua  ->  menu.lua
code/sprites.lua  ->  level.lua  ->  editor.lua  ->  game.lua
main.lua + conf.lua  ->  start the game
audio/  ->  look only
```

Run the game from the project folder:

```
love .
```
