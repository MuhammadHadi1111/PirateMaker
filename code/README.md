# Level Loom - the code folder

This folder holds everything you run:

- `levelloom.py` - the whole game in one file. Use it to see the finished code in one place.
- 29 step folders, from `project_setup` to `final`. Each one is a small complete program. The names hold no number, so read them in the order of the table below.

Every step folder uses the same image and sound folders: `../../graphics` and `../../audio`, relative to the step folder.

## How to run

```
cd code/final
python main.py
```

The bare start code is `code/project_setup`. Its three files are close to the first commit: only the image paths changed, from `../graphics` to `../../graphics`, so they match the other step folders. It loads no images, so it runs fine.

## The files in a step folder

A step folder only holds the files it needs yet. `final` has all eight.

### `main.py` - the program start

Makes the window, loads every image and sound into one place, and starts the round wipe transition.
Then it runs the main loop: read the keys, update the editor or the level, draw, repeat.
It switches between the editor and the played level with the `switch` method.
In `final` it also holds the extra controls: pause with `P`, frame rate with `F3` and fullscreen with `F11`.

### `settings.py` - the shared values

One place for numbers and tables that many files read:

- `TILE_SIZE`, `WINDOW_WIDTH`, `WINDOW_HEIGHT`, `ANIMATION_SPEED`.
- `EDITOR_DATA`: one row per editor item. Each row says the style (terrain, coin, enemy, palm...), the type (tile or object), the menu button image, the preview image and the animation folder.
- `NEIGHBOR_DIRECTIONS`: the eight letters A to H and the grid step each letter means. Terrain images are named with these letters, so a tile knows which sides touch other terrain.
- `LEVEL_LAYERS`: the draw order, from clouds behind to the player and terrain in front.
- The color values used by the editor and the level.

### `editor.py` - the level editor

Draws the grid, the sky, the clouds and support lines.
Handles panning with the middle mouse button and the wheel, choosing items with the arrow keys or the menu, placing and removing tiles, and dragging objects.
`create_grid()` turns the drawn cells into the level grid that the game plays.
It also holds two small classes:

- `CanvasTile` - one grid cell: does it have terrain, water, a coin, an enemy, and which objects sit on it.
- `CanvasObject` - a draggable sprite in the editor, such as the player or a palm tree.

### `menu.py` - the item menu

The box in the bottom right corner of the editor.
Builds its buttons from `EDITOR_DATA`, draws the item icon on each button, switches to the next variant on right click, toggles the palm foreground/background set on middle click, and reports the picked item.
`Button` is one clickable square.

### `level.py` - the playable level

Builds every sprite from the level grid, sorts them into groups (all sprites, coins, damage, collisions, shells), and keeps the camera on the player with `CameraGroup`.
Draws the sky, horizon, sea and moving clouds, collects coins, plays the coin and hit sounds, and returns to the editor on `Escape`.

### `sprites.py` - the game objects

- `Generic` - a still sprite at a position, with a layer number.
- `Block` - an invisible block used for collision.
- `Cloud` - a cloud that drifts left and removes itself at the end.
- `Animated` - a sprite that cycles through image frames.
- `Particle` - the coin pickup burst; it disappears after its last frame.
- `Coin` - gold, silver or diamond.
- `Spikes` - a still hazard with a pixel mask.
- `Tooth` - an enemy that walks, turns at walls and at edges, and kills itself if it starts in the air.
- `Shell` - an enemy that shoots pearls when the player is close.
- `Pearl` - the projectile; it removes itself after a set time.
- `Player` - input, gravity, horizontal and vertical collision, jump, damage with a short invulnerability time, and the idle, run, jump and fall animations.

### `support.py` - the image loaders

- `import_folder(path)` - loads every image in a folder into a list.
- `import_folder_dict(path)` - loads them into a dict keyed by file name without the extension.

### `timer.py` - the small timer

`Timer(duration)` counts milliseconds. `activate()` starts it and `update()` turns it off when the time is over. Used for invulnerability, the shell attack cooldown and the pearl life time.

## The steps

| Step | What it adds |
| --- | --- |
| `project_setup` | The bare start: a white window and a quit handler. Only the image paths changed since the first commit. |
| `editor_origin` | The editor origin point and the tile grid lines. |
| `custom_cursor` | A custom mouse cursor. |
| `item_menu` | The item menu with clickable buttons. |
| `canvas_tile` | The grid data model: a cell can hold terrain, water, a coin or an enemy. |
| `tile_drawing` | Draws placed tiles on the screen. |
| `terrain_neighbors` | Terrain images that match their neighbors (the A to H system). |
| `water_tiles` | Water tiles with a surface part and a deep part. |
| `animations` | Animated water and item frames. |
| `tile_deletion` | Removes tiles with the right mouse button. |
| `canvas_objects` | Objects you can place, such as palms and the player. |
| `object_rate_limit` | The timer helper and the object placement rate limit. |
| `placement_preview` | A ghost preview and a selection frame. |
| `sky_and_clouds` | The sky, the horizon and drifting clouds. |
| `grid_export` | Builds the level grid from the drawn cells. |
| `draw_order_fix` | Fixes the draw order of terrain and water. |
| `scene_transition` | The round wipe transition between editor and level. |
| `level_terrain_player` | First playable build: terrain and the player. |
| `animated_water` | Animated water and scenery in the level. |
| `coins_and_enemies` | Draws coins, enemies and the layer order. |
| `player_movement` | The camera and player movement with gravity. |
| `player_animation` | Player animations: idle, run, jump and fall. |
| `camera_follow` | The camera follows the player. |
| `shell_enemy` | The shell enemy that shoots pearls. |
| `tooth_enemy` | The walking tooth enemy. |
| `damage_system` | Damage and a short time with no damage. |
| `level_background` | Sky, horizon and clouds inside the played level. |
| `audio` | Coin, hit and jump sounds, plus the background music. |
| `final` | The complete game, plus pause, frame rate and fullscreen. |

`grid_export` and `draw_order_fix` used to print the level grid to the terminal when you pressed Enter. That debug print is gone, so in those two steps Enter does nothing. `scene_transition` adds the transition and the first played level, so Enter works again from there on.

## The single-file version

`levelloom.py` is the same finished game as `final`, joined into one file.
It is split into named sections with comment headers, in this order:

1. Settings
2. Asset loading helpers
3. Timer
4. Editor menu
5. Game sprites
6. Playable level
7. Level editor
8. Main and transition

A section only uses code from the sections above it, so you can read the file from top to bottom.

## How long the project takes to code

About 50 to 70 hours for one developer who knows Python and pygame.

| Part | Time |
| --- | --- |
| Setup, window, settings | 2 h |
| Editor: grid, pan, menu, placing, objects, preview | 18 h |
| Terrain edges, water, animations, deleting | 10 h |
| Sky, clouds, export, transition | 8 h |
| Level rendering, camera, layers | 10 h |
| Player movement, collision, animations | 8 h |
| Enemies: shell, pearls, tooth | 8 h |
| Damage, sounds, music | 4 h |
| Bug fixing and polish | 8 h |
