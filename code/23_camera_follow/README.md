# Step 23 - `23_camera_follow`

Step 23 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The camera follows the player.

**Start from:** copy the folder `22_player_animation`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/23_camera_follow
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 26 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | `Generic.__init__` | 2 | 1 |
| `sprites.py` | `Animated.__init__` | 2 | 2 |
| `level.py` | `Level.__init__` | 1 | 1 |
| `level.py` | `Level.build_level` | 6 | 6 |
| `level.py` | `Level.run` | 1 | 1 |
| `level.py` | `CameraGroup` | 1 | 0 |
| `level.py` | `CameraGroup.__init__` | 4 | 0 |
| `level.py` | `CameraGroup.custom_draw` | 9 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `22_player_animation`. The step after is `24_shell_enemy`.
