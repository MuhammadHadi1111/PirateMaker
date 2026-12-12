# Step 22 - `22_player_animation`

Step 22 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Player animations: idle, run, jump and fall.

**Start from:** copy the folder `21_player_movement`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `main.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/22_player_animation
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 27 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | `Player.__init__` | 7 | 3 |
| `sprites.py` | `Player.get_status` | 7 | 0 |
| `sprites.py` | `Player.animate` | 5 | 0 |
| `sprites.py` | `Player.input` | 2 | 0 |
| `sprites.py` | `Player.update` | 2 | 0 |
| `level.py` | `Level.build_level` | 1 | 1 |
| `level.py` | `Level.run` | 0 | 1 |
| `main.py` | `Main.imports` | 1 | 0 |
| `main.py` | `Main.switch` | 2 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `21_player_movement`. The step after is `23_camera_follow`.
