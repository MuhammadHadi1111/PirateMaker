# Step 18 - `18_level_terrain_player`

Step 18 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** First playable build: terrain and the player.

**Start from:** copy the folder `17_scene_transition`. Then make these changes:

| File | Change |
| --- | --- |
| `sprites.py` | new file |
| `level.py` | changed |
| `main.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/18_level_terrain_player
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 45 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | the whole file | 28 | 0 |
| `level.py` | top of the file | 1 | 0 |
| `level.py` | `Level.__init__` | 3 | 1 |
| `level.py` | `Level.build_level` | 7 | 0 |
| `level.py` | `Level.run` | 3 | 1 |
| `main.py` | `Main.switch` | 3 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `17_scene_transition`. The step after is `19_animated_water`.
