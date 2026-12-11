# Level Loom - the graphics folder

This folder holds every image. All images are PNG files with a transparent background.
The code loads a whole folder with `import_folder` (a list) or `import_folder_dict` (a dict by file name), or one file with `pygame.image.load`.
From a step folder the paths start with `../../graphics`; from `levelloom.py` they start with `../graphics`.

The artwork is from Pixelfrog: https://pixelfrog-assets.itch.io/treasure-hunters (CC0).

## `cursors/`

- `mouse.png` - the custom mouse pointer, set once in `main.py`.
- `handle.png` - the round handle you drag to move the sky line in the editor.

## `clouds/`

3 cloud images. The editor and the level pick one at random and let it drift across the sky. There is no fixed order.

## `terrain/`

- `terrain/water/water_bottom.png` - the deep water block, used under the animated surface.
- `terrain/water/animation/0.png`, `1.png`, `2.png` - the 3 frames of the moving water surface.
- `terrain/land/` - 232 images for the ground. Each file name is a set of letters from `A` to `H`. Each letter is one side that touches another land tile:
  - `A` = above, `B` = above right, `C` = right, `D` = below right, `E` = below, `F` = below left, `G` = left, `H` = above left.
  - For example `AFG.png` is land with land above, below left and left; it draws a corner that fits there.
  - If a name has no matching file, the editor uses `X.png`, the plain block.
- `terrain/palm/` - 8 palm tree sets, each a folder of 4 animation frames:
  - `small_fg`, `large_fg`, `left_fg`, `right_fg` - palm trees in front of the player. They also get a collision block.
  - `small_bg`, `large_bg`, `left_bg`, `right_bg` - the same trees behind the player, in the background layer.

## `items/`

- `items/gold/` - 4 frames of the spinning gold coin.
- `items/silver/` - 4 frames of the silver coin.
- `items/diamond/` - 4 frames of the diamond coin.
- `items/particle/` - 3 frames of the burst that shows when a coin is picked up.

## `enemies/`

- `enemies/spikes/spikes.png` - the still spike hazard. It uses a pixel mask, so only the spikes hurt.
- `enemies/tooth/` - the walking tooth enemy, in three folders:
  - `idle/` - 8 frames, used when it stands still.
  - `run_left/` - 6 frames, walking left.
  - `run_right/` - 6 frames, walking right.
- `enemies/shell_left/` and `enemies/shell_right/` - the shell enemy that shoots pearls:
  - `idle/` - 1 frame.
  - `attack/` - 5 frames; the pearl leaves the shell at the third frame.
  - The `right` set is the mirrored copy, made with `pygame.transform.flip` in the code, so the shell can face both ways.
- `enemies/pearl/pearl.png` - the pearl projectile the shell shoots.

## `player/`

8 folders of animation frames for the pirate:
- `idle_left/` (5 frames), `idle_right/` (5 frames)
- `run_left/` (6 frames), `run_right/` (6 frames)
- `jump_left/` (1 frame), `jump_right/` (1 frame)
- `fall_left/` (1 frame), `fall_right/` (1 frame)

The code picks `status_orientation`, for example `run_left`, so the player always faces the way it moves.

## `menu/`

17 button icons, one per editor item: `land.png`, `water.png`, `gold.png`, `silver.png`, `diamond.png`, `spikes.png`, `tooth.png`, `shell_left.png`, `shell_right.png`, `small_fg.png`, `large_fg.png`, `left_fg.png`, `right_fg.png`, `small_bg.png`, `large_bg.png`, `left_bg.png`, `right_bg.png`.
`settings.py` points each item at its icon with `menu_surf`.

## `preview/`

The same 17 pictures, made see-through in the code. They follow the mouse and show where the selected item will go. `settings.py` points each item at its picture with `preview`.
