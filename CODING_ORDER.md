# Level Loom - the order to read and code the files

This file gives one order for the whole project.
Follow it from the first line to the last. A file mainly uses files that come before it, so you meet each name first in the place where it is made.

The game began as a small 9-file editor and one-level game (plus `main.lua`). Level Loom keeps those files and their roles, and adds four folders below `code/`. If you typed the original game before, you can skip straight to step 3.

## Step 1 - the three asset folders

| Order | Folder | What to do there |
| --- | --- | --- |
| 1 | `graphics/` | Look at the images first. You do not write them. See [graphics/README.md](graphics/README.md). |
| 2 | `code/` | Read or write all the code here. Use the order below. See [code/README.md](code/README.md). |
| 3 | `audio/` | Look at the recorded sounds last. The rest is made in code. See [audio/README.md](audio/README.md). |

## Step 2 - the start files

| Order | File | What it does |
| --- | --- | --- |
| 1 | `conf.lua` | Sets the title, the window size, the game identity and the LÖVE modules. |
| 2 | `main.lua` | Puts `code/` on the require path and loads `code/game.lua`. |

## Step 3 - the shared values and helpers

| Order | File | Why it comes here | What it uses |
| --- | --- | --- | --- |
| 1 | `code/settings.lua` | Numbers, colors, the 53 entry `EDITOR_DATA` table, item numbers, layer names. | nothing |
| 2 | `code/support.lua` | Clamp, approach, overlap, keys, time format and other small helpers. | nothing |
| 3 | `code/timer.lua` | A short countdown. | nothing |
| 4 | `code/group.lua` | A list of sprites that update and draw together. | nothing |

## Step 4 - the systems in `code/core/`

| Order | File | What it does | What it uses |
| --- | --- | --- | --- |
| 1 | `json.lua` | JSON encode and decode. | nothing |
| 2 | `input.lua` | Actions for keys, mouse and pad; key bindings. | nothing |
| 3 | `save.lua` | Slots, options, records, stats, custom levels, guide and Boss Rush data. | `json`, `input` |
| 4 | `assets.lua` | Image and frame cache. | `support`, `settings` |
| 5 | `audio.lua` | Synthesizes music and effects; volume, fades, intensity. | `save` |
| 6 | `worlds.lua` | The six worlds and their unlock rules. | `leveldata` (lazy) |
| 7 | `leveldata.lua` | Map legend, map parser, grid converter, loader. | `settings`, `support`, `worlds` |
| 8 | `levelcode.lua` | Share code encoder and decoder. | `json`, `support` |
| 9 | `ui.lua` | Fonts, panels, bars, stars, hints, toasts, the menu widget. | `input`, `audio` |
| 10 | `camera.lua` | Follow camera and boss arenas. | nothing |
| 11 | `effects.lua` | Shake, flashes, hit-stop, slow motion, weather, transitions. | `save`, `audio` |
| 12 | `particles.lua` | Emitters and particle kinds. | nothing |
| 13 | `backdrop.lua` | Skies, sea, fog and themed backgrounds. | `support` |
| 14 | `guide.lua` | Field Guide entries and unlock helpers. | `save` |
| 15 | `medals.lua` | Gold, Silver and Bronze time medals. | `leveldata` |
| 16 | `achievements.lua` | Badge list, refresh and unlock toasts. | `save`, `ui`, `audio` |
| 17 | `skins.lua` | Costumes and recolored player frames. | `save`, `assets`, `ui` |

## Step 5 - the moving parts in `code/gameplay/`

| Order | File | What it does |
| --- | --- | --- |
| 1 | `player.lua` | The pirate: movement, jump, swim, ice, damage, power-ups. |
| 2 | `enemies.lua` | 15 enemy types. |
| 3 | `projectiles.lua` | Shots, shockwaves and other flying things. |
| 4 | `blocks.lua` | Blocks, gates, switches and platforms. |
| 5 | `hazards.lua` | Saws and fire geysers. |
| 6 | `pickups.lua` | Coins, gems, hearts, lives and power-up badges. |
| 7 | `bosses.lua` | The Boss class and the six boss definitions. |

## Step 6 - the maps and the world

| Order | File | What it does |
| --- | --- | --- |
| 1 | `code/levels/tutorial.lua` | 6 tutorial lessons. |
| 2 | `code/levels/world1.lua` ... `world6.lua` | 6 story levels per world. |
| 3 | `code/menu.lua` | The editor palette panel. |
| 4 | `code/sprites.lua` | The original Level Loom sprite classes. |
| 5 | `code/level.lua` | The World runtime that runs everything above. |
| 6 | `code/editor.lua` | The full level editor. |

## Step 7 - the screens in `code/scenes/`

| Order | File | What it does |
| --- | --- | --- |
| 1 | `common.lua` | Shared scene helpers: backdrop, header, footer, cards. |
| 2 | `title.lua` | Title screen. |
| 3 | `saveslots.lua` | Save slots. |
| 4 | `worldmap.lua` | World map. |
| 5 | `levelselect.lua` | Level select with records and medals. |
| 6 | `play.lua` | The gameplay scene, HUD, pause, results and Boss Rush flow. |
| 7 | `bossrush.lua` | Boss Rush start screen. |
| 8 | `guide.lua` | Field Guide browser. |
| 9 | `tutorial.lua` | Tutorial list. |
| 10 | `options.lua` | Options. |
| 11 | `jukebox.lua` | Music Room and Sound Test. |
| 12 | `controls.lua` | Key bindings. |
| 13 | `achievements.lua` | Achievements. |
| 14 | `stats.lua` | Statistics. |
| 15 | `leaderboard.lua` | Leaderboards. |
| 16 | `costumes.lua` | Costumes. |
| 17 | `credits.lua` | Credits. |
| 18 | `custom.lua` | Custom levels. |

## Step 8 - the start of the game and the checks

| Order | File | What it does |
| --- | --- | --- |
| 1 | `code/game.lua` | The App: boots every system, owns the scene registry and the LÖVE callbacks. |
| 2 | `code/selftest.lua` | The built-in checks behind `love . --selftest`. |

## Short version

```
graphics/  ->  look only
conf.lua  ->  main.lua
code/settings.lua  ->  support.lua  ->  timer.lua  ->  group.lua
code/core/  json -> input -> save -> assets -> audio -> worlds -> leveldata -> levelcode
            -> ui -> camera -> effects -> particles -> backdrop -> guide -> medals
            -> achievements -> skins
code/gameplay/  player -> enemies -> projectiles -> blocks -> hazards -> pickups -> bosses
code/levels/  tutorial -> world1 ... world6
code/menu.lua -> sprites.lua -> level.lua -> editor.lua
code/scenes/  common -> title -> ... -> custom
code/game.lua -> selftest.lua
audio/  ->  look only
```

Run the game from the project folder:

```
love .
love . --selftest
```
