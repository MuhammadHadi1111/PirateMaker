# Step 19 - `19_animated_water`

Step 19 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Animated water and palms in the level.

**Start from:** copy the folder `18_level_terrain_player`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `sprites.py` | changed |
| `main.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/19_animated_water
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 57 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | top of the file | 1 | 0 |
| `sprites.py` | `Animated` | 1 | 0 |
| `sprites.py` | `Animated.__init__` | 4 | 0 |
| `sprites.py` | `Animated.animate` | 4 | 0 |
| `sprites.py` | `Animated.update` | 2 | 0 |
| `sprites.py` | `Particle` | 1 | 0 |
| `sprites.py` | `Particle.__init__` | 3 | 0 |
| `sprites.py` | `Particle.animate` | 6 | 0 |
| `sprites.py` | `Coin` | 1 | 0 |
| `sprites.py` | `Coin.__init__` | 4 | 0 |
| `level.py` | top of the file | 1 | 1 |
| `level.py` | `Level.__init__` | 2 | 0 |
| `level.py` | `Level.build_level` | 8 | 0 |
| `level.py` | `Level.get_coins` | 4 | 0 |
| `level.py` | `Level.run` | 2 | 1 |
| `main.py` | `Main.imports` | 6 | 0 |
| `main.py` | `Main.switch` | 7 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `18_level_terrain_player`. The step after is `20_coins_and_enemies`.
