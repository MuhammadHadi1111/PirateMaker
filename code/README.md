# PirateMaker - the code folder

This folder holds the whole game. `main.lua` at the top of the project puts `code/` on the require path, and `code/game.lua` starts everything.
Every Lua file is loaded with `require` using a path from this folder, for example `require("core.save")` or `require("gameplay.player")`.

## How to run

Run this from the project folder, the folder with `main.lua`:

```
love .
love . --selftest
```

## Map of the folder

| Folder or file | What it holds |
| --- | --- |
| `game.lua` | The App: boots every system, owns the scene registry, the transition wipe, global keys (F3, F11), autosave and the LÖVE callbacks. |
| `settings.lua` | Shared numbers, colors, the 53 entry `EDITOR_DATA` table, `ITEM` numbers and the `ITEM_ENEMY` / `ITEM_PICKUP` / `ITEM_HAZARD` / `ITEM_PALM` maps. |
| `support.lua` | Small helpers: clamp, approach, sign, overlap, distance, `key`, `key_to_cell`, time format, mouse cursor helpers. |
| `timer.lua` | The small countdown timer used by the original sprites. |
| `group.lua` | A list of sprites that update and draw together (clouds, for example). |
| `menu.lua` | The editor palette panel: 53 buttons with icons or glyph badges. Left click selects, right click cycles the variant, middle click flips palm layers. |
| `sprites.lua` | The original Level Loom sprite classes: Generic, Block, Cloud, Animated, Particle, Coin, Spikes, Tooth, Shell, Pearl, Player. |
| `level.lua` | The playable World runtime. Builds the level from a layout, runs the player, enemies, bosses, blocks, pickups, hazards, projectiles, effects, camera, HUD hooks, completion and game over. |
| `editor.lua` | The full level editor, built out from the original palette menu. |
| `selftest.lua` | The built-in checks behind `love . --selftest`. |
| `core/` | Shared systems that have no gameplay rules of their own. |
| `gameplay/` | The moving parts of a level. |
| `levels/` | The handcrafted story maps and the tutorial maps. |
| `scenes/` | Every screen of the game: title, menus and play. |

### `core/` - shared systems

| File | What it does |
| --- | --- |
| `json.lua` | A small JSON encoder and decoder for the save file, custom levels and share codes. |
| `input.lua` | Keyboard, mouse and controller input in actions: left, right, up, down, jump, run, confirm, back, pause. Stores the key bindings. |
| `save.lua` | Three save slots, options, records, statistics, leaderboards, achievements, costumes, tutorials, Field Guide sightings, Boss Rush records, custom level files. Writes `piratemaker_save.json`. |
| `audio.lua` | Builds every music track and sound effect in Lua at load time (with two recorded `.ogg` tracks added), handles volume, fades, pause, and the music intensity layer. |
| `assets.lua` | Loads and caches images and animation frames for the original sprites and the new drawing code. |
| `camera.lua` | Follows the player, clamps to the level, zooms into boss arenas, checks `visible(x, y, w, h)`. |
| `effects.lua` | Screen shake, flashes, hit-stop, slow motion, damage flash, vignette, weather and the scene transition wipe. |
| `particles.lua` | The particle system: coins, sparks, dust, fire, smoke, bubbles, confetti, explosions, rings. |
| `backdrop.lua` | Procedural skies, sea, fog, stars, far islands and themed backgrounds for every world. |
| `ui.lua` | Fonts, panels, bars, stars, hearts, coins, key caps, hints, toasts, the shared menu widget (`UI.new_menu`) and the drawing helpers. |
| `worlds.lua` | The six worlds: names, blurbs, colors, themes, music, boss and unlock rules. |
| `leveldata.lua` | The ASCII map legend, `parse` for map definitions, `from_grid` for editor grids, `build` and `load_all`. |
| `levelcode.lua` | The `PM1:` share code encoder and decoder for custom levels. |
| `guide.lua` | The Field Guide: 8 categories, 85+ entries with facts and tips, `mark`, `is_unlocked`, `discovered_total`. |
| `medals.lua` | Gold, Silver and Bronze time medals against each level's par time. |
| `achievements.lua` | The 37 achievement definitions, `refresh` and unlock toasts. |
| `skins.lua` | The 16 pirate costumes, their unlock tasks and the recolored player frames. |

### `gameplay/` - the moving parts

| File | What it does |
| --- | --- |
| `player.lua` | Movement, variable jump, air jump (Feather), water swim, ice friction, damage, shield, magnet, invulnerability, respawn, drawing. |
| `enemies.lua` | The 15 enemy types with their own update and draw code. |
| `bosses.lua` | The Boss class and the six boss definitions: attacks, phases, transitions, weak points and drawing. |
| `blocks.lua` | Bricks, steel, ice, crates, item blocks, gates, switches, one-way, moving, lift, crumbling platforms and springboards. |
| `hazards.lua` | Saw blades and fire geysers. |
| `pickups.lua` | Coins, gems, star coins, hearts, extra lives and the power-up badge. |
| `projectiles.lua` | Pearls, ink, bones, cannonballs, fireballs and other enemy and boss shots, plus shockwaves. |

### `levels/` - the maps

