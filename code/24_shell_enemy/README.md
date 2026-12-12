# Step 24 - `24_shell_enemy`

Step 24 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The shell enemy that shoots pearls.

**Start from:** copy the folder `23_camera_follow`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `main.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/24_shell_enemy
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 65 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | top of the file | 1 | 0 |
| `sprites.py` | `Shell.__init__` | 5 | 1 |
| `sprites.py` | `Shell.animate` | 14 | 0 |
| `sprites.py` | `Shell.get_status` | 5 | 0 |
| `sprites.py` | `Shell.update` | 4 | 0 |
| `sprites.py` | `Pearl` | 1 | 0 |
| `sprites.py` | `Pearl.__init__` | 7 | 0 |
| `sprites.py` | `Pearl.update` | 6 | 0 |
| `level.py` | `Level.__init__` | 1 | 0 |
| `level.py` | `Level.build_level` | 18 | 2 |
| `main.py` | `Main.imports` | 1 | 0 |
| `main.py` | `Main.switch` | 2 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `23_camera_follow`. The step after is `25_tooth_enemy`.
