# Level Loom - the order to code the files

This file gives one order for the whole project.
Follow it from the first line to the last. Each step folder runs on its own, so you can stop at any step.
The step folders are numbered, so their names already show the order: `01_project_setup` is the first and `29_final` is the last.

## Step 1 - the three main folders, in this order

| Order | Folder | What to do there |
| --- | --- | --- |
| 1 | `graphics/` | Look at the images first. You do not write them. See [graphics/README.md](graphics/README.md). |
| 2 | `code/` | Write all the code here. Use the order below. See [code/README.md](code/README.md). |
| 3 | `audio/` | Look at the sounds last. Only `code/28_sound` and `code/29_final` play them. See [audio/README.md](audio/README.md). |

The images come first because the editor shows them from the second step, `02_editor_origin`.
The sounds come last because the game gets sound only in the `28_sound` step.

## Step 2 - the files inside one step folder, in this order

| Order | File | Why it comes here |
| --- | --- | --- |
| 1 | `settings.py` | Holds the numbers, the colors and the paths. It uses no other file. |
| 2 | `support.py` | Small helpers that load images. It uses only `settings.py`. |
| 3 | `timer.py` | A short countdown. It uses no other file. |
| 4 | `menu.py` | The item menu. It uses `settings.py`. |
| 5 | `sprites.py` | The game objects. It uses `settings.py` and `timer.py`. |
| 6 | `level.py` | The played level. It uses `settings.py` and `sprites.py`. |
| 7 | `editor.py` | The level editor. It uses `settings.py`, `menu.py`, `timer.py` and `support.py`. |
| 8 | `main.py` | Starts the program and holds the main loop. It uses every file above. |

A file only uses files that come before it in this table. Write them in this order and you never import something you have not written yet.

Not every step has all eight files yet. `support.py` starts in `07_terrain_neighbors`, `timer.py` in `12_object_rate_limit`, `menu.py` in `04_item_menu`, `sprites.py` in `18_level_terrain_player` and `level.py` in `17_scene_transition`.

## Step 3 - the 29 step folders, in this order

Open one folder at a time. Copy the folder before it, then change only the files in the "files you change" column.
Each folder has a `README.md` with the same facts for that step alone.

| Step | Folder | New files | Files you change | What you learn | Images and sounds you see |
| --- | --- | --- | --- | --- | --- |
| 1 | `01_project_setup` | `main.py`, `editor.py`, `settings.py` | - | A window opens and closes. | none |
| 2 | `02_editor_origin` | - | `editor.py`, `settings.py` | The origin point and the grid lines. | none |
| 3 | `03_custom_cursor` | - | `main.py` | A custom mouse cursor. | `graphics/cursors` |
| 4 | `04_item_menu` | `menu.py` | `editor.py`, `settings.py` | The item menu with clickable buttons. | `graphics/menu` and the item icons |
| 5 | `05_canvas_tile` | - | `editor.py`, `settings.py` | One grid cell can hold terrain, water, a coin or an enemy. | none |
| 6 | `06_tile_drawing` | - | `editor.py` | Draw the placed cells on the screen. | `graphics/terrain` |
| 7 | `07_terrain_neighbors` | `support.py` | `editor.py`, `main.py` | Terrain images that match their neighbors, letters A to H. | `graphics/terrain` |
| 8 | `08_water_tiles` | - | `editor.py` | Water with a surface part and a deep part. | `graphics/terrain` |
| 9 | `09_animations` | - | `editor.py` | Animated water and item frames. | `graphics/terrain` |
| 10 | `10_tile_deletion` | - | `editor.py` | Remove a tile with the right mouse button. | none |
| 11 | `11_canvas_objects` | - | `editor.py`, `support.py` | Objects you can place and drag, such as palms and the player. | `graphics/player`, `graphics/terrain` |
| 12 | `12_object_rate_limit` | `timer.py` | `editor.py` | A time limit between two placements. | none |
| 13 | `13_placement_preview` | - | `editor.py` | A ghost preview and a selection frame. | `graphics/preview`, `graphics/cursors/handle.png` |
| 14 | `14_sky_and_clouds` | - | `editor.py` | The sky, the horizon and drifting clouds. | `graphics/clouds` |
| 15 | `15_grid_export` | - | `editor.py` | Turn the drawn cells into the level grid. Enter does nothing yet. | none |
| 16 | `16_draw_order_fix` | - | `editor.py` | Fix the draw order of terrain and water. Enter still does nothing. | none |
| 17 | `17_scene_transition` | `level.py` | `editor.py`, `main.py` | The round wipe and the first switch to a level. | none |
| 18 | `18_level_terrain_player` | `sprites.py` | `level.py`, `main.py` | First playable build: terrain and the player. | `graphics/terrain/land`, `graphics/player` |
| 19 | `19_animated_water` | - | `level.py`, `sprites.py`, `main.py` | Animated water and palms in the level. | `graphics/terrain/water`, `graphics/terrain/palm` |
| 20 | `20_coins_and_enemies` | - | `level.py`, `main.py`, `sprites.py` | Coins, enemies and the layer order. | `graphics/items`, `graphics/enemies` |
| 21 | `21_player_movement` | - | `level.py`, `main.py`, `sprites.py` | Movement, gravity and collision. | `graphics/player` |
| 22 | `22_player_animation` | - | `level.py`, `main.py`, `sprites.py` | Player animations: idle, run, jump and fall. | `graphics/player` |
| 23 | `23_camera_follow` | - | `level.py`, `sprites.py` | The camera follows the player. | none |
| 24 | `24_shell_enemy` | - | `level.py`, `main.py`, `sprites.py` | The shell enemy that shoots pearls. | `graphics/enemies` |
| 25 | `25_tooth_enemy` | - | `level.py`, `sprites.py` | The tooth enemy that walks and turns. | `graphics/enemies` |
| 26 | `26_damage_system` | - | `level.py`, `sprites.py` | Damage and a short time with no damage. | `graphics/enemies` |
| 27 | `27_level_background` | - | `level.py`, `main.py`, `sprites.py` | Sky, horizon and clouds inside the played level. | `graphics/clouds` |
| 28 | `28_sound` | - | `editor.py`, `level.py`, `main.py`, `sprites.py` | Coin, hit and jump sounds, plus the music. | all of `audio/` |
| 29 | `29_final` | - | `main.py`, `editor.py` | Pause with `P`, frame rate with `F3`, fullscreen with `F11`. | none |

Step `29_final` is the finished game. Run it with `python main.py` inside that folder.

## Step 4 - the one-file version

After `29_final`, read `code/levelloom.py`. It is the same game in one file, cut into named sections.
The sections follow the file order above:

1. Settings (`settings.py`)
2. Asset loading helpers (`support.py`)
3. Timer (`timer.py`)
4. Editor menu (`menu.py`)
5. Game sprites (`sprites.py`)
6. Playable level (`level.py`)
7. Level editor (`editor.py`)
8. Main and transition (`main.py`)

Read it from top to bottom. A section only uses the sections above it.

## Short version

```
graphics/  ->  look only
code/01_project_setup  ->  ...  ->  code/29_final   (settings, support, timer, menu, sprites, level, editor, main)
code/levelloom.py  ->  the same code in one file
audio/  ->  look only
```