| File | What it holds |
| --- | --- |
| `tutorial.lua` | 6 tutorial lessons (tut-1 to tut-6). |
| `world1.lua` ... `world6.lua` | 6 story levels per world: `1-1` to `1-5` and `1-B`, up to `6-1` to `6-6`... `6-B`. Each level has `id`, `name`, `par`, `intro`, `boss` (boss levels), `music` and an ASCII `map`. |

### `scenes/` - the screens

| File | What it does |
| --- | --- |
| `common.lua` | Shared scene helpers: backdrop, header, footer hints, rating stars, stat cards, `fit_text`, theme lookup. |
| `title.lua` | The title screen, logo, animated cove and main menu. |
| `saveslots.lua` | Pick, create or erase one of the three save slots. |
| `worldmap.lua` | The route through the six worlds and the level stops on each. |
| `levelselect.lua` | All 36 levels with records, medals, star coins and a voyage record panel. |
| `play.lua` | Runs a Level: HUD, banners, pause menu, results, game over and Boss Rush flow. |
| `bossrush.lua` | Pick a beaten boss and start a Boss Rush. |
| `guide.lua` | The Field Guide browser with 8 tabs, list and detail card. |
| `tutorial.lua` | The tutorial lesson list. |
| `options.lua` | Volumes, screen options, key bindings, Music Room and reset. |
| `jukebox.lua` | Music Room and Sound Test: 12 tracks and 44 sound effects. |
| `controls.lua` | Key binding editor. |
| `achievements.lua` | Badge list with categories and unlock state. |
| `stats.lua` | Full statistics screen, medals, guide progress and Boss Rush records. |
| `leaderboard.lua` | Local top ten runs for every level. |
| `costumes.lua` | Costume picker with previews and unlock tasks. |
| `credits.lua` | Credits page. |
| `custom.lua` | Your saved custom levels: play, edit, share, delete. |

## How a level is defined

Story levels use ASCII maps. One character is one 64x64 tile cell. The legend lives in `core/leveldata.lua`:

```
  # ground      X steel       B brick       ? item block  C crate     I ice
  g gate        e switch      = one-way     - move H      | move V    ~ crumble
  S spring      ^ spikes      w water       l lava        F goal      p spawn
  k checkpoint  o gold        c silver      d diamond     * star      h heart
  + power-up    m magnet      b boots       f feather     u shield    1 extra life
  T tooth       R crab        Q squid       Z slime       G gull      J jelly
  Y bat         O octopus     K cannon      N skeleton    M mummy     a keg
  % saw         ! geyser      P palm fg     q palm bg     9 boss spawn
```

Each level definition has this shape:

```lua
{
	id = "1-1",
	name = "Sunny Landing",
	par = 70,
	intro = "A short line of advice shown when the level starts.",
	music = "classic",
	map = [[
...13 to 14 rows of 72 characters...
]],
}
```

Boss levels add `boss = "kraken"` (or `golem`, `witch`, `titan`, `dragon`, `admiral`) and a `9` in the map where the boss waits. The arena is 8 tiles to each side of the `9` and must have flat ground.

Custom levels use a layered grid made by the editor:

```lua
{
	terrain = {[key] = true},          blocks = {[key] = kind},
	platforms = {[key] = kind},        water = {[key] = true},
	lava = {[key] = true},             coins = {[pixel_key] = item_id},
	pickups = {[key] = item_id},       enemies = {[key] = item_id},
	hazards = {[key] = item_id},       ["bg palms"] = {[pixel_key] = item_id},
	["fg objects"] = {[pixel_key] = item_id},
}
```

`core/leveldata.lua` turns both kinds of data into one layout table that `level.lua` builds a World from.

## How to add a level or a piece

- **New story level**: add a map table to the right `levels/worldN.lua` list. Keep 36+ total and give the level an `id`, `name`, `par`, `intro` and `at least 3 star coins`.
- **New boss**: add a definition to `Bosses.defs` in `gameplay/bosses.lua` (name, title, size, color, `update_position`, `weak_rect`, `choose_attack`, `tick_attack`, `draw`) and point a boss level at it.
- **New editor piece**: append a row to `settings.EDITOR_DATA`, give it the next `ITEM` number and add it to the right `ITEM_*` table. The editor and the level loader read those tables.
- **New guide entry**: add a table to `Guide.entries` in `core/guide.lua` with `id`, `cat`, `name`, `where`, `glyph`, `color`, `desc`, `tips` (2 or more) and `stats` (2 or more).

## The self test

```
love . --selftest
```

The self test prints one line per check and finishes with `== Result: N passed, M failed ==`. It exits with code 0 only when every check passes. It runs against a temporary "Selftest Bot" profile in slot 3 and puts your own slots back at the end, so your saves are not touched.

## Drawing and sound

Every frame is drawn with LÖVE shapes and the original PNG art in `graphics/`. New tiles, enemies, bosses, particles and backgrounds are drawn procedurally in code, so the game adds no new image files.

All new music and every sound effect are synthesized into LÖVE SoundData buffers by `core/audio.lua` when the game loads. The two recorded tracks (`audio/SuperHero.ogg` and `audio/Explorer.ogg`) are still used for World 1 and the editor.
