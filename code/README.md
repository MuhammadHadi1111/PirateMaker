# Level Loom - the code folder

This folder holds the whole game: 9 Lua files and this page. Nothing else.
The start file `main.lua` at the top of the project loads them.

## How to run

Run this from the project folder, the folder with `main.lua`:

```
love .
```

## The files

| File | What it holds |
| --- | --- |
| `settings.lua` | The shared numbers, the editor items and the colors. |
| `support.lua` | The image loaders and small helpers. |
| `timer.lua` | The small timer. |
| `group.lua` | A list of sprites that update and draw together. |
| `menu.lua` | The item menu of the editor. |
| `sprites.lua` | The game objects: coins, enemies, the player and so on. |
| `level.lua` | The level you play and the camera. |
| `editor.lua` | The level editor. |
| `game.lua` | The program start, the scene switch and the round wipe. |

A file only uses files above it in this table. Read them in this order.
The order to type them is in [CODING_ORDER.md](../CODING_ORDER.md).

## What each file does

### `settings.lua` - the shared values

One place for numbers and tables that many files read:

- `TILE_SIZE`, `WINDOW_WIDTH`, `WINDOW_HEIGHT`, `ANIMATION_SPEED`.
- `EDITOR_DATA`: one row per editor item. Each row says the style (terrain, coin, enemy, palm...), the type (tile or object), the menu button image, the preview image and the animation folder.
- `NEIGHBOR_DIRECTIONS`: the eight letters A to H and the grid step each letter means. Terrain images are named with these letters, so a tile knows which sides touch other terrain.
- `LEVEL_LAYERS`: the draw order, from clouds behind to the player and terrain in front.
- The color values used by the editor and the level.

### `support.lua` - the image loaders

- `import_folder(path)` - loads every image in a folder into a list.
- `import_folder_dict(path)` - loads them into a table keyed by file name without the extension.
- Small helpers for colors, rectangles, overlaps and cell keys.

### `timer.lua` - the small timer

`Timer(duration)` counts seconds. `activate()` starts it and `update()` turns it off when the time is over. Used for invulnerability, the shell attack cooldown and the pearl life time.

### `group.lua` - a list of sprites

A group holds sprites, updates them all and draws them all. The camera group keeps the view on the player.

### `menu.lua` - the item menu

The box in the bottom right corner of the editor.
Builds its buttons from `EDITOR_DATA`, draws the item icon on each button, switches to the next variant on right click, toggles the palm foreground/background set on middle click, and reports the picked item.
`Button` is one clickable square.

### `sprites.lua` - the game objects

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

### `level.lua` - the playable level

Builds every sprite from the level grid, sorts them into groups (all sprites, coins, damage, collisions, shells), and keeps the camera on the player with the camera group.
Draws the sky, horizon, sea and moving clouds, collects coins, plays the coin and hit sounds, and returns to the editor on `Escape`.

### `editor.lua` - the level editor

Draws the grid, the sky, the clouds and support lines.
Handles panning with the middle mouse button and the wheel, choosing items with the arrow keys or the menu, placing and removing tiles, and dragging objects.
`create_grid()` turns the drawn cells into the level grid that the game plays.
It also holds two small tables:

- `CanvasTile` - one grid cell: does it have terrain, water, a coin, an enemy, and which objects sit on it.
- `CanvasObject` - a draggable sprite in the editor, such as the player or a palm tree.

### `game.lua` - the program start

Makes the window, loads every image and sound into one place, and starts the round wipe transition.
Then it runs the main loop: read the keys, update the editor or the level, draw, repeat.
It switches between the editor and the played level with `switch`.
It also holds the extra controls: pause with `P`, frame rate with `F3` and fullscreen with `F11`, and it sets the custom mouse cursor.

## The same game, with small differences from the original

The original Level Loom is written in Python with pygame. This copy is Lua with LÖVE.
The rules, the images, the numbers and the controls are the same.
Four things work in a simpler way:

- **Damage** uses the sprite rectangle, not a pixel mask. A hit needs the player rectangle to touch the hazard rectangle.
- **The invulnerable flash** makes the player half transparent for a moment. It does not draw a white silhouette.
- **The clouds** appear on a time count, not on a timer event.
- **The round wipe** uses a stencil circle. The hole shrinks to zero, then grows again.

Two more small differences:

- **The item numbers start at 1.** Python counts from 0, because its tables are lists. Lua tables count from 1.
- **`settings.lua` holds every value from the start.** You never add values to it later.

## Which images and sounds the game uses

The images come from `../graphics` and the sounds from `../audio`, relative to the project folder.
Every path in the code starts with `graphics/` or `audio/`, for example `graphics/menu/land.png` or `audio/coin.wav`.
LÖVE reads the game folder, so keep the three folders side by side.

`graphics/README.md` lists every image and `audio/README.md` lists every sound.

## How long the project takes to code

About 50 to 70 hours for a beginner who types every line by hand. About 20 to 30 hours if you already know Lua and LÖVE.
The method to type it by hand is in [TYPING_GUIDE.md](../TYPING_GUIDE.md).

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
