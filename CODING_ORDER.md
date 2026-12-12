# Level Loom - the order to code the files

This file gives one order for the whole project.
Follow it from the first line to the last. Each step folder runs on its own, so you can stop at any step.

## Step 1 - the three main folders, in this order

| Order | Folder | What to do there |
| --- | --- | --- |
| 1 | `graphics/` | Look at the images first. You do not write them. See [graphics/README.md](graphics/README.md). |
| 2 | `code/` | Write all the code here. Use the order below. See [code/README.md](code/README.md). |
| 3 | `audio/` | Look at the sounds last. Only `code/audio` and `code/final` play them. See [audio/README.md](audio/README.md). |

The images come first because the editor shows them from the second step, `custom_cursor`.
The sounds come last because the game gets sound only in the `audio` step.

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

Not every step has all eight files yet. `support.py` starts in `terrain_neighbors`, `timer.py` in `object_rate_limit`, `menu.py` in `item_menu`, `sprites.py` in `level_terrain_player` and `level.py` in `scene_transition`.

## Step 3 - the 29 step folders, in this order

Open one folder at a time. Copy the folder before it, then change only the files in the "files you change" column.

| Step | New files | Files you change | What you learn | Images and sounds you see |
| --- | --- | --- | --- | --- |
| `project_setup` | `main.py`, `editor.py`, `settings.py` | - | A window opens and closes. | none |
| `editor_origin` | - | `editor.py`, `settings.py` | The origin point and the grid lines. | none |
| `custom_cursor` | - | `main.py` | A custom mouse cursor. | `graphics/cursors` |
| `item_menu` | `menu.py` | `editor.py`, `settings.py` | The item menu with clickable buttons. | `graphics/menu` and the item icons |
| `canvas_tile` | - | `editor.py`, `settings.py` | One grid cell can hold terrain, water, a coin or an enemy. | none |
| `tile_drawing` | - | `editor.py` | Draw the placed cells on the screen. | `graphics/terrain` |
| `terrain_neighbors` | `support.py` | `editor.py`, `main.py` | Terrain images that match their neighbors, letters A to H. | `graphics/terrain` |
| `water_tiles` | - | `editor.py` | Water with a surface part and a deep part. | `graphics/terrain` |
| `animations` | - | `editor.py` | Animated water and item frames. | `graphics/terrain` |
| `tile_deletion` | - | `editor.py` | Remove a tile with the right mouse button. | none |
| `canvas_objects` | - | `editor.py`, `support.py` | Objects you can place and drag, such as palms and the player. | `graphics/player`, `graphics/terrain` |
| `object_rate_limit` | `timer.py` | `editor.py` | A time limit between two placements. | none |
| `placement_preview` | - | `editor.py` | A ghost preview and a selection frame. | `graphics/preview`, `graphics/cursors/handle.png` |
| `sky_and_clouds` | - | `editor.py` | The sky, the horizon and drifting clouds. | `graphics/clouds` |
| `grid_export` | - | `editor.py` | Turn the drawn cells into the level grid. Enter does nothing yet. | none |
| `draw_order_fix` | - | `editor.py` | Fix the draw order of terrain and water. Enter still does nothing. | none |
| `scene_transition` | `level.py` | `editor.py`, `main.py` | The round wipe and the first switch to a level. | none |
| `level_terrain_player` | `sprites.py` | `level.py`, `main.py` | First playable build: terrain and the player. | `graphics/terrain/land`, `graphics/player` |
| `animated_water` | - | `level.py`, `sprites.py`, `main.py` | Animated water and palms in the level. | `graphics/terrain/water`, `graphics/terrain/palm` |
| `coins_and_enemies` | - | `level.py`, `main.py`, `sprites.py` | Coins, enemies and the layer order. | `graphics/items`, `graphics/enemies` |
| `player_movement` | - | `level.py`, `main.py`, `sprites.py` | Movement, gravity and collision. | `graphics/player` |
| `player_animation` | - | `level.py`, `main.py`, `sprites.py` | Player animations: idle, run, jump and fall. | `graphics/player` |
| `camera_follow` | - | `level.py`, `sprites.py` | The camera follows the player. | none |
| `shell_enemy` | - | `level.py`, `main.py`, `sprites.py` | The shell enemy that shoots pearls. | `graphics/enemies` |
| `tooth_enemy` | - | `level.py`, `sprites.py` | The tooth enemy that walks and turns. | `graphics/enemies` |
| `damage_system` | - | `level.py`, `sprites.py` | Damage and a short time with no damage. | `graphics/enemies` |
| `level_background` | - | `level.py`, `main.py`, `sprites.py` | Sky, horizon and clouds inside the played level. | `graphics/clouds` |
| `audio` | - | `editor.py`, `level.py`, `main.py`, `sprites.py` | Coin, hit and jump sounds, plus the music. | all of `audio/` |
| `final` | - | `main.py`, `editor.py` | Pause with `P`, frame rate with `F3`, fullscreen with `F11`. | none |

Step `final` is the finished game. Run it with `python main.py` inside that folder.

## Step 4 - the one-file version

After `final`, read `code/levelloom.py`. It is the same game in one file, cut into named sections.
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
code/project_setup  ->  ...  ->  code/final   (settings, support, timer, menu, sprites, level, editor, main)
code/levelloom.py  ->  the same code in one file
audio/  ->  look only
```
