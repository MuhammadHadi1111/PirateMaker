# Step 27 - `27_level_background`

Step 27 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Sky, horizon and clouds inside the played level.

**Start from:** copy the folder `26_damage_system`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `main.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/27_level_background
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 63 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | top of the file | 1 | 1 |
| `sprites.py` | `Cloud` | 1 | 0 |
| `sprites.py` | `Cloud.__init__` | 5 | 0 |
| `sprites.py` | `Cloud.update` | 5 | 0 |
| `level.py` | top of the file | 2 | 1 |
| `level.py` | `Level.__init__` | 9 | 0 |
| `level.py` | `Level.build_level` | 3 | 0 |
| `level.py` | `Level.event_loop` | 6 | 0 |
| `level.py` | `Level.startup_clouds` | 7 | 0 |
| `level.py` | `CameraGroup.draw_horizon` | 14 | 0 |
| `level.py` | `CameraGroup.custom_draw` | 7 | 1 |
| `main.py` | `Main.imports` | 1 | 0 |
| `main.py` | `Main.switch` | 2 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `26_damage_system`. The step after is `28_sound`.
